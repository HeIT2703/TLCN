# -*- coding: utf-8 -*-
"""Dựng bản báo cáo đầy đủ: chèn Chương 4, Chương 5 và Kết luận vào bản sao docx.

Cách chạy (Python 3, chỉ dùng thư viện chuẩn):
    python -I build_report.py
- Đọc file gốc bao-cao/input/TIỂU LUẬN CHUYÊN NGÀNH.docx (không ghi đè).
- Ghi bao-cao/output/report/TIEU_LUAN_CHUYEN_NGANH_CH4_CH5.docx.
- Nội dung chèn NGAY TRƯỚC tiêu đề "TÀI LIỆU THAM KHẢO"; tài liệu mới đánh số tiếp
  từ [19] sau mục [18]. Không sửa Lời mở đầu, Chương 1-3 và metadata tác giả.
- Hình/Bảng/Đoạn mã đánh số tự động theo thứ tự xuất hiện: Hình từ 53,
  Bảng từ 7, Đoạn mã từ 1. Số liệu đọc từ bao-cao/output/results_v3/*.csv.
"""
import os
import re
import sys
import struct
import zipfile

sys.stdout.reconfigure(encoding='utf-8')
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import docx_lib as D  # noqa: E402
import provenance as P  # noqa: E402

OUT_DIR = os.path.dirname(HERE)                      # bao-cao/output/report
BASE = os.path.dirname(OUT_DIR)                      # bao-cao/output
PROJECT = os.path.dirname(os.path.dirname(BASE))     # thư mục gốc dự án
SRC_DOCX = os.path.join(os.path.dirname(BASE), 'input', 'TIỂU LUẬN CHUYÊN NGÀNH.docx')
OUT_DOCX = os.path.join(OUT_DIR, 'TIEU_LUAN_CHUYEN_NGANH_CH4_CH5.docx')
FIG_DIR = os.path.join(BASE, 'figures_v3')
RES_DIR = os.path.join(BASE, 'results_v3')

FIG_START, TAB_START, CODE_START = 53, 7, 1
EMU_PER_CM = 360000


class Ctx:
    """Bộ đăng ký hình/bảng/đoạn mã; số thứ tự được gán sau khi dựng xong."""

    def __init__(self):
        self.images = []          # (key, path)
        self.next_pid = 900001

    # ---- tham chiếu trong văn bản (thay bằng số ở bước cuối) ----
    @staticmethod
    def H(key):
        return f'Hình «FIG:{key}»'

    @staticmethod
    def B(key):
        return f'Bảng «TAB:{key}»'

    @staticmethod
    def M(key):
        return f'Đoạn mã «CODE:{key}»'

    # ---- khối hình ----
    def figure(self, key, filename, text, width_cm=15.0, source='Nhóm thực hiện'):
        path = os.path.join(FIG_DIR, filename)
        if not os.path.isfile(path):
            raise FileNotFoundError(path)
        w, h = png_size(path)
        cx = int(width_cm * EMU_PER_CM)
        cy = int(cx * h / w)
        rid = f'rIdCH{len(self.images) + 1:03d}'
        self.images.append((rid, path))
        pid = self.next_pid
        self.next_pid += 1
        if source == 'Nhóm thực hiện':
            source = P.source('FIG', key)
        return [D.image(rid, cx, cy, pid, filename),
                D.caption_below(f'Hình «FIGDEF:{key}».', text, source)]

    # ---- khối bảng: chú thích phía trên ----
    def table(self, key, text, header, rows, widths, source='Nhóm thực hiện', **kw):
        if source == 'Nhóm thực hiện':
            source = P.source('TAB', key)
        return [D.caption(f'Bảng «TABDEF:{key}».', text, source),
                D.table(header, rows, widths, **kw), D.spacer()]

    # ---- khối đoạn mã: chú thích phía trên, nội dung trích nguyên văn ----
    def code(self, key, text, rel_path, first, last, source=None, drop_blank=False):
        lines = read_lines(rel_path)[first - 1:last]
        note = ''
        if drop_blank:
            lines = [ln for ln in lines if ln.strip()]
            note = '; đã bỏ các dòng trống'
        cap = f'{text} (trích dòng {first}–{last}, {rel_path.replace(os.sep, "/")}{note})'
        return [D.caption(f'Đoạn mã «CODEDEF:{key}».', cap, source),
                D.code_block([ln.rstrip('\n').replace('\t', '    ') for ln in lines]), D.spacer()]


def code_ranges(ctx, key, text, rel_path, ranges, source=None):
    """Đoạn mã gồm nhiều khúc dòng không liền nhau, ngăn cách bằng dòng '...'."""
    allx = read_lines(rel_path)
    out, labels = [], []
    for k, (a, b) in enumerate(ranges):
        if k:
            out.append('    ...')
        out += [ln.rstrip().replace(chr(9), '    ') for ln in allx[a - 1:b]]
        labels.append(f'{a}' if a == b else f'{a}–{b}')
    cap = f'{text} (trích dòng {", ".join(labels)}, {rel_path.replace(os.sep, "/")})'
    return [D.caption(f'Đoạn mã «CODEDEF:{key}».', cap, source), D.code_block(out), D.spacer()]


def read_lines(rel_path):
    # Đếm dòng theo LF (như grep -n / wc -l). Vài file gốc của tác giả kết thúc dòng bằng CR CR LF;
    # coi cả cụm CR trước LF là một lần xuống dòng để không sinh dòng trống giả.
    with open(os.path.join(PROJECT, rel_path), 'rb') as f:
        return re.split(r'\r*\n', f.read().decode('utf-8'))


def find_line(rel_path, needle, start=1):
    """Số dòng (đếm từ 1) đầu tiên chứa needle, để trích mã không bị lệch dòng."""
    for k, ln in enumerate(read_lines(rel_path), 1):
        if k >= start and needle in ln:
            return k
    raise ValueError(f'Không thấy "{needle}" trong {rel_path}')


def png_size(path):
    with open(path, 'rb') as f:
        head = f.read(24)
    return struct.unpack('>II', head[16:24])


def resolve_numbers(xml):
    for kind, start in (('FIG', FIG_START), ('TAB', TAB_START), ('CODE', CODE_START)):
        defs = re.findall(f'«{kind}DEF:([^»]+)»', xml)
        if len(defs) != len(set(defs)):
            dup = [d for d in defs if defs.count(d) > 1]
            raise ValueError(f'Trùng khóa {kind}: {sorted(set(dup))}')
        num = {k: start + i for i, k in enumerate(defs)}
        refs = set(re.findall(f'«{kind}:([^»]+)»', xml))
        missing = refs - set(num)
        if missing:
            raise ValueError(f'Tham chiếu {kind} chưa định nghĩa: {sorted(missing)}')
        xml = re.sub(f'«{kind}DEF:([^»]+)»', lambda m: str(num[m.group(1)]), xml)
        xml = re.sub(f'«{kind}:([^»]+)»', lambda m: str(num[m.group(1)]), xml)
        print(f'{kind}: {len(defs)} mục, từ {start} đến {start + len(defs) - 1}')
    return xml


def check_first_reference(xml):
    """Mỗi hình/bảng/đoạn mã phải được nhắc tới trong văn bản trước khi xuất hiện."""
    problems = []
    for kind in ('FIG', 'TAB', 'CODE'):
        for m in re.finditer(f'«{kind}DEF:([^»]+)»', xml):
            key = m.group(1)
            first_ref = xml.find(f'«{kind}:{key}»')
            if first_ref < 0 or first_ref > m.start():
                problems.append(f'{kind}:{key}')
    return problems


def check_table_analysis(blocks):
    """Quy tắc trình bày bảng: câu dẫn (kiểm ở check_first_reference) – bảng – đoạn phân tích ngay sau bảng.

    Khối ngay sau bảng (bỏ qua đoạn trống) phải là một đoạn văn thường: không phải tiêu đề, chú thích hình/bảng,
    hình, bảng hay khối mã. Bảng phân tích mã (khóa an_*) và bảng ký hiệu là nội dung tự đủ, không cần đoạn sau.
    """
    problems = []
    for i, blk in enumerate(blocks):
        m = re.search('«TABDEF:([^»]+)»', blk)
        if not m:
            continue
        key = m.group(1)
        if key.startswith('an_') or key in ('glossary',):
            continue
        j = i + 2                                   # chú thích, bảng, rồi các khối sau
        while j < len(blocks) and not plain_text(blocks[j]).strip() and '<w:drawing' not in blocks[j] \
                and '<w:tbl>' not in blocks[j]:
            j += 1
        nxt = blocks[j] if j < len(blocks) else ''
        bad = (not nxt or '<w:tbl>' in nxt or '<w:drawing' in nxt or 'TABDEF:' in nxt or 'FIGDEF:' in nxt
               or re.search(r'w:pStyle w:val="(Heading|heading|\d)', nxt) is not None)
        if bad:
            problems.append(key)
    return problems


def split_body(doc):
    """Tách phần thân thành các phần tử con cấp cao nhất (đoạn, bảng, sectPr)."""
    i0 = doc.index('<w:body>') + len('<w:body>')
    i1 = doc.rindex('</w:body>')
    body = doc[i0:i1]
    pat = re.compile(r'<(/?)w:(p|tbl|sectPr)\b[^>]*?(/?)>')
    depth, start, parts = 0, None, []
    for mt in pat.finditer(body):
        close, selfc = mt.group(1), mt.group(3)
        if selfc:
            if depth == 0:
                parts.append((mt.start(), mt.end()))
            continue
        if not close:
            if depth == 0:
                start = mt.start()
            depth += 1
        else:
            depth -= 1
            if depth == 0:
                parts.append((start, mt.end()))
    return i0, body, parts


def plain_text(xml):
    return ''.join(re.findall(r'<w:t(?: [^>]*)?>([^<]*)</w:t>', xml))


def main():
    import content_ch4
    import content_ch5
    import content_kl
    import references

    ctx = Ctx()
    blocks = []
    blocks += content_ch4.build(ctx)
    blocks += content_ch5.build(ctx)
    blocks += content_kl.build(ctx)
    loose = check_table_analysis(blocks)
    if loose:
        print('CẢNH BÁO - bảng không có đoạn phân tích ngay sau:', loose)
    new_xml = ''.join(blocks)
    late = check_first_reference(new_xml)
    if late:
        print('CẢNH BÁO - nhắc tới sau khi xuất hiện hoặc không nhắc tới:', late)
    new_xml = resolve_numbers(new_xml)

    zin = zipfile.ZipFile(SRC_DOCX)
    files = {n: zin.read(n) for n in zin.namelist()}
    order = zin.namelist()
    doc = files['word/document.xml'].decode('utf-8')
    i0, body, parts = split_body(doc)
    texts = [plain_text(body[a:b]) for a, b in parts]
    k_tltk = next(k for k, t in enumerate(texts) if t.strip() == 'TÀI LIỆU THAM KHẢO')
    k_ref18 = next(k for k, t in enumerate(texts) if t.strip().startswith('[18]'))
    ins_at = i0 + parts[k_tltk][0]
    ref_at = i0 + parts[k_ref18][1]
    refs_xml = ''.join(references.build())
    # chèn từ sau ra trước để vị trí không bị lệch
    doc = doc[:ref_at] + refs_xml + doc[ref_at:]
    doc = doc[:ins_at] + new_xml + D.page_break() + doc[ins_at:]
    files['word/document.xml'] = doc.encode('utf-8')

    rels = files['word/_rels/document.xml.rels'].decode('utf-8')
    add = ''
    for rid, path in ctx.images:
        name = 'media/' + os.path.basename(path).replace('.png', '') + '_' + rid.lower() + '.png'
        files['word/' + name] = open(path, 'rb').read()
        order.append('word/' + name)
        add += (f'<Relationship Id="{rid}" Type="http://schemas.openxmlformats.org/officeDocument/2006/'
                f'relationships/image" Target="{name}"/>')
    rels = rels.replace('</Relationships>', add + '</Relationships>')
    files['word/_rels/document.xml.rels'] = rels.encode('utf-8')

    os.makedirs(OUT_DIR, exist_ok=True)
    with zipfile.ZipFile(OUT_DOCX, 'w', zipfile.ZIP_DEFLATED) as zout:
        for n in order:
            zout.writestr(n, files[n])
    print('Đã ghi', OUT_DOCX, f'({len(ctx.images)} hình mới)')


if __name__ == '__main__':
    main()

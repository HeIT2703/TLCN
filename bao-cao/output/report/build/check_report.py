# -*- coding: utf-8 -*-
"""Rà checklist cho bản báo cáo đã dựng (python -I check_report.py).

1. Lời mở đầu, Chương 1–3 và phần tài liệu [1]–[18] giữ nguyên từng byte so với file gốc.
2. Metadata tác giả (docProps/core.xml) không đổi.
3. Không còn ký hiệu markup sót (^{ _{ ** « » $) trong văn bản.
4. Không có từ cấm trong docx và trong mọi file của bao-cao/output (mã, CSV, ghi chú, tên file).
5. Không nhắc SCRIMP trong Chương 4, Chương 5, Kết luận.
6. Số hình/bảng/đoạn mã liên tục: Hình 53…, Bảng 7…, Đoạn mã 1….
"""
import os
import re
import sys
import zipfile

sys.stdout.reconfigure(encoding='utf-8')
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_report as B  # noqa: E402

FORBIDDEN = [r'\bAI\b', r'\bClaude\b', r'Anthropic', r'ChatGPT', r'mô hình ngôn ngữ', r'\bgenerated\b', r'\bGPT\b',
             r'\bLLM\b']
ok = True


def fail(msg):
    global ok
    ok = False
    print('KHÔNG ĐẠT:', msg)


src = zipfile.ZipFile(B.SRC_DOCX)
out = zipfile.ZipFile(B.OUT_DOCX)
d0 = src.read('word/document.xml').decode('utf-8')
d1 = out.read('word/document.xml').decode('utf-8')

# 1. phần trước điểm chèn và phần tài liệu gốc giữ nguyên
i0, body0, parts0 = B.split_body(d0)
texts0 = [B.plain_text(body0[a:b]) for a, b in parts0]
k_tltk = next(k for k, t in enumerate(texts0) if t.strip() == 'TÀI LIỆU THAM KHẢO')
k18 = next(k for k, t in enumerate(texts0) if t.strip().startswith('[18]'))
prefix = d0[:i0 + parts0[k_tltk][0]]
refs_old = d0[i0 + parts0[k_tltk][0]: i0 + parts0[k18][1]]
tail_old = d0[i0 + parts0[k18][1]:]
if not d1.startswith(prefix):
    fail('Phần Lời mở đầu – Chương 3 bị thay đổi')
else:
    print('Đạt: Lời mở đầu – Chương 3 giữ nguyên từng byte (%d ký tự XML).' % len(prefix))
if refs_old not in d1:
    fail('Danh mục tài liệu [1]–[18] bị thay đổi')
else:
    print('Đạt: tài liệu [1]–[18] giữ nguyên.')
if not d1.endswith(tail_old):
    fail('Phần sau [18] (sectPr) bị thay đổi')
for name in src.namelist():
    if name in ('word/document.xml', 'word/_rels/document.xml.rels'):
        continue
    if src.read(name) != out.read(name):
        fail(f'File {name} trong docx bị thay đổi')
print('Đạt: các phần khác của docx (core.xml, styles, numbering, …) giữ nguyên.' if ok else '')

# phần mới
new = d1[len(prefix):len(d1) - len(tail_old)]
k = new.find(refs_old)
chapters = new[:k]                       # Chương 4, 5, Kết luận
new_refs = new[k + len(refs_old):]       # tài liệu [19] trở đi
new_text = B.plain_text(chapters) + B.plain_text(new_refs)
print('Tài liệu mới:', re.findall(r'\[(\d+)\]', B.plain_text(new_refs)))
# 3. markup sót
# Biểu thức Python chưa được tính (f-string thiếu tiền tố f), bỏ qua các khối mã nền xám.
prose = B.plain_text(re.sub(r'<w:tbl>(?:(?!<w:tbl>).)*?w:fill="F2F2F2".*?</w:tbl>', '', chapters, flags=re.S))
for m in re.finditer(r'\{\s*[A-Za-z_]\w*\s*[.(\[]', prose):
    fail(f'Còn biểu thức chưa tính quanh: …{prose[max(0, m.start() - 40): m.start() + 60]}…')
for pat in [r'\^\{', r'_\{', r'\*\*', '«', '»', r'\$']:
    if re.search(pat, new_text):
        m = re.search(pat, new_text)
        fail(f'Còn ký hiệu "{pat}" quanh: …{new_text[max(0, m.start() - 40): m.start() + 40]}…')
# 4. từ cấm trong docx
for pat in FORBIDDEN:
    for m in re.finditer(pat, new_text):
        fail(f'Từ cấm "{pat}" trong phần mới của docx: …{new_text[max(0, m.start() - 40): m.start() + 40]}…')
    n_old = len(re.findall(pat, B.plain_text(prefix)))
    if n_old:
        print(f'Ghi chú: "{pat}" xuất hiện {n_old} lần trong phần gốc (Lời mở đầu – Chương 3), không sửa.')
# 5. SCRIMP trong phần mới
for m in re.finditer(r'SCRIMP|SCRIM', B.plain_text(chapters), flags=re.I):
    fail(f'Có nhắc SCRIMP trong Chương 4–5/Kết luận: …{new_text[max(0, m.start() - 40): m.start() + 40]}…')
# 5b. tên và nguồn số liệu đã bỏ: Baseline MASS v1 (thay bằng Brute Force từ 24/11/2026), vòng lặp massSearch,
#     tổng hợp v3_* (đối chiếu với Baseline) và exp9_stamp_variants (đo massSearch).
STALE = [r'baseline', r'massSearch', r'v3_accuracy', r'v3_time', r'v3_baseline', r'exp9_stamp',
         r'summary_exp9', r'baseline_ties', r'mass_v1_nn']
for pat in STALE:
    for m in re.finditer(pat, B.plain_text(chapters), flags=re.I):
        txt = B.plain_text(chapters)
        fail(f'Còn "{pat}" (đã bỏ khỏi hệ thống) quanh: …{txt[max(0, m.start() - 50): m.start() + 50]}…')
# 6. đánh số
paras = [B.plain_text(p) for p in chapters.split('</w:p>')]
for kind, start in (('Hình', 53), ('Bảng', 7), ('Đoạn mã', 1)):
    # Chỉ đếm đoạn chú thích (đoạn bắt đầu bằng "Hình N."), không đếm lời dẫn "… Hình 37." trong thân bài.
    nums = [int(m.group(1)) for p in paras for m in [re.match(kind + r' (\d+)\.(?= )', p.strip())] if m]
    labels = sorted(set(nums))
    if labels and labels != list(range(start, start + len(labels))):
        fail(f'{kind} không liên tục: {labels}')
    else:
        print(f'Đạt: {kind} {labels[0]}–{labels[-1]} liên tục ({len(labels)} mục).' if labels else f'{kind}: không có')

# 7. nguồn gốc số liệu: mọi file kết quả ghi trong chú thích phải tồn tại
import provenance as P  # noqa: E402
missing = []
for table in (P.TAB, P.FIG):
    for key, (files, script) in table.items():
        for f in [x.strip() for x in files.split(',')]:
            if not f.startswith('results_v3/') and '/' not in f and not f.endswith(('.csv', '.mat', '.txt')):
                continue
            rel = f if f.startswith('results_v3/') else 'results_v3/' + f
            if '*' in rel:
                import glob
                if not glob.glob(os.path.join(B.BASE, rel)):
                    missing.append(rel)
            elif not os.path.exists(os.path.join(B.BASE, rel)):
                missing.append(rel)
        for s in [x.strip() for x in script.split(',')]:
            if not os.path.isfile(os.path.join(B.BASE, 'experiments', s)):
                missing.append('experiments/' + s)
if missing:
    fail('File nguồn ghi trong chú thích không tồn tại: ' + ', '.join(sorted(set(missing))))
else:
    print('Đạt: mọi file kết quả và script ghi trong chú thích đều tồn tại.')
ncap = len(re.findall(r'số liệu: ', B.plain_text(chapters)))
print(f'Số chú thích có ghi nguồn số liệu: {ncap}.')

# 4b. từ cấm trong mọi file của bao-cao/output
root = B.BASE
for dp, dn, fn in os.walk(root):
    if '__pycache__' in dp:
        continue
    for f in fn:
        path = os.path.join(dp, f)
        for pat in FORBIDDEN:
            if re.search(pat, f):
                fail(f'Từ cấm trong tên file: {path}')
        if f == 'check_report.py':
            continue
        if os.path.splitext(f)[1].lower() in ('.m', '.py', '.csv', '.md', '.txt', '.json', '.log'):
            try:
                txt = open(path, encoding='utf-8', errors='ignore').read()
            except OSError:
                continue
            for pat in FORBIDDEN:
                m = re.search(pat, txt)
                if m:
                    fail(f'Từ cấm "{pat}" trong {os.path.relpath(path, root)}: …{txt[max(0, m.start() - 30): m.start() + 30]}…')
print('KẾT QUẢ:', 'ĐẠT' if ok else 'CÒN LỖI')

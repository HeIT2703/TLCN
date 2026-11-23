# -*- coding: utf-8 -*-
"""Các khối XML (WordprocessingML) theo đúng định dạng đang dùng trong tiểu luận.

Định dạng được sao từ các đoạn có sẵn của Chương 1-3:
- thân bài: Times New Roman 13pt, giãn dòng 1.5 (line=360), cách đoạn 4pt
  (before/after=80), thụt dòng đầu 1.27 cm (firstLine=720), canh đều (both);
- Heading 1: TNR 14pt đậm, căn giữa; Heading 2/3: TNR 13pt đậm;
- chú thích hình/bảng: căn giữa, "Hình N." đậm, phần nguồn in nghiêng.
Nội dung inline dùng ký hiệu đơn giản: **đậm**, __nghiêng__, _{chỉ số dưới},
^{chỉ số trên}, $...$ là công thức OMML (xem omml.py).
"""
import re
from xml.sax.saxutils import escape
from omml import omath, omath_para

TNR = ('<w:rFonts w:ascii="Times New Roman" w:eastAsia="Times New Roman" '
       'w:hAnsi="Times New Roman" w:cs="Times New Roman"/>')
CODE_FONT = '<w:rFonts w:ascii="Consolas" w:eastAsia="Consolas" w:hAnsi="Consolas" w:cs="Consolas"/>'

BODY_PPR = ('<w:spacing w:before="80" w:after="80" w:line="360" w:lineRule="auto"/>'
            '<w:ind w:firstLine="720"/><w:jc w:val="both"/>')
BODY_NOIND_PPR = '<w:spacing w:before="80" w:after="80" w:line="360" w:lineRule="auto"/><w:jc w:val="both"/>'
CENTER_PPR = '<w:spacing w:before="80" w:after="80" w:line="360" w:lineRule="auto"/><w:jc w:val="center"/>'


def rpr(bold=False, italic=False, sz=26, font=TNR, vert=None, color=None):
    # Thứ tự phần tử theo lược đồ: rFonts, b, bCs, i, iCs, color, sz, szCs, vertAlign
    s = font
    if bold:
        s += '<w:b/><w:bCs/>'
    if italic:
        s += '<w:i/><w:iCs/>'
    if color:
        s += f'<w:color w:val="{color}"/>'
    s += f'<w:sz w:val="{sz}"/><w:szCs w:val="{sz}"/>'
    if vert:
        s += f'<w:vertAlign w:val="{vert}"/>'
    return f'<w:rPr>{s}</w:rPr>'


def run(text, **kw):
    if text == '':
        return ''
    return f'<w:r>{rpr(**kw)}<w:t xml:space="preserve">{escape(text)}</w:t></w:r>'


TOKEN = re.compile(r'(\*\*|__|\$[^$]+\$|_\{[^}]*\}|\^\{[^}]*\})')


def inline(text, sz=26, bold=False, italic=False, font=TNR):
    """Chuyển chuỗi có ký hiệu inline thành dãy <w:r>/<m:oMath>."""
    out = []
    b, it = bold, italic
    for part in TOKEN.split(text):
        if part == '':
            continue
        if part == '**':
            b = not b
        elif part == '__':
            it = not it
        elif part.startswith('$') and part.endswith('$') and len(part) > 1:
            out.append(omath(part[1:-1], sz=sz))
        elif part.startswith('_{'):
            out.append(run(part[2:-1], bold=b, italic=it, sz=sz, font=font, vert='subscript'))
        elif part.startswith('^{'):
            out.append(run(part[2:-1], bold=b, italic=it, sz=sz, font=font, vert='superscript'))
        else:
            out.append(run(part, bold=b, italic=it, sz=sz, font=font))
    return ''.join(out)


def p(content_xml, ppr, style=None, rpr_mark=None):
    st = f'<w:pStyle w:val="{style}"/>' if style else ''
    mark = rpr_mark if rpr_mark is not None else rpr()
    return f'<w:p><w:pPr>{st}{ppr}{mark}</w:pPr>{content_xml}</w:p>'


def body(text, indent=True):
    return p(inline(text), BODY_PPR if indent else BODY_NOIND_PPR)


def bullet(text, symbol='-'):
    """Gạch đầu dòng thủ công (thụt trái 0.63 cm, treo 0.63 cm), giống cách liệt kê của Chương 1-3."""
    ppr = ('<w:spacing w:before="80" w:after="80" w:line="360" w:lineRule="auto"/>'
           '<w:ind w:left="720" w:hanging="360"/><w:jc w:val="both"/>')
    return p(run(symbol + '\t') + inline(text), ppr)


def numbered(label, text):
    ppr = ('<w:spacing w:before="80" w:after="80" w:line="360" w:lineRule="auto"/>'
           '<w:ind w:left="720" w:hanging="360"/><w:jc w:val="both"/>')
    return p(run(label + '\t') + inline(text), ppr)


def heading1(text, page_break=True):
    ppr = (('<w:pageBreakBefore/>' if page_break else '') +
           '<w:spacing w:before="80" w:after="80" w:line="360" w:lineRule="auto"/><w:jc w:val="center"/>')
    mark = rpr(bold=True, sz=28)
    return p(run(text, bold=True, sz=28), ppr, style='Heading1', rpr_mark=mark)


def heading2(text):
    ppr = '<w:spacing w:before="120" w:line="360" w:lineRule="auto"/><w:jc w:val="both"/>'
    mark = rpr(bold=True, sz=26)
    return p(run(text, bold=True, sz=26), ppr, style='Heading2', rpr_mark=mark)


def heading3(text):
    ppr = '<w:spacing w:before="80" w:line="360" w:lineRule="auto"/><w:jc w:val="both"/>'
    mark = rpr(bold=True, sz=26, color='auto')
    return p(run(text, bold=True, sz=26, color='auto'), ppr, style='Heading3', rpr_mark=mark)


def caption(label, text, source='Nhóm thực hiện'):
    """Chú thích hình/bảng/đoạn mã: 'Hình N.' đậm, nội dung thường, nguồn nghiêng."""
    x = run(label, bold=True) + run(' ') + inline(text)
    if source:
        x += run(' (', italic=True) + run('Nguồn:', bold=True, italic=True) + run(' ' + source + ')', italic=True)
    # keepLines: chú thích nhiều dòng không bị tách sang hai trang (dòng nguồn rơi xuống trang sau).
    ppr = ('<w:keepNext/><w:keepLines/><w:spacing w:before="80" w:after="80" w:line="360" w:lineRule="auto"/>'
           '<w:jc w:val="center"/>')
    return p(x, ppr)


def caption_below(label, text, source='Nhóm thực hiện'):
    """Chú thích đặt dưới hình (không keepNext)."""
    x = run(label, bold=True) + run(' ') + inline(text)
    if source:
        x += run(' (', italic=True) + run('Nguồn:', bold=True, italic=True) + run(' ' + source + ')', italic=True)
    return p(x, '<w:keepLines/>' + CENTER_PPR)


def equation(latex):
    return p(omath_para(latex, sz=26), CENTER_PPR)


def image(rid, cx, cy, pid, name):
    """Đoạn chứa một hình inline căn giữa (kích thước EMU)."""
    g = ('<a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">'
         '<a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
         '<pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">'
         f'<pic:nvPicPr><pic:cNvPr id="{pid}" name="{escape(name)}"/><pic:cNvPicPr/></pic:nvPicPr>'
         f'<pic:blipFill><a:blip r:embed="{rid}"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
         f'<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="{cx}" cy="{cy}"/></a:xfrm>'
         '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic>')
    d = ('<w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0">'
         f'<wp:extent cx="{cx}" cy="{cy}"/><wp:effectExtent l="0" t="0" r="0" b="0"/>'
         f'<wp:docPr id="{pid}" name="{escape(name)}"/>'
         '<wp:cNvGraphicFramePr><a:graphicFrameLocks xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" noChangeAspect="1"/></wp:cNvGraphicFramePr>'
         f'{g}</wp:inline></w:drawing>')
    ppr = '<w:keepNext/><w:spacing w:before="80" w:after="0" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/>'
    return p(f'<w:r><w:rPr><w:noProof/></w:rPr>{d}</w:r>', ppr)


def _cell(xml_paras, width, shade=None, vmerge=None, gridspan=None):
    tcpr = f'<w:tcW w:w="{width}" w:type="dxa"/>'
    if gridspan:
        tcpr += f'<w:gridSpan w:val="{gridspan}"/>'
    if shade:
        tcpr += f'<w:shd w:val="clear" w:color="auto" w:fill="{shade}"/>'
    tcpr += '<w:vAlign w:val="center"/>'
    return f'<w:tc><w:tcPr>{tcpr}</w:tcPr>{xml_paras}</w:tc>'


def _cell_para(text, sz, bold=False, align='center', keep=False):
    ppr = ('<w:keepNext/>' if keep else '') +         f'<w:spacing w:before="20" w:after="20" w:line="264" w:lineRule="auto"/><w:jc w:val="{align}"/>'
    return p(inline(text, sz=sz, bold=bold), ppr, rpr_mark=rpr(sz=sz, bold=bold))


def table(header, rows, widths, sz=22, align=None, header_shade='D9E2F3', bold_first_col=False):
    """Bảng có viền (style Table Grid); widths tính theo twip, tổng <= 8787."""
    total = sum(widths)
    grid = ''.join(f'<w:gridCol w:w="{w}"/>' for w in widths)
    tblpr = (f'<w:tblPr><w:tblStyle w:val="TableGrid"/><w:tblW w:w="{total}" w:type="dxa"/>'
             '<w:jc w:val="center"/><w:tblLayout w:type="fixed"/>'
             '<w:tblCellMar><w:left w:w="70" w:type="dxa"/><w:right w:w="70" w:type="dxa"/></w:tblCellMar>'
             '<w:tblLook w:val="04A0" w:firstRow="1" w:lastRow="0" w:firstColumn="1" w:lastColumn="0" w:noHBand="0" w:noVBand="1"/></w:tblPr>')
    align = align or ['center'] * len(widths)
    out = [f'<w:tbl>{tblpr}<w:tblGrid>{grid}</w:tblGrid>']
    # Bảng ngắn (<= 15 dòng) giữ trọn trên một trang: keepNext ở mọi dòng trừ dòng cuối.
    keep = len(rows) <= 15
    hdr = ''.join(_cell(_cell_para(h, sz, bold=True, keep=keep), w, shade=header_shade) for h, w in zip(header, widths))
    out.append(f'<w:tr><w:trPr><w:tblHeader/><w:cantSplit/></w:trPr>{hdr}</w:tr>')
    for ri, r in enumerate(rows):
        kr = keep and ri < len(rows) - 1
        cells = ''.join(_cell(_cell_para(str(v), sz, bold=(bold_first_col and k == 0), align=align[k], keep=kr), w)
                        for k, (v, w) in enumerate(zip(r, widths)))
        out.append(f'<w:tr><w:trPr><w:cantSplit/></w:trPr>{cells}</w:tr>')
    out.append('</w:tbl>')
    return ''.join(out)


def code_block(lines, width=8600):
    """Đoạn mã: bảng một ô nền xám nhạt, Consolas 10pt, giãn dòng đơn."""
    paras = []
    for ln in lines:
        ppr = '<w:spacing w:before="0" w:after="0" w:line="240" w:lineRule="auto"/>'
        r = run(ln if ln else ' ', sz=20, font=CODE_FONT)
        paras.append(p(r, ppr, rpr_mark=rpr(sz=20, font=CODE_FONT)))
    tblpr = (f'<w:tblPr><w:tblStyle w:val="TableGrid"/><w:tblW w:w="{width}" w:type="dxa"/>'
             '<w:jc w:val="center"/><w:tblLayout w:type="fixed"/>'
             '<w:tblCellMar><w:top w:w="60" w:type="dxa"/><w:left w:w="110" w:type="dxa"/>'
             '<w:bottom w:w="60" w:type="dxa"/><w:right w:w="110" w:type="dxa"/></w:tblCellMar>'
             '<w:tblLook w:val="04A0" w:firstRow="0" w:lastRow="0" w:firstColumn="0" w:lastColumn="0" w:noHBand="1" w:noVBand="1"/></w:tblPr>')
    cell = _cell(''.join(paras), width, shade='F2F2F2')
    # cantSplit: khối mã (≤ 20 dòng) không bị ngắt ngang trang, cả khối sang trang sau nếu không đủ chỗ.
    return (f'<w:tbl>{tblpr}<w:tblGrid><w:gridCol w:w="{width}"/></w:tblGrid>'
            f'<w:tr><w:trPr><w:cantSplit/></w:trPr>{cell}</w:tr></w:tbl>')


def spacer():
    """Đoạn trống nhỏ sau bảng để tách bảng với đoạn văn kế tiếp."""
    return p('', '<w:spacing w:before="0" w:after="0" w:line="240" w:lineRule="auto"/>', rpr_mark=rpr(sz=12))


def page_break():
    return f'<w:p><w:r><w:br w:type="page"/></w:r></w:p>'

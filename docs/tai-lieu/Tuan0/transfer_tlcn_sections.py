from copy import deepcopy
from pathlib import Path

from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn


ROOT = Path(__file__).resolve().parent
TEMPLATE = ROOT / "Mau.docx"
SOURCE = ROOT / "TIỂU LUẬN CHUYÊN NGÀNH.docx"
OUTPUT = ROOT / "Mau_da_chen_noi_dung.docx"


def top_level_paragraphs(doc):
    return [
        p for p in doc.paragraphs
        if p._p.getparent() is doc.element.body
    ]


def replace_text(paragraph, text):
    first_rpr = None
    for run in paragraph.runs:
        if run._r.rPr is not None:
            first_rpr = deepcopy(run._r.rPr)
            break
    p = paragraph._p
    for child in list(p):
        if child.tag != qn("w:pPr"):
            p.remove(child)
    r = OxmlElement("w:r")
    if first_rpr is not None:
        r.append(first_rpr)
    t = OxmlElement("w:t")
    if text.startswith(" ") or text.endswith(" "):
        t.set(qn("xml:space"), "preserve")
    t.text = text
    r.append(t)
    p.append(r)


def cloned_paragraph(template_paragraph, text):
    new_p = deepcopy(template_paragraph._p)
    for child in list(new_p):
        if child.tag != qn("w:pPr"):
            new_p.remove(child)
    first_rpr = None
    for run in template_paragraph.runs:
        if run._r.rPr is not None:
            first_rpr = deepcopy(run._r.rPr)
            break
    r = OxmlElement("w:r")
    if first_rpr is not None:
        r.append(first_rpr)
    t = OxmlElement("w:t")
    if text.startswith(" ") or text.endswith(" "):
        t.set(qn("xml:space"), "preserve")
    t.text = text
    r.append(t)
    new_p.append(r)
    return new_p


def normalize(text):
    return text.replace("Luận văn", "Tiểu luận").replace("luận văn", "tiểu luận")


src_doc = Document(SOURCE)
src = src_doc.paragraphs

# Source groups, taken verbatim except normalizing "luận văn" to "tiểu luận".
opening_sections = [
    ("Đặt vấn đề", [(i, "body") for i in range(2, 10)]),
    ("Lý do chọn đề tài", [(i, "body") for i in range(12, 15)]),
    (
        "Mục tiêu nghiên cứu",
        [(17, "body")] + [(i, "list") for i in range(18, 24)],
    ),
    (
        "Đối tượng và phạm vi nghiên cứu",
        [(i, "body") for i in range(25, 28)],
    ),
    (
        "Bố cục tiểu luận",
        [(30, "body")] + [(i, "list") for i in range(31, 36)],
    ),
]
tasks = [normalize(src[i].text.strip()) for i in range(18, 24)]

doc = Document(TEMPLATE)
paras = top_level_paragraphs(doc)

def find_exact(text):
    return next(p for p in paras if p.text.strip() == text)


# Capture Mau's own paragraph formatting as the design authority.
heading_template = next(
    p for p in paras
    if p.style.name == "Heading 5"
    and p.text.strip() == "Tính cấp thiết của đề tài"
)
body_template = next(
    p for p in paras
    if p.style.name == "Body Text" and p.text.strip()
)
list_template = next(
    p for p in paras
    if p.style.name == "List Paragraph" and p.text.strip()
)
blank_template = next(
    p for p in paras
    if p.style.name == "Body Text" and not p.text.strip()
)

# Fill the TLCN task section using the six source objectives.
task_heading = next(
    p for p in paras
    if p.text.strip().startswith("Nhiệm vụ của Tiểu luận chuyên ngành:")
)
replace_text(task_heading, "Nhiệm vụ của Tiểu luận chuyên ngành:")
anchor = task_heading._p
for task in tasks:
    new_p = cloned_paragraph(list_template, task)
    anchor.addnext(new_p)
    anchor = new_p

# Update the proposal's opening outline while preserving its existing page break.
outline_old = [
    "Tính cấp thiết của đề tài",
    "Lý do chọn đề tài",
    "Mục tiêu đề tài",
    "Nhiệm vụ thực hiện đề tài",
    "Phương pháp nghiên cứu",
    "Phạm vi thực hiện",
]
outline_new = [
    "Đặt vấn đề",
    "Lý do chọn đề tài",
    "Mục tiêu nghiên cứu",
    "Đối tượng và phạm vi nghiên cứu",
    "Bố cục tiểu luận",
]
outline_paras = [find_exact(text) for text in outline_old]
for paragraph, text in zip(outline_paras, outline_new):
    replace_text(paragraph, text)
outline_paras[-1]._p.getparent().remove(outline_paras[-1]._p)

# Replace everything after the actual "PHẦN 1: MỞ ĐẦU" title.
opening_title = find_exact("PHẦN 1: MỞ ĐẦU")
body = doc.element.body
after_title = False
for child in list(body):
    if child is opening_title._p:
        after_title = True
        continue
    if after_title and child.tag != qn("w:sectPr"):
        body.remove(child)

anchor = opening_title._p
for section_index, (heading, entries) in enumerate(opening_sections):
    if section_index:
        blank = cloned_paragraph(blank_template, "")
        anchor.addnext(blank)
        anchor = blank
    new_heading = cloned_paragraph(heading_template, heading)
    anchor.addnext(new_heading)
    anchor = new_heading
    for src_index, kind in entries:
        text = normalize(src[src_index].text.strip())
        template = list_template if kind == "list" else body_template
        new_p = cloned_paragraph(template, text)
        anchor.addnext(new_p)
        anchor = new_p

# Refresh the template's static (non-field) table of contents.
for child in doc.element.body:
    if child.tag != qn("w:sdt"):
        continue
    all_text = "".join((node.text or "") for node in child.iter(qn("w:t")))
    if "PHẦN 1: MỞ ĐẦU" not in all_text:
        continue
    toc_paras = list(child.iter(qn("w:p")))
    toc_items = [
        ("Đặt vấn đề", "1"),
        ("Lý do chọn đề tài", "2"),
        ("Mục tiêu nghiên cứu", "3"),
        ("Đối tượng và phạm vi nghiên cứu", "3"),
        ("Bố cục tiểu luận", "4"),
    ]
    for p, (title, page) in zip(toc_paras[1:], toc_items):
        text_nodes = list(p.iter(qn("w:t")))
        if text_nodes:
            text_nodes[0].text = title
            for node in text_nodes[1:-1]:
                node.text = ""
            if len(text_nodes) > 1:
                text_nodes[-1].text = page
    if len(toc_paras) > 1 + len(toc_items):
        extra = toc_paras[1 + len(toc_items)]
        extra.getparent().remove(extra)
    break

# Ask Word to refresh TOC/fields when opened.
settings = doc.settings.element
update = settings.find(qn("w:updateFields"))
if update is None:
    update = OxmlElement("w:updateFields")
    settings.append(update)
update.set(qn("w:val"), "true")

doc.save(OUTPUT)
print(OUTPUT)

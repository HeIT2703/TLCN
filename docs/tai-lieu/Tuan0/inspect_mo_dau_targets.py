from __future__ import annotations

import re
import sys
import zipfile
from pathlib import Path

from lxml import etree


NS = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}
TARGET = re.compile(
    r"(LÊ THỊ KHÁNH NGÂN|PHẠM QUỲNH NHƯ|Lê Thị Khánh Ngân|Phạm Quỳnh Như|"
    r"21110253|21110843|SƯ PHẠM KỸ THUẬT|Sư phạm Kỹ thuật|"
    r"2025|Tên đề tài|Nhiệm vụ của Khóa luận|KẾ HOẠCH THỰC HIỆN|"
    r"MỤC LỤC|DANH MỤC BẢNG BIỂU|DANH MỤC HÌNH ẢNH|DANH SÁCH TỪ VIẾT TẮT)"
)


def paragraph_text(paragraph: etree._Element) -> str:
    bits: list[str] = []
    for node in paragraph.xpath(".//w:t | .//w:tab | .//w:br", namespaces=NS):
        local = etree.QName(node).localname
        if local == "t":
            bits.append(node.text or "")
        elif local == "tab":
            bits.append("\t")
        else:
            bits.append("\n")
    return "".join(bits)


def main() -> None:
    path = Path(sys.argv[1])
    requested_range = None
    if len(sys.argv) == 4:
        requested_range = (int(sys.argv[2]), int(sys.argv[3]))
    with zipfile.ZipFile(path) as archive:
        part_names = [
            name
            for name in archive.namelist()
            if name == "word/document.xml"
            or re.fullmatch(r"word/(header|footer)\d+\.xml", name)
        ]
        for part_name in sorted(part_names):
            root = etree.fromstring(archive.read(part_name))
            print(f"## {part_name}")
            for index, paragraph in enumerate(root.xpath(".//w:p", namespaces=NS), 1):
                text = paragraph_text(paragraph)
                in_requested_range = (
                    requested_range is not None
                    and part_name == "word/document.xml"
                    and requested_range[0] <= index <= requested_range[1]
                )
                if in_requested_range or (requested_range is None and TARGET.search(text)):
                    sect_pr = bool(paragraph.xpath("./w:pPr/w:sectPr", namespaces=NS))
                    page_break_before = bool(
                        paragraph.xpath("./w:pPr/w:pageBreakBefore", namespaces=NS)
                    )
                    explicit_page_break = bool(
                        paragraph.xpath('.//w:br[@w:type="page"]', namespaces=NS)
                    )
                    rendered_page_break = bool(
                        paragraph.xpath(".//w:lastRenderedPageBreak", namespaces=NS)
                    )
                    print(
                        f"{index}: sectPr={sect_pr} pageBreakBefore={page_break_before} "
                        f"pageBreak={explicit_page_break} renderedBreak={rendered_page_break} "
                        f"{text!r}"
                    )


if __name__ == "__main__":
    main()

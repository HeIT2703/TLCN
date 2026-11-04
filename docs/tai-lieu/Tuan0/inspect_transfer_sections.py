from __future__ import annotations

import sys
from pathlib import Path

from docx import Document
from docx.oxml.ns import qn
from docx.table import Table
from docx.text.paragraph import Paragraph


def iter_body(document: Document):
    paragraph_index = 0
    table_index = 0
    for child in document.element.body.iterchildren():
        if child.tag == qn("w:p"):
            paragraph_index += 1
            yield "p", paragraph_index, Paragraph(child, document)
        elif child.tag == qn("w:tbl"):
            table_index += 1
            yield "t", table_index, Table(child, document)


def main() -> None:
    path = Path(sys.argv[1])
    document = Document(path)
    print(f"FILE: {path}")
    print(f"SECTIONS: {len(document.sections)}")
    for kind, index, item in iter_body(document):
        if kind == "p":
            ppr = item._p.pPr
            sect = ppr is not None and ppr.find(qn("w:sectPr")) is not None
            print(
                f"P{index:03d} style={item.style.name!r} sect={sect} "
                f"align={item.alignment} text={item.text!r}"
            )
        else:
            print(
                f"TABLE{index:02d} rows={len(item.rows)} cols={len(item.columns)} "
                f"text={item._tbl.text!r}"
            )


if __name__ == "__main__":
    main()

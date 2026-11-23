# -*- coding: utf-8 -*-
"""Chuyển một tập con cú pháp kiểu LaTeX sang OMML (công thức Word).

Nhóm dùng module này để chèn công thức dạng equation của Word (không chèn
ảnh). Hỗ trợ: \\frac{a}{b}, \\sqrt{x}, x_{i}, x^{2}, x_{i}^{2}, \\sum_{a}^{b},
\\max_{...}, \\min_{...}, \\left( ... \\right), \\text{...}, chữ Hy Lạp và
các toán tử thường gặp. Đủ cho các công thức của Chương 4-5.
"""
from xml.sax.saxutils import escape

FONT = ('<w:rPr><w:rFonts w:ascii="Cambria Math" w:eastAsia="Times New Roman" '
        'w:hAnsi="Cambria Math" w:cs="Times New Roman"/>{extra}<w:sz w:val="{sz}"/>'
        '<w:szCs w:val="{sz}"/></w:rPr>')

SYMBOLS = {
    'alpha': 'α', 'beta': 'β', 'gamma': 'γ', 'delta': 'δ', 'mu': 'μ', 'sigma': 'σ',
    'rho': 'ρ', 'tau': 'τ', 'lambda': 'λ', 'Delta': 'Δ', 'Sigma': 'Σ', 'infty': '∞',
    'le': '≤', 'leq': '≤', 'ge': '≥', 'geq': '≥', 'neq': '≠', 'ne': '≠', 'approx': '≈',
    'cdot': '·', 'times': '×', 'pm': '±', 'in': '∈', 'ldots': '…', 'dots': '…',
    'to': '→', 'leftarrow': '←', 'lfloor': '⌊', 'rfloor': '⌋', 'lceil': '⌈', 'rceil': '⌉',
    'mid': '|', 'quad': ' ', ',': ' ', 'forall': '∀', 'sim': '∼', 'lVert': '‖', 'rVert': '‖',
}
FUNCS = {'max', 'min', 'log', 'sum', 'median', 'arg'}


class Parser:
    def __init__(self, s, sz):
        self.s = s
        self.i = 0
        self.sz = sz

    # ------------------------------------------------------------- tiện ích
    def peek(self):
        return self.s[self.i] if self.i < len(self.s) else ''

    def run(self, text, plain=False):
        extra = '' if not plain else ''
        rpr = FONT.format(extra=extra, sz=self.sz)
        sty = '<m:rPr><m:sty m:val="p"/></m:rPr>' if plain else ''
        return f'<m:r>{sty}{rpr}<m:t xml:space="preserve">{escape(text)}</m:t></m:r>'

    def group(self):
        """Đọc {...} hoặc một ký hiệu đơn."""
        while self.peek() == ' ':
            self.i += 1
        if self.peek() == '{':
            self.i += 1
            out = self.expr(stop='}')
            self.i += 1
            return out
        if self.peek() == '\\':
            return self.command()
        ch = self.peek()
        self.i += 1
        return self.run(ch, plain=not ch.isalpha())

    def command(self):
        self.i += 1
        j = self.i
        if not self.peek().isalpha():
            self.i += 1
            name = self.s[j:self.i]
        else:
            while self.peek().isalpha():
                self.i += 1
            name = self.s[j:self.i]
        if name == 'frac':
            a = self.group(); b = self.group()
            return f'<m:f><m:num>{a}</m:num><m:den>{b}</m:den></m:f>'
        if name == 'sqrt':
            a = self.group()
            return ('<m:rad><m:radPr><m:degHide m:val="1"/></m:radPr><m:deg/>'
                    f'<m:e>{a}</m:e></m:rad>')
        if name == 'text':
            j = self.i + 1
            k = self.s.index('}', j)
            self.i = k + 1
            return self.run(self.s[j:k], plain=True)
        if name == 'overline':
            a = self.group()
            return f'<m:bar><m:barPr><m:pos m:val="top"/></m:barPr><m:e>{a}</m:e></m:bar>'
        if name in ('sum', 'prod'):
            sub = sup = ''
            if self.peek() == '_':
                self.i += 1; sub = self.group()
            if self.peek() == '^':
                self.i += 1; sup = self.group()
            body = self.group_until_space()
            hide_sub = '' if sub else '<m:subHide m:val="1"/>'
            hide_sup = '' if sup else '<m:supHide m:val="1"/>'
            sym = '∑' if name == 'sum' else '∏'
            return (f'<m:nary><m:naryPr><m:chr m:val="{sym}"/><m:limLoc m:val="undOvr"/>'
                    f'{hide_sub}{hide_sup}</m:naryPr><m:sub>{sub}</m:sub><m:sup>{sup}</m:sup>'
                    f'<m:e>{body}</m:e></m:nary>')
        if name in ('max', 'min', 'log', 'median', 'arg'):
            fname = self.run(name, plain=True)
            if self.peek() == '_':
                self.i += 1
                lim = self.group()
                fname = f'<m:limLow><m:e>{fname}</m:e><m:lim>{lim}</m:lim></m:limLow>'
            body = self.group_until_space()
            return f'<m:func><m:fName>{fname}</m:fName><m:e>{body}</m:e></m:func>'
        if name == 'left':
            beg = self.peek(); self.i += 1
            inner = self.expr(stop='\\right')
            self.i += len('\\right')
            end = self.peek(); self.i += 1
            return (f'<m:d><m:dPr><m:begChr m:val="{escape(beg)}"/><m:endChr m:val="{escape(end)}"/>'
                    f'</m:dPr><m:e>{inner}</m:e></m:d>')
        if name in SYMBOLS:
            return self.run(SYMBOLS[name], plain=name not in ('alpha', 'beta', 'gamma', 'delta', 'mu',
                                                              'sigma', 'rho', 'tau', 'lambda'))
        return self.run(name, plain=True)

    def group_until_space(self):
        """Phần thân của \\sum/\\max: nhóm {...} nếu có, ngược lại một phần tử."""
        while self.peek() == ' ':
            self.i += 1
        if self.peek() == '{':
            return self.group()
        return self.atom_with_scripts()

    def atom_with_scripts(self):
        base = self.group()
        sub = sup = None
        while self.peek() in ('_', '^'):
            c = self.peek(); self.i += 1
            g = self.group()
            if c == '_':
                sub = g
            else:
                sup = g
        if sub is not None and sup is not None:
            return f'<m:sSubSup><m:e>{base}</m:e><m:sub>{sub}</m:sub><m:sup>{sup}</m:sup></m:sSubSup>'
        if sub is not None:
            return f'<m:sSub><m:e>{base}</m:e><m:sub>{sub}</m:sub></m:sSub>'
        if sup is not None:
            return f'<m:sSup><m:e>{base}</m:e><m:sup>{sup}</m:sup></m:sSup>'
        return base

    def expr(self, stop=''):
        out = []
        while self.i < len(self.s):
            if stop and self.s.startswith(stop, self.i):
                break
            c = self.peek()
            if c == ' ':
                self.i += 1
                continue
            out.append(self.atom_with_scripts())
        return ''.join(out)


def omath(latex, sz=26):
    """Trả về <m:oMath> cho chuỗi kiểu LaTeX."""
    p = Parser(latex, sz)
    return f'<m:oMath>{p.expr()}</m:oMath>'


def omath_para(latex, sz=26):
    """Công thức đứng riêng một dòng, căn giữa."""
    return f'<m:oMathPara><m:oMathParaPr><m:jc m:val="center"/></m:oMathParaPr>{omath(latex, sz)}</m:oMathPara>'

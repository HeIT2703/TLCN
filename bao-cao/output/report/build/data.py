# -*- coding: utf-8 -*-
"""Đọc kết quả thực nghiệm (results/*.csv) và định dạng số theo kiểu Việt Nam.

Mọi con số đưa vào văn bản/bảng của Chương 4-5 đều đi qua module này, nên luôn
truy ngược được về file CSV và script MATLAB đã tạo ra nó.
"""
import csv
import math
import os
import re

RES = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), 'results')


def rows(name):
    with open(os.path.join(RES, name), encoding='utf-8-sig') as f:
        out = []
        for r in csv.DictReader(f):
            out.append({k: conv(v) for k, v in r.items()})
        return out


def conv(v):
    if v is None:
        return v
    s = v.strip()
    if s in ('NaN', 'nan', ''):
        return float('nan') if s else s
    if s in ('Inf', 'inf'):
        return float('inf')
    if s in ('true', 'false'):
        return s == 'true'
    try:
        if s.lstrip('-').isdigit():
            return int(s)
        return float(s)
    except ValueError:
        return s


def env():
    out = {}
    with open(os.path.join(RES, 'env.txt'), encoding='utf-8') as f:
        for ln in f:
            if ':' in ln:
                k, v = ln.split(':', 1)
                out[k.strip()] = v.strip()
    # Dung lượng RAM viết theo kiểu Việt Nam (dấu phẩy thập phân), ví dụ "23,6 GB".
    if 'RAM' in out:
        out['RAM'] = re.sub(r'(\d)\.(\d)', r'\1,\2', out['RAM'])
    return out


def select(rs, **kw):
    def ok(r):
        for k, v in kw.items():
            x = r.get(k)
            if isinstance(v, float) and math.isnan(v):
                if not (isinstance(x, float) and math.isnan(x)):
                    return False
            elif x != v:
                return False
        return True
    return [r for r in rs if ok(r)]


def one(rs, **kw):
    s = select(rs, **kw)
    if len(s) != 1:
        raise ValueError(f'Cần đúng 1 dòng cho {kw}, có {len(s)}')
    return s[0]


def isnan(x):
    return isinstance(x, float) and math.isnan(x)


# ------------------------------------------------------------ định dạng số
def num(x, d=2, thousands=True):
    """Số thập phân kiểu Việt Nam: dấu phẩy thập phân, dấu chấm phân cách nghìn."""
    if x is None or isnan(x):
        return '–'
    if isinstance(x, float) and math.isinf(x):
        return '∞'
    s = f'{abs(x):,.{d}f}'
    s = s.replace(',', '§').replace('.', ',').replace('§', '.' if thousands else '')
    return ('−' if x < 0 else '') + s


def integer(x):
    return num(x, 0)


def pct(x, d=1):
    return num(100 * x, d) + '%'


def sec(x):
    """Thời gian (giây) với số chữ số có nghĩa hợp lý."""
    if x is None or isnan(x):
        return '–'
    if x < 1:
        return num(x, 3)
    if x < 100:
        return num(x, 2)
    return num(x, 1)


def hours(x):
    return num(x / 3600, 1)


def times(x, d=2):
    """Hệ số speedup, ví dụ 3,45×."""
    if x is None or isnan(x):
        return '–'
    if x >= 100:
        d = 0
    elif x >= 10:
        d = 1
    return num(x, d) + '×'


def pow2(n):
    e = round(math.log2(n))
    return f'2^{{{e}}}' if 2 ** e == n else integer(n)


def geomean(xs):
    xs = [x for x in xs if x is not None and not isnan(x) and x > 0]
    return math.exp(sum(math.log(x) for x in xs) / len(xs)) if xs else float('nan')


def sci(x, d=1):
    """Số rất nhỏ/lớn dạng a·10^b, ví dụ 2,8·10⁻⁹ (dùng cho sai số số học)."""
    if x is None or isnan(x):
        return '–'
    if x == 0:
        return '0'
    m, e = f'{x:.{d}e}'.split('e')
    sup = str.maketrans('-0123456789', '⁻⁰¹²³⁴⁵⁶⁷⁸⁹')
    return m.replace('.', ',') + '·10' + str(int(e)).translate(sup)


def claim(cond, text):
    """Câu khẳng định chỉ được đưa vào báo cáo khi số liệu thỏa điều kiện; nếu không, dừng dựng."""
    if not cond:
        raise AssertionError('Nhận định không còn đúng với số liệu: ' + text[:120])
    return text


def all_true(xs):
    xs = list(xs)
    return len(xs) > 0 and all(xs)


def monotone_up(vals, tol=0.0):
    """Không giảm (cho phép dao động nhỏ tol)."""
    return all(b >= a - tol for a, b in zip(vals, vals[1:]))

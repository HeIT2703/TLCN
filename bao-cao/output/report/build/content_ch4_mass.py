# -*- coding: utf-8 -*-
"""Mục 4.3: MASS (bốn phiên bản, đối chiếu distance profile theo định nghĩa), STAMP (MASS V1–V4) và STOMP,
đối chiếu với Brute Force (mục 4.3.4) trên lưới chung của Chương 4–5 (exp14_grid.m)."""
import docx_lib as D
import data as X
from build_report import find_line

UI = 'ui/integrations'
STAMP = f'{UI}/STAMP/Time_series_Self_Join_Fast.m'
STAMPM = f'{UI}/STAMP/stamp_mass_ui.m'
STOMP = f'{UI}/STOMP/stomp_mstamp_ui.m'
VERS = ['fastfindNN', 'MASS_V2', 'MASS_V3', 'MASS_V4']
VNAME = {'fastfindNN': 'MASS V1 (fastfindNN)', 'MASS_V2': 'MASS V2', 'MASS_V3': 'MASS V3', 'MASS_V4': 'MASS V4'}
SNAME = {'stamp': 'STAMP · MASS V1', 'mass_v2': 'STAMP · MASS V2', 'mass_v3': 'STAMP · MASS V3',
         'mass_v4': 'STAMP · MASS V4'}
STAMPS = ['stamp', 'mass_v2', 'mass_v3', 'mass_v4']
GRID_DS = ['EOG50', 'RW']
TOL = 1e-6          # ngưỡng sai số của MASS; nhỏ hơn nhiều khoảng cách tới cặp kế tiếp (mục 5.2.1)


def analysis(c, key, title, mech, strong, tech, edge):
    """Bảng phân tích mã theo bốn khía cạnh: cơ chế, điểm mạnh, kỹ thuật, trường hợp biên."""
    rows = [['Cơ chế', mech], ['Điểm mạnh', strong], ['Kỹ thuật cài đặt', tech], ['Trường hợp biên', edge]]
    # Câu dẫn nhắc tới bảng trước khi bảng xuất hiện (quy ước trình bày của báo cáo).
    subject = title.rstrip('.')
    subject = subject[len('Phân tích mã'):].strip() if subject.startswith('Phân tích mã') else subject
    lead = D.body(f'{c.B(key)} phân tích mã {subject} theo bốn khía cạnh: cơ chế hoạt động, điểm mạnh, kỹ thuật cài '
                  'đặt và các trường hợp biên mà mã phải xử lý.')
    return [lead] + c.table(key, title, ['Khía cạnh', 'Nội dung'], rows, [1900, 6700], sz=21, align=['left', 'left'],
                            bold_first_col=True)


def gm(xs):
    xs = [x for x in xs if x == x and x > 0]
    return X.geomean(xs) if xs else float('nan')


def grid():
    """Lưới chung exp14 (summary_exp14_grid.csv): khóa (dữ liệu, n, m, thuật toán)."""
    return {(r['dataset'], r['n'], r['m'], r['algorithm']): r for r in X.rows('summary_exp14_grid.csv')}


def grid_axes(G):
    ns = sorted({k[1] for k in G})
    ms = sorted({k[2] for k in G})
    return ns, ms


def rng(xs, fmt=X.times):
    xs = [x for x in xs if x == x]
    return fmt(min(xs)) if abs(min(xs) - max(xs)) < 1e-12 else f'{fmt(min(xs))} – {fmt(max(xs))}'


def build(c):
    import content_ch4_new
    return intro43(c) + mass(c) + stamp(c) + stomp(c) + content_ch4_new.brute_force(c)


# =====================================================================
def intro43(c):
    G = grid()
    ns, ms = grid_axes(G)
    algs = sorted({k[3] for k in G})
    return [D.heading2('4.3. Cài đặt các thuật toán Matrix Profile nền tảng.'),
            D.body('Mục này trình bày ba thuật toán nền tảng MASS, STAMP, STOMP và thuật toán Brute Force dùng làm chuẩn '
                   'đối chiếu. Với mỗi thuật toán, ngoài phần mã, nhóm kiểm tra hai điều: kết quả có đúng cặp motif Top-1 '
                   'của Brute Force không, và chạy nhanh hay chậm hơn Brute Force bao nhiêu. Brute Force – xét mọi cặp đoạn '
                   'con theo đúng định nghĩa – được trình bày ở mục 4.3.4; ở đây chỉ cần biết nó cho đáp án đúng theo định '
                   'nghĩa, độc lập với mọi thuật toán được đánh giá.'),
            D.body('Để Chương 4 và Chương 5 dùng chung một bộ số liệu, nhóm đo mọi thuật toán trên cùng một lưới cấu hình '
                   '(script exp14_grid.m), gọi là lưới chung: hai chuỗi – random walk seed 1 (RW) và đoạn đầu của ví dụ '
                   f'xuyên suốt EOG50 – với n ∈ {{{"; ".join(X.pow2(n) for n in ns)}}} và m ∈ '
                   f'{{{"; ".join(X.integer(m) for m in ms)}}}, tức {len(GRID_DS) * len(ns) * len(ms)} cấu hình. Mỗi cấu '
                   f'hình chạy {len(algs)} thuật toán trong cùng một phiên MATLAB, theo quy trình đo ở mục 5.1.5 (khởi '
                   'động trước, 3 hoặc 5 lần đo, báo trung vị). Chương 4 dùng lưới này để thấy đặc điểm của từng thuật '
                   'toán; Chương 5 dùng cùng số liệu để so sánh tổng hợp và phân tích MOMP.')]


# =====================================================================
def mass(c):
    E = X.rows('exp0_mass_grid.csv')
    S = X.rows('summary_exp0_mass_grid.csv')
    by = {(r['prep'], r['version']): r for r in S}
    sets = sorted({r['dataset'] for r in E})
    ns = sorted({r['n'] for r in E})
    ms = sorted({r['m'] for r in E})
    q = E[0]['queries']
    b = [D.heading3('4.3.1. Thuật toán MASS.'),
         D.body('MASS tính một distance profile – khoảng cách từ một truy vấn Q độ dài m tới mọi đoạn con của T – trong '
                'thời gian O(n log n). Ý tưởng là mọi tích vô hướng $QT_{i}$ = Σ_{k} q_{k} t_{i+k} cùng xuất hiện trong một '
                'phép tích chập của T với Q đảo ngược, và tích chập được tính bằng FFT:'),
         D.equation(r'QT = \text{IFFT}\left(\text{FFT}(T) \cdot \text{FFT}(Q_{\text{đảo}})\right), \quad '
                    r'D_{Q}(i) = \sqrt{2m\left(1 - \frac{QT_{i} - m\mu_{Q}\mu_{i}}{m\sigma_{Q}\sigma_{i}}\right)}'),
         D.body(f'trong đó μ_{{i}}, σ_{{i}} được tính cho mọi i trong O(n) bằng thống kê trượt. {c.H("masspipe")} tóm tắt luồng '
                'tính và điểm khác nhau giữa các phiên bản MASS có trong dự án.')]
    b += c.figure('masspipe', 'ch4_mass_pipeline.png', 'Luồng tính distance profile bằng MASS và khác biệt giữa các phiên bản.')
    a = find_line(STAMP, 'function dist = fastfindNN(')
    b.append(D.body(f'STAMP gốc không gọi các file MASS_V2/V3/V4 mà gọi hàm con fastfindNN nằm ngay trong file '
                    f'Time_series_Self_Join_Fast.m ({c.M("mass")}). Đây là MASS của Mueen ở dạng gốc, gọi là MASS V1: truy '
                    'vấn được chuẩn hóa, đảo ngược và đệm 0 tới độ dài 2n; chuỗi T cũng được đệm tới 2n và biến đổi FFT một '
                    'lần duy nhất trong hàm fastfindNNPre, cùng với các tổng tích lũy để suy ra μ_{i}, σ_{i}.'))
    b += c.code('mass', 'MASS V1 (fastfindNN) – phiên bản STAMP gốc sử dụng.', STAMP, a, a + 18)
    b += analysis(c, 'an_mass', 'Phân tích mã MASS V1 (fastfindNN).',
                  'Đảo ngược truy vấn rồi nhân phổ với FFT(T) để có mọi tích vô hướng QT_{i} trong một lần IFFT; khoảng '
                  'cách được ghép từ QT_{i}, tổng và tổng bình phương của từng đoạn.',
                  'Chi phí O(n log n) cho mỗi truy vấn, không phụ thuộc m; FFT(T) và thống kê trượt được tính một lần cho '
                  'mọi truy vấn, nên STAMP chỉ trả hai phép FFT độ dài 2n cho mỗi truy vấn.',
                  'fastfindNNPre lưu FFT(T đệm 2n) và hiệu các tổng tích lũy cumsum(x), cumsum(x²) để có tổng của từng '
                  'đoạn trong O(1); khoảng cách được tính dưới dạng bình phương rồi mới lấy căn.',
                  'σ_{i} từ hiệu hai tổng tích lũy bị triệt tiêu số học khi chuỗi có mức nền lớn so với dao động; đoạn hằng '
                  'cho σ_{i} = 0 (chia cho 0); làm tròn có thể cho bình phương khoảng cách âm rất nhỏ hoặc phần ảo nhỏ. Lớp '
                  'tích hợp xử lý bằng cách trừ T(1) và chia biên độ trước khi gọi (mục 4.2.1), bỏ truy vấn hằng, gán vô '
                  'cùng cho đoạn hằng và lấy sqrt(max(0, real(·))).')
    b.append(D.body('Dự án còn ba phiên bản MASS khác của nhóm tác giả MASS: V2 dùng tích chập "valid" độ dài n và movstd; '
                    'V3 chia T thành các khối độ dài k để mỗi phép FFT nhỏ hơn; V4 (Sheng Zhong và Mueen) thay FFT bằng '
                    'biến đổi cosin rời rạc (DCT) trên từng khối. Kích thước khối k không có giá trị mặc định trong mã của '
                    'tác giả; nhóm chọn k = min(n, 2^{⌈log₂ max(4m, 256)⌉}) (V4 cần thêm k ≥ (3m + 1)/2), và dùng đúng giá '
                    'trị này trong vòng lặp STAMP ở mục 4.3.2. Giá trị k này không qua khảo sát, nên thứ hạng thời gian giữa '
                    'V2, V3, V4 dưới đây là thứ hạng với k đã chọn. Nhóm so sánh bốn bản (script exp0_mass_versions.m) với '
                    'distance profile tính theo định nghĩa: với mỗi truy vấn, chuẩn hóa Z truy vấn và từng đoạn đích rồi '
                    'lấy chuẩn Euclid của hiệu. Đây là phép kiểm tra từng distance profile, khác với Brute Force ở mục 4.3.4 '
                    'là thuật toán tìm motif trên mọi cặp. Thiết kế cụ thể:'))
    b.append(D.bullet(f'Lưới cấu hình: đúng lưới chung – dữ liệu {", ".join(sets)}; n ∈ {{{"; ".join(X.pow2(x) for x in ns)}}}; '
                      f'm ∈ {{{"; ".join(X.integer(x) for x in ms)}}} – với hai cách chuẩn bị dữ liệu: biến đổi affine như '
                      'runAlgorithm (trừ T(1), chia biên độ lớn nhất) và dữ liệu gốc.'))
    b.append(D.bullet(f'Mỗi cấu hình {X.integer(q)} truy vấn khác nhau, lấy ngẫu nhiên (seed cố định) trong các đoạn không '
                      'hằng; mọi bản chạy khởi động trước; thứ tự gọi các bản được xáo ngẫu nhiên ở từng truy vấn.'))
    b.append(D.bullet('Thời gian một lời gọi được đo riêng; với fastfindNN, phần tiền xử lý t_{pre} được đo riêng. Thời gian '
                      'tính distance profile theo định nghĩa cũng được đo, để biết MASS nhanh hơn cách tính trực tiếp bao '
                      'nhiêu lần.'))
    b.append(D.body('Sai số được đo trên tập J các đoạn đích hợp lệ ngoài vùng loại trừ của truy vấn, với d là kết quả của '
                    'phiên bản MASS và d^{đn} là distance profile theo định nghĩa:'))
    b.append(D.equation(r'e_{\text{max}} = \max_{i \in J} |d_{i} - d_{i}^{đn}|, \quad '
                        r'e_{rel} = \max_{i \in J} \frac{|d_{i} - d_{i}^{đn}|}{d_{i}^{đn}}'))
    b.append(D.body('Hai độ đo này chỉ kiểm tra độ chính xác số học của phép tính khoảng cách bằng FFT/DCT, không phải độ đo '
                    'chất lượng motif. Sai số làm tròn chỉ có thể đổi cặp motif khi cặp tốt nhất và cặp tốt thứ hai cách '
                    'nhau không quá vài lần e_{max}; trên mọi cấu hình đã đo, khoảng cách đó lớn hơn e_{max} nhiều bậc '
                    '(mục 5.2). Tiêu chí đánh giá thuật toán ở Chương 4–5 vì vậy là khớp đúng cặp {i, j} với Brute Force, '
                    'không phải sai số khoảng cách.'))
    b.append(D.body('Ngoài hai độ đo trên, nhóm đếm số truy vấn mà phiên bản MASS trả về đúng láng giềng gần nhất như cách '
                    'tính theo định nghĩa (cột "Đúng NN"). Tiêu chí xếp hạng được cố định trước khi xem số liệu: (i) e_{max} '
                    '< 10⁻⁶ – nhỏ hơn nhiều khoảng cách giữa cặp tốt nhất và cặp kế tiếp (mục 5.2.1) – ở mọi cấu hình đã '
                    'biến đổi affine; (ii) đúng láng '
                    'giềng gần nhất ở mọi truy vấn; (iii) trong các bản thỏa (i) và (ii), bản có thời gian một lời gọi nhỏ '
                    f'nhất theo trung bình nhân trên mọi cấu hình. Kết quả tổng hợp theo phiên bản ở {c.B("mass")}.'))
    rows = []
    for prep, plab in [('affine', 'affine'), ('raw', 'gốc')]:
        for v in VERS:
            r = by.get((prep, v))
            if not r:
                continue
            rows.append([plab, VNAME[v], X.sci(r['e_max_max']),
                         X.sci(r['e_rel_max']), f'{X.integer(r["nn_match"])}/{X.integer(r["queries"])}',
                         X.num(r['geomean_time_ratio_to_v2'], 2), X.num(r['geomean_speedup_vs_bf'], 0)])
    b += c.table('mass', 'Sai số so với distance profile theo định nghĩa và thời gian của bốn phiên bản MASS (lưới chung, '
                 'tổng hợp trên mọi cấu hình).',
                 ['Dữ liệu', 'Phiên bản', 'e_{max} lớn nhất', 'e_{rel} lớn nhất', 'Đúng NN',
                  'Thời gian / V2 (GM)', 'Nhanh hơn tính theo định nghĩa (GM)'],
                 rows, [900, 1750, 1150, 1150, 1100, 1200, 1350], sz=17)
    ok = [v for v in VERS if by.get(('affine', v)) and by[('affine', v)]['e_max_max'] < TOL
          and by[('affine', v)]['nn_match'] == by[('affine', v)]['queries']]
    pick = min(ok, key=lambda v: by[('affine', v)]['geomean_time_ratio_to_v2']) if ok else None
    raw_bad = [VNAME[v] for v in VERS if by.get(('raw', v)) and by[('raw', v)]['e_max_max'] >= TOL]
    worst = max(VERS, key=lambda v: by[('affine', v)]['e_max_max'])
    cfg = {}
    for r in E:
        if r['prep'] == 'affine':
            cfg.setdefault((r['dataset'], r['n'], r['m']), {})[r['version']] = r['t_call_median_ms']
    full = [v for v in cfg.values() if all(k in v for k in VERS)]
    txt = (f'Trên dữ liệu đã biến đổi affine, {len(ok)}/{len(VERS)} phiên bản thỏa hai điều kiện về độ chính xác; sai số lớn '
           f'nhất thuộc về {VNAME[worst]} (e_{{max}} = {X.sci(by[("affine", worst)]["e_max_max"])}). Cột "Thời gian / V2" '
           'là tỷ số thời gian một lời gọi so với MASS V2, lấy trung bình nhân trên mọi cấu hình. ')
    if pick:
        rest = sorted((v for v in ok if v != pick), key=lambda v: by[('affine', v)]['geomean_time_ratio_to_v2'])
        r_pick = by[('affine', pick)]['geomean_time_ratio_to_v2']
        run = rest[0] if rest else None
        beat = sum(1 for v in full if run and v[run] < v[pick])
        txt += (f'Theo tiêu chí đã nêu, {VNAME[pick]} đứng đầu; bản kế tiếp là {VNAME[run]} với thời gian bằng '
                f'{X.num(by[("affine", run)]["geomean_time_ratio_to_v2"] / r_pick, 2)} lần {VNAME[pick]}'
                + (f', dù {VNAME[run]} nhanh hơn {VNAME[pick]} ở {beat}/{len(full)} cấu hình' if beat else '') + '. ')
    if raw_bad:
        txt += ('Trên dữ liệu gốc chưa biến đổi, ' + ', '.join(raw_bad) + ' vượt ngưỡng 10⁻⁶ ở ít nhất một cấu hình – đúng '
                'nguồn lỗi triệt tiêu số học đã nêu ở mục 3.1.8; đây là bằng chứng định lượng cho bước biến đổi affine '
                'chung của runAlgorithm. ')
    else:
        EG = {}
        for r in X.rows('exp0_mass_grid.csv'):
            EG[(r['dataset'], r['n'], r['m'], r['version'], r['prep'])] = r['e_max']
        pairs = [(k, EG[k[:4] + ('raw',)]) for k in EG if k[4] == 'affine' and k[:4] + ('raw',) in EG]
        worse = sum(1 for k, raw in pairs if EG[k] > raw)
        txt += ('Trên dữ liệu gốc chưa biến đổi, mọi phiên bản cũng giữ sai số dưới 10⁻⁶ trên các bộ đã đo. Bước biến đổi '
                f'affine của runAlgorithm không làm giảm sai số trên các chuỗi này: e_{{max}} khi đã biến đổi lớn hơn dữ '
                f'liệu gốc ở {worse}/{len(pairs)} cặp (cấu hình, phiên bản) – các chuỗi đã đo có mức nền nhỏ so với dao '
                'động nên không có triệt tiêu đáng kể để khử, còn phép chia biên độ chỉ đổi thang đo. MASS V1 có sai số '
                'lớn nhất ở cả hai cách chuẩn bị (lớn hơn MASS V2 khoảng '
                f'{X.num(by[("affine", "fastfindNN")]["e_max_max"] / by[("affine", "MASS_V2")]["e_max_max"], 0)} lần trên '
                'dữ liệu đã biến đổi và '
                f'{X.num(by[("raw", "fastfindNN")]["e_max_max"] / by[("raw", "MASS_V2")]["e_max_max"], 0)} lần trên dữ '
                'liệu gốc), đúng dấu hiệu của phép trừ hai tổng tích lũy khi tính σ_{i} (mục 3.1.8). ')
    ff = by[('affine', 'fastfindNN')]
    txt += (f'Riêng MASS V1 cần tiền xử lý một lần (trung vị t_{{pre}} = {X.num(ff["t_pre_median_ms"], 2)} ms, lớn nhất '
            f'{X.num(ff["t_pre_max_ms"], 2)} ms); với STAMP, phần này được chia đều cho n − m + 1 truy vấn nên không đáng kể.')
    b.append(D.body(txt))
    n_big = max(ns)
    eog = {(r['version'], r['m']): r['t_call_median_ms'] for r in E
           if r['dataset'] == 'EOG50' and r['prep'] == 'affine' and r['n'] == n_big}
    b.append(D.body(f'{c.H("masserr")} cho thấy chi tiết theo từng cấu hình: (a) sai số tương đối của mọi cấu hình; (b) thời '
                    f'gian một truy vấn theo m trên EOG50 với n = {X.pow2(n_big)}, so với cách tính theo định nghĩa.'))
    b += c.figure('masserr', 'ch4_mass_error_time.png',
                  'Bốn phiên bản MASS so với distance profile theo định nghĩa: (a) sai số tương đối lớn nhất của từng cấu '
                  f'hình; (b) thời gian một truy vấn theo m (EOG50, n = {X.pow2(n_big)}, dữ liệu đã biến đổi affine).')
    v4slow = sum(1 for v in full if v['MASS_V4'] > max(v[k] for k in VERS if k != 'MASS_V4'))
    fastest = {}
    for v in full:
        k = min(VERS, key=lambda x: v[x])
        fastest[k] = fastest.get(k, 0) + 1
    order = sorted(fastest, key=fastest.get, reverse=True)
    fast_txt = '; '.join(f'{VNAME[k]} ở {fastest[k]}/{len(full)}' for k in order)
    b.append(D.body(f'Hình (b) cho thấy thời gian của MASS V1, V2 gần như không đổi theo m (MASS V1: '
                    f'{X.num(eog[("fastfindNN", ms[0])], 2)} – {X.num(eog[("fastfindNN", ms[-1])], 2)} ms; MASS V2: '
                    f'{X.num(eog[("MASS_V2", ms[0])], 2)} – {X.num(eog[("MASS_V2", ms[-1])], 2)} ms), còn MASS V4 giảm mạnh '
                    f'khi m tăng: {X.num(eog[("MASS_V4", ms[0])], 1)} ms ở m = {X.integer(ms[0])} và '
                    f'{X.num(eog[("MASS_V4", ms[-1])], 1)} ms ở m = {X.integer(ms[-1])}. Lý do là kích thước khối k tỷ lệ với m: '
                    'm nhỏ cho nhiều khối nhỏ và mỗi khối phải thực hiện một phép DCT riêng. Cách tính theo định nghĩa thì '
                    'tăng tuyến tính theo m. Trên '
                    f'{len(full)} cấu hình đã biến đổi affine, bản nhanh nhất là {fast_txt} cấu hình; MASS V4 chậm nhất ở '
                    f'{v4slow}/{len(full)} cấu hình. Vì mọi bản đều cho cùng láng giềng gần nhất trên dữ liệu đã chuẩn bị, lựa '
                    'chọn phiên bản không làm thay đổi kết quả motif mà chỉ ảnh hưởng hằng số thời gian. STAMP gốc giữ MASS V1; '
                    'ảnh hưởng của việc thay MASS bên trong STAMP được đo ở mục 4.3.2.'))
    return b


# =====================================================================
def stamp(c):
    G = grid()
    ns, ms = grid_axes(G)
    b = [D.heading3('4.3.2. Thuật toán STAMP.')]
    a = find_line(STAMP, 'pickedIdx = randperm(MatrixProfileLength);')
    b.append(D.body(f'STAMP gọi MASS cho từng đoạn con làm truy vấn theo một hoán vị ngẫu nhiên của các chỉ số '
                    f'(randperm), đúng như dòng 2 của giả mã STAMP ở mục 3.2.4. {c.M("stamp")} là vòng lặp chính sau khi '
                    'nhóm tích hợp: các truy vấn hằng bị bỏ qua, distance profile được chặn dưới trước khi lấy căn, áp '
                    'vùng loại trừ, rồi cập nhật đồng thời MP và MPI.'))
    b += c.code('stamp', 'Vòng lặp chính của STAMP gốc (MASS V1).', STAMP, a, a + 16)
    b += analysis(c, 'an_stamp', 'Phân tích mã STAMP.',
                  'Mỗi vòng lấy một truy vấn theo thứ tự ngẫu nhiên, tính cả distance profile bằng MASS, áp vùng loại trừ '
                  'rồi cập nhật P, I theo hai chiều (hàng của truy vấn và các cột tương ứng).',
                  'Anytime: sau mỗi truy vấn, min(P) là một bsf hợp lệ và hội tụ nhanh vì thứ tự ngẫu nhiên phủ đều chuỗi; '
                  'các truy vấn độc lập nên dễ song song hóa.',
                  'FFT(T) và thống kê trượt tính một lần (fastfindNNPre); log anytime qua motifdemo.checkpoint chỉ lưu khi '
                  'cách lần trước ít nhất 0,25 giây và nén còn một nửa khi vượt 400 điểm.',
                  'Truy vấn hằng bị bỏ qua và đoạn hằng nhận khoảng cách vô cùng; vùng loại trừ bị cắt ở hai đầu chuỗi; '
                  'bán kính vùng loại trừ đổi từ round(m/4) của mã gốc thành ⌊m/2⌋ chung cho mọi thuật toán.')
    b.append(D.body('Thứ tự ngẫu nhiên là yếu tố tạo ra tính anytime: sau mỗi truy vấn, MP hiện có là một cận trên của '
                    'MP thật và giá trị nhỏ nhất của nó là một bsf hợp lệ. Đây là log anytime của STAMP được dùng ở mục 5.7; '
                    'chi phí của việc ghi log được đo ở mục 5.1.5.'))
    a2 = find_line(STAMPM, 'switch id')
    b.append(D.body('Câu hỏi tiếp theo: nếu thay MASS V1 bên trong STAMP bằng MASS V2, V3 hoặc V4 thì STAMP nhanh hơn hay '
                    'chậm hơn, và kết quả có đổi không? Để trả lời công bằng, nhóm viết hàm stamp_mass_ui '
                    '(ui/integrations/STAMP/stamp_mass_ui.m) giữ nguyên vòng lặp của STAMP gốc – thứ tự truy vấn randperm, '
                    'vùng loại trừ ⌊m/2⌋, cập nhật hai chiều – và chỉ thay lời gọi fastfindNN bằng MASS_V2, MASS_V3 hoặc '
                    f'MASS_V4 trên toàn chuỗi ({c.M("stampmass")}), với kích thước khối k như mục 4.3.1. Như vậy bốn bản '
                    'STAMP dưới đây chỉ khác nhau ở chương trình con MASS; trong MOMP Lab chúng là bốn lựa chọn của nhóm '
                    'STAMP.'))
    b += c.code('stampmass', 'STAMP với MASS V2/V3/V4: chỉ thay chương trình con tính distance profile.', STAMPM, a2 - 1,
                a2 + 5)
    v4 = sorted((k[1], k[2]) for k in G if k[3] == 'mass_v4' and k[0] == 'EOG50')
    v4_txt = '; '.join(f'n = {X.pow2(n)}, m = {X.integer(m)}' for n, m in v4)
    b.append(D.body(f'{c.B("stampvar")} là kết quả trên lưới chung (mục 4.3). Cột Brute Force là thời gian của đáp án '
                    '(mục 4.3.4); cột cuối đếm số lần chạy của bốn bản STAMP trả về đúng cặp {i, j} của Brute Force trên tổng '
                    'số lần chạy. STAMP với MASS V4 rất chậm nên chỉ được đo 1 lần ở mỗi cấu hình: ' + v4_txt + '; các '
                    f'cấu hình còn lại ở n = {X.pow2(max(ns))} không đo vì quỹ thời gian của đợt đo bổ sung (một lần ở '
                    f'n = {X.pow2(max(ns))}, m = 512 đã mất khoảng '
                    f'{X.num(G[("EOG50", max(ns), 512, "mass_v4")]["median_s"] / 60, 0)} phút; mục 5.1.5).'))
    rows = []
    v2v1, v3v1, v4v1, bf_vs_best, v1_by_n = [], [], [], [], {}
    tot_runs = tot_ok = 0
    for ds in GRID_DS:
        for n in ns:
            for m in ms:
                bf = G[(ds, n, m, 'brute_force')]
                cells = [ds, X.pow2(n), X.integer(m), X.sec(bf['median_s'])]
                runs = okc = 0
                best = float('inf')
                for alg in STAMPS:
                    r = G.get((ds, n, m, alg))
                    if not r:
                        cells.append('–')
                        continue
                    cells.append(X.sec(r['median_s']) + (' (1 lần)' if r['runs'] == 1 else ''))
                    runs += r['runs']
                    okc += r['match'] + r['tie']
                    best = min(best, r['median_s'])
                t1 = G[(ds, n, m, 'stamp')]['median_s']
                v1_by_n.setdefault(n, []).append(t1)
                v2v1.append(G[(ds, n, m, 'mass_v2')]['median_s'] / t1)
                v3v1.append(G[(ds, n, m, 'mass_v3')]['median_s'] / t1)
                if (ds, n, m, 'mass_v4') in G:
                    v4v1.append(G[(ds, n, m, 'mass_v4')]['median_s'] / t1)
                bf_vs_best.append(best / bf['median_s'])
                tot_runs += runs
                tot_ok += okc
                cells.append(f'{okc}/{runs}')
                rows.append(cells)
    b += c.table('stampvar', 'Brute Force và STAMP với bốn phiên bản MASS trên lưới chung: thời gian (giây, trung vị) và '
                 'số lần chạy khớp cặp Top-1 của Brute Force.',
                 ['Dữ liệu', 'n', 'm', 'Brute Force', 'STAMP · MASS V1', 'STAMP · MASS V2', 'STAMP · MASS V3',
                  'STAMP · MASS V4', 'Khớp Top-1'],
                 rows, [850, 600, 650, 1000, 1050, 1050, 1050, 1250, 1100], sz=17)
    b.append(D.body(X.claim(tot_ok == tot_runs, f'Cả {tot_runs}/{tot_runs} lần chạy STAMP trả về đúng cặp Top-1 của Brute '
                    'Force: thay phiên bản MASS không làm đổi kết quả motif. ') +
                    'Về thời gian giữa các bản STAMP: thời gian STAMP gần như không đổi theo m – STAMP · MASS V1 mất '
                    + '; '.join(f'{rng(v1_by_n[n], X.sec)} giây ở n = {X.pow2(n)}' for n in ns) +
                    ' – đúng với độ phức tạp O(n² log n) không phụ thuộc m. So với STAMP gốc, STAMP · MASS V2 nhanh hơn ở '
                    f'mọi cấu hình (thời gian bằng {rng(v2v1, lambda x: X.num(x, 2))} lần), STAMP · MASS V3 bằng '
                    f'{rng(v3v1, lambda x: X.num(x, 2))} lần, còn STAMP · MASS V4 chậm hơn '
                    f'{rng(v4v1, lambda x: X.num(x, 1))} lần – chậm nhất ở m nhỏ vì kích thước khối k nhỏ (mục 4.3.1). Thứ '
                    'hạng này khớp với thời gian một lời gọi MASS ở ' + c.B('mass') + ': STAMP chỉ là n − m + 1 lời gọi MASS '
                    'liên tiếp.'))
    # số phép tính: Brute Force 2·m·L²; STAMP gốc hai FFT độ dài 2n mỗi truy vấn, 2,5–5·N·log₂N phép tính mỗi FFT
    import math
    n0, m_lo, m_hi = min(ns), min(ms), max(ms)
    fl_bf = lambda n, m: 2 * m * (n - m + 1) ** 2
    fl_st = lambda n, m, cst: (n - m + 1) * 2 * cst * (2 * n) * math.log2(2 * n)
    r_lo = [fl_bf(n0, m_lo) / fl_st(n0, m_lo, cst) for cst in (5, 2.5)]
    r_hi = [fl_bf(n0, m_hi) / fl_st(n0, m_hi, cst) for cst in (5, 2.5)]
    st_rate = [fl_st(n, m, 5) / G[(ds, n, m, 'stamp')]['median_s'] / 1e9 for ds in GRID_DS for n in ns for m in ms]
    bf_rate = [fl_bf(n, m) / G[(ds, n, m, 'brute_force')]['median_s'] / 1e9 for ds in GRID_DS for n in ns for m in ms]
    grow = [G[(ds, n, m_hi, 'brute_force')]['median_s'] / G[(ds, n, m_lo, 'brute_force')]['median_s']
            for ds in GRID_DS for n in ns]
    cross = {'mass_v2': [], 'stamp': []}
    for ds in GRID_DS:
        for n in ns:
            t1, t2 = G[(ds, n, ms[-2], 'brute_force')]['median_s'], G[(ds, n, m_hi, 'brute_force')]['median_s']
            slope = (t2 - t1) / (m_hi - ms[-2])
            for a in cross:
                cross[a].append(ms[-2] + (G[(ds, n, m_hi, a)]['median_s'] - t1) / slope)
    rd = lambda x: X.integer(round(x, -2))
    b.append(D.body('Kết quả đáng chú ý là Brute Force nhanh hơn mọi bản STAMP ở mọi cấu hình của lưới: bản STAMP nhanh nhất '
                    f'vẫn chậm hơn Brute Force {rng(bf_vs_best, X.times)}. Về số phép tính, Brute Force cần 2·m·L² phép tính '
                    '(nhân và cộng), STAMP gốc cần cho mỗi truy vấn hai phép FFT độ dài 2n – ước tính 2,5 – 5·N·log₂N phép '
                    'tính cho một FFT độ dài N, tùy dữ liệu thực hay phức. Ở n = ' + X.pow2(n0) + ', m = ' + X.integer(m_lo) +
                    f' hai số này cùng cỡ (Brute Force bằng {X.num(min(r_lo), 1)} – {X.num(max(r_lo), 1)} lần STAMP); ở m = '
                    f'{X.integer(m_hi)} Brute Force cần nhiều phép tính hơn {X.num(min(r_hi), 0)} – {X.num(max(r_hi), 0)} lần. '
                    'Khác biệt chính nằm ở tốc độ thực hiện: phép nhân ma trận của Brute Force đạt khoảng '
                    f'{X.num(min(bf_rate), 0)} – {X.num(max(bf_rate), 0)} tỷ phép tính mỗi giây, còn STAMP chỉ khoảng '
                    f'{X.num(min(st_rate), 0)} – {X.num(max(st_rate), 0)} tỷ (tính với cận trên 5·N·log₂N). STAMP là một vòng '
                    'lặp L lần, mỗi lần gọi vài phép FFT độ dài 2n và nhiều phép toán vector đọc – ghi lại toàn bộ chuỗi; '
                    'Brute Force gom toàn bộ công việc vào một số ít phép nhân ma trận lớn mà thư viện BLAS của MATLAB thực '
                    'hiện theo khối vừa bộ nhớ đệm, bằng lệnh vector và trên cả 4 luồng. Lợi thế này giảm dần khi m tăng: '
                    'số phép tính của Brute Force tỷ lệ với m, còn của STAMP thì không. Thời gian Brute Force tăng chậm hơn m '
                    f'(m gấp {X.integer(m_hi // m_lo)} lần, thời gian gấp {X.num(min(grow), 2)} – {X.num(max(grow), 2)} lần) vì '
                    'phép nhân ma trận càng hiệu quả khi m lớn. Theo đường thẳng qua hai điểm m = '
                    f'{X.integer(ms[-2])} và {X.integer(m_hi)} của Brute Force, STAMP · MASS V2 sẽ nhanh bằng Brute Force ở '
                    f'khoảng m ≈ {rd(min(cross["mass_v2"]))} – {rd(max(cross["mass_v2"]))} (*) và STAMP gốc ở khoảng m ≈ '
                    f'{rd(min(cross["stamp"]))} – {rd(max(cross["stamp"]))} (*), đều ngoài lưới đã đo. Kết luận "Brute Force '
                    'nhanh hơn STAMP" vì vậy chỉ đúng trong phạm vi đã đo (MATLAB, n ≤ ' + X.pow2(max(ns)) + ', m ≤ ' +
                    X.integer(max(ms)) + '); về bộ nhớ, Brute Force cần ma trận Z cỡ 8·m·L byte, còn STAMP chỉ cần O(n).'))
    b.append(D.body('Nhóm dùng STAMP gốc (MASS V1) làm mốc STAMP chính trong Chương 5, vì đó là đúng bản được công bố – lựa '
                    'chọn này không dựa trên số đo, vì STAMP · MASS V2 nhanh hơn ở mọi cấu hình (thời gian bằng '
                    f'{rng(v2v1, lambda x: X.num(x, 2))} lần). Các speedup "so với STAMP" ở Chương 5 vì vậy là so với bản V1; '
                    f'so với bản V2 chúng nhỏ hơn khoảng {X.num(1 / max(v2v1), 1)} – {X.num(1 / min(v2v1), 1)} lần. Các bản '
                    'thay MASS cho thấy chương trình con MASS chỉ ảnh hưởng hằng số thời gian của STAMP.'))
    return b


# =====================================================================
def stomp(c):
    G = grid()
    ns, ms = grid_axes(G)
    b = [D.heading3('4.3.3. Thuật toán STOMP.')]
    a = find_line(STOMP, 'query=[flipud(T(1:m));zeros(n,1)];')
    b.append(D.body(f'Mã STOMP của nhóm được rút từ mSTAMP của Yeh [20] (bản STOMP nhiều chiều) về trường hợp một '
                    f'chiều. Chỉ hàng đầu tiên dùng FFT; mọi hàng sau tính lại vector tích vô hướng từ hàng trước theo '
                    'công thức truy hồi ở mục 3.3.2 với chi phí O(1) cho mỗi phần tử:'))
    b.append(D.equation(r'QT_{i+1,j+1} = QT_{i,j} - t_{i}t_{j} + t_{i+m}t_{j+m}'))
    b.append(D.body(f'Công thức đúng vì hai đoạn dịch sang phải một vị trí chỉ mất cặp tích đầu t_{{i}}·t_{{j}} và thêm cặp tích '
                    f'cuối t_{{i+m}}·t_{{j+m}}. {c.M("stomp")} là phần mã tương ứng.'))
    b += c.code('stomp', 'Truy hồi tích vô hướng của STOMP.', STOMP, a, a + 19)
    b.append(D.body('Dòng last(2:L) = last(1:L−1) − T(1:L−1)·T(i−1) + T(m+1:n)·T(i+m−1) chính là công thức trên áp dụng '
                    'đồng thời cho mọi j bằng phép toán vector (với i − 1 ở vai trò của i trong công thức).'))
    b += analysis(c, 'an_stomp', 'Phân tích mã STOMP.',
                  'Tính hàng đầu tiên của ma trận tích vô hướng bằng FFT, rồi suy ra hàng i từ hàng i − 1 bằng truy hồi; '
                  'mỗi hàng đổi sang distance profile, áp vùng loại trừ và cập nhật P, I.',
                  'Mỗi hàng chỉ tốn O(n) thay vì O(n log n) như STAMP; toàn bộ hàng là phép toán vector nên được thư viện '
                  'của MATLAB song song hóa.',
                  'Lưu riêng hàng đầu tiên (biến first) để lấy phần tử đầu của mỗi hàng mới nhờ tính đối xứng QT_{i,1} = '
                  'QT_{1,i}; μ_{i}, σ_{i} tính một lần bằng tổng tích lũy, và nếu một đoạn hợp lệ bị mất phương sai do phép '
                  'trừ thì σ_{i} được tính lại trực tiếp bằng std.',
                  'Sai số làm tròn tích lũy dọc theo truy hồi (không tính lại định kỳ); đoạn hằng bị gán vô cùng qua mặt nạ '
                  'valid; khoảng cách không hữu hạn tại đoạn hợp lệ làm hàm dừng với lỗi thay vì trả kết quả sai; bình '
                  'phương khoảng cách âm nhỏ được chặn bằng max(0, ·).')
    b.append(D.body(f'{c.H("orders")} so sánh thứ tự tính các phần tử của ma trận khoảng cách giữa STAMP, STOMP và MPX (thuật '
                    'toán MP mà MOMP dùng, mục 4.4.6).'))
    b += c.figure('orders', 'ch4_mp_orders.png', 'Thứ tự tính các phần tử của ma trận khoảng cách: (a) STAMP; (b) STOMP; (c) MPX.')
    b.append(D.body('Khác biệt so với STAMP là STOMP phải đi tuần tự từ hàng 1 tới hàng n − m + 1 nên mất tính anytime theo '
                    'nghĩa của mục 2.2: kết quả giữa chừng chỉ phản ánh các đoạn đầu chuỗi. MPX cũng dùng truy hồi O(1) mỗi '
                    'phần tử nhưng đi theo đường chéo và chỉ xét nửa trên của ma trận (khoảng cách đối xứng), nên thực hiện '
                    'khoảng một nửa số phép tính của STOMP; bộ máy streaming gia tăng ở mục 4.7.4 dùng lại đúng công thức '
                    'cập nhật theo đường chéo này.'))
    rows = []
    ratio_by_m = {}
    stomp_by_n = {}
    tot_runs = tot_ok = 0
    for ds in GRID_DS:
        for n in ns:
            for m in ms:
                bf, so, mp = (G[(ds, n, m, a)] for a in ('brute_force', 'stomp', 'mpx_full'))
                ratio = bf['median_s'] / so['median_s']
                ratio_by_m.setdefault(m, []).append(ratio)
                stomp_by_n.setdefault(n, []).append(so['median_s'])
                runs = so['runs'] + mp['runs']
                okc = so['match'] + so['tie'] + mp['match'] + mp['tie']
                tot_runs += runs
                tot_ok += okc
                rows.append([ds, X.pow2(n), X.integer(m), X.sec(bf['median_s']), X.sec(so['median_s']),
                             X.sec(mp['median_s']), X.times(ratio), f'{okc}/{runs}'])
    b.append(D.body(f'{c.B("stompbf")} đặt STOMP cạnh Brute Force trên lưới chung, kèm MPX. Cột "STOMP so với Brute Force" là '
                    't_{BF}/t_{STOMP}: lớn hơn 1 nghĩa là STOMP nhanh hơn; cột cuối đếm số lần chạy STOMP và MPX khớp cặp '
                    'Top-1 của Brute Force.'))
    b += c.table('stompbf', 'Brute Force, STOMP và MPX trên lưới chung: thời gian (giây, trung vị), tỷ số và số lần chạy khớp '
                 'cặp Top-1 của Brute Force.',
                 ['Dữ liệu', 'n', 'm', 'Brute Force', 'STOMP', 'MPX', 'STOMP so với Brute Force', 'Khớp Top-1'],
                 rows, [900, 650, 700, 1150, 1050, 1050, 1700, 1400], sz=18)
    cross = [m for m in ms if min(ratio_by_m[m]) < 1 < max(ratio_by_m[m])]
    G1 = [(ds, n, m) for ds in GRID_DS for n in ns for m in ms]
    rate = [2 * m * (n - m + 1) ** 2 / G[(ds, n, m, 'brute_force')]['median_s'] / 1e9 for ds, n, m in G1]
    b.append(D.body(X.claim(tot_ok == tot_runs, f'STOMP và MPX trả về đúng cặp Top-1 của Brute Force ở {tot_ok}/{tot_runs} lần '
                    'chạy. ') +
                    'Thời gian STOMP gần như không đổi theo m ('
                    + '; '.join(f'{rng(stomp_by_n[n], X.sec)} giây ở n = {X.pow2(n)}' for n in ns) +
                    '), đúng độ phức tạp O(n²); thời gian Brute Force thì tăng theo m. Hệ quả là thứ tự giữa hai thuật toán '
                    'đổi theo m: ' + '; '.join(f'm = {X.integer(m)}: STOMP bằng {rng(ratio_by_m[m], lambda x: X.num(x, 2))} '
                                              'lần tốc độ Brute Force' for m in ms) +
                    ('' if not cross else ' (ở m = ' + ', '.join(X.integer(m) for m in cross) + ' hai thuật toán xấp xỉ '
                     'nhau)') + '. Như vậy ở m nhỏ Brute Force nhanh hơn STOMP, còn ở m lớn STOMP nhanh hơn.'))
    b.append(D.body('Nguyên nhân giống như với STAMP. Với mỗi cặp đoạn, Brute Force làm m phép nhân – cộng, STOMP chỉ làm vài '
                    'phép tính nhờ truy hồi; nhưng phép nhân ma trận của Brute Force đạt tốc độ tính cao – ước tính từ số '
                    f'đo, khoảng {X.num(min(rate), 0)} – {X.num(max(rate), 0)} tỷ phép tính dấu phẩy động mỗi giây (2·m·L² '
                    'phép tính chia cho thời gian) – còn mỗi hàng của STOMP là chuỗi phép toán vector phải đọc – ghi lại '
                    'các mảng độ dài L. Khi m nhỏ, số phép tính của Brute Force đủ ít để tốc độ cao bù lại; khi m lớn, '
                    'lợi thế về số phép tính của STOMP chiếm ưu thế. MPX, cùng họ truy hồi O(1) mỗi phần tử nhưng chỉ tính '
                    'nửa ma trận, nhanh hơn cả STOMP và Brute Force ở mọi cấu hình của lưới – kết quả này cũng ủng hộ việc '
                    'tác giả chọn MPX cho bước tính chính xác (mục 4.4.6). MPX nhanh hơn STOMP '
                    f'{rng([G[(ds, n, m, "stomp")]["median_s"] / G[(ds, n, m, "mpx_full")]["median_s"] for ds, n, m in G1], lambda x: X.num(x, 2))} '
                    'lần, nhiều hơn mức 2 lần mà riêng việc tính nửa ma trận giải thích được, dù vòng lặp của MPX chỉ chạy '
                    'trên một luồng; phần chênh còn lại là đặc điểm của cài đặt trên MATLAB (mỗi hàng của STOMP tạo và đọc – '
                    'ghi lại nhiều mảng độ dài L), không phải khác biệt về bậc độ phức tạp.'))
    return b

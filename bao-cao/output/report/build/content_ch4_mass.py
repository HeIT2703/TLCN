# -*- coding: utf-8 -*-
"""Mục 4.3: MASS (bốn phiên bản, đối chiếu vét cạn), STAMP (bản gốc và bản thay MASS_V2/V3/V4), STOMP."""
import docx_lib as D
import data as X
from build_report import find_line

UI = 'ui/integrations'
STAMP = f'{UI}/STAMP/Time_series_Self_Join_Fast.m'
STOMP = f'{UI}/STOMP/stomp_mstamp_ui.m'
VERS = ['fastfindNN', 'MASS_V2', 'MASS_V3', 'MASS_V4']
VNAME = {'fastfindNN': 'MASS V1 (fastfindNN, trong STAMP)', 'MASS_V2': 'MASS_V2', 'MASS_V3': 'MASS_V3', 'MASS_V4': 'MASS_V4'}
TOL = 1e-6          # cùng ngưỡng "cùng khoảng cách" với TN1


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


def build(c):
    import content_ch4_new
    return mass(c) + stamp(c) + stomp(c) + content_ch4_new.baseline(c)


# =====================================================================
def mass(c):
    E = X.rows('exp0_mass_versions.csv')
    S = X.rows('summary_exp0_mass.csv')
    by = {(r['prep'], r['version']): r for r in S}
    sets = sorted({r['dataset'] for r in E})
    ns = sorted({r['n'] for r in E})
    ms = sorted({r['m'] for r in E})
    q = E[0]['queries']
    b = [D.heading2('4.3. Cài đặt các thuật toán Matrix Profile nền tảng.'),
         D.heading3('4.3.1. Thuật toán MASS.'),
         D.body('MASS tính một distance profile – khoảng cách từ một truy vấn Q độ dài m tới mọi đoạn con của T – trong '
                'thời gian O(n log n). Ý tưởng là mọi tích vô hướng $QT_{i}$ = Σ_{k} q_{k} t_{i+k} cùng xuất hiện trong một '
                'phép tích chập của T với Q đảo ngược, và tích chập được tính bằng FFT:'),
         D.equation(r'QT = \text{IFFT}\left(\text{FFT}(T) \cdot \text{FFT}(Q_{\text{đảo}})\right), \quad '
                    r'D_{Q}(i) = \sqrt{2m\left(1 - \frac{QT_{i} - m\mu_{Q}\mu_{i}}{m\sigma_{Q}\sigma_{i}}\right)}'),
         D.body(f'trong đó μ_{{i}}, σ_{{i}} được tính cho mọi i trong O(n) bằng thống kê trượt. {c.H("masspipe")} tóm tắt luồng '
                'tính và điểm khác nhau giữa các phiên bản MASS có trong dự án.')]
    b += c.figure('masspipe', 'ch4_mass_pipeline.png', 'Luồng tính distance profile bằng MASS và khác biệt giữa các phiên bản.')
    a = find_line(STAMP, 'function dist = fastfindNN(')
    b.append(D.body(f'STAMP không gọi các file MASS_V2/V3/V4 mà gọi hàm con fastfindNN nằm ngay trong file '
                    f'Time_series_Self_Join_Fast.m ({c.M("mass")}). Đây là MASS của Mueen ở dạng gốc (V1): truy vấn được '
                    'chuẩn hóa, đảo ngược và đệm 0 tới độ dài 2n; chuỗi T cũng được đệm tới 2n và biến đổi FFT một lần duy '
                    'nhất trong hàm fastfindNNPre, cùng với các tổng tích lũy để suy ra μ_{i}, σ_{i}.'))
    b += c.code('mass', 'MASS (fastfindNN) – phiên bản STAMP thực sự sử dụng.', STAMP, a, a + 18)
    b += analysis(c, 'an_mass', 'Phân tích mã MASS (fastfindNN).',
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
                    'biến đổi cosin rời rạc (DCT) để không sinh phần ảo do làm tròn. Nhóm so sánh bốn bản (script '
                    'exp0_mass_versions.m) trên một lưới cấu hình; để phép so công bằng, phần tiền xử lý fastfindNNPre '
                    'được tính vào thời gian và mọi bản đều được chạy khởi động trước. Thiết kế cụ thể:'))
    b.append(D.bullet(f'Lưới cấu hình: dữ liệu {", ".join(sets)}; n ∈ {{{"; ".join(X.pow2(x) for x in ns)}}}; m ∈ '
                      f'{{{"; ".join(X.integer(x) for x in ms)}}}; hai cách chuẩn bị dữ liệu: biến đổi affine như runAlgorithm '
                      '(trừ T(1), chia biên độ lớn nhất) và dữ liệu gốc.'))
    b.append(D.bullet(f'Mỗi cấu hình {X.integer(q)} truy vấn khác nhau, lấy ngẫu nhiên (seed cố định) trong các đoạn không '
                      'hằng; mọi bản chạy khởi động trước; thứ tự gọi các bản được xáo ngẫu nhiên ở từng truy vấn.'))
    b.append(D.bullet('Đáp án là distance profile tính theo định nghĩa (chuẩn hóa từng đoạn rồi lấy chuẩn Euclid); thời gian '
                      'của đáp án cũng được đo để biết MASS nhanh hơn vét cạn bao nhiêu lần.'))
    b.append(D.bullet('Thời gian một lời gọi được đo riêng; với fastfindNN, phần tiền xử lý t_{pre} được đo riêng và cộng '
                      'vào tổng thời gian của cả loạt truy vấn.'))
    b.append(D.body('Sai số được đo trên tập J các đoạn đích hợp lệ ngoài vùng loại trừ của truy vấn, với d là kết quả của '
                    'phiên bản MASS và d^{bf} là đáp án:'))
    b.append(D.equation(r'e_{\text{max}} = \max_{i \in J} |d_{i} - d_{i}^{bf}|, \quad '
                        r'e_{rel} = \max_{i \in J} \frac{|d_{i} - d_{i}^{bf}|}{d_{i}^{bf}}'))
    b.append(D.body('Hai độ đo này chỉ kiểm tra độ chính xác số học của phép tính khoảng cách bằng FFT, không phải độ đo '
                    'chất lượng motif. Sai số làm tròn chỉ có thể đổi cặp motif khi cặp tốt nhất và cặp tốt thứ hai cách '
                    'nhau không quá vài lần e_{max}; Baseline loại trường hợp đó bằng cách tính lại trực tiếp khoảng cách '
                    'của mọi ứng viên trong một dải rộng quanh giá trị nhỏ nhất (mục 4.3.4), và trên dữ liệu thực '
                    'nghiệm, khoảng cách giữa cặp tốt nhất và cặp tốt thứ hai lớn hơn e_{max} nhiều bậc (mục 5.2). Tiêu '
                    'chí đánh giá thuật toán ở Chương 5 vì vậy là khớp đúng cặp {i, j} với Baseline, không phải sai số '
                    'khoảng cách.'))
    b.append(D.body('Ngoài hai độ đo trên, nhóm đếm số truy vấn mà phiên bản MASS trả về đúng láng giềng gần nhất như đáp án '
                    '(cột "Đúng NN"). Tiêu chí chọn bản MASS chính được nhóm cố định trước khi xem số liệu: (i) e_{max} < 10⁻⁶ '
                    '– cùng ngưỡng "cùng khoảng cách" của TN1 – ở mọi cấu hình đã biến đổi affine; (ii) đúng láng giềng gần '
                    'nhất ở mọi truy vấn; (iii) trong các bản thỏa (i) và (ii), chọn bản có thời gian một lời gọi nhỏ nhất '
                    f'theo trung bình nhân trên mọi cấu hình. Kết quả tổng hợp theo phiên bản ở {c.B("mass")}.'))
    rows = []
    for prep, plab in [('affine', 'affine'), ('raw', 'gốc')]:
        for v in VERS:
            r = by.get((prep, v))
            if not r:
                continue
            rows.append([plab, VNAME[v], X.sci(r['e_max_max']),
                         X.sci(r['e_rel_max']), f'{X.integer(r["nn_match"])}/{X.integer(r["queries"])}',
                         X.num(r['geomean_time_ratio_to_v2'], 2), X.num(r['geomean_speedup_vs_bf'], 0)])
    b += c.table('mass', 'Sai số so với đáp án vét cạn và thời gian của bốn phiên bản MASS (tổng hợp trên mọi cấu hình).',
                 ['Dữ liệu', 'Phiên bản', 'e_{max} lớn nhất', 'e_{rel} lớn nhất', 'Đúng NN',
                  'Thời gian / V2 (GM)', 'Nhanh hơn vét cạn (GM)'],
                 rows, [900, 1700, 1150, 1150, 1100, 1250, 1350], sz=17)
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
           'là tỷ số thời gian một lời gọi so với MASS_V2, lấy trung bình nhân trên mọi cấu hình. ')
    if pick:
        rest = sorted((v for v in ok if v != pick), key=lambda v: by[('affine', v)]['geomean_time_ratio_to_v2'])
        r_pick = by[('affine', pick)]['geomean_time_ratio_to_v2']
        if rest and by[('affine', rest[0])]['geomean_time_ratio_to_v2'] / r_pick < 1.02:
            # Bản thứ hai chỉ chậm hơn rất ít: nói rõ là gần như ngang nhau, không gọi bản được chọn là "nhanh nhất".
            run = rest[0]
            gap = by[('affine', run)]['geomean_time_ratio_to_v2'] / r_pick
            beat = sum(1 for v in full if v[run] < v[pick])
            txt += (f'Theo tiêu chí đã nêu, {VNAME[pick]} được chọn làm bản MASS chính của nhóm, nhưng chỉ với cách biệt '
                    f'rất nhỏ: thời gian của {VNAME[run]} bằng {X.num(gap, 4)} lần {VNAME[pick]} (chênh '
                    f'{X.num(100 * (gap - 1), 2)} %), và {VNAME[run]} lại nhanh hơn {VNAME[pick]} ở {beat}/{len(full)} cấu '
                    f'hình. Về tốc độ, hai bản coi như ngang nhau; {VNAME[pick]} được chọn vì tiêu chí (iii) đã được cố định '
                    f'trước là trung bình nhân, và chọn {VNAME[run]} cũng cho đúng láng giềng gần nhất ở mọi truy vấn. ')
        else:
            txt += (f'Theo tiêu chí đã nêu, {VNAME[pick]} là bản MASS chính của nhóm: nhanh nhất trong các bản đạt độ '
                    'chính xác. ')
    if raw_bad:
        txt += ('Trên dữ liệu gốc chưa biến đổi, ' + ', '.join(raw_bad) + ' vượt ngưỡng 10⁻⁶ ở ít nhất một cấu hình – đúng '
                'nguồn lỗi triệt tiêu số học đã nêu ở mục 3.1.8; đây là bằng chứng định lượng cho bước biến đổi affine '
                'chung của runAlgorithm. ')
    else:
        txt += ('Trên dữ liệu gốc chưa biến đổi, mọi phiên bản cũng giữ sai số dưới 10⁻⁶ trên các bộ đã đo; tuy vậy '
                f'e_{{max}} của fastfindNN vẫn lớn hơn của MASS_V2 khoảng {X.num(by[("raw", "fastfindNN")]["e_max_max"] / by[("raw", "MASS_V2")]["e_max_max"], 0)} '
                'lần, đúng dấu hiệu của phép trừ hai tổng tích lũy khi tính σ_{i} (mục 3.1.8). ')
    ff = by[('affine', 'fastfindNN')]
    txt += (f'Riêng fastfindNN cần tiền xử lý một lần (trung vị t_{{pre}} = {X.num(ff["t_pre_median_ms"], 2)} ms, lớn nhất '
            f'{X.num(ff["t_pre_max_ms"], 2)} ms); với STAMP, phần này được chia đều cho n − m + 1 truy vấn nên không đáng kể, '
            'nhưng nếu chỉ cần vài truy vấn thì phải cộng vào.')
    b.append(D.body(txt))
    b.append(D.body(f'{c.H("masserr")} cho thấy chi tiết theo từng cấu hình: (a) sai số tương đối của mọi cấu hình; (b) thời '
                    'gian một truy vấn theo n trên EOG50, so với distance profile tính theo định nghĩa.'))
    b += c.figure('masserr', 'ch4_mass_error_time.png',
                  'Bốn phiên bản MASS so với đáp án vét cạn: (a) sai số tương đối lớn nhất của từng cấu hình; (b) thời gian '
                  'một truy vấn theo n (EOG50, m = 512, dữ liệu đã biến đổi affine).')
    v4slow = sum(1 for v in full if v['MASS_V4'] > max(v[k] for k in VERS if k != 'MASS_V4'))
    fastest = {}
    for v in full:
        k = min(VERS, key=lambda x: v[x])
        fastest[k] = fastest.get(k, 0) + 1
    top = max(fastest, key=fastest.get) if fastest else None
    b.append(D.body('Từ hai kết quả trên, nhóm rút ra khung lựa chọn MASS theo hai mục tiêu. Khi cần độ chính xác cao nhất '
                    '(ví dụ làm đáp án đối chiếu hoặc dữ liệu có mức nền lớn chưa được chuẩn bị), nên dùng bản tính σ_{i} bằng '
                    'movstd thay vì hiệu hai tổng tích lũy, hoặc biến đổi affine chuỗi trước khi gọi. Khi cần tốc độ, yếu tố '
                    'quyết định là độ dài và số phép biến đổi: bản đệm 2n trả gấp đôi độ dài FFT nhưng dùng lại FFT(T) cho '
                    'mọi truy vấn; bản chia khối thay một phép FFT dài bằng nhiều phép ngắn. Trên '
                    f'{len(full)} cấu hình đã biến đổi affine, bản nhanh nhất thường gặp nhất là {VNAME[top] if top else "–"} '
                    f'({fastest.get(top, 0)}/{len(full)} cấu hình); '
                    f'MASS_V4 (DCT) chậm nhất ở {v4slow}/{len(full)} cấu hình. Vì mọi bản đều nhanh hơn vét cạn nhiều lần và '
                    'cho cùng láng giềng gần nhất trên dữ liệu đã chuẩn bị, lựa chọn phiên bản không làm thay đổi kết quả motif '
                    'mà chỉ ảnh hưởng hằng số thời gian. Nhóm vẫn giữ fastfindNN bên trong STAMP để thời gian STAMP ở Chương 5 '
                    'là thời gian của đúng bản được công bố; ảnh hưởng của việc thay MASS trong STAMP được đo riêng ở mục 4.3.2.'))
    return b


# =====================================================================
def stamp(c):
    S = X.rows('summary_exp9_stamp_variants.csv')
    b = [D.heading3('4.3.2. Thuật toán STAMP.')]
    a = find_line(STAMP, 'pickedIdx = randperm(MatrixProfileLength);')
    b.append(D.body(f'STAMP gọi MASS cho từng đoạn con làm truy vấn theo một hoán vị ngẫu nhiên của các chỉ số '
                    f'(randperm), đúng như dòng 2 của giả mã STAMP ở mục 3.2.4. {c.M("stamp")} là vòng lặp chính sau khi '
                    'nhóm tích hợp: các truy vấn hằng bị bỏ qua, distance profile được chặn dưới trước khi lấy căn, áp '
                    'vùng loại trừ, rồi cập nhật đồng thời MP và MPI.'))
    b += c.code('stamp', 'Vòng lặp chính của STAMP.', STAMP, a, a + 16)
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
    if S:
        n_list = sorted({r['n'] for r in S})
        ALGS = ['stamp', 'mass_v2', 'mass_v3', 'mass_v4', 'baseline_mass_v1']   # chỉ CPU (GPU để tham khảo, không đưa vào)
        get = {(r['n'], r['algorithm']): r for r in S}
        name = {'stamp': 'STAMP gốc (MASS V1)', 'mass_v2': 'STAMP (MASS_V2)', 'mass_v3': 'STAMP (MASS_V3)',
                'mass_v4': 'STAMP (MASS_V4)', 'baseline_mass_v1': 'Vét cạn – Baseline (MASS V1)'}
        ns = lambda alg: sorted(n for n in n_list if (n, alg) in get)
        v4_ns = ns('mass_v4')
        v4_note = ''
        if v4_ns and len(v4_ns) < len(n_list):
            v4_note = (f' MASS_V4 rất chậm nên chỉ được đo {X.integer(get[(v4_ns[0], "mass_v4")]["runs"])} lần ở n = '
                       + ', '.join(X.pow2(n) for n in v4_ns) + '.')
        b.append(D.body('Câu hỏi tiếp theo: nếu thay MASS V1 (fastfindNN) bên trong STAMP bằng MASS_V2, V3 hoặc V4 thì STAMP '
                        'nhanh hơn hay chậm hơn, và kết quả có đổi không? Nhóm chạy STAMP với từng phiên bản MASS, kèm Baseline '
                        'vét cạn (mục 4.3.4), trên EOG50 với m = 512, n = ' + ', '.join(X.pow2(n) for n in n_list) +
                        f' (script exp9_stamp_variants.m).{v4_note} Ba dòng STAMP (MASS_V2/V3/V4) chạy bằng vòng lặp '
                        'motifdemo.massSearch của nhóm; vòng lặp này lấy truy vấn theo thứ tự 1, 2, 3, … thay vì thứ tự ngẫu '
                        'nhiên của STAMP gốc. Thứ tự chỉ ảnh hưởng tới kết quả tạm khi dừng giữa chừng (tính anytime), không '
                        f'đổi kết quả khi chạy hết. Cột "So với đáp án" trong {c.B("stampvar")} so cặp motif và khoảng cách mà '
                        'mỗi dòng trả về với đáp án tính theo định nghĩa (brute_force_motif, không dùng FFT).'))
        rows = []
        for n in n_list:
            for alg in ALGS:
                r = get.get((n, alg))
                if not r:
                    continue
                res = ('đúng cặp' if r['same_pair_as_bf'] == 1 else 'sai cặp') + f', lệch {X.sci(r["abs_err_vs_bf"])}'
                rows.append([X.pow2(n), name[alg], X.integer(r['runs']), X.num(r['median_s'], 2),
                             f'{X.num(r["min_s"], 2)} – {X.num(r["max_s"], 2)}', X.num(r['ratio_to_base'], 2), res])
        b += c.table('stampvar', 'STAMP với bốn phiên bản MASS và Baseline vét cạn (EOG50, m = 512).',
                     ['n', 'Thuật toán', 'Số lần đo', 'Thời gian trung vị (s)', 'Nhanh nhất – chậm nhất (s)',
                      'Thời gian so với STAMP gốc', 'So với đáp án'],
                     rows, [650, 2400, 750, 1100, 1450, 1050, 1200], sz=18)
        shown = [r for r in S if r['algorithm'] in ALGS]
        allok = all(r['abs_err_vs_bf'] < TOL and r['same_pair_as_bf'] == 1 for r in shown)
        txt = ('Mọi dòng đều trả về đúng cặp motif của đáp án, khoảng cách lệch dưới 10⁻⁶: thay phiên bản MASS không làm '
               'đổi kết quả. ' if allok else 'Có dòng trả về cặp khác đáp án hoặc khoảng cách lệch quá 10⁻⁶. ')
        per = lambda alg: '; '.join(f'{X.num(get[(n, alg)]["ratio_to_base"], 2)} lần ở n = {X.pow2(n)}' for n in ns(alg))
        v2 = [get[(n, 'mass_v2')] for n in ns('mass_v2')]
        txt += f'Về thời gian, STAMP (MASS_V2) bằng {per("mass_v2")} so với STAMP gốc'
        if v2 and min(r['ratio_to_base'] for r in v2) < 1 < max(r['ratio_to_base'] for r in v2):
            txt += ', tức nhanh hay chậm hơn còn tùy n'
        txt += f'; STAMP (MASS_V3) bằng {per("mass_v3")}'
        if v4_ns:
            txt += f'; STAMP (MASS_V4) bằng {per("mass_v4")}'
        txt += '. '
        bl = [n for n in n_list if (n, 'baseline_mass_v1') in get]
        if bl:
            txt += ('Chênh lệch này đến chủ yếu từ phiên bản MASS, không phải từ thứ tự lấy truy vấn: Baseline dùng cùng MASS V1 '
                    'với STAMP gốc, chỉ khác là lấy truy vấn theo thứ tự 1, 2, 3, … (và kiểm chứng lại cặp tốt nhất, phần này '
                    f'tốn không đáng kể), và thời gian của nó bằng {per("baseline_mass_v1")} so với STAMP gốc. Về cơ chế, MASS '
                    'V1 đệm chuỗi tới độ dài 2n nên mỗi truy vấn cần hai phép FFT độ dài 2n, còn MASS_V2 cần ba phép FFT độ '
                    'dài n và tính lại movstd ở mỗi lần gọi; bên nào lợi hơn thay đổi theo n trên các cỡ đã đo, và nhóm không '
                    'đo thêm để tách nguyên nhân sâu hơn. ')
        txt += ('Nhóm vì vậy dùng STAMP gốc (MASS V1) làm mốc thời gian chính trong Chương 5, vì đó là đúng bản được công bố, '
                'và ghi kèm dòng STAMP (MASS_V2) ở đây để người đọc thấy mức ảnh hưởng của việc chọn phiên bản MASS.')
        b.append(D.body(txt))
    return b


# =====================================================================
def stomp(c):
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
    return b

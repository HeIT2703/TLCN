# -*- coding: utf-8 -*-
"""Mục 4.3: MASS (bốn phiên bản, đối chiếu vét cạn), STAMP (bản gốc và biến thể MASS vét cạn), STOMP."""
import docx_lib as D
import data as X
from build_report import find_line

UI = 'ui/integrations'
STAMP = f'{UI}/STAMP/Time_series_Self_Join_Fast.m'
STOMP = f'{UI}/STOMP/stomp_mstamp_ui.m'
VERS = ['fastfindNN', 'MASS_V2', 'MASS_V3', 'MASS_V4']
VNAME = {'fastfindNN': 'fastfindNN (trong STAMP)', 'MASS_V2': 'MASS_V2', 'MASS_V3': 'MASS_V3', 'MASS_V4': 'MASS_V4'}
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
    return mass(c) + stamp(c) + stomp(c)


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
                    'biến đổi cosin rời rạc (DCT) để không sinh phần ảo do làm tròn. Ở bản trước của báo cáo, nhóm chỉ so '
                    'bốn bản trên một cấu hình và chỉ báo sai lệch lớn nhất; cách đo đó có hai điểm chưa công bằng: phần '
                    'tiền xử lý fastfindNNPre nằm ngoài đồng hồ và các bản không được chạy khởi động trước. Thực nghiệm '
                    'được làm lại (script exp0_mass_versions.m) với thiết kế sau:'))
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
    # Hai dòng phương trình riêng: viết chung một dòng thì Word tự ngắt giữa "RMSE" và vế phải.
    b.append(D.equation(r'e_{\text{max}} = \max_{i \in J} |d_{i} - d_{i}^{bf}|, \quad '
                        r'e_{rel} = \max_{i \in J} \frac{|d_{i} - d_{i}^{bf}|}{d_{i}^{bf}}'))
    b.append(D.equation(r'MAE = \frac{1}{|J|}\sum_{i \in J} |d_{i} - d_{i}^{bf}|, \quad '
                        r'RMSE = \sqrt{\frac{1}{|J|}\sum_{i \in J} (d_{i} - d_{i}^{bf})^{2}}'))
    b.append(D.body('Ngoài bốn độ đo trên, nhóm đếm số truy vấn mà phiên bản MASS trả về đúng láng giềng gần nhất như đáp án '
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
            rows.append([plab, VNAME[v], X.sci(r['e_max_max']), X.sci(r['mae_median']), X.sci(r['rmse_max']),
                         X.sci(r['e_rel_max']), f'{X.integer(r["nn_match"])}/{X.integer(r["queries"])}',
                         X.num(r['geomean_time_ratio_to_v2'], 2), X.num(r['geomean_speedup_vs_bf'], 0)])
    b += c.table('mass', 'Sai số so với đáp án vét cạn và thời gian của bốn phiên bản MASS (tổng hợp trên mọi cấu hình).',
                 ['Dữ liệu', 'Phiên bản', 'e_{max} lớn nhất', 'MAE (trung vị)', 'RMSE lớn nhất', 'e_{rel} lớn nhất', 'Đúng NN',
                  'Thời gian / V2 (GM)', 'Nhanh hơn vét cạn (GM)'],
                 rows, [800, 1500, 950, 950, 950, 950, 900, 900, 800], sz=17)
    ok = [v for v in VERS if by.get(('affine', v)) and by[('affine', v)]['e_max_max'] < TOL
          and by[('affine', v)]['nn_match'] == by[('affine', v)]['queries']]
    pick = min(ok, key=lambda v: by[('affine', v)]['geomean_time_ratio_to_v2']) if ok else None
    raw_bad = [VNAME[v] for v in VERS if by.get(('raw', v)) and by[('raw', v)]['e_max_max'] >= TOL]
    worst = max(VERS, key=lambda v: by[('affine', v)]['e_max_max'])
    txt = (f'Trên dữ liệu đã biến đổi affine, {len(ok)}/{len(VERS)} phiên bản thỏa hai điều kiện về độ chính xác; sai số lớn '
           f'nhất thuộc về {VNAME[worst]} (e_{{max}} = {X.sci(by[("affine", worst)]["e_max_max"])}). ')
    if pick:
        txt += (f'Theo tiêu chí đã nêu, {VNAME[pick]} là bản MASS chính của nhóm: nhanh nhất trong các bản đạt độ chính '
                'xác (cột "Thời gian / V2" là tỷ số thời gian một lời gọi so với MASS_V2, lấy trung bình nhân trên mọi cấu '
                'hình). ')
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
    cfg = {}
    for r in E:
        if r['prep'] == 'affine':
            cfg.setdefault((r['dataset'], r['n'], r['m']), {})[r['version']] = r['t_call_median_ms']
    full = [v for v in cfg.values() if all(k in v for k in VERS)]
    v4slow = sum(1 for v in full if v['MASS_V4'] > max(v[k] for k in VERS if k != 'MASS_V4'))
    v3fast = sum(1 for v in full if v['MASS_V3'] < v['MASS_V2'])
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
                    f'({fastest.get(top, 0)}/{len(full)} cấu hình); MASS_V3 nhanh hơn MASS_V2 ở {v3fast}/{len(full)} cấu hình; '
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
        b.append(D.body('Câu hỏi tiếp theo là có nên thay fastfindNN trong STAMP bằng bản MASS nhanh hơn hay không. Nhóm so '
                        'STAMP gốc với một biến thể "tìm motif vét cạn bằng MASS": duyệt mọi truy vấn theo thứ tự, mỗi truy '
                        'vấn gọi MASS_V2, V3 hoặc V4 trên toàn chuỗi (hàm motifdemo.massSearch), trên EOG50 với m = 512 '
                        f'(script exp9_stamp_variants.m). Kết quả ở {c.B("stampvar")}.'))
        rows = []
        name = {'stamp': 'STAMP gốc (fastfindNN)', 'mass_v2': 'STAMP–MASS_V2 vét cạn', 'mass_v3': 'STAMP–MASS_V3 vét cạn',
                'mass_v4': 'STAMP–MASS_V4 vét cạn'}
        for n in n_list:
            for alg in ['stamp', 'mass_v2', 'mass_v3', 'mass_v4']:
                r = next((x for x in S if x['n'] == n and x['algorithm'] == alg), None)
                if not r:
                    continue
                rows.append([X.pow2(n), name[alg], X.integer(r['runs']), X.num(r['median_s'], 2),
                             f'{X.num(r["min_s"], 2)} – {X.num(r["max_s"], 2)}', X.num(r['ratio_to_base'], 2),
                             X.sci(r['abs_err_vs_bf']), 'có' if r['same_pair_as_bf'] == 1 else 'không'])
        b += c.table('stampvar', 'STAMP gốc so với tìm motif vét cạn bằng MASS V2/V3/V4 (EOG50, m = 512; thời gian tính bằng giây).',
                     ['n', 'Biến thể', 'Số lần', 'Trung vị', 'Min – max', 'So với STAMP', '|d − d_{vét cạn}|', 'Cùng cặp'],
                     rows, [700, 2300, 700, 950, 1350, 1000, 1100, 700], sz=18)
        st = [r for r in S if r['algorithm'] == 'stamp']
        v2 = [r for r in S if r['algorithm'] == 'mass_v2']
        ratio = gm([r['ratio_to_base'] for r in v2])
        allok = all(r['abs_err_vs_bf'] < TOL for r in S if r['abs_err_vs_bf'] == r['abs_err_vs_bf'])
        b.append(D.body(('Mọi biến thể cho cùng khoảng cách với đáp án vét cạn (sai lệch dưới 10⁻⁶). ' if allok else
                         'Có biến thể cho khoảng cách lệch đáp án vét cạn quá 10⁻⁶. ') +
                        f'Thời gian của biến thể dùng MASS_V2 bằng {X.num(ratio, 2)} lần STAMP gốc (trung bình nhân trên '
                        f'{len(v2)} cỡ n; theo từng cỡ: ' +
                        '; '.join(f'n = {X.pow2(r["n"])}: {X.num(r["ratio_to_base"], 2)}'
                                  for r in sorted(v2, key=lambda r: r['n'])) +
                        (')' + (', nên kết luận "nhanh hơn" hay "chậm hơn" phụ thuộc cỡ dữ liệu'
                               if min(r['ratio_to_base'] for r in v2) < 1 < max(r['ratio_to_base'] for r in v2) else '')) +
                        '. Sự khác biệt này đến từ cả chương trình con MASS lẫn cách tổ chức vòng lặp (biến thể '
                        'vét cạn tính lại FFT(T) ở mỗi truy vấn và không có tính anytime theo thứ tự ngẫu nhiên). Nhóm vì '
                        'vậy dùng STAMP gốc làm mốc thời gian chính trong Chương 5, và ghi kèm dòng "STAMP–MASS_V2 vét cạn" ở '
                        'đây để người đọc thấy mức ảnh hưởng của việc chọn chương trình con MASS.'))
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

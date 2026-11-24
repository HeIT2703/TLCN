# -*- coding: utf-8 -*-
"""Các phần mới của Chương 5: ý chính, lý do chọn dữ liệu, độ đo bổ sung, TN1 đối chiếu vét cạn,
ví dụ xuyên suốt EOG50 theo n và m, TN8 streaming."""
import docx_lib as D
import data as X
import math

NAN = float('nan')
TOL = 1e-6
ALG = {'momp_v9': 'MOMP', 'mpx_full': 'MPX', 'stomp': 'STOMP', 'stamp': 'STAMP', 'momp_v2': 'MOMP v2',
       'momp_v3': 'MOMP v3', 'momp_v4': 'MOMP v4', 'momp_v5': 'MOMP v5', 'momp_v6': 'MOMP v6',
       'momp_score': 'MOMP v9_score', 'mass_v2': 'STAMP (MASS_V2)', 'mass_v3': 'STAMP (MASS_V3)', 'mass_v4': 'STAMP (MASS_V4)',
       'momp_v9_gpu': 'MOMP v9 · GPU', 'mpx_gpu_full': 'MPX · GPU', 'baseline_mass_v1': 'Baseline CPU',
       'baseline_mass_v1_gpu': 'Baseline GPU', 'diag_gpu': 'Vét cạn GPU (đường chéo)'}
EXPS = {'exp2': 'TN2', 'exp3': 'TN3', 'exp4': 'TN4', 'exp7': 'TN7', 'exp2e': 'EOG50-n', 'exp3e': 'EOG50-m',
        'exp8': 'Phiên bản', 'exp9': 'STAMP'}
EXPN = {'exp2': 'TN2 (RW theo n)', 'exp3': 'TN3 (RW theo m)', 'exp4': 'TN4 (nhiễu)', 'exp7': 'TN7 (★)',
        'exp2e': 'EOG50 theo n', 'exp3e': 'EOG50 theo m', 'exp8': 'Phiên bản MOMP', 'exp9': 'Biến thể STAMP'}


def pick(S, alg, **kw):
    s = X.select(S, algorithm=alg, **kw)
    return s[0] if s else None


def ms(x, d=3):
    return X.num(x, d)


# =====================================================================
def key_points(c):
    """Đoạn "ý chính" ở đầu Chương 5: mọi con số đọc từ CSV."""
    # Đếm giống hệt Bảng đối chiếu ở mục 5.2: mọi lần chạy (trừ chính đáp án) so với Baseline.
    A = [r for r in X.rows('v3_accuracy.csv') if r['algorithm'] != r['reference'] and r['algorithm'] != 'baseline_mass_v1_gpu']
    runs = sum(r['runs'] for r in A)
    ok = sum(r['match'] + r['tie'] for r in A)
    key = lambda r: (r['experiment'], r['dataset'], str(r['seed']), str(r['param']), r['n'], r['m'])
    cfg = len({key(r) for r in A})
    cfg_diag = len({key(r) for r in A if r['reference'] == 'diag_gpu'})
    S2 = X.rows('summary_exp2_n.csv')
    mo = [r for r in S2 if r['algorithm'] == 'momp_v9' and r['extrapolated'] == 0]
    top = max(mo, key=lambda r: r['n'])
    G = X.rows('summary_exp7_geomean.csv')[0]
    E2 = X.rows('summary_exp2e_n.csv')
    e17 = pick(E2, 'momp_v9', n=max(r['n'] for r in E2 if r['algorithm'] == 'momp_v9'))
    EN = X.rows('exp10_engine.csv')
    big = max(r['n'] for r in EN)
    eog = next(r for r in EN if r['dataset'] == 'EOG50' and r['mode'] == 'top1' and r['n'] == big)
    mit = next(r for r in EN if r['dataset'] == 'MITDB100' and r['mode'] == 'top1' and r['n'] == big)
    b = [D.body('Trước khi đi vào chi tiết, các kết quả chính của chương được tóm tắt như sau (mỗi ý được chứng minh ở mục '
                'ghi trong ngoặc). Các kết luận về tốc độ dựa trên số đo CPU ở các mức n lớn; số liệu GPU chỉ để tham '
                'khảo (mục 5.1.4).')]
    b.append(D.bullet(('MOMP và mọi thuật toán so sánh đều chính xác: ' if ok == runs else 'Về tính chính xác: ') +
                      f'{X.integer(ok)}/{X.integer(runs)} lần chạy thuộc {X.integer(cfg)} cấu hình trả về đúng cặp motif của '
                      f'Baseline vét cạn MASS v1 hoặc một cặp đồng hạng với nó (MATCH hoặc TIE); {X.integer(cfg_diag)} cấu hình '
                      'n = 2^{20} đối chiếu với vét cạn GPU theo đường chéo (mục 5.2).'))
    b.append(D.bullet(f'Trên random walk, ở n = {X.pow2(top["n"])} lớn nhất đã đo thật, MOMP nhanh hơn STOMP '
                      f'{X.times(top["speedup_vs_stomp"])}{" (*)" if top.get("stomp_extrapolated") == 1 else ""}, STAMP '
                      f'{X.times(top["speedup_vs_stamp"])}{" (*)" if top.get("stamp_extrapolated") == 1 else ""} và MPX '
                      f'{X.times(top["speedup_vs_mpx"])}{" (*)" if top.get("mpx_extrapolated") == 1 else ""} (mục 5.3).'))
    if e17:
        # Nếu điểm STOMP lớn nhất lệch bậc n² (tăng hơn 6 lần khi n gấp đôi), báo speedup so với STOMP ở cỡ liền trước.
        st = sorted([r for r in E2 if r['algorithm'] == 'stomp' and r['extrapolated'] != 1], key=lambda r: r['n'])
        odd = len(st) >= 2 and st[-1]['median_s'] / st[-2]['median_s'] > 6
        if odd:
            e16 = pick(E2, 'momp_v9', n=st[-2]['n'])
            b.append(D.bullet(f'Trên ví dụ xuyên suốt EOG50, MOMP nhanh hơn MPX {X.times(e17["speedup_vs_mpx"])} ở n = '
                              f'{X.pow2(e17["n"])} và nhanh hơn STOMP {X.times(e16["speedup_vs_stomp"])} ở n = '
                              f'{X.pow2(e16["n"])}; điểm đo STOMP ở n = {X.pow2(st[-1]["n"])} lệch bậc n² nên không dùng '
                              'để so sánh (mục 5.3).'))
        else:
            b.append(D.bullet(f'Trên ví dụ xuyên suốt EOG50 ở n = {X.pow2(e17["n"])}, MOMP nhanh hơn STOMP '
                              f'{X.times(e17["speedup_vs_stomp"])} và MPX {X.times(e17["speedup_vs_mpx"])} (mục 5.3).'))
    b.append(D.bullet(f'Trên {X.integer(G["datasets"])} bộ dữ liệu thực tế ★, trung bình nhân speedup của MOMP là '
                      f'{X.times(G["geomean_speedup_vs_mpx"])} so với MPX, {X.times(G["geomean_speedup_vs_stomp"])} so với STOMP '
                      f'và {X.times(G["geomean_speedup_vs_stamp"])} so với STAMP; mức lợi ích phụ thuộc mạnh vào độ nổi bật '
                      'của motif (mục 5.8).'))
    b.append(D.bullet(f'Ở chế độ streaming, bộ máy gia tăng xử lý mỗi mẫu mới trong {ms(eog["per_sample_median_ms"])} ms '
                      f'(trung vị) khi đã nhận {X.integer(big)} mẫu EOG50 và {ms(mit["per_sample_median_ms"])} ms với MIT-BIH '
                      f'100, so với khoảng thời gian giữa hai mẫu là {ms(eog["budget_ms"], 1)} ms và {ms(mit["budget_ms"], 2)} ms '
                      '(mục 5.9).'))
    return b


# =====================================================================
def dataset_rationale(c):
    """Trả lời câu hỏi "Tại sao chọn bộ dữ liệu này?" cho ví dụ xuyên suốt EOG50."""
    M = {r['dataset']: r for r in X.rows('exp7_mp_stats.csv')}
    ks = sorted(M, key=lambda k: M[k]['contrast_median_over_bsf'])
    rank = ks.index('EOG50') + 1 if 'EOG50' in M else None
    E = {r['key']: r['value'] for r in X.rows('ex_canonical.csv')}
    b = [D.body(f'{c.H("thumbs")} cho thấy đoạn 2^{{16}} mẫu đầu của từng bộ ★ cùng cặp motif vét cạn của nó. Các bộ rất '
                'khác nhau về hình thái: có bộ gần tuần hoàn (ECG, hô hấp), có bộ gồm các đoạn phẳng xen hoạt động đột ngột '
                '(Penguin, Electricity), có bộ biến thiên chậm không đều (EOG50, Wind Turbine).')]
    b += c.figure('thumbs', 'ch5_star_thumbs.png',
                  'Đoạn 2^{16} mẫu đầu của 11 bộ dữ liệu ★ và cặp motif vét cạn (m = 512).')
    b.append(D.body('Tại sao chọn EOG50 làm ví dụ xuyên suốt? Nhóm dựa trên năm tiêu chí, mỗi tiêu chí kiểm chứng được:'))
    b.append(D.numbered('(1)', 'Đối chiếu được với bài báo: EOG50 nằm trong bộ dữ liệu thực nghiệm đi kèm bài báo MOMP [25], '
                               'và mục V của bài báo dùng chính tín hiệu điện nhãn đồ 50 Hz làm ví dụ.'))
    b.append(D.numbered('(2)', 'Có nghĩa vật lý rõ ràng: tín hiệu thật, có tần số lấy mẫu biết trước nên mọi vị trí đổi được '
                               f'sang giây; m = {X.integer(E["m"])} ứng với {X.num(E["len_s"], 2)} giây, đủ cho một chuỗi cử động mắt.'))
    b.append(D.numbered('(3)', 'Đủ dài: tệp có 180.000 mẫu, đủ cho mọi cỡ n từ 2^{14} tới 2^{17} mà không phải ghép hay lặp dữ liệu.'))
    if rank:
        b.append(D.numbered('(4)', f'Độ khó trung bình: theo tỷ số tương phản median(MP)/bsf của mục 5.8, EOG50 đứng thứ '
                                   f'{rank}/{len(ks)} trong các bộ ★ (xếp từ thấp tới cao), tức không phải trường hợp thuận lợi '
                                   'nhất cho MOMP mà cũng không phải trường hợp xấu nhất; kết luận rút ra trên EOG50 vì vậy '
                                   'không bị thiên lệch về phía có lợi.'))
    b.append(D.numbered('(5)', 'Không tuần hoàn chặt: khác ECG, motif của EOG không lặp lại ở mỗi chu kỳ, nên cặp motif không '
                               'phải hai nhịp liền kề tầm thường mà là hai đoạn cách xa nhau (mục 4.2.1).'))
    b.append(D.body('Các tiêu chí này cũng là cách chọn dữ liệu cho những trường hợp tương tự: muốn đánh giá một thuật toán '
                    'motif trên một miền mới, nên chọn một bộ có nguồn công khai, có tần số lấy mẫu, đủ dài cho dải n cần '
                    'đo, và nằm ở giữa phân bố độ khó (đo bằng tỷ số tương phản của MP); khi chỉ chọn bộ thuận lợi, speedup '
                    'đo được sẽ không đại diện.'))
    return b


# =====================================================================
def metrics_extra(c):
    b = [D.body('**Khớp motif chính xác** (Exact Motif Match): mỗi lần chạy được so với đáp án của cùng cấu hình (dữ liệu, '
                'n, m) – Baseline vét cạn dùng MASS v1 (mục 4.3.4) – và xếp vào đúng một trong ba loại: MATCH khi cặp {i, j} '
                'trả về trùng cặp của Baseline; TIE khi cặp khác nhưng nằm trong danh sách cặp đồng hạng mà Baseline liệt kê '
                '(khoảng cách trực tiếp chênh không quá 10⁻⁹·max(1, d*)); MISMATCH trong mọi trường hợp còn lại. Một thuật '
                'toán chính xác chỉ được có MATCH hoặc TIE. Tiêu chí này so sánh vị trí, không so sánh sai số khoảng cách: '
                'sai số khoảng cách chỉ là phép kiểm tra số học của MASS (mục 4.3.1).'),
         D.body('**Speedup** của thuật toán A so với thuật toán tham chiếu R trên cùng cấu hình là tỷ số trung vị thời gian '
                'S_{R}(A) = t_{R}/t_{A}; S > 1 nghĩa là A nhanh hơn. Chương này báo cáo speedup so với hai tham chiếu: '
                'Baseline (đáp án vét cạn) và MPX (thuật toán Matrix Profile nhanh nhất trong các thuật toán so sánh), đều '
                'trên CPU; speedup so với bản GPU của chúng chỉ để tham khảo. Khi gộp nhiều cấu hình, nhóm dùng trung bình '
                'nhân GM của các speedup.'),
         D.body('**Phạm vi kết luận.** Mọi kết luận về tốc độ trong chương dựa trên số đo trên CPU (MATLAB, 4 luồng). Đây '
                'cũng là điều kiện của bài báo gốc: MOMP và SCAMP (bản MATLAB, chạy theo lô) được đo trên một máy CPU Intel '
                'Core i7-7700, 64 GB RAM mà tác giả cố ý chọn cấu hình không mạnh [9]. Các bản GPU (mục 4.4.8) chỉ dùng cho '
                'hai việc: làm đáp án Baseline ở n lớn (TN1) và cho số liệu tham khảo về khả năng tăng tốc; mọi bảng, câu có '
                'số GPU đều được ghi là tham khảo và không dùng để kết luận về MOMP. Ngoài ra, kết luận về tốc độ dựa trên '
                'các mức n lớn nhất đã đo của mỗi nhóm dữ liệu (random walk: 2^{17} – 2^{19}; EOG50: 2^{17}; dữ liệu thực tế: '
                '2^{16}). Ở n nhỏ, mỗi lần chạy chỉ mất từ dưới một giây đến vài giây, chi phí cố định (khởi tạo, KTIP, các '
                'mức thô) chiếm tỷ trọng lớn, và chính bài báo cũng nêu rằng khi n nhỏ thuật toán MP nền đã đủ nhanh nên '
                'không còn nhiều chỗ để tăng tốc [9]; số đo ở n nhỏ vì vậy chỉ mang tính tương đối, dùng để thấy xu hướng.'),
         D.body('**Tương quan hạng Spearman** ρ được dùng ở mục 5.8 để đo mức liên hệ đơn điệu giữa một đặc trưng của dữ '
                'liệu và tỷ lệ cắt tỉa; ρ là hệ số tương quan Pearson của hai dãy hạng (giá trị bằng nhau nhận hạng trung '
                'bình), với rg(x) là hạng của x:'),
         D.equation(r'\rho = \frac{\text{cov}(u, v)}{\sigma_{u}\sigma_{v}}, \quad u_{k} = rg(x_{k}), \quad v_{k} = rg(y_{k})'),
         D.body('**Mô hình ngoại suy** thời gian chạy có dạng t(n) = c·f(n), với f(n) = n² cho STOMP và MPX, f(n) = n²·log₂n '
                'cho STAMP. Hệ số c được ước lượng bằng bình phương tối thiểu trên thang logarit từ K điểm đo thật (n_{k}, t_{k}):'),
         D.equation(r'c = \exp\left(\frac{1}{K}\sum_{k=1}^{K} \left(\ln t_{k} - \ln f(n_{k})\right)\right)')]
    return b


# =====================================================================
ORDER = ['momp_v9', 'momp_v9_gpu', 'momp_score', 'momp_v2', 'momp_v3', 'momp_v4', 'momp_v5', 'momp_v6', 'mpx_full',
         'mpx_gpu_full', 'stomp', 'stamp', 'mass_v2', 'mass_v3', 'mass_v4', 'baseline_mass_v1', 'diag_gpu']
REFN = {'baseline_mass_v1_gpu': 'Baseline GPU', 'baseline_mass_v1': 'Baseline CPU', 'diag_gpu': 'vét cạn GPU (đường chéo)'}


def cfgkey(r):
    return (r['experiment'], r['dataset'], str(r['seed']), str(r['param']), r['n'], r['m'])


def sec52(c):
    A = X.rows('v3_accuracy.csv')
    K = X.rows('v3_baseline_check.csv')
    BF = X.rows('bf_reference.csv')
    R = X.rows('run_details.csv')
    ref_rows = [r for r in A if r['algorithm'] == r['reference']]
    n_cfg = len({cfgkey(r) for r in ref_rows})
    n_bgpu = len({cfgkey(r) for r in ref_rows if r['reference'] == 'baseline_mass_v1_gpu'})
    n_diag = len({cfgkey(r) for r in ref_rows if r['reference'] == 'diag_gpu'})
    nmax_b = max((r['n'] for r in A if r['algorithm'] == 'baseline_mass_v1_gpu'), default=NAN)
    tb19 = next((r['median_s'] for r in X.rows('v3_time.csv') if r['experiment'] == 'exp2'
                 and r['algorithm'] == 'baseline_mass_v1_gpu' and r['n'] == nmax_b), NAN)
    g20 = (2 ** 20 / nmax_b) ** 2 * 20 / math.log2(nmax_b)          # tỷ lệ n² log n giữa 2^20 và n lớn nhất đã đo
    b = [D.heading2('5.2. Thực nghiệm 1: Tính chính xác của kết quả.'),
         D.body('Câu hỏi Q1 là mọi thuật toán có trả về đúng cặp motif hay không. Đáp án của mỗi cấu hình là Baseline vét cạn '
                f'dùng MASS v1 (mục 4.3.4), chạy trên GPU ở {X.integer(n_bgpu)}/{X.integer(n_cfg)} cấu hình của Chương 5 (mọi n '
                f'tới {X.pow2(nmax_b)}). Ở n = 2^{{20}}, Baseline GPU ước tính cần khoảng {X.num(g20 * tb19 / 3600, 1)} giờ (*) '
                f'(gấp {X.num(g20, 1)} lần {X.integer(tb19)} giây đo ở n = {X.pow2(nmax_b)}, theo bậc n² log n) nên đáp án là vét cạn GPU theo đường chéo '
                f'(diag_gpu, mục 4.4.8) – {X.integer(n_diag)} cấu hình. Mỗi lần chạy được phân loại MATCH, TIE hoặc MISMATCH '
                'theo định nghĩa ở mục 5.1.4.')]

    # ---- (a) Bản thân Baseline có đúng không: so với vét cạn theo định nghĩa ----
    groups = {}
    for r in K:
        g = groups.setdefault(r['algorithm'], [0, 0, 0, 0])
        g[0] += 1
        g[1 + ['MATCH', 'TIE', 'MISMATCH'].index(r['status'])] += 1
    b.append(D.body('Trước hết cần chắc chắn chính Baseline đúng. Nhóm đối chiếu Baseline với một cách tính hoàn toàn độc lập: '
                    'hàm brute_force_motif tính mọi khoảng cách theo đúng định nghĩa bằng phép nhân ma trận khối (không dùng '
                    f'FFT), chạy một lần cho {X.integer(len(BF))} cấu hình n ≤ 2^{{17}} (script bf_reference.m). '
                    f'{c.B("bfcheck")} ghi số cấu hình mà cặp của Baseline trùng cặp vét cạn theo định nghĩa.'))
    rows = []
    for a in ['baseline_mass_v1_gpu', 'baseline_mass_v1']:
        g = groups.get(a)
        if g:
            rows.append([REFN[a], X.integer(g[0]), X.integer(g[1]), X.integer(g[2]), X.integer(g[3])])
    b += c.table('bfcheck', 'Baseline MASS v1 so với vét cạn theo định nghĩa (brute_force_motif) trên các cấu hình n ≤ 2^{17}: '
                 'số cấu hình theo từng loại kết quả.',
                 ['Bản Baseline', 'Số cấu hình', 'MATCH', 'TIE', 'MISMATCH'], rows, [2600, 1500, 1500, 1500, 1500])
    allok = all(g[3] == 0 for g in groups.values()) and groups
    b.append(D.body(('Cả hai bản Baseline không có cấu hình MISMATCH nào: ' if allok else
                     'Có cấu hình Baseline lệch vét cạn theo định nghĩa: ') +
                    'cặp mà Baseline chọn trùng cặp vét cạn, hoặc là một cặp đồng hạng với nó. Hai đường tính khác hẳn nhau '
                    '(FFT với kiểm chứng trực tiếp, so với nhân ma trận), nên kết quả trùng nhau là bằng chứng mạnh rằng Baseline '
                    'dùng làm đáp án được. Bản GPU và bản CPU của Baseline cũng cho cùng cặp ở mọi cấu hình đo cả hai '
                    '(các dòng Baseline CPU ở ' + c.B("exp1") + ').'))

    # ---- (b) Bảng chính: mọi thuật toán so với Baseline ----
    per = {}
    for r in A:
        if r['algorithm'] == r['reference'] or r['algorithm'] == 'baseline_mass_v1_gpu':
            continue
        p = per.setdefault(r['algorithm'], {'cfg': set(), 'runs': 0, 'm': 0, 't': 0, 'x': 0, 'exps': set(), 'refs': set()})
        p['cfg'].add(cfgkey(r)); p['runs'] += r['runs']; p['m'] += r['match']; p['t'] += r['tie']; p['x'] += r['mismatch']
        p['exps'].add(r['experiment']); p['refs'].add(r['reference'])
    b.append(D.body(f'{c.B("exp1")} là kết quả chính của Q1: mỗi dòng là một thuật toán (hoặc phiên bản), gộp mọi lần chạy '
                    'của nó trong tất cả thực nghiệm; ba cột MATCH, TIE, MISMATCH đếm số lần chạy theo từng loại, cột cuối là '
                    'tỷ lệ lần chạy cho kết quả chính xác (MATCH + TIE). Cột "Thực nghiệm" cho biết thuật toán xuất hiện ở '
                    'những thực nghiệm nào.'))
    rows = []
    tot = [0, 0, 0, 0, set()]
    for a in ORDER + sorted(set(per) - set(ORDER)):
        p = per.get(a)
        if not p:
            continue
        ok = p['m'] + p['t']
        rows.append([ALG.get(a, a), X.integer(len(p['cfg'])), X.integer(p['runs']), X.integer(p['m']), X.integer(p['t']),
                     X.integer(p['x']), X.pct(ok / p['runs'], 1) if p['runs'] else '–',
                     ', '.join(EXPS.get(e, e) for e in sorted(p['exps'], key=lambda e: list(EXPS).index(e) if e in EXPS else 99))])
        tot[0] += p['runs']; tot[1] += p['m']; tot[2] += p['t']; tot[3] += p['x']; tot[4] |= p['cfg']
    rows.append(['Tổng', X.integer(len(tot[4])), X.integer(tot[0]), X.integer(tot[1]), X.integer(tot[2]), X.integer(tot[3]),
                 X.pct((tot[1] + tot[2]) / tot[0], 1) if tot[0] else '–', ''])
    b += c.table('exp1', 'Khớp motif chính xác so với Baseline của mọi lần chạy, theo thuật toán (MATCH: cùng cặp {i, j}; '
                 'TIE: cặp đồng hạng do Baseline liệt kê; MISMATCH: sai).',
                 ['Thuật toán', 'Số cấu hình', 'Số lần chạy', 'MATCH', 'TIE', 'MISMATCH', 'Chính xác', 'Thực nghiệm'],
                 rows, [1700, 900, 900, 900, 700, 1000, 1000, 1900], sz=17)
    bad = [r for r in A if r['mismatch'] > 0 and r['algorithm'] != r['reference']]
    ties = [r for r in A if r['tie'] > 0]
    txt = (f'Trên {X.integer(tot[0])} lần chạy thuộc {X.integer(len(tot[4]))} cấu hình, {X.integer(tot[1])} lần trả về đúng '
           f'cặp của Baseline và {X.integer(tot[2])} lần trả về một cặp đồng hạng; ')
    if not bad:
        txt += 'không có lần chạy MISMATCH nào. '
    else:
        txt += (f'{X.integer(tot[3])} lần MISMATCH, thuộc: ' + '; '.join(sorted({
            f'{ALG.get(r["algorithm"], r["algorithm"])} – {r["dataset"]}, n = {X.integer(r["n"])}, m = {X.integer(r["m"])}'
            for r in bad})) + '. ')
    if ties:
        tie_cfg = sorted({(r['dataset'], r['n'], r['m']) for r in ties})
        txt += ('Các lần TIE thuộc ' + ', '.join(f'{d} (n = {X.integer(n)}, m = {X.integer(m)})' for d, n, m in tie_cfg) +
                ': dữ liệu ở đó có nhiều cặp cùng khoảng cách tối thiểu tới 10⁻⁹, nên thuật toán trả về cặp khác Baseline '
                'vẫn là một đáp án đúng. ')
    momp_bad = [r for r in bad if str(r['algorithm']).startswith('momp')]
    if not momp_bad:
        txt += ('Câu trả lời cho Q1: MOMP – cả bản CPU và bản GPU, cùng mọi phiên bản của tác giả – là thuật toán chính xác '
                'trên mọi cấu hình đã đo, đúng như tính chất đã nêu ở mục 3.4.5; mọi so sánh thời gian ở các mục sau là so '
                'sánh giữa các thuật toán cho cùng một kết quả. ')
    else:
        txt += 'Có lần chạy MOMP lệch Baseline, nên câu trả lời cho Q1 chỉ đúng trên các cấu hình còn lại. '
    gpu_pairs = [r for r in A if r['algorithm'] in ('momp_v9_gpu', 'mpx_gpu_full')]
    if gpu_pairs and all(r['mismatch'] == 0 for r in gpu_pairs):
        txt += ('Các bản GPU (MOMP v9 GPU, MPX GPU) không có lần MISMATCH nào, tức chuyển bước MPX sang GPU không làm đổi '
                'kết quả. ')
    b.append(D.body(txt))
    # Khoảng cách giữa cặp tốt nhất và cặp tốt thứ hai theo Baseline: căn cứ cho nhận định ở mục 4.3.1.
    gaps = []
    for r in R:
        if r['algorithm'] == 'baseline_mass_v1_gpu' and r['run'] == 1 and r['tie_count'] == 1:
            best = next((x['ref_dist'] for x in A if x['algorithm'] == 'baseline_mass_v1_gpu' and x['dataset'] == r['dataset']
                         and x['n'] == r['n'] and x['m'] == r['m'] and str(x['param']) == str(r['param'])), None)
            if best is not None and r['second_dist'] == r['second_dist']:
                gaps.append(r['second_dist'] - best)
    if gaps:
        b.append(D.body(f'Ở các cấu hình không có cặp đồng hạng, khoảng cách giữa cặp tốt nhất và cặp tốt thứ hai (theo MASS) '
                        f'nhỏ nhất là {X.sci(min(gaps))} và trung vị là {X.sci(sorted(gaps)[len(gaps) // 2])}, lớn hơn nhiều bậc '
                        'so với sai số số học của MASS v1 ở mục 4.3.1; sai số làm tròn vì vậy không thể đổi thứ tự hai cặp, và '
                        'bước tính lại trực tiếp của Baseline (mục 4.3.4) là lớp bảo đảm thứ hai.'))
    return b


# =====================================================================
def eog50_scaling(c):
    """Bổ sung cho TN2/TN3: cùng phép đo trên ví dụ xuyên suốt EOG50."""
    S2 = X.rows('summary_exp2e_n.csv')
    S3 = X.rows('summary_exp3e_m.csv')
    b = [D.body('Để kết luận theo n và theo m không chỉ dựa trên random walk, nhóm lặp lại hai thực nghiệm trên ví dụ xuyên '
                f'suốt EOG50 (script exp_eog50.m). {c.H("eogscale")} và {c.B("eogscale")} tóm tắt kết quả.')]
    b += c.figure('eogscale', 'ch5_eog50_scaling.png',
                  'Ví dụ xuyên suốt EOG50: (a) thời gian theo n với m = 512 (đường chấm: ngoại suy); (b) thời gian theo m với '
                  'n = 2^{16}.')
    rows = []
    for n in sorted({r['n'] for r in S2}):
        mo = pick(S2, 'momp_v9', n=n)
        row = [X.pow2(n)]
        for a in ['momp_v9', 'mpx_full', 'stomp', 'stamp']:
            r = pick(S2, a, n=n)
            if r is None:
                row.append('–')
            elif r['extrapolated'] == 1:
                row.append(X.sec(r['median_s']) + ' (*)')
            else:
                row.append(X.sec(r['median_s']))
        for a in ['mpx', 'stomp', 'stamp']:
            v = mo.get(f'speedup_vs_{a}') if mo else None
            row.append('–' if v is None or X.isnan(v) else X.times(v) + (' (*)' if mo.get(f'{a}_extrapolated') == 1 else ''))
        row.append(X.pct(mo['prune_rate'], 1) if mo else '–')
        rows.append(row)
    b += c.table('eogscale', 'Thời gian (giây, trung vị), speedup và tỷ lệ cắt tỉa của MOMP theo n trên EOG50 (m = 512).',
                 ['n', 'MOMP', 'MPX', 'STOMP', 'STAMP', 'S_{MPX}', 'S_{STOMP}', 'S_{STAMP}', 'p'], rows,
                 [700, 950, 950, 1000, 1050, 950, 1000, 1050, 950], sz=18)
    mo = sorted([r for r in S2 if r['algorithm'] == 'momp_v9'], key=lambda r: r['n'])
    smpx = [(r['n'], r['speedup_vs_mpx']) for r in mo if not X.isnan(r['speedup_vs_mpx'])]
    txt = ('Trên EOG50, speedup của MOMP so với MPX – mốc ổn định nhất vì MPX có thời gian tăng đúng bậc n² – lần lượt là '
           + '; '.join(f'{X.times(v)} (n = {X.pow2(n)})' for n, v in smpx) + '. ')
    # Tỷ số thời gian khi n tăng gấp đôi, để phát hiện điểm đo lệch bậc n².
    growth = {}
    for a in ['momp_v9', 'mpx_full', 'stomp']:
        pts = sorted([r for r in S2 if r['algorithm'] == a and r['extrapolated'] != 1], key=lambda r: r['n'])
        if len(pts) >= 2:
            growth[a] = (pts[-2]['n'], pts[-1]['n'], pts[-1]['median_s'] / pts[-2]['median_s'])
    if 'stomp' in growth and growth['stomp'][2] > 6:
        n0, n1, gs = growth['stomp']
        others = '; '.join(f'{ALG[a]} {X.num(growth[a][2], 1)} lần' for a in ['mpx_full', 'momp_v9'] if a in growth)
        sst = next((r['speedup_vs_stomp'] for r in mo if r['n'] == n1), NAN)
        txt += (f'Riêng STOMP, thời gian tăng {X.num(gs, 1)} lần khi n tăng từ {X.pow2(n0)} lên {X.pow2(n1)}, trong khi '
                f'các thuật toán khác chỉ tăng khoảng bốn lần ({others}); ba lần đo STOMP ở {X.pow2(n1)} cho kết quả sát '
                'nhau nên đây không phải nhiễu đo. Nhóm chưa xác định nguyên nhân của điểm đo này, vì vậy speedup '
                f'{X.times(sst)} so với STOMP ở n = {X.pow2(n1)} không được dùng để kết luận xu hướng; so sánh theo n dựa '
                'trên MPX như trên. ')
    m3 = sorted([r for r in S3 if r['algorithm'] == 'momp_v9'], key=lambda r: r['m'])
    if m3:
        lo = min(m3, key=lambda r: r['speedup_vs_mpx'])
        hi = max(m3, key=lambda r: r['speedup_vs_mpx'])
        slow = [r['m'] for r in m3 if r['speedup_vs_mpx'] < 1]
        txt += ('Theo m, ' + (f'MOMP chậm hơn MPX khi m ∈ {{{"; ".join(X.integer(m) for m in slow)}}}; ' if slow else
                              'MOMP nhanh hơn MPX ở mọi m đã đo; ') +
                f'speedup so với MPX lớn nhất ở m = {X.integer(hi["m"])} ({X.times(hi["speedup_vs_mpx"])}) và nhỏ nhất ở '
                f'm = {X.integer(lo["m"])} ({X.times(lo["speedup_vs_mpx"])}). Speedup đi cùng tỷ lệ cắt tỉa: '
                + '; '.join(f'm = {X.integer(r["m"])}: p = {X.pct(r["prune_rate"], 1)}' for r in m3) + '. ')
        if lo['m'] == m3[0]['m']:
            txt += ('Điểm thấp ở m nhỏ khớp với cơ chế đã phân tích ở mục 4.4.2: m nhỏ làm đoạn con ở mức thô quá ngắn, '
                    'KTIP lớn so với MP và cận dưới kém chặt, nên ít vị trí bị cắt.')
    b.append(D.body(txt))
    b += repeat_note()
    return b


def repeat_note():
    """Cùng cấu hình EOG50 (n = 2^16, m = 512) đo ở nhiều thực nghiệm: nêu độ dao động giữa các lần đo."""
    n0, m0 = 2 ** 16, 512
    src = []                                   # (tên, {thuật toán: trung vị giây}, ngày đo)
    def day(raw, cond):
        ts = sorted(r['timestamp'] for r in X.rows(raw) if cond(r) and isinstance(r.get('timestamp'), str))
        return ts[0][:10] if ts else ''
    for name, f, raw, cond in [
            ('TN7', 'summary_exp7_real.csv', 'exp7_real.csv', lambda r: r['dataset'] == 'EOG50'),
            ('EOG50 theo n', 'summary_exp2e_n.csv', 'exp2e_n.csv', lambda r: True),
            ('EOG50 theo m', 'summary_exp3e_m.csv', 'exp3e_m.csv', lambda r: True)]:
        rows = [r for r in X.rows(f) if cond(r) and r['n'] == n0 and r['m'] == m0 and r['extrapolated'] == 0]
        med = {r['algorithm']: r['median_s'] for r in rows}
        if med:
            src.append((name, med, day(raw, lambda r: cond(r) and r['n'] == n0 and r['m'] == m0)))
    R = [r for r in X.rows('exp10_recompute.csv') if r['dataset'] == 'EOG50' and r['n'] == n0 and r['m'] == m0]
    if R:
        med = {}
        for a in {r['algorithm'] for r in R}:
            t = sorted(r['time_s'] for r in R if r['algorithm'] == a)
            med[a] = t[len(t) // 2]
        src.append(('TN8', med, day('exp10_recompute.csv', lambda r: r['dataset'] == 'EOG50' and r['n'] == n0)))
    if len(src) < 2:
        return []
    def rng(a):
        v = [m[a] for _, m, _ in src if a in m]
        return (min(v), max(v)) if v else None
    smpx = [m['mpx_full'] / m['momp_v9'] for _, m, _ in src if 'mpx_full' in m and 'momp_v9' in m]
    days = [f'{d[8:10]}/{d[5:7]}/{d[:4]}' for d in sorted({d for _, _, d in src if d})]   # dd/mm/yyyy
    parts = [f'{ALG[a]} {X.num(rng(a)[0], 2)} – {X.num(rng(a)[1], 2)} s' for a in ['momp_v9', 'mpx_full', 'stomp'] if rng(a)]
    spread = max(rng(a)[1] / rng(a)[0] - 1 for a in ['momp_v9', 'mpx_full', 'stomp'] if rng(a))
    head = (f'Cùng cấu hình EOG50 với n = {X.pow2(n0)}, m = {X.integer(m0)} xuất hiện trong {len(src)} thực nghiệm ('
            + ', '.join(n for n, _, _ in src) + '), đo vào ' + (' và '.join(days) if days else 'các thời điểm khác nhau')
            + ' trên cùng máy. ')
    if spread < 0.10:
        return [D.body(head + f'Thời gian tuyệt đối giữa các lần đo chênh nhau không quá {X.pct(spread, 0)}: ' + '; '.join(parts) +
                       f'; tỷ số t_{{MPX}}/t_{{MOMP}} nằm trong khoảng {X.num(min(smpx), 2)} – {X.num(max(smpx), 2)}. Số liệu '
                       'của các thực nghiệm khác nhau vì vậy nhất quán; dù vậy mỗi mục vẫn chỉ so sánh các thuật toán trong '
                       'cùng một thực nghiệm (cùng phiên đo).')]
    return [D.body(head + 'Thời gian tuyệt đối dao động đáng kể giữa các lần đo: ' + '; '.join(parts) +
                   f'; trong khi tỷ số t_{{MPX}}/t_{{MOMP}} chỉ nằm trong khoảng {X.num(min(smpx), 2)} – {X.num(max(smpx), 2)}. '
                   'Vì vậy mỗi mục chỉ so sánh các thuật toán trong cùng một thực nghiệm (cùng phiên đo), không ghép số liệu '
                   'của các thực nghiệm khác nhau; con số ở các mục có thể lệch nhau vì lý do này.')]


# =====================================================================
def sec_tn8(c, number='5.9'):
    EN = X.rows('exp10_engine.csv')
    R = X.rows('exp10_recompute.csv')
    U = X.rows('exp10_ui.csv')
    P = X.rows('exp10_profile_check.csv')
    marks = sorted({r['n'] for r in EN})
    b = [D.heading2(f'{number}. Thực nghiệm 8: Streaming – tính lại cả tiền tố so với cập nhật gia tăng.'),
         D.body('Thực nghiệm này trả lời Q8: bộ máy gia tăng của mục 4.7.4 có đủ nhanh để theo kịp dữ liệu thời gian thực '
                'không, và hơn cách tính lại cả tiền tố bao nhiêu. Dữ liệu là EOG50 (50 Hz, mỗi mẫu cách nhau 20 ms) và ECG '
                'MIT-BIH 100 (360 Hz, mỗi mẫu cách nhau khoảng 2,78 ms), m = 512, phát lần lượt từng mẫu của đoạn đầu '
                f'{X.pow2(max(marks))} mẫu (script exp10_streaming.m). Ở lần chạy trong đợt đo chính, mọi phép đo của TN8 '
                '(cả bộ máy gia tăng lẫn các lượt tính lại) chậm hơn cùng cấu hình ở các thực nghiệm khác khoảng hai lần, '
                'nên nhóm chạy lại riêng TN8 sau đó trên cùng máy, cùng script; số liệu dưới đây là của lần chạy lại, và '
                'thời gian tính lại của nó khớp với TN7 (đối chiếu ở đoạn phân tích ngay sau bảng chi phí mỗi mẫu). Có ba phép đo:')]
    b.append(D.bullet('Bộ máy gia tăng: đo bằng tic/toc thời gian xử lý từng mẫu; tại mỗi mốc n ∈ {' +
                      '; '.join(X.integer(n) for n in marks) + '} báo trung vị, phân vị 95 và lớn nhất của 256 mẫu cuối, và so '
                      'motif hiện tại với đáp án vét cạn của tiền tố.'))
    b.append(D.bullet('Tính lại cả tiền tố: thời gian một lượt tính lại cả tiền tố tại cùng các mốc n bằng MOMP, MPX và STOMP (quy tắc '
                      '3/5 lần) – đây là độ trễ tối thiểu của một kết quả ở chế độ worker, chưa kể khởi động tiến trình và ghi file.'))
    b.append(D.bullet('Chạy thật giao diện ở hai chế độ trên cùng một chuỗi nhỏ, đo thời điểm có kết quả đầu tiên và độ trễ '
                      'từ lúc tiền tố đến tới lúc có kết quả của tiền tố đó.'))
    b.append(D.body(f'{c.B("tn8")} so sánh chi phí cho mỗi mẫu mới.'))
    rows = []
    for ds in ['EOG50', 'MITDB100']:
        for n in marks:
            e = next((r for r in EN if r['dataset'] == ds and r['mode'] == 'top1' and r['n'] == n), None)
            p = next((r for r in EN if r['dataset'] == ds and r['mode'] == 'profile' and r['n'] == n), None)
            row = [ds, X.integer(n), ms(e['per_sample_median_ms']) if e else '–', ms(e['per_sample_p95_ms']) if e else '–',
                   ms(p['per_sample_median_ms']) if p else '–']
            for a in ['momp_v9', 'mpx_full', 'stomp']:
                t = [r['time_s'] for r in R if r['dataset'] == ds and r['n'] == n and r['algorithm'] == a]
                t.sort()
                row.append(X.num(1000 * t[len(t) // 2], 1) if t else 'lỗi')
            row.append(ms(e['budget_ms'], 2) if e else '–')
            rows.append(row)
    b += c.table('tn8', 'Chi phí cho mỗi mẫu mới (ms): bộ máy gia tăng (trung vị, p95; chỉ Top-1 và có duy trì MP) so với một '
                 'lượt tính lại cả tiền tố (trung vị), và khoảng thời gian giữa hai mẫu 1/fs.',
                 ['Dữ liệu', 'n', 'Gia tăng', 'p95', 'Gia tăng + MP', 'MOMP lại', 'MPX lại', 'STOMP lại', '1/fs'], rows,
                 [1100, 900, 900, 800, 1100, 1000, 950, 1000, 800], sz=17)
    fits = all(r['per_sample_p95_ms'] < r['budget_ms'] for r in EN if r['mode'] == 'top1')
    big = max(marks)
    eg = {ds: next(r for r in EN if r['dataset'] == ds and r['mode'] == 'top1' and r['n'] == big) for ds in ['EOG50', 'MITDB100']}
    rec = {}                                  # cách tính lại nhanh nhất ở mốc lớn nhất: (ms, tên thuật toán)
    for ds in ['EOG50', 'MITDB100']:
        best = (NAN, '')
        for a in ['momp_v9', 'mpx_full', 'stomp']:
            t = sorted(r['time_s'] for r in R if r['dataset'] == ds and r['n'] == big and r['algorithm'] == a)
            if t and not (1000 * t[len(t) // 2] >= best[0]):
                best = (1000 * t[len(t) // 2], ALG[a])
        rec[ds] = best
    nstar = {ds: big * eg[ds]['budget_ms'] / eg[ds]['per_sample_median_ms'] for ds in eg}
    nstar95 = {ds: big * eg[ds]['budget_ms'] / eg[ds]['per_sample_p95_ms'] for ds in eg}   # bảo thủ hơn: theo p95
    txt = ('Ở mọi mốc đã đo, phân vị 95 của chi phí gia tăng nhỏ hơn khoảng thời gian giữa hai mẫu, tức bộ máy theo kịp dữ '
           'liệu thời gian thực ở cả 50 Hz lẫn 360 Hz. ' if fits else
           'Có mốc mà phân vị 95 của chi phí gia tăng vượt khoảng thời gian giữa hai mẫu; ở đó bộ máy phải xử lý dồn nhiều '
           'mẫu trong một nhịp vẽ. ')
    mxs = []
    for ds, lab in [('EOG50', 'EOG50'), ('MITDB100', 'MIT-BIH 100')]:
        rr = [r for r in EN if r['dataset'] == ds and r['mode'] == 'top1']
        if rr:
            mx = max(rr, key=lambda r: r['per_sample_max_ms'])
            mxs.append((lab, mx['per_sample_max_ms'], mx['n'], mx['budget_ms']))
    if mxs:
        txt += ('Giá trị lớn nhất trong 256 mẫu cuối của các mốc (chế độ Top-1, cột per_sample_max_ms) là ' +
                '; '.join(f'{ms(v)} ms trên {lab} (n = {X.integer(nn)})' for lab, v, nn, _ in mxs) +
                (', đều nhỏ hơn 1/fs của bộ tương ứng. ' if all(v < bud for _, v, _, bud in mxs) else
                 '; có giá trị vượt 1/fs, tức thỉnh thoảng một mẫu phải chờ sang nhịp sau. '))
    txt += (f'Tại n = {X.integer(big)}, lượt tính lại cả tiền tố nhanh nhất trong ba thuật toán tốn '
            + '; '.join(f'{X.num(rec[ds][0], 0)} ms trên {lab} ({rec[ds][1]}), gấp '
                        f'{X.num(rec[ds][0] / eg[ds]["per_sample_median_ms"], 0)} lần chi phí gia tăng cho một mẫu'
                        for ds, lab in [('EOG50', 'EOG50'), ('MITDB100', 'MIT-BIH 100')]) + '. ' +
            tn7_crosscheck(eg, big) + 'Chi phí gia tăng '
            'tăng tuyến tính theo n (O(n) mỗi mẫu): nếu ngoại suy tuyến tính trung vị chi phí từ mốc lớn nhất, bộ máy theo kịp 360 Hz tới '
            f'khoảng n ≈ {X.integer(round(nstar["MITDB100"], -3))} mẫu (*) – tương ứng khoảng '
            f'{X.num(nstar["MITDB100"] / 360 / 60, 0)} phút tín hiệu ECG – và theo kịp 50 Hz tới khoảng '
            f'{X.integer(round(nstar["EOG50"], -3))} mẫu (*). Nếu đòi hỏi 95 % số mẫu được xử lý kịp (ngoại suy theo phân vị 95), '
            f'các mốc tương ứng nhỏ hơn: khoảng {X.integer(round(nstar95["MITDB100"], -3))} mẫu ở 360 Hz (khoảng '
            f'{X.num(nstar95["MITDB100"] / 360 / 60, 0)} phút ECG) và {X.integer(round(nstar95["EOG50"], -3))} mẫu ở 50 Hz (*). '
            'Vượt quá các mốc đó, chế độ cửa sổ trượt (đo ở cuối mục này) giữ chi phí mỗi mẫu cố định theo W.')
    b.append(D.body(txt))
    errs = [r['abs_err'] for r in EN]
    same = sum(1 for r in EN if r['same_pair'] == 1)
    drift = max(r['max_drift'] for r in EN)
    res = max(r['resyncs'] for r in EN)
    pe = max(r['max_abs_err_vs_mpx'] for r in P) if P else NAN
    b.append(D.body(f'Về độ chính xác, tại {len(EN)} điểm kiểm tra (hai bộ dữ liệu, hai chế độ, {len(marks)} mốc), sai lệch '
                    f'lớn nhất so với đáp án vét cạn của tiền tố là {X.sci(max(errs))} và {same}/{len(EN)} điểm cho đúng cùng '
                    f'cặp. Độ trôi lớn nhất của công thức truy hồi trước mỗi lần tính lại là {X.sci(drift)} (đơn vị tương quan, '
                    f'qua tối đa {X.integer(res)} lần tính lại), nhỏ hơn nhiều mức có thể đổi thứ tự hai cặp. Ở chế độ duy trì '
                    f'cả MP, sai lệch lớn nhất của MP gia tăng so với MP do MPX tính lại trên toàn chuỗi là {X.sci(pe)}.'))
    b.append(D.body(f'{c.H("tn8")} vẽ các số liệu trên cùng với phép đo trên giao diện.'))
    b += c.figure('tn8', 'ch5_streaming.png',
                  'Streaming: (a), (b) chi phí cho mỗi mẫu mới theo số mẫu đã nhận, gia tăng so với tính lại cả tiền tố, '
                  'đường đứt là 1/fs; (c) chạy thật giao diện ở hai chế độ.')
    w = next((r for r in U if r['mode'] == 'worker'), None)
    i = next((r for r in U if r['mode'] == 'incremental'), None)
    if w and i:
        b.append(D.body(f'Trên giao diện (EOG50, {X.integer(i["n"])} mẫu, m = {X.integer(i["m"])}, nhịp '
                        f'{X.num(i["interval_s"], 2)} s/mẫu), chế độ gia tăng có kết quả đầu tiên sau {X.num(i["first_result_s"], 2)} s, '
                        f'khi dữ liệu vừa đủ cho cặp đầu tiên ở giây {X.num(i["data_ready_s"], 2)}; độ trễ trung vị từ lúc tiền '
                        f'tố đến tới lúc có kết quả là {X.num(i["lag_median_s"], 3)} s. Bộ máy tính motif cho mọi tiền tố từ '
                        f'mẫu thứ {X.integer(i["first_pair_sample"])} trở đi '
                        f'({X.integer(i["n"] - i["first_pair_sample"] + 1)} tiền tố); vòng đo chỉ đọc kết quả qua giao diện '
                        f'sau mỗi lần vẽ lại nên ghi nhận {X.integer(i["published"])} trạng thái khác nhau – con số này phụ '
                        'thuộc tốc độ vẽ của giao diện chứ không phải số kết quả bộ máy tính được. Chế độ worker (STOMP) có '
                        f'kết quả đầu tiên sau {X.num(w["first_result_s"], 2)} s (dữ liệu đủ từ giây '
                        f'{X.num(w["data_ready_s"], 2)}), độ trễ trung vị {X.num(w["lag_median_s"], 2)} s, với '
                        f'{X.integer(w["published"])} lượt tính lại hoàn thành (mỗi lượt ghi một file kết quả; các mẫu đến '
                        'trong lúc đang tính chỉ được tính ở lượt sau). ' +
                        (f'Kết quả cuối của cả hai chế độ đều khớp đáp án vét cạn (sai lệch {X.sci(i["abs_err"])} và '
                         f'{X.sci(w["abs_err"])}). ' if max(i['abs_err'], w['abs_err']) < TOL else
                         f'Sai lệch kết quả cuối so với đáp án vét cạn là {X.sci(i["abs_err"])} (gia tăng) và '
                         f'{X.sci(w["abs_err"])} (worker). ') +
                        ('Câu trả lời cho Q8: bộ máy gia tăng chính xác như chế độ worker, nhưng loại bỏ được độ trễ khởi động và '
                         'độ trễ tính lại, nên kết quả theo sát dữ liệu.' if i['lag_median_s'] < w['lag_median_s'] else
                         'Câu trả lời cho Q8: trên chuỗi nhỏ này, độ trễ của hai chế độ chưa khác biệt rõ.')))
    import content_ch5_v3 as V3
    b += V3.window(c)
    return b


# =====================================================================
def reproducibility(c):
    """Mục 5.10.4: bảng tra nguồn gốc số liệu theo script."""
    rows = [
        ['run_v3.py, run_step_v3.m', 'Bộ điều phối: mỗi TN một phiên MATLAB, timeout, checkpoint, RAM',
         'steps_done.csv, run_status.csv, run_memory.csv', '5.1.5'],
        ['write_env.m', 'Cấu hình máy, GPU, phiên bản MATLAB, số luồng', 'env.txt', '4.1.1'],
        ['test_units.m, test_lbmp.m, test_lbmp_star.m, test_correctness.m', 'Kiểm thử đơn vị, cận dưới, tính đúng',
         'test_*.csv', '4.5'],
        ['test_incremental.m', 'Bộ kiểm thử của bộ máy streaming gia tăng', 'test_incremental.csv', '4.7.4'],
        ['ex_canonical.m', 'Số liệu ví dụ xuyên suốt EOG50', 'ex_canonical*.csv, logs/ex_canonical.mat', '4.2–4.4'],
        ['exp0_mass_versions.m', 'Bốn phiên bản MASS so với vét cạn', 'exp0_mass_versions.csv', '4.3.1'],
        ['exp9_stamp_variants.m', 'STAMP với bốn phiên bản MASS', 'exp9_stamp_variants.csv', '4.3.2'],
        ['exp8_momp_versions.m', 'Các phiên bản MOMP v2–v9', 'exp8_momp_versions.csv', '4.4.1'],
        ['illus_momp_trace.m', 'Ghi vết từng vòng của MOMP', 'illus_rounds.csv, logs/illus/', '4.6'],
        ['capture_ui.m', 'Ảnh màn hình MOMP Lab', 'ui_capture.csv, figures_v3/ui_*.png', '4.7'],
        ['bf_reference.m', 'Vét cạn theo định nghĩa mọi cấu hình n ≤ 2^{17} (kiểm tra Baseline)', 'bf_reference.csv', '5.2'],
        ['bench_config.m', 'Đo một cấu hình; Baseline, bản GPU: thiết bị, pha, VRAM, cặp đồng hạng',
         'run_details.csv, baseline_ties.csv (chỉ khi có cặp đồng hạng)', '5.2–5.8'],
        ['exp2_n.m, exp3_m.m, exp4_noise.m', 'TN2, TN3, TN4 trên dữ liệu tổng hợp', 'exp2_n.csv, exp3_m.csv, exp4_noise.csv',
         '5.3–5.5'],
        ['exp_eog50.m', 'Ví dụ xuyên suốt EOG50 theo n và m', 'exp2e_n.csv, exp3e_m.csv', '5.3–5.4'],
        ['exp6_anytime.m', 'Chi phí ghi log anytime', 'exp6_logging_overhead.csv', '5.1.5'],
        ['exp7_real.m, exp7_mp_stats.m', 'TN7 trên 11 bộ ★, đặc trưng MP', 'exp7_real.csv, exp7_mp_stats.csv', '5.8'],
        ['exp10_streaming.m', 'TN8 streaming', 'exp10_engine.csv, exp10_recompute.csv, exp10_ui.csv', '5.9'],
        ['exp13_window.m', 'TN8 cửa sổ trượt', 'exp13_window*.csv', '5.9'],
        ['summarize_results.m', 'Trung vị, speedup so với MPX/STOMP/STAMP, ngoại suy', 'summary_*.csv, fit_*.csv, '
         'exp5_cost_model.csv', '5.3–5.10'],
        ['summarize_v3.py', 'MATCH/TIE/MISMATCH so với Baseline, speedup so với Baseline và GPU, pha GPU, bộ nhớ',
         'v3_*.csv', '5.2–5.9'],
        ['make_figures.m, make_figures_v2.m, make_figures_v3.m', 'Mọi hình số liệu và sơ đồ', 'figures_v3/*.png', 'Chương 4–5'],
    ]
    b = [D.heading3('5.10.4. Khả năng tái lập và nguồn gốc số liệu.'),
         D.body('Mọi bảng và hình có số liệu trong Chương 4–5 đều ghi tên file kết quả và script tạo ra nó ở phần nguồn của '
                f'chú thích. {c.B("prov")} tra ngược theo script: chạy lệnh python run_v3.py tại thư mục '
                'bao-cao/output/experiments sẽ tạo lại toàn bộ các file trong cột thứ ba (thư mục results_v3/), rồi chạy '
                'python -I build_report.py để dựng lại báo cáo từ các file đó.')]
    b += c.table('prov', 'Các script thực nghiệm, file kết quả và mục sử dụng trong báo cáo.',
                 ['Script (experiments/)', 'Nội dung', 'File kết quả (results_v3/)', 'Mục'], rows,
                 [2700, 2500, 2600, 900], sz=18, align=['left', 'left', 'left', 'center'])
    b.append(D.body('Các số đánh dấu (*) là giá trị ngoại suy theo mô hình ở mục 5.1.4, không phải số đo; mọi số còn lại là số '
                    'đo trực tiếp trên máy ở mục 4.1.1.'))
    return b


def tn7_crosscheck(eg, big):
    """Đối chiếu thời gian tính lại của TN8 với cùng cấu hình ở TN7 (n = 2^16, m = 512) và tỷ số thận trọng."""
    V = [r for r in X.rows('v3_time.csv') if r['experiment'] == 'exp7' and r['n'] == big and r['m'] == 512]
    R = X.rows('exp10_recompute.csv')
    slow, cons = [], []
    for ds, lab in [('EOG50', 'EOG50'), ('MITDB100', 'MIT-BIH 100')]:
        t7 = {a: next((r['median_s'] for r in V if r['dataset'] == ds and r['algorithm'] == a), None)
              for a in ('momp_v9', 'mpx_full', 'stomp')}
        t8 = sorted(r['time_s'] for r in R if r['dataset'] == ds and r['n'] == big and r['algorithm'] == 'mpx_full')
        if t7['mpx_full'] and t8:
            slow.append((lab, t8[len(t8) // 2], t7['mpx_full']))
        best = min(((v, a) for a, v in t7.items() if v), default=None)
        if best:
            cons.append((lab, 1000 * best[0] / eg[ds]['per_sample_median_ms'], ALG[best[1]], best[0]))
    if not slow or not cons:
        return ''
    k = [t8 / t7 for _, t8, t7 in slow]
    if max(k) < 1.3:
        return ('Thời gian tính lại của TN8 nhất quán với cùng cấu hình ở TN7 (MPX: ' +
                '; '.join(f'{X.sec(t8)} s so với {X.sec(t7)} s trên {lab}' for lab, t8, t7 in slow) + '). ')
    return ('Các lượt tính lại của TN8 chậm hơn cùng cấu hình ở TN7 khoảng ' + f'{X.num(min(k), 1)} – {X.num(max(k), 1)} lần '
            '(MPX: ' + '; '.join(f'{X.sec(t8)} s so với {X.sec(t7)} s trên {lab}' for lab, t8, t7 in slow) +
            '), tức phiên đo TN8 chạy chậm hơn các phiên khác; chi phí gia tăng mỗi mẫu được đo trong cùng phiên nên '
            'cũng có thể lớn hơn thực tế, và các kết luận "theo kịp thời gian thực" ở trên là thận trọng. Nếu dùng thời '
            'gian của TN7 cho cùng cấu hình, tỷ số giữa một lượt tính lại nhanh nhất và chi phí gia tăng còn khoảng ' +
            '; '.join(f'{X.num(v, 0)} lần trên {lab} ({a}, {X.sec(t)} s)' for lab, v, a, t in cons) +
            ' – vẫn chênh nhau hàng nghìn lần. ')

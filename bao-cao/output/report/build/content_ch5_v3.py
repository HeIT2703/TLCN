# -*- coding: utf-8 -*-
"""Các phần Chương 5 dựa trên đợt đo results_v3: Brute Force (tham khảo) và GPU theo n (TN2), trên dữ liệu thực tế
(TN7), và streaming cửa sổ trượt (TN8). Mọi số đọc từ v4_time.csv (thời gian Brute Force: bf_ref_v4.csv, một lần đo),
v3_gpu.csv (thời gian theo pha của các bản GPU) và exp13_window*.csv."""
import os

import docx_lib as D
import data as X

NAME = {'momp_v9': 'MOMP', 'momp_v9_gpu': 'MOMP GPU', 'mpx_full': 'MPX', 'mpx_gpu_full': 'MPX GPU',
        'diag_gpu': 'Quét đường chéo GPU'}
GPU_ALGS = ('momp_v9_gpu', 'mpx_gpu_full', 'diag_gpu')


def T(V, exp, alg, **kw):
    for r in V:
        if r['experiment'] == exp and r['algorithm'] == alg and all(r.get(k) == v for k, v in kw.items()):
            return r
    return None


def t(r):
    return X.sec(r['median_s']) if r else '–'


def ratio(a, b):
    """t_a / t_b dưới dạng speedup, '–' khi thiếu."""
    if not a or not b or not b['median_s'] or X.isnan(a['median_s']) or X.isnan(b['median_s']):
        return '–'
    return X.times(a['median_s'] / b['median_s'])


def rv(a, b):
    if not a or not b or not b['median_s']:
        return float('nan')
    return a['median_s'] / b['median_s']


def bf_of(r):
    """Thời gian Brute Force (bf_ref_v4.csv, một lần đo) gắn với một dòng v4_time."""
    if not r or X.isnan(r.get('bf_time_s', float('nan'))) or r.get('bf_time_s') in ('', None):
        return None
    return {'median_s': r['bf_time_s']}


# =====================================================================
def gpu_n(c):
    """TN2: Brute Force (tham khảo, một lần đo) và các bản GPU (tham khảo) theo n (random walk, m = 1.024)."""
    V = X.rows('v4_time.csv')
    Gall = [r for r in X.rows('v3_gpu.csv') if r['algorithm'] in GPU_ALGS]
    G = [r for r in Gall if r['experiment'] == 'exp2']
    ns = sorted({r['n'] for r in V if r['experiment'] == 'exp2'})
    nmax = max(ns)
    cut = T(V, 'exp2', 'momp_v9', n=nmax) is None
    b = [D.body(f'**So sánh với Brute Force và bản GPU – tham khảo.** {c.B("gpu_n")} đặt MOMP cạnh Brute Force trên cùng chuỗi '
                'random walk, kèm các bản GPU: mỗi ô là trung vị thời gian (giây). Thời gian Brute Force là lần chạy đáp án '
                '(bf_ref_v4.m): một lần đo, trong một phiên MATLAB khác, nên cột "MOMP so với Brute Force" chỉ để tham khảo '
                '(mục 5.1.4); so sánh có kiểm soát với Brute Force là lưới chung ở mục 5.2.2. Các cột GPU cũng chỉ để tham '
                'khảo. Ô "–" là cấu hình không đo: ngoài dải đo của thuật toán (mục 5.1.3)' +
                (f', hoặc – riêng MOMP CPU ở n = {X.pow2(nmax)} – lần đo đang chạy thì đợt đo chạm giới hạn tổng 15 giờ '
                 '(steps_done.csv ghi BUDGET cho exp2_n). Để không mất số liệu GPU khi hết giờ, exp2_n chạy các bản GPU '
                 'cho mọi n trước rồi mới chạy các bản CPU theo n tăng dần' if cut else '') +
                f'. {c.H("time_n_gpu")} vẽ cùng số liệu trên thang log–log.')]
    rows = []
    for n in ns:
        r = {a: T(V, 'exp2', a, n=n) for a in NAME}
        bf = bf_of(r['momp_v9'] or r['momp_v9_gpu'])
        rows.append([X.pow2(n), t(bf), t(r['momp_v9']), ratio(bf, r['momp_v9']), t(r['momp_v9_gpu']), t(r['mpx_gpu_full']),
                     t(r['diag_gpu']), ratio(r['mpx_gpu_full'], r['momp_v9_gpu']), ratio(r['momp_v9'], r['momp_v9_gpu'])])
    b += c.table('gpu_n', 'Thời gian (giây, trung vị) của Brute Force (một lần đo), MOMP và các bản GPU theo n (random walk, '
                 'm = 1.024); cột Brute Force và các cột GPU: tham khảo.',
                 ['n', 'Brute Force', 'MOMP', 'MOMP so với Brute Force', 'MOMP GPU', 'MPX GPU', 'Quét đường chéo GPU',
                  'MOMP GPU so với MPX GPU', 'MOMP GPU so với MOMP'], rows, [650, 950, 850, 1000, 900, 900, 1050, 1100, 1100],
                 sz=16)
    # ---- phân tích: mọi khẳng định tính từ bảng ----
    pts = [(n, T(V, 'exp2', 'momp_v9', n=n), T(V, 'exp2', 'momp_v9_gpu', n=n), T(V, 'exp2', 'mpx_gpu_full', n=n)) for n in ns]
    bc = [(n, rv(bf_of(m), m)) for n, m, _, _ in pts if m and bf_of(m)]
    gg = [(n, rv(mc, mg)) for n, mc, mg, _ in pts if mc and mg]
    xg = [(n, rv(xg_, mg)) for n, _, mg, xg_ in pts if xg_ and mg]
    txt = ''
    if bc:
        txt += (f'So với Brute Force (một lần đo), MOMP nhanh hơn {X.times(bc[0][1])} ở n = {X.pow2(bc[0][0])} và '
                f'{X.times(bc[-1][1])} ở n = {X.pow2(bc[-1][0])}; nhìn chung khoảng cách tăng theo n vì Brute Force tính mọi '
                'cặp (O(n²·m)) trong khi MOMP chỉ tính chính xác trên phần sống sót. ')
    if gg:
        big = max(gg, key=lambda x: x[0])
        txt += (f'Chuyển bước MPX sang GPU làm MOMP nhanh hơn {X.times(big[1])} ở n = {X.pow2(big[0])}'
                + (f', nhưng ở n = {X.pow2(gg[0][0])} hệ số chỉ là {X.times(gg[0][1])}' if gg[0][1] < big[1] else '') +
                ': ở n nhỏ, phần ngoài GPU (KTIP, lbMP, cắt tỉa trên CPU và trao đổi dữ liệu giữa MATLAB và tiến trình Python '
                'của GPU) chiếm phần lớn thời gian. ')
    if xg:
        lo = min(xg, key=lambda x: x[1])
        hi = max(xg, key=lambda x: x[1])
        if hi[1] < 1:
            txt += (f'So với MPX GPU, MOMP GPU chậm hơn ở mọi n đã đo: tỷ số chỉ từ {X.times(lo[1])} (n = {X.pow2(lo[0])}) '
                    f'tới {X.times(hi[1])} (n = {X.pow2(hi[0])})' +
                    ('; tỷ số tăng dần theo n' if xg[-1][1] == hi[1] else '') + '. ')
        else:
            txt += (f'So với MPX GPU, tỷ số của MOMP GPU nằm trong khoảng {X.times(lo[1])} (n = {X.pow2(lo[0])}) tới '
                    f'{X.times(hi[1])} (n = {X.pow2(hi[0])}). ')
        txt += ('Khi bước MP chính xác đã rất nhanh trên GPU, phần việc ngoài GPU của MOMP trở thành phần chủ yếu, nên lợi '
                'thế của cắt tỉa so với MPX GPU nhỏ hơn so với MPX CPU (phân tích ở bảng tiếp theo).')
    dg = [(n, T(V, 'exp2', 'diag_gpu', n=n), T(V, 'exp2', 'momp_v9_gpu', n=n)) for n in ns]
    dg = [(n, d, g) for n, d, g in dg if d and g]
    faster = [(n, d, g) for n, d, g in dg if d['median_s'] < g['median_s']]
    if faster:
        lo_n, hi_n = faster[0], faster[-1]
        txt += (' Đáng chú ý, quét đường chéo trên GPU (diag_gpu, mục 4.4.8) nhanh hơn MOMP GPU ở mọi n từ '
                f'{X.pow2(lo_n[0])} trở lên (ví dụ {X.sec(lo_n[1]["median_s"])} s so với {X.sec(lo_n[2]["median_s"])} s ở n = '
                f'{X.pow2(lo_n[0])}; {X.sec(hi_n[1]["median_s"])} s so với {X.sec(hi_n[2]["median_s"])} s ở n = '
                f'{X.pow2(hi_n[0])}). Nhân này chỉ giữ một tương quan lớn nhất cho mỗi đường chéo, không cần atomicMax theo '
                'cột và không cần lượt chuỗi đảo như MPX GPU, vì bài toán Top-1 không cần cả Matrix Profile; toàn bộ việc '
                'nằm trên GPU. Như vậy, với cài đặt của nhóm, trên GPU một lượt quét đường chéo cho motif Top-1 nhanh hơn '
                'MOMP GPU: lợi ích của cắt tỉa chỉ phát huy trên GPU khi phần cắt tỉa cũng chạy trên GPU.')
    b.append(D.body(txt))
    # Dao động giữa các phiên đo của bản GPU: cùng cấu hình RW, n = 2^16, m = 1.024 có ở cả TN2 và TN3.
    var = []
    for a in ('momp_v9_gpu', 'mpx_gpu_full', 'momp_v9', 'mpx_full'):
        r2 = T(V, 'exp2', a, n=2 ** 16, m=1024)
        r3 = T(V, 'exp3', a, n=2 ** 16, m=1024, dataset='RW')
        if r2 and r3:
            var.append((a, r2['median_s'], r3['median_s']))
    gv = [v for v in var if v[0].endswith('gpu') or v[0].endswith('gpu_full')]
    cv = [v for v in var if v not in gv]
    if gv and cv:
        def dev(v):
            return abs(v[1] - v[2]) / min(v[1], v[2])
        b.append(D.body(
            'Cùng cấu hình random walk n = 2^{16}, m = 1.024 được đo trong cả TN2 và TN3 (hai phiên MATLAB khác nhau). Với các '
            'bản CPU, trung vị của hai phiên chênh nhau không quá ' + X.pct(max(dev(v) for v in cv), 0) + '; với các bản GPU, '
            'chênh lệch là ' + '; '.join(f'{NAME[a]} {X.sec(x2)} s (TN2) so với {X.sec(x3)} s (TN3)' for a, x2, x3 in gv) +
            '. Dao động của bản GPU lớn hơn nhiều so với bản CPU, nên các so sánh GPU trong mục này chỉ dùng số liệu của cùng '
            'một thực nghiệm (TN2 đo mọi n trong một phiên).'))
    b += c.figure('time_n_gpu', 'ch5_time_n_gpu.png',
                  'Thời gian thực thi theo n của mọi thuật toán, kể cả Brute Force (một lần đo mỗi n) và các bản GPU (random '
                  'walk, m = 1.024; trung vị, thang log–log; Brute Force và các đường GPU: tham khảo).')

    # ---- chi tiết thời gian GPU theo pha ----
    rows = []

    def cpu_part(g):
        return g['time_s'] - g['h2d_s'] - g['compute_s'] - g['d2h_s']
    for a in ['momp_v9_gpu', 'mpx_gpu_full', 'diag_gpu']:
        for n in ns:
            g = next((r for r in G if r['algorithm'] == a and r['n'] == n and r['dataset'] == 'RW' and r['m'] == 1024), None)
            if not g or n < 2 ** 16 or X.isnan(g['compute_s']):
                continue
            rows.append([NAME[a], X.pow2(n), X.sec(g['time_s']), X.sec(g['compute_s']), X.sec(g['h2d_s'] + g['d2h_s']),
                         X.sec(cpu_part(g)), X.pct(g['compute_s'] / g['time_s'], 0),
                         X.integer(g['vram_pool_peak_mb']),
                         X.integer(g['ram_ws_peak_mb']) if not isinstance(g['ram_ws_peak_mb'], str) else '–'])
    if rows:
        b.append(D.body(f'{c.B("gpu_phase")} tách thời gian một lần chạy của các bản GPU (giá trị trung vị, TN2) thành ba phần: '
                        'tính trên GPU, chép dữ liệu hai chiều giữa RAM và bộ nhớ GPU, và phần còn lại ngoài GPU – gồm việc '
                        'chạy trên CPU (với MPX GPU và quét đường chéo GPU: chuẩn bị dữ liệu, tìm đối tác của cặp; với MOMP '
                        'GPU: thêm KTIP, lbMP, cắt tỉa và các mức thô nhỏ hơn ngưỡng dùng GPU) và việc trao đổi dữ liệu giữa '
                        'MATLAB và tiến trình Python của GPU. Cột VRAM là dung lượng vùng nhớ đệm CuPy đang giữ khi lời gọi kết '
                        'thúc; vùng nhớ này có thể còn giữ khối của lời gọi trước nên đây là cận trên của bộ nhớ GPU mà lời gọi '
                        'cần (các bản GPU cùng n vì vậy có thể trùng giá trị). Cột RAM là RAM đỉnh của tiến trình MATLAB cùng '
                        'tiến trình Python của GPU (gồm cả khoảng 1 GB nền của MATLAB). Khởi động GPU (nạp thư viện, biên dịch '
                        'nhân) đã làm trước khi đo và không nằm trong bảng.'))
        b += c.table('gpu_phase', 'Tham khảo: thời gian theo phần (giây, trung vị) và bộ nhớ lớn nhất (MB) của các bản GPU (random walk, '
                     'm = 1.024, n ≥ 2^{16}); VRAM: vùng nhớ đệm CuPy đang giữ (cận trên).',
                     ['Bản GPU', 'n', 'Tổng', 'Tính trên GPU', 'Chép dữ liệu', 'Ngoài GPU', 'Tỷ lệ GPU', 'VRAM', 'RAM'], rows,
                     [1500, 700, 900, 1000, 950, 950, 850, 800, 850], sz=16)
        h = [r for r in G if r['algorithm'] in ('mpx_gpu_full', 'diag_gpu') and r['dataset'] == 'RW'
             and r['m'] == 1024 and r['n'] >= 2 ** 16 and r['time_s'] > 0 and not X.isnan(r['compute_s'])]
        mg = [r for r in G if r['algorithm'] == 'momp_v9_gpu' and r['dataset'] == 'RW' and r['m'] == 1024
              and r['n'] >= 2 ** 16 and not X.isnan(r['compute_s'])]
        if h:
            share = max((r['h2d_s'] + r['d2h_s']) / r['time_s'] for r in h)
            comp = min(r['compute_s'] / r['time_s'] for r in h)
            vmax = max(r['vram_pool_peak_mb'] for r in Gall if not X.isnan(r['vram_pool_peak_mb']))
            txt = (f'Với MPX GPU và quét đường chéo GPU, chép dữ liệu hai chiều chiếm nhiều nhất {X.pct(share, 1)} thời gian, '
                   f'còn phần tính trên GPU chiếm ít nhất {X.pct(comp, 0)}: dữ liệu vào chỉ là chuỗi độ dài n và kết quả là '
                   'một vector, nên đường truyền PCIe không phải nút thắt. Vùng nhớ GPU lớn nhất mà CuPy giữ trên các lần đo '
                   f'này là {X.integer(vmax)} MB, trong giới hạn 4 GB của card. ')
            if mg:
                lo = min(cpu_part(r) / r['time_s'] for r in mg)
                hi = max(cpu_part(r) / r['time_s'] for r in mg)
                txt += (f'Ngược lại, với MOMP GPU phần ngoài GPU chiếm {X.pct(lo, 0)} – {X.pct(hi, 0)} thời gian: sau khi '
                        'bước MP chính xác được đưa lên GPU, KTIP, lbMP, cắt tỉa trên CPU và các lần trao đổi dữ liệu giữa '
                        'MATLAB và Python (MOMP GPU gọi GPU nhiều lần mỗi lượt chạy) trở thành phần chủ yếu. Đây là lý do '
                        'speedup của MOMP GPU so với MPX GPU nhỏ hơn speedup tương ứng trên CPU, và là hai hướng tăng tốc '
                        'tiếp theo: đưa cả các bước cắt tỉa lên GPU và giảm chi phí trao đổi giữa MATLAB và tiến trình Python.')
            b.append(D.body(txt))
    return b


# =====================================================================
def real_v3(c):
    """TN7: MOMP so với Brute Force (tham khảo, một lần đo) và các bản GPU (tham khảo) trên 11 bộ dữ liệu thực tế."""
    V = X.rows('v4_time.csv')
    ds = sorted({r['dataset'] for r in V if r['experiment'] == 'exp7'})
    b = [D.body(f'{c.B("real_v3")} so sánh trên cùng 11 bộ dữ liệu ★ với hai mốc tham khảo (mục 5.1.4): Brute Force – thời gian '
                'của lần chạy đáp án, một lần đo trong phiên riêng – và các bản GPU. Mỗi dòng là một bộ dữ liệu (n = 2^{16}, '
                'm = 512); các cột thời gian là trung vị (giây), các cột speedup là t_{tham chiếu}/t_{MOMP} tương ứng; dòng '
                f'cuối là trung bình nhân (GM). {c.H("real_v3")} vẽ ba cột speedup chính trên thang log.')]
    rows = []
    acc = {'bc': [], 'gg': [], 'xg': []}
    for d in ds:
        r = {a: T(V, 'exp7', a, dataset=d) for a in NAME}
        bf = bf_of(r['momp_v9'])
        v = {'bc': rv(bf, r['momp_v9']), 'gg': rv(r['momp_v9'], r['momp_v9_gpu']),
             'xg': rv(r['mpx_gpu_full'], r['momp_v9_gpu'])}
        for k in acc:
            acc[k].append(v[k])
        rows.append([d, t(bf), t(r['momp_v9']), t(r['momp_v9_gpu']), t(r['mpx_gpu_full']),
                     X.times(v['bc']), X.times(v['xg']), X.times(v['gg'])])
    gm = {k: X.geomean(v) for k, v in acc.items()}
    rows.append(['GM', '', '', '', '', X.times(gm['bc']), X.times(gm['xg']), X.times(gm['gg'])])
    b += c.table('real_v3', 'Thời gian (giây) và speedup của MOMP trên 11 bộ dữ liệu ★ so với Brute Force (một lần đo) và các bản '
                 'GPU; các cột đều để tham khảo (n = 2^{16}, m = 512).',
                 ['Bộ dữ liệu', 'Brute Force', 'MOMP', 'MOMP GPU', 'MPX GPU', 'MOMP so với Brute Force',
                  'MOMP GPU so với MPX GPU', 'MOMP GPU so với MOMP'],
                 rows, [1400, 1000, 950, 1000, 1000, 1100, 1100, 1050], sz=16)
    lo = min((x for x in zip(acc['xg'], ds) if not X.isnan(x[0])), default=None)
    hi = max((x for x in zip(acc['xg'], ds) if not X.isnan(x[0])), default=None)
    bcs = sorted((x for x in zip(acc['bc'], ds) if not X.isnan(x[0])))
    txt = (f'Trên dữ liệu thực tế, MOMP nhanh hơn Brute Force trung bình {X.times(gm["bc"])} (từ {X.times(bcs[0][0])} trên '
           f'{bcs[0][1]} tới {X.times(bcs[-1][0])} trên {bcs[-1][1]}), theo đúng thứ tự tỷ lệ cắt tỉa ở {c.B("real")}; GPU làm '
           f'MOMP nhanh thêm trung bình {X.times(gm["gg"])}. ')
    if lo and hi:
        xs = sorted((x for x in zip(acc['xg'], ds) if not X.isnan(x[0])), reverse=True)
        if hi[0] < 1:
            txt += (f'So với MPX GPU, MOMP GPU chậm hơn trên cả {X.integer(len(xs))} bộ: tỷ số từ {X.times(lo[0])} '
                    f'({lo[1]}) tới {X.times(hi[0])} ({hi[1]}). Các bộ có tỷ số gần 1 nhất ('
                    + ', '.join(f'{d}: {X.times(v)}' for v, d in xs[:3]) +
                    f') cũng là các bộ cắt tỉa tốt ở {c.B("real")}; các bộ gần như không cắt được dừng ở khoảng '
                    f'{X.times(lo[0])}. Khi MPX đã chạy trên GPU, phần CPU của MOMP (KTIP, lbMP, cắt tỉa) lớn hơn phần '
                    'thời gian tiết kiệm được nhờ cắt tỉa, nên trên máy đo MOMP GPU chưa vượt MPX GPU; đưa các bước đó lên '
                    'GPU là điều kiện để cắt tỉa phát huy tác dụng ở cấu hình GPU.')
        else:
            txt += (f'So với MPX GPU, tỷ số của MOMP GPU từ {X.times(lo[0])} ({lo[1]}) tới {X.times(hi[0])} ({hi[1]}), cùng '
                    'chiều với tỷ lệ cắt tỉa ở phần trên.')
    b.append(D.body(txt))
    b += c.figure('real_v3', 'ch5_real_v3.png',
                  'Speedup của MOMP trên 11 bộ dữ liệu ★: so với Brute Force (một lần đo) và so với MPX, và tham khảo MOMP GPU so '
                  'với MPX GPU (n = 2^{16}, m = 512; thang log, đường ngang là 1×).')
    return b


# =====================================================================
def window(c):
    """TN8: streaming cửa sổ trượt (exp13_window)."""
    W = X.rows('exp13_window.csv')
    K = X.rows('exp13_window_check.csv')
    b = [D.body('**Cửa sổ trượt.** Phần cuối của TN8 đo chế độ cửa sổ trượt (mục 4.7.5) trên dòng dữ liệu dài hơn nhiều so '
                'với phần trên (script exp13_window.m): toàn bộ bản ghi MIT-BIH 100 (650.000 mẫu, 360 Hz) với W = 10⁴ và '
                'W = 10⁵, và một random walk 1,1·10⁶ mẫu với W = 10⁶ (lấp đầy cửa sổ rồi trượt thêm 100.000 mẫu); m = 512. '
                f'{c.B("window")} ghi chi phí mỗi mẫu khi cửa sổ đã đầy (trung vị, phân vị 95 và lớn nhất), bộ nhớ của bộ máy '
                'lúc cửa sổ vừa đầy và lúc kết thúc, số lần dồn bộ đệm, và khoảng thời gian giữa hai mẫu của tín hiệu để so '
                'sánh.')]
    rows = []
    for r in sorted(W, key=lambda r: (r['dataset'], r['window'])):
        rows.append([r['dataset'], X.integer(r['window']), X.integer(r['n']), X.num(r['per_sample_median_ms'], 3),
                     X.num(r['per_sample_p95_ms'], 3), X.num(r['per_sample_max_ms'], 2),
                     X.num(r['budget_ms'], 2) if not X.isnan(r['budget_ms']) else '–',
                     X.num(r['memory_mb_full'], 1), X.num(r['memory_mb_end'], 1), X.integer(r['compactions'])])
    # Cấu hình dự kiến (exp13_window.m); cấu hình nào không có dòng kết quả là đã vượt giới hạn thời gian của bước.
    plan = [('MITDB100', 10 ** 4, 650000), ('MITDB100', 10 ** 5, 650000), ('RW', 10 ** 6, 1100000)]
    missing = [p for p in plan if not any(r['dataset'] == p[0] and r['window'] == p[1] for r in W)]
    # Ngoại suy tuyến tính chi phí trung vị theo W từ các cấu hình đã đo (chi phí mỗi mẫu là O(W)).
    fit = sorted(((r['window'], r['per_sample_median_ms']) for r in W), key=lambda x: x[0])
    est = {}
    if len(fit) >= 2:
        (w1, c1), (w2, c2) = fit[0], fit[-1]
        slope = (c2 - c1) / (w2 - w1)
        for p in missing:
            est[p] = c1 + slope * (p[1] - w1)
    for p in missing:
        e = est.get(p)
        rows.append([p[0], X.integer(p[1]), X.integer(p[2]), (X.num(e, 1) + ' (*)') if e else '–', 'quá hạn', '–', '–',
                     '–', '–', '–'])
    b += c.table('window', 'Chi phí mỗi mẫu (ms) và bộ nhớ (MB) của chế độ cửa sổ trượt khi cửa sổ đã đầy; "quá hạn": cấu '
                 'hình không xong trong giới hạn 6 giờ của bước đo, (*): giá trị ngoại suy tuyến tính theo W.',
                 ['Dữ liệu', 'W', 'Số mẫu', 'Trung vị', 'P95', 'Lớn nhất', 'Giữa 2 mẫu', 'Bộ nhớ (đầy)', 'Bộ nhớ (cuối)',
                  'Số lần dồn'], rows, [1150, 900, 1000, 800, 800, 850, 850, 950, 950, 750], sz=16)
    flat = all(abs(r['memory_mb_end'] - r['memory_mb_full']) < 1e-6 for r in W)
    txt = ('Bộ nhớ của bộ máy không đổi từ lúc cửa sổ đầy tới khi kết thúc ở mọi cấu hình đã đo, dù dòng dữ liệu dài gấp '
           'nhiều lần W – đúng thiết kế bộ đệm cố định 2W. ' if flat else 'Bộ nhớ có thay đổi sau khi cửa sổ đầy; cần xem lại. ')
    mit = sorted([r for r in W if r['dataset'] == 'MITDB100'], key=lambda r: r['window'])
    if len(mit) >= 2:
        g = mit[-1]['per_sample_median_ms'] / mit[0]['per_sample_median_ms']
        txt += (f'Khi W tăng {X.integer(mit[-1]["window"] / mit[0]["window"])} lần, chi phí trung vị mỗi mẫu tăng '
                f'{X.num(g, 1)} lần, khớp với độ phức tạp O(W) mỗi mẫu. ')
    if mit:
        bud = mit[0]['budget_ms']
        okw = [r for r in mit if r['per_sample_p95_ms'] < r['budget_ms']]
        badw = [r for r in mit if r['per_sample_median_ms'] >= r['budget_ms']]
        if okw:
            r = max(okw, key=lambda r: r['window'])
            txt += (f'Trên MIT-BIH 100 (360 Hz, {X.num(bud, 2)} ms giữa hai mẫu), với W = {X.integer(r["window"])} phân vị 95 '
                    f'là {X.num(r["per_sample_p95_ms"], 3)} ms, tức theo kịp tín hiệu với dư địa khoảng '
                    f'{X.num(bud / r["per_sample_p95_ms"], 1)} lần. ')
        for r in badw:
            txt += (f'Với W = {X.integer(r["window"])}, trung vị {X.num(r["per_sample_median_ms"], 3)} ms đã vượt '
                    f'{X.num(bud, 2)} ms, nên bộ máy chậm dần so với tín hiệu 360 Hz')
            if len(fit) >= 2:
                wrt = w1 + (bud - c1) / slope
                txt += (f'; theo đường tuyến tính qua hai điểm đo, giới hạn theo kịp 360 Hz (theo trung vị) trên máy đo là '
                        f'W ≈ {X.integer(round(wrt, -3))} mẫu (*), khoảng {X.num(wrt / 360 / 60, 1)} phút ECG (*)')
            txt += '. '
    rw = [r for r in W if r['dataset'] == 'RW']
    if rw:
        r = rw[0]
        txt += (f'Với W = {X.integer(r["window"])}, chi phí trung vị là {X.num(r["per_sample_median_ms"], 3)} ms mỗi mẫu, tức '
                f'theo kịp tín hiệu tới khoảng {X.integer(1000 / r["per_sample_median_ms"])} mẫu/giây; chi phí tỷ lệ với W '
                'chứ không với độ dài dòng dữ liệu. ')
    for p in missing:
        e = est.get(p)
        txt += (f'Cấu hình {p[0]} với W = {X.integer(p[1])} không xong trong giới hạn 6 giờ của bước đo: trong lúc lấp đầy, '
                'mẫu thứ k tốn O(k) nên riêng giai đoạn lấp đầy đã tốn O(W²), khoảng W/2 lần chi phí một mẫu lúc cửa sổ đầy. ')
        if e:
            budget = mit[0]['budget_ms'] if mit else float('nan')
            txt += (f'Ngoại suy tuyến tính từ hai cấu hình đã đo cho chi phí khoảng {X.num(e, 1)} ms mỗi mẫu (*) khi cửa sổ '
                    'đầy. ')
            # Cận dưới từ việc quá hạn: thời gian còn lại của bước sau hai cấu hình đã đo và các mốc kiểm tra của chúng,
            # chia cho khối lượng việc tương đương (W/2 mẫu lấp đầy + phần trượt), đều tính theo chi phí lúc cửa sổ đầy.
            st = next((r for r in X.rows('steps_done.csv') if r['step'] == 'exp13_window'), None)
            used = sum(r['wall_s'] for r in W) + sum(r['ref_time_s'] for r in K)
            if st and not X.isnan(st['minutes']):
                left = st['minutes'] * 60 - used
                lb = 1000 * left / (p[1] / 2 + (p[2] - p[1]))
                txt += (f'Tuy vậy bước đo còn khoảng {X.num(left / 3600, 1)} giờ cho cấu hình này mà không xong, tức chi phí '
                        f'thực tế ít nhất khoảng {X.num(lb, 0)} ms mỗi mẫu (*), không quá {X.integer(1000 / lb)} mẫu/giây; '
                        f'giá trị ngoại suy {X.num(e, 1)} ms vì vậy là cận dưới lạc quan. ')
            txt += ('Ở mức này cửa sổ 10⁶ mẫu chỉ phù hợp tín hiệu lấy mẫu chậm, ' +
                    (f'không theo kịp tín hiệu 360 Hz (cần dưới {X.num(budget, 2)} ms mỗi mẫu). ' if e > budget else
                     'còn tín hiệu 360 Hz vẫn theo kịp. '))
    KB = X.rows('exp13_window_check_bf.csv') if os.path.isfile(os.path.join(X.RES, 'exp13_window_check_bf.csv')) else []
    okb = [r for r in KB if r['status'] in ('MATCH', 'TIE')]
    txt += X.claim(KB and len(okb) == len(KB),
                   f'Ở {X.integer(len(okb))}/{X.integer(len(KB))} mốc kiểm tra, cặp motif của cửa sổ trùng đáp án Brute Force tính '
                   'trên đúng các mẫu của cửa sổ (script exp13_window_bfcheck.m chạy Brute Force trên các đoạn đã ghi ở '
                   'exp13_window_check.csv, sau đợt đo).')
    b.append(D.body(txt))
    b.append(D.body(f'{c.H("window_trace")} cho thấy diễn biến theo vị trí trên dòng dữ liệu: chi phí mỗi mẫu tăng tuyến tính '
                    'trong lúc cửa sổ đang lấp đầy rồi giữ ngang khi cửa sổ trượt, còn bộ nhớ dừng ở mức cố định.'))
    b += c.figure('window_trace', 'ch5_window_trace.png',
                  'Cửa sổ trượt: (a) chi phí mỗi mẫu (trung vị theo khối 10.000 mẫu; nét đứt: khoảng giữa hai mẫu ở 360 Hz) và '
                  '(b) bộ nhớ của bộ máy theo vị trí '
                  'trên dòng dữ liệu.')
    return b

"""Tổng hợp đợt đo results_v3: độ chính xác so với Baseline, thời gian và speedup, chi tiết GPU, bộ nhớ.

Cách dùng (tại thư mục experiments):  python -I summarize_v3.py [thư mục kết quả, mặc định ../results_v3]
Chỉ đọc các CSV thô do bench_config/run_v3.py ghi và ghi thêm các tệp v3_*.csv; không sửa tệp thô.

Đầu ra:
  v3_accuracy.csv : mỗi (thực nghiệm, cấu hình, thuật toán) – số lần MATCH / TIE / MISMATCH so với đáp án.
      Đáp án: Baseline MASS v1 GPU của cùng cấu hình; nếu không có thì Baseline CPU; ở n = 2^20 (Baseline
      không chạy) là vét cạn GPU theo đường chéo (diag_gpu). MATCH: cùng cặp {i, j}; TIE: cặp khác nhưng nằm
      trong danh sách cặp đồng hạng của Baseline (baseline_ties.csv) – với đáp án diag_gpu: khoảng cách chênh
      không quá 1e-9*max(1, d); MISMATCH: còn lại.
  v3_baseline_check.csv : Baseline (CPU/GPU) so với vét cạn theo định nghĩa bf_reference.csv (brute_force_motif).
  v3_time.csv     : trung vị thời gian mỗi (thực nghiệm, cấu hình, thuật toán) và speedup so với Baseline CPU,
      Baseline GPU, MPX CPU, MPX GPU của cùng cấu hình (t_tham_chiếu / t_thuật_toán).
  v3_gpu.csv      : theo thực nghiệm, trung vị thời gian chuẩn bị / chép lên / tính / chép về, VRAM đỉnh (CuPy), RAM đỉnh.
  v3_status.csv   : các lần đo TIMEOUT / OOM / GPU_ERROR / CRASH.
"""
import csv
import math
import os
from datetime import datetime
import statistics
import sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
RES = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(HERE), 'results_v3')

BENCH = [('exp2', 'exp2_n.csv'), ('exp2e', 'exp2e_n.csv'), ('exp3', 'exp3_m.csv'), ('exp3e', 'exp3e_m.csv'),
         ('exp4', 'exp4_noise.csv'), ('exp7', 'exp7_real.csv'), ('exp8', 'exp8_momp_versions.csv'),
         ('exp9', 'exp9_stamp_variants.csv')]
REF_ORDER = ['baseline_mass_v1_gpu', 'baseline_mass_v1', 'diag_gpu']


def read(name):
    f = os.path.join(RES, name)
    if not os.path.isfile(f):
        return []
    with open(f, encoding='utf-8-sig') as fh:
        return list(csv.DictReader(fh))


def fnum(x):
    try:
        return float(x)
    except (TypeError, ValueError):
        return float('nan')


def gkey(r):
    """Khóa cấu hình, cùng cách viết với bench_config (seed/param kiểu %g)."""
    return (r['dataset'], fmt_g(r['seed']), fmt_g(r['param']), int(float(r['n'])), int(float(r['m'])))


def fmt_g(x):
    v = fnum(x)
    if math.isnan(v):
        return 'NaN'
    return f'{v:g}'


def write(name, header, rows):
    with open(os.path.join(RES, name), 'w', encoding='utf-8', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(header)
        w.writerows(rows)
    print(f'  {name}: {len(rows)} dòng')


def median(xs):
    xs = [x for x in xs if not math.isnan(x)]
    return statistics.median(xs) if xs else float('nan')


def main():
    ties = defaultdict(set)                       # (cấu hình, thuật toán) -> {(i, j)}
    for r in read('baseline_ties.csv'):
        ties[(gkey(r), r['algorithm'])].add((int(r['tie_i']), int(r['tie_j'])))
    bf = {gkey(r): r for r in read('bf_reference.csv')}

    acc, timing, bchk = [], [], []
    for exp, fname in BENCH:
        rows = read(fname)
        if not rows:
            continue
        by = defaultdict(lambda: defaultdict(list))
        for r in rows:
            by[gkey(r)][r['algorithm']].append(r)
        for cfg, algs in by.items():
            # ---- đáp án ----
            ref = next((a for a in REF_ORDER if a in algs), None)
            if ref:
                r0 = algs[ref][0]
                rp = tuple(sorted((int(r0['motif_i']), int(r0['motif_j']))))
                rd = fnum(r0['motif_dist'])
            for a, rs in sorted(algs.items()):
                if ref:
                    m = t = x = 0
                    dmax = 0.0
                    for r in rs:
                        p = tuple(sorted((int(r['motif_i']), int(r['motif_j']))))
                        d = fnum(r['motif_dist'])
                        dmax = max(dmax, abs(d - rd))
                        if p == rp:
                            m += 1
                        elif ref != 'diag_gpu' and p in ties[(cfg, ref)]:
                            t += 1
                        elif ref == 'diag_gpu' and abs(d - rd) <= 1e-9 * max(1.0, rd):
                            t += 1
                        else:
                            x += 1
                    acc.append([exp, *cfg, a, ref, len(rs), m, t, x, f'{dmax:.3e}', rp[0], rp[1], f'{rd:.12f}',
                                len(ties[(cfg, ref)])])
                if a.startswith('baseline') and cfg in bf:
                    b = bf[cfg]
                    bp = tuple(sorted((int(b['bf_i']), int(b['bf_j']))))
                    for r in rs[:1]:
                        p = tuple(sorted((int(r['motif_i']), int(r['motif_j']))))
                        st = 'MATCH' if p == bp else ('TIE' if bp in ties[(cfg, a)] else 'MISMATCH')
                        bchk.append([exp, *cfg, a, p[0], p[1], r['motif_dist'], bp[0], bp[1], b['bf_dist'], st])
            # ---- thời gian ----
            med = {a: median([fnum(r['time_s']) for r in rs]) for a, rs in algs.items()}
            for a, rs in sorted(algs.items()):
                t = med[a]

                def sp(refa):
                    v = med.get(refa)
                    return f'{v / t:.4g}' if v and t and not math.isnan(v) and t > 0 else ''
                times = [fnum(r['time_s']) for r in rs]
                timing.append([exp, *cfg, a, len(rs), f'{t:.6f}', f'{min(times):.6f}', f'{max(times):.6f}',
                               rs[0].get('prune_rate_final', ''), sp('baseline_mass_v1'), sp('baseline_mass_v1_gpu'),
                               sp('mpx_full'), sp('mpx_gpu_full')])
    write('v3_accuracy.csv', ['experiment', 'dataset', 'seed', 'param', 'n', 'm', 'algorithm', 'reference', 'runs',
                              'match', 'tie', 'mismatch', 'max_abs_dist_diff', 'ref_i', 'ref_j', 'ref_dist',
                              'ref_tie_pairs'], acc)
    write('v3_baseline_check.csv', ['experiment', 'dataset', 'seed', 'param', 'n', 'm', 'algorithm', 'i', 'j', 'dist',
                                    'bf_i', 'bf_j', 'bf_dist', 'status'], bchk)
    write('v3_time.csv', ['experiment', 'dataset', 'seed', 'param', 'n', 'm', 'algorithm', 'runs', 'median_s', 'min_s',
                          'max_s', 'prune_rate', 'speedup_vs_baseline_cpu', 'speedup_vs_baseline_gpu',
                          'speedup_vs_mpx_cpu', 'speedup_vs_mpx_gpu'], timing)

    # ---- GPU và bộ nhớ ----
    # run_details.csv và run_memory.csv ghi chung cho mọi thực nghiệm; một cấu hình (dữ liệu, n, m) có thể xuất hiện ở
    # nhiều thực nghiệm (ví dụ RW, n = 2^16, m = 1.024 ở TN2 và TN3). Gán mỗi dòng chi tiết về đúng thực nghiệm bằng cách
    # khớp (cấu hình, thuật toán, lần đo, thời gian) với file kết quả của từng thực nghiệm.
    owner = {}
    for exp, fname in BENCH + [('exp10', 'exp10_recompute.csv')]:
        for r in read(fname):
            owner[(gkey(r), r['algorithm'], r['run'], round(fnum(r['time_s']), 5))] = exp
    mem = defaultdict(list)
    for r in read('run_memory.csv'):
        mem[(r['key'], r['run'])].append(r)

    def ts(x):
        return datetime.strptime(x, '%Y-%m-%d %H:%M:%S')

    def mem_of(key, r):
        """Bản ghi RAM của cùng lần đo: cùng khóa và lần đo, thời điểm gần nhất (trong vòng 60 giây)."""
        best = None
        for c in mem.get((key, r['run']), []):
            dt = abs((ts(c['timestamp']) - ts(r['timestamp'])).total_seconds())
            if dt <= 60 and (best is None or dt < best[0]):
                best = (dt, c)
        return best[1] if best else None
    det = defaultdict(list)
    for r in read('run_details.csv'):
        exp = owner.get((gkey(r), r['algorithm'], r['run'], round(fnum(r['time_s']), 5)), '')
        det[(exp, gkey(r), r['algorithm'])].append(r)
    gpu = []
    for (exp, cfg, a), rs in sorted(det.items()):
        key = f'{cfg[0]}|{cfg[1]}|{cfg[2]}|{cfg[3]}|{cfg[4]}|{a}'
        ms = [m for m in (mem_of(key, r) for r in rs) if m]
        ram = [fnum(m['ram_ws_peak_mb']) for m in ms]
        ram0 = [fnum(m['ram_ws_start_mb']) for m in ms]
        vdev = [fnum(m['vram_device_peak_mb']) for m in ms]
        gpu.append([exp, *cfg, a, len(rs), rs[0]['device'],
                    *(f'{median([fnum(r[c]) for r in rs]):.6f}' for c in ('time_s', 'prep_s', 'h2d_s', 'compute_s', 'd2h_s')),
                    f'{median([fnum(r["vram_peak_mb"]) for r in rs]):.1f}',
                    f'{max(ram):.0f}' if ram else '', f'{max([r - s for r, s in zip(ram, ram0)]):.0f}' if ram else '',
                    f'{max(vdev):.0f}' if vdev and not all(math.isnan(v) for v in vdev) else '',
                    rs[0]['gpu_calls'], rs[0]['cpu_calls'], rs[0]['tie_count'], rs[0]['fallback']])
    write('v3_gpu.csv', ['experiment', 'dataset', 'seed', 'param', 'n', 'm', 'algorithm', 'runs', 'device', 'time_s',
                         'prep_s', 'h2d_s', 'compute_s', 'd2h_s', 'vram_pool_peak_mb', 'ram_ws_peak_mb',
                         'ram_ws_growth_mb', 'vram_device_peak_mb', 'gpu_calls', 'cpu_calls', 'tie_count', 'fallback'],
          gpu)
    st = read('run_status.csv')
    write('v3_status.csv', list(st[0].keys()) if st else ['dataset'], [list(r.values()) for r in st])


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    main()

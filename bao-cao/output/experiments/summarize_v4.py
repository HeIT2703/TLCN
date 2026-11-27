"""Tổng hợp theo chuẩn đối chiếu mới: Brute Force theo định nghĩa (bf_ref_v4.csv) là đáp án duy nhất.

Cách dùng (tại thư mục experiments):  python -I summarize_v4.py [thư mục kết quả, mặc định ../results_v3]
Chỉ đọc CSV thô (bench_config, bf_ref_v4.m, exp0_mass_versions.m) và ghi thêm các tệp v4_* / summary_*;
không sửa tệp thô.

Đầu ra:
  v4_accuracy.csv  : mỗi (thực nghiệm, cấu hình, thuật toán) – số lần MATCH / TIE / MISMATCH so với Brute Force
      và tổng thời gian của các lần chạy đó (total_time_s, giây).
      MATCH: cùng cặp {i, j}; TIE: cặp khác nhưng nằm trong danh sách cặp đồng hạng của Brute Force
      (bf_ref_v4_ties.csv); MISMATCH: còn lại. Cấu hình không có Brute Force: ref = "none" (không xếp loại).
  v4_time.csv      : trung vị thời gian mỗi (thực nghiệm, cấu hình, thuật toán) và speedup so với Brute Force
      (t_BF / t_thuật_toán; t_BF lấy từ bf_ref_v4.csv, một lần đo; cấu hình có trong bf_ref_v4_recheck.csv
      – đo lại bằng bf_recheck_n18.m, cùng cặp motif – dùng thời gian của lần đo lại).
  summary_exp14_grid.csv : lưới chung – mỗi (dữ liệu, n, m, thuật toán): số lần đo, trung vị/min/max, cặp,
      đối chiếu với Brute Force, speedup so với Brute Force của cùng lưới (trung vị 3/5 lần đo), tỷ lệ cắt tỉa.
  summary_exp0_mass_grid.csv : bốn bản MASS so với Brute Force trên lưới chung, gộp theo (cách chuẩn bị, bản).
"""
import csv
import math
import os
import statistics
import sys
from collections import defaultdict

sys.stdout.reconfigure(encoding='utf-8', errors='replace')
HERE = os.path.dirname(os.path.abspath(__file__))
RES = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(HERE), 'results_v3')

BENCH = [('exp2', 'exp2_n.csv'), ('exp2e', 'exp2e_n.csv'), ('exp3', 'exp3_m.csv'), ('exp3e', 'exp3e_m.csv'),
         ('exp4', 'exp4_noise.csv'), ('exp7', 'exp7_real.csv'), ('exp8', 'exp8_momp_versions.csv'),
         ('exp14', 'exp14_grid.csv')]
# exp9_stamp_variants không đưa vào: các dòng mass_v2/v3/v4 của nó đo vòng lặp massSearch cũ (đã bỏ);
# STAMP với MASS V1–V4 được đo lại bằng vòng lặp STAMP thật trong lưới chung exp14.
# Các dòng của đợt trước dùng Baseline MASS v1 (đã bỏ khỏi hệ thống) không được xếp loại lại.
DROP = {'baseline_mass_v1', 'baseline_mass_v1_gpu'}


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


def fmt_g(x):
    v = fnum(x)
    return 'NaN' if math.isnan(v) else f'{v:g}'


def gkey(r):
    return (r['dataset'], fmt_g(r['seed']), fmt_g(r['param']), int(float(r['n'])), int(float(r['m'])))


def median(xs):
    xs = [x for x in xs if not math.isnan(x)]
    return statistics.median(xs) if xs else float('nan')


def gmean(xs):
    xs = [x for x in xs if x > 0 and not math.isnan(x)]
    return math.exp(sum(math.log(x) for x in xs) / len(xs)) if xs else float('nan')


def write(name, header, rows):
    with open(os.path.join(RES, name), 'w', newline='', encoding='utf-8') as fh:
        w = csv.writer(fh)
        w.writerow(header)
        w.writerows(rows)
    print(f'  {name}: {len(rows)} dòng')


def classify(pair, bf, ties):
    if bf is None:
        return 'NONE'
    if pair == (int(bf['bf_i']), int(bf['bf_j'])):
        return 'MATCH'
    if pair in ties:
        return 'TIE'
    return 'MISMATCH'


def main():
    print(f'Tổng hợp {RES}')
    BF = {gkey(r): r for r in read('bf_ref_v4.csv')}
    for r in read('bf_ref_v4_recheck.csv'):              # lần đo lại: cùng cặp, thay thời gian
        k = gkey(dict(r, param='NaN'))
        if k in BF:
            assert (int(r['bf_i']), int(r['bf_j'])) == (int(BF[k]['bf_i']), int(BF[k]['bf_j'])), k
            BF[k] = dict(BF[k], time_s=r['time_s'])
    TIES = defaultdict(set)
    for r in read('bf_ref_v4_ties.csv'):
        TIES[gkey(r)].add((int(r['i']), int(r['j'])))

    # ---------------- độ chính xác và thời gian theo từng thực nghiệm ----------------
    acc, tim = [], []
    for exp, f in BENCH:
        groups = defaultdict(list)
        for r in read(f):
            if r['algorithm'] in DROP or r['algorithm'] == 'brute_force' and exp != 'exp14':
                continue
            if fnum(r.get('extrapolated', 0)) == 1:
                continue
            groups[(gkey(r), r['algorithm'])].append(r)
        for (k, alg), rs in sorted(groups.items()):
            bf = BF.get(k)
            cnt = defaultdict(int)
            if alg != 'brute_force':
                for r in rs:
                    pair = tuple(sorted((int(float(r['motif_i'])), int(float(r['motif_j'])))))
                    cnt[classify(pair, bf, TIES.get(k, set()))] += 1
                acc.append([exp, *k, alg, len(rs), cnt['MATCH'], cnt['TIE'], cnt['MISMATCH'],
                            'bf' if bf else 'none', f"{sum(fnum(r['time_s']) for r in rs):.6g}"])
            t = median([fnum(r['time_s']) for r in rs])
            tbf = fnum(bf['time_s']) if bf else float('nan')
            tim.append([exp, *k, alg, len(rs), f'{t:.6g}', f'{tbf:.6g}' if bf else '',
                        f'{tbf / t:.6g}' if bf and t > 0 else ''])
    write('v4_accuracy.csv', ['experiment', 'dataset', 'seed', 'param', 'n', 'm', 'algorithm', 'runs', 'match',
                              'tie', 'mismatch', 'ref', 'total_time_s'], acc)
    write('v4_time.csv', ['experiment', 'dataset', 'seed', 'param', 'n', 'm', 'algorithm', 'runs', 'median_s',
                          'bf_time_s', 'speedup_vs_bf'], tim)

    # ---------------- lưới chung exp14 ----------------
    G = defaultdict(list)
    for r in read('exp14_grid.csv'):
        G[(gkey(r), r['algorithm'])].append(r)
    rows = []
    for (k, alg), rs in sorted(G.items()):
        t = [fnum(r['time_s']) for r in rs]
        med = median(t)
        bfrows = G.get((k, 'brute_force'), [])
        bfmed = median([fnum(r['time_s']) for r in bfrows])
        bf = BF.get(k)
        cnt = defaultdict(int)
        for r in rs:
            pair = tuple(sorted((int(float(r['motif_i'])), int(float(r['motif_j'])))))
            cnt[classify(pair, bf, TIES.get(k, set()))] += 1
        dist = fnum(rs[0]['motif_dist'])
        err = abs(dist - fnum(bf['bf_dist'])) if bf else float('nan')
        pr = median([fnum(r.get('prune_rate_final', 'nan')) for r in rs])
        rows.append([*k, alg, len(rs), f'{med:.6g}', f'{min(t):.6g}', f'{max(t):.6g}',
                     rs[0]['motif_i'], rs[0]['motif_j'], f'{dist:.12g}',
                     f'{err:.3e}' if bf else '', cnt['MATCH'], cnt['TIE'], cnt['MISMATCH'],
                     'bf' if bf else 'none', f'{bfmed / med:.6g}' if bfrows and med > 0 else '',
                     '' if math.isnan(pr) else f'{pr:.6g}'])
    write('summary_exp14_grid.csv', ['dataset', 'seed', 'param', 'n', 'm', 'algorithm', 'runs', 'median_s', 'min_s',
                                     'max_s', 'motif_i', 'motif_j', 'motif_dist', 'abs_err_vs_bf', 'match', 'tie',
                                     'mismatch', 'ref', 'speedup_vs_bf', 'prune_rate'], rows)

    # ---------------- bốn bản MASS trên lưới chung ----------------
    E = read('exp0_mass_grid.csv')
    by = defaultdict(list)
    for r in E:
        by[(r['prep'], r['version'])].append(r)
    ref = {(r['prep'], r['dataset'], r['n'], r['m']): fnum(r['t_call_median_ms']) for r in E if r['version'] == 'MASS_V2'}
    rows = []
    for (prep, ver), rs in sorted(by.items()):
        ratio = gmean([fnum(r['t_call_median_ms']) / ref[(prep, r['dataset'], r['n'], r['m'])] for r in rs])
        speed = gmean([fnum(r['bf_median_ms']) / fnum(r['t_call_median_ms']) for r in rs])
        rows.append([prep, ver, len(rs), f"{max(fnum(r['e_max']) for r in rs):.6e}",
                     f"{max(fnum(r['e_rel_max']) for r in rs):.6e}", sum(int(float(r['nn_match'])) for r in rs),
                     sum(int(float(r['queries'])) for r in rs), f'{ratio:.6g}', f'{speed:.6g}',
                     f"{median([fnum(r['t_pre_ms']) for r in rs]):.6g}", f"{max(fnum(r['t_pre_ms']) for r in rs):.6g}"])
    write('summary_exp0_mass_grid.csv', ['prep', 'version', 'configs', 'e_max_max', 'e_rel_max', 'nn_match',
                                         'queries', 'geomean_time_ratio_to_v2', 'geomean_speedup_vs_bf',
                                         't_pre_median_ms', 't_pre_max_ms'], rows)


if __name__ == '__main__':
    main()

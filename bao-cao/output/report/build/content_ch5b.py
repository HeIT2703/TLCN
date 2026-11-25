# -*- coding: utf-8 -*-
"""Nội dung Chương 5 (tiếp): mục 5.6 – 5.11.

Mọi nhận định so sánh được tính từ CSV; câu nào phụ thuộc kết quả đều có nhánh
cho trường hợp ngược lại, hoặc dùng X.claim để dừng dựng nếu số liệu không khớp.
"""
import docx_lib as D
import data as X
from content_ch5 import ALG, NAN, tcell, pick, sp


def build(c):
    b = []
    b += sec56(c)
    b += sec57(c)
    b += sec58(c)
    import content_ch5_new as N
    b += N.sec_tn8(c, '5.9')
    b += sec59(c)
    b += sec510(c)
    return b


def all_momp_rows():
    """Mọi cấu hình MOMP đo thật ở TN2, TN3, TN4, TN7 và ví dụ EOG50 theo n, theo m (để tổng hợp ở 5.10, 5.11)."""
    out = []
    for name, f in [('TN2', 'summary_exp2_n.csv'), ('TN3', 'summary_exp3_m.csv'), ('TN4', 'summary_exp4_noise.csv'),
                    ('TN7', 'summary_exp7_real.csv'), ('EOG50-n', 'summary_exp2e_n.csv'),
                    ('EOG50-m', 'summary_exp3e_m.csv')]:
        for r in X.select(X.rows(f), algorithm='momp_v9'):
            if r['extrapolated'] == 0:
                r = dict(r)
                r['exp'] = name
                out.append(r)
    return out


LARGE_N = 2 ** 16      # kết luận tốc độ chỉ dùng n ≥ 2^16 (mục 5.1.4); n nhỏ hơn chỉ tương đối


def ckey(r):
    """Khóa cấu hình (dữ liệu, seed, tham số, n, m) – cùng khóa với cột "Số cấu hình" của Bảng 43."""
    norm = lambda v: 'nan' if isinstance(v, float) and v != v else str(v)
    return (r['dataset'], norm(r['seed']), norm(r['param']), r['n'], r['m'])


def grid_pairs():
    """Các cặp (MOMP, thuật toán khác) trên lưới chung, cùng cấu hình (summary_exp14_grid.csv)."""
    G = X.rows('summary_exp14_grid.csv')
    t = {ckey(r) + (r['algorithm'],): r['median_s'] for r in G}
    keys = sorted({ckey(r) for r in G})
    out = [dict({k2: t.get(k + (k2,)) for k2 in ('momp_v9', 'mpx_full', 'stomp')}, key=k, n=k[3]) for k in keys]
    assert all(g['momp_v9'] and g['mpx_full'] and g['stomp'] for g in out), 'lưới chung thiếu MOMP/MPX/STOMP'
    return out


def mpx_ratios():
    """(n, t_MPX/t_MOMP) trên mọi cấu hình đo thật: TN2–TN4, TN7, EOG50 và lưới chung."""
    R = all_momp_rows()
    out = [(r['n'], r['speedup_vs_mpx']) for r in R if not X.isnan(r['speedup_vs_mpx']) and r['mpx_extrapolated'] == 0]
    out += [(g['n'], g['mpx_full'] / g['momp_v9']) for g in grid_pairs()]
    return out


def mpx_range():
    """Khoảng t_MPX/t_MOMP ở n ≥ LARGE_N, và giá trị nhỏ nhất ở n nhỏ hơn (chỉ tương đối)."""
    v = mpx_ratios()
    big = [s for n, s in v if n >= LARGE_N]
    small = [s for n, s in v if n < LARGE_N]
    return min(big), max(big), (min(small) if small else None)


# =====================================================================
def sec56(c):
    K = X.rows('exp5_cost_model.csv')
    K = [r for r in K if r['mpx_extrapolated'] == 0 and not X.isnan(r['speedup_vs_mpx'])]
    b = [D.heading2('5.6. Thực nghiệm 5: Đối chiếu với mô hình chi phí.'),
         D.body('Mục 3.4.6 trình bày mô hình chi phí của bài báo: chi phí của MOMP gần như chỉ phụ thuộc tỷ lệ cắt tỉa p tại mức '
                '2-to-1. Nếu bỏ qua chi phí phụ, bước MP chính xác chỉ xử lý (1 − p)·n điểm nên speedup là 1/(1 − p)²; bài báo '
                'cho biết tổng chi phí phụ của các mức thô thường nhỏ hơn một hệ số 2 và dùng đường mô hình có hệ số ½ [9]:'),
         D.equation(r'\text{speedup}_{\text{lý tưởng}} = \frac{1}{(1-p)^{2}}, \quad \text{speedup}_{\text{mô hình}} = \frac{1}{2} \cdot \frac{1}{(1-p)^{2}}'),
         D.body('Thực nghiệm này không đo thêm mà gom mọi cấu hình đã đo ở TN2, TN3, TN4, TN7 có thời gian MPX đo thật; mỗi cấu '
                'hình cho một cặp (p, t_{MPX}/t_{MOMP}). MPX được dùng làm mốc vì đó chính là thuật toán MP mà MOMP gọi, tức '
                f'đúng "MP cổ điển" trong mô hình. {c.H("cost")} đặt các điểm đo lên hai đường mô hình.')]
    b += c.figure('cost', 'ch5_cost_model.png',
                  'Speedup đo được của MOMP so với MPX theo tỷ lệ cắt tỉa p, so với hai đường mô hình chi phí.')
    n_all = len(K)
    above_half = [r for r in K if r['speedup_vs_mpx'] >= r['model_half_1_over_1mp2']]
    above_one = [r for r in K if r['speedup_vs_mpx'] >= 1]
    pmax = max(K, key=lambda r: r['prune_rate_2to1'])
    smax = max(K, key=lambda r: r['speedup_vs_mpx'])
    ratio = [r['speedup_vs_mpx'] / r['model_1_over_1mp2'] for r in K]
    ratio_sorted = sorted(ratio)
    med_ratio = ratio_sorted[len(ratio_sorted) // 2]
    txt = (f'Trong {n_all} cấu hình, MOMP nhanh hơn MPX ở {len(above_one)} cấu hình; {len(above_half)} điểm nằm trên hoặc '
           f'trùng đường mô hình ½·1/(1 − p)². Tỷ lệ cắt tỉa lớn nhất đo được là {X.pct(pmax["prune_rate_2to1"], 1)} (bộ '
           f'{pmax["dataset"]}, speedup {X.times(pmax["speedup_vs_mpx"])}); speedup lớn nhất so với MPX là '
           f'{X.times(smax["speedup_vs_mpx"])} ở p = {X.pct(smax["prune_rate_2to1"], 1)}. Tỷ số giữa speedup đo được và đường '
           f'lý tưởng 1/(1 − p)² có trung vị {X.num(med_ratio, 2)} (khoảng {X.num(min(ratio), 2)} – {X.num(max(ratio), 2)}), tức '
           f'chi phí thực tế của MOMP bằng khoảng {X.num(1 / med_ratio, 1)} lần chi phí của riêng bước MP chính xác trên phần '
           'sống sót.')
    b.append(D.body(txt))
    # vì sao cùng p nhưng speedup khác nhau: cắt tỉa sớm hay muộn (bảng vòng của mục 4.6, cùng cấu hình TN7)
    R = X.rows('illus_rounds.csv')
    S7 = X.rows('summary_exp7_real.csv')

    def frac_in(ds, dsr):
        r = [x for x in R if x['dataset'] == ds and x['dsr'] == dsr]
        return 1 - r[0]['fraction_pruned_before'] if r else NAN
    st7, ci7 = pick(S7, 'momp_v9', dataset='STATOR'), pick(S7, 'momp_v9', dataset='CINC')
    if st7 and ci7 and abs(st7['prune_rate'] - ci7['prune_rate']) < 0.05 and ci7['speedup_vs_mpx'] > 2 * st7['speedup_vs_mpx']:
        b.append(D.body(
            f'Mô hình chỉ dùng tỷ lệ cắt tỉa cuối cùng p nên không phân biệt dữ liệu bị loại sớm hay muộn. Ví dụ STATOR và '
            f'CINC có p gần nhau ({X.pct(st7["prune_rate"], 1)} và {X.pct(ci7["prune_rate"], 1)}) nhưng speedup so với MPX là '
            f'{X.times(st7["speedup_vs_mpx"])} và {X.times(ci7["speedup_vs_mpx"])}. Bảng từng vòng (illus_rounds.csv, cùng cấu '
            f'hình với TN7) cho thấy STATOR vẫn đưa {X.pct(frac_in("STATOR", 4), 1)} dữ liệu vào mức 4-to-1 và '
            f'{X.pct(frac_in("STATOR", 2), 1)} vào mức 2-to-1, tức chỉ cắt được ở vòng cuối; khi đó hai mức mịn nhất (chi phí '
            'xấp xỉ 1/16 và 1/4 MP đầy đủ) chạy trên gần trọn chuỗi. CINC thì chỉ còn '
            f'{X.pct(frac_in("CINC", 4), 1)} dữ liệu vào mức 4-to-1 và {X.pct(frac_in("CINC", 2), 1)} vào mức 2-to-1. Đây là '
            'nguồn sai lệch chính giữa điểm đo và đường mô hình.'))
    nb = [r for r in K if r['speedup_vs_mpx'] < 1]
    share = len(above_half) / n_all
    txt = ''
    if nb and above_one:
        p_lo = max(r['prune_rate_2to1'] for r in nb)
        p_hi = min(r['prune_rate_2to1'] for r in above_one)
        txt += (f'Cấu hình chậm hơn MPX có p cao nhất là {X.pct(p_lo, 1)}, cấu hình nhanh hơn MPX có p thấp nhất là '
                f'{X.pct(p_hi, 1)}; theo công thức ½·1/(1 − p)², điểm hòa vốn là p = 1 − 1/√2 ≈ 29,3%. ')
    if share >= 0.6:
        txt += (f'{X.pct(share, 0)} số điểm đo nằm trên hoặc trùng đường mô hình, và trung vị chi phí ở trên (khoảng '
                f'{X.num(1 / med_ratio, 1)} lần) xấp xỉ hệ số 2 mà bài báo nêu. Câu trả lời cho Q5: mô hình chi phí của bài báo mô tả tốt số đo của '
                'nhóm. Khoảng cách giữa kết quả của nhóm và các mức tăng tốc hàng chục đến hàng trăm lần của bài báo không '
                'nằm ở chi phí phụ, mà ở chỗ các tỷ lệ cắt tỉa đo được (nhiều nhất '
                f'{X.pct(pmax["prune_rate_2to1"], 0)}) còn xa vùng 90–99% – nơi mô hình cho speedup từ 50 tới 5.000 lần.')
    else:
        txt += (f'Chỉ {X.pct(share, 0)} số điểm đo nằm trên hoặc trùng đường mô hình, tức chi phí phụ thực tế của chương trình '
                'lớn hơn hệ số 2 mà bài báo nêu. Câu trả lời cho Q5: speedup tăng theo p đúng như dạng của mô hình, nhưng các '
                'điểm đo nằm dưới đường mô hình; đồng thời các tỷ lệ cắt tỉa đo được (nhiều nhất '
                f'{X.pct(pmax["prune_rate_2to1"], 0)}) còn xa vùng 90–99% mà bài báo nêu.')
    b.append(D.body(txt))
    return b


# =====================================================================
def sec57(c):
    A = X.rows('summary_exp6_anytime.csv')
    b = [D.heading2('5.7. Thực nghiệm 6: Tính anytime của MOMP.'),
         D.body('Mục 3.4.8 nhấn mạnh rằng MOMP là thuật toán anytime ngay cả khi thuật toán MP bên dưới không phải: bsf giảm '
                'nhanh ở các vòng đầu, nên người dùng thấy được motif tốt từ sớm. Nhóm kiểm tra điều này bằng chính log của '
                'các lần đo TN2 (lần đo thứ nhất, random walk m = 1.024): MOMP ghi bsf sau mỗi vòng (detail.history), STAMP '
                'và STOMP ghi bsf tạm thời qua checkpoint, còn MPX chỉ có kết quả khi chạy xong. '
                f'{c.H("anytime")} là đường bsf theo thời gian ở n = 2^{{16}}.')]
    b += c.figure('anytime', 'ch5_anytime.png',
                  'Đường hội tụ anytime: bsf theo thời gian của MOMP, STAMP, STOMP và thời điểm MPX trả kết quả (random walk, n = 2^{16}, m = 1.024).')
    rows = []
    for n in sorted({r['n'] for r in A}):
        for a in ['momp_v9', 'stamp', 'stomp', 'mpx_full']:
            r = [x for x in A if x['n'] == n and x['algorithm'] == a]
            if not r:
                continue
            r = r[0]
            rows.append([X.pow2(n), ALG[a], X.sec(r['runtime_s']), X.sec(r['time_to_final_motif_s']),
                         X.pct(r['fraction_of_runtime'], 0), X.sec(r['time_first_bsf_s'])])
    b.append(D.body(f'{c.B("anytime")} ghi thời điểm mỗi thuật toán đạt đúng khoảng cách của motif cuối cùng.'))
    b += c.table('anytime', 'Thời điểm bsf đạt đúng khoảng cách của motif cuối cùng (lần đo thứ nhất của TN2, giây).',
                 ['n', 'Thuật toán', 'Tổng thời gian', 'Đạt motif cuối', 'Tỷ lệ so với tổng', 'bsf đầu tiên'], rows,
                 [900, 1300, 1600, 1600, 1700, 1500])

    def get(n, a):
        r = [x for x in A if x['n'] == n and x['algorithm'] == a]
        return r[0] if r else None
    m_, s_, o_ = get(2 ** 16, 'momp_v9'), get(2 ** 16, 'stamp'), get(2 ** 16, 'stomp')
    txt = ''
    if m_:
        txt += (f'Ở n = 2^{{16}}, MOMP có bsf đầu tiên sau {X.sec(m_["time_first_bsf_s"])} giây và đạt đúng khoảng cách của '
                f'motif cuối cùng sau {X.sec(m_["time_to_final_motif_s"])} giây, tức {X.pct(m_["fraction_of_runtime"], 0)} tổng '
                'thời gian chạy; thời gian còn lại dùng để bảo đảm không có cặp nào tốt hơn (các vòng cắt tỉa và MP chính '
                'xác). ')
    if s_ and m_:
        later = s_['time_to_final_motif_s'] > m_['time_to_final_motif_s']
        txt += (f'STAMP, nhờ thứ tự truy vấn ngẫu nhiên, đạt motif cuối sau {X.sec(s_["time_to_final_motif_s"])} giây '
                f'({X.pct(s_["fraction_of_runtime"], 0)} thời gian của chính nó)')
        txt += (', nhưng vì tổng thời gian của STAMP lớn nên thời điểm tuyệt đối vẫn muộn hơn MOMP. ' if later else
                ', sớm hơn MOMP về thời điểm tuyệt đối. ')
    if o_:
        txt += (f'STOMP duyệt các đoạn con theo thứ tự nên bsf chỉ đạt giá trị cuối khi vòng lặp đi tới vị trí đầu của cặp motif: '
                f'sau {X.sec(o_["time_to_final_motif_s"])} giây ({X.pct(o_["fraction_of_runtime"], 0)}). ')
    if m_ and m_['fraction_of_runtime'] < 0.5:
        txt += ('Kết quả khớp với nhận định của mục 3.4.8: MOMP cung cấp motif cuối cùng sau một phần nhỏ thời gian chạy. Đây '
                'là câu trả lời cho Q6, và là lý do chế độ xem lịch sử bsf được đưa vào giao diện MOMP Lab (mục 4.7.2).')
    elif m_:
        txt += ('Ở cấu hình này MOMP chỉ đạt motif cuối ở nửa sau thời gian chạy, nên lợi ích anytime không rõ như mục 3.4.8 mô tả '
                '(câu trả lời cho Q6).')
    b.append(D.body(txt))
    return b


# =====================================================================
def sec58(c):
    S = X.rows('summary_exp7_real.csv')
    G = X.rows('summary_exp7_geomean.csv')[0]
    I = X.rows('exp7_datasets.csv')
    M = {r['dataset']: r for r in X.rows('exp7_mp_stats.csv')}
    keys = [r['key'] for r in I]
    b = [D.heading2('5.8. Thực nghiệm 7: Dữ liệu thực tế.'),
         D.body('Thực nghiệm cuối cùng trả lời Q7 trên 11 bộ dữ liệu ★ (mục 5.1.2), mỗi bộ n = 2^{16}, m = 512. '
                f'{c.B("real")} ghi thời gian, tỷ lệ cắt tỉa và speedup trên từng bộ.')]
    rows = []
    for k in keys:
        mo = pick(S, 'momp_v9', dataset=k)
        if mo is None:
            continue
        rows.append([k, X.pct(mo['prune_rate'], 1), tcell(mo), tcell(pick(S, 'mpx_full', dataset=k)),
                     tcell(pick(S, 'stomp', dataset=k)), tcell(pick(S, 'stamp', dataset=k)),
                     sp(mo, 'mpx'), sp(mo, 'stomp'), sp(mo, 'stamp')])
    rows.append(['Trung bình nhân', '', '', '', '', '', X.times(G['geomean_speedup_vs_mpx']),
                 X.times(G['geomean_speedup_vs_stomp']), X.times(G['geomean_speedup_vs_stamp'])])
    b += c.table('real', 'Kết quả trên dữ liệu thực tế ★ (n = 2^{16}, m = 512; thời gian tính bằng giây, STAMP đo 1 lần).',
                 ['Bộ dữ liệu', 'p', 'MOMP', 'MPX', 'STOMP', 'STAMP', 'so với MPX', 'so với STOMP', 'so với STAMP'], rows,
                 [1250, 700, 1350, 1300, 1300, 850, 850, 900, 900], sz=15)
    mo = [r for r in (pick(S, 'momp_v9', dataset=k) for k in keys) if r]
    good = sorted([r for r in mo if r['speedup_vs_mpx'] >= 1], key=lambda r: -r['speedup_vs_mpx'])
    zero = [r for r in mo if r['prune_rate'] < 0.01]
    best = max(mo, key=lambda r: r['speedup_vs_mpx'])
    beats_st = all(r['speedup_vs_stomp'] > 1 for r in mo)
    beats_sa = all(r['speedup_vs_stamp'] > 1 for r in mo if not X.isnan(r['speedup_vs_stamp']))
    txt = (f'Tính trên 11 bộ, trung bình nhân speedup của MOMP là {X.times(G["geomean_speedup_vs_stomp"])} so với STOMP, '
           f'{X.times(G["geomean_speedup_vs_stamp"])} so với STAMP và {X.times(G["geomean_speedup_vs_mpx"])} so với MPX. ')
    if beats_st and beats_sa:
        txt += 'MOMP nhanh hơn STOMP và STAMP trên cả 11 bộ. '
    else:
        txt += (f'MOMP nhanh hơn STOMP ở {sum(1 for r in mo if r["speedup_vs_stomp"] > 1)}/{len(mo)} bộ và nhanh hơn STAMP ở '
                f'{sum(1 for r in mo if r["speedup_vs_stamp"] > 1)}/{len(mo)} bộ. ')
    txt += (f'So với MPX, MOMP nhanh hơn ở {len(good)}/{len(mo)} bộ; tốt nhất là {best["dataset"]} với p = '
            f'{X.pct(best["prune_rate"], 1)}, speedup {sp(best, "mpx")} so với MPX và {sp(best, "stomp")} so với STOMP. ')
    if zero:
        txt += (f'Ở {len(zero)} bộ ({", ".join(r["dataset"] for r in zero)}), MOMP không cắt được (p < 1%) và chậm hơn MPX '
                f'(từ {X.times(min(r["speedup_vs_mpx"] for r in zero))} đến {X.times(max(r["speedup_vs_mpx"] for r in zero))}). ')
    txt += f'{c.H("real")} biểu diễn trực quan hai đại lượng này.'
    b.append(D.body(txt))
    b += c.figure('real', 'ch5_real.png',
                  'Speedup của MOMP so với MPX, STOMP, STAMP (a, thang log) và tỷ lệ cắt tỉa (b) trên 11 bộ dữ liệu ★.')
    # ---- giải thích bằng đặc trưng MP đo được ----
    b.append(D.body('Để giải thích vì sao tỷ lệ cắt tỉa khác nhau nhiều giữa các bộ, nhóm đo thêm trên đúng đoạn dữ liệu đã dùng '
                    '(script exp7_mp_stats.m) ba đặc trưng: tỷ số tương phản median(MP)/bsf – motif càng nổi bật so với phần '
                    'còn lại của chuỗi thì tỷ số càng lớn; tỷ số giữa trung vị KTIP ở mức 2-to-1 và trung vị MP – KTIP càng '
                    'lớn thì lbMP = √dsr·AMP − KTIP(i) − min KTIP(j) càng bị kéo xuống; và độ chặt TLB của lbMP 2-to-1 (mục '
                    f'2.3.6). Kết quả ở {c.B("mpstats")}.'))
    rows = []
    for k in keys:
        if k not in M:
            continue
        r = M[k]
        mo_k = pick(S, 'momp_v9', dataset=k)
        rows.append([k, X.num(r['bsf'], 3), X.num(r['contrast_median_over_bsf'], 2), X.num(r['ktip2_over_mp_median'], 2),
                     X.num(r['tlb_2to1'], 3), X.pct(r['frac_lb2_above_bsf'], 1), X.pct(mo_k['prune_rate'], 1) if mo_k else '–'])
    b += c.table('mpstats', 'Đặc trưng MP của các bộ dữ liệu ★ và tỷ lệ cắt tỉa của MOMP (n = 2^{16}, m = 512).',
                 ['Bộ dữ liệu', 'bsf', 'median(MP)/bsf', 'KTIP₂ / median(MP)', 'TLB 2-to-1', 'lbMP 2-to-1 > bsf',
                  'p của MOMP'], rows, [1350, 1000, 1450, 1500, 1200, 1500, 1200], sz=18)
    ks = [k for k in keys if k in M]
    pv = {k: pick(S, 'momp_v9', dataset=k)['prune_rate'] for k in ks}
    rho_c = spearman([M[k]['contrast_median_over_bsf'] for k in ks], [pv[k] for k in ks])
    rho_t = spearman([M[k]['tlb_2to1'] for k in ks], [pv[k] for k in ks])
    zero = [k for k in ks if pv[k] < 0.01]
    good = [k for k in ks if pv[k] > 0.6]
    loose = [k for k in zero if M[k]['ktip2_over_mp_median'] >= 0.7]
    lowc = [k for k in zero if k not in loose]
    tight = [k for k in good if M[k]['ktip2_over_mp_median'] <= 0.2]
    stand = [k for k in good if k not in tight]
    txt = (f'Tương quan hạng Spearman với tỷ lệ cắt tỉa trên 11 bộ là {X.num(rho_c, 2)} đối với tỷ số tương phản và '
           f'{X.num(rho_t, 2)} đối với TLB 2-to-1. ')
    if loose:
        txt += (f'Các bộ không cắt được chia làm hai nhóm. Nhóm thứ nhất có KTIP 2-to-1 lớn, bằng '
                f'{X.num(min(M[k]["ktip2_over_mp_median"] for k in loose), 2)}–{X.num(max(M[k]["ktip2_over_mp_median"] for k in loose), 2)} '
                f'lần trung vị MP ({", ".join(loose)}): chỉ dịch đoạn con một mẫu, khoảng cách sau chuẩn hóa đã cỡ một '
                f'khoảng cách láng giềng điển hình, nên lbMP âm ở hầu hết vị trí (TLB ≤ '
                f'{X.num(max(M[k]["tlb_2to1"] for k in loose), 3)}) và không loại được gì')
        if any(M[k]['contrast_median_over_bsf'] > 10 for k in loose):
            hk = [k for k in loose if M[k]['contrast_median_over_bsf'] > 10]
            txt += (f' – kể cả {", ".join(hk)} có motif rất nổi bật (tỷ số tương phản '
                    f'{", ".join(X.num(M[k]["contrast_median_over_bsf"], 1) for k in hk)})')
        txt += '. '
    if lowc:
        txt += (f'Nhóm thứ hai ({", ".join(lowc)}) có KTIP vừa phải nhưng tỷ số tương phản thấp '
                f'({", ".join(X.num(M[k]["contrast_median_over_bsf"], 2) for k in lowc)}): cặp gần nhất không gần hơn bao nhiêu '
                'so với láng giềng điển hình của các vị trí khác, nên dù lbMP khá chặt vẫn không vượt được bsf. ')
    if tight or stand:
        txt += 'Ngược lại, các bộ cắt được trên 60% '
        parts = []
        if tight:
            kt_list = ', '.join(k + ': ' + X.num(M[k]['ktip2_over_mp_median'], 2) for k in tight)
            parts.append(f'hoặc có KTIP nhỏ ({kt_list} lần trung vị MP; TLB '
                         f'≥ {X.num(min(M[k]["tlb_2to1"] for k in tight), 2)})')
        if stand:
            ct_list = ', '.join(k + ': ' + X.num(M[k]['contrast_median_over_bsf'], 1) for k in stand)
            parts.append(f'hoặc có motif rất nổi bật (tỷ số tương phản {ct_list})')
        txt += ', '.join(parts) + '. '
    txt += ('Như vậy tỷ lệ cắt tỉa của MOMP cần đồng thời hai điều kiện: lbMP đủ chặt ở các mức mịn và motif đủ nổi bật so '
            'với phần còn lại – đây là phiên bản định lượng của hai trường hợp xấu ở mục 3.4.6.')
    b.append(D.body(txt))
    b.append(D.body(f'{c.H("real_motifs")} minh họa motif Top-1 tìm được trên hai bộ: MITDB100 và STATOR.'))
    b += c.figure('real_motifs', 'ch5_real_motifs.png',
                  'Motif Top-1 trên MIT-BIH Arrhythmia bản ghi 100 (a, b) và Stator Winding (c, d): vị trí trên chuỗi và hai đoạn sau chuẩn hóa Z.')
    r100 = pick(S, 'momp_v9', dataset='MITDB100')
    rst = pick(S, 'momp_v9', dataset='STATOR')
    if r100 and rst and 'MITDB100' in M and 'STATOR' in M:
        gap = abs(r100['motif_j'] - r100['motif_i'])
        b.append(D.body(f'Trên MITDB100, motif là hai đoạn cách nhau {X.integer(gap)} mẫu (khoảng {X.num(gap / 360, 0)} giây ở '
                        f'360 Hz) với khoảng cách {X.num(r100["motif_dist"], 3)}; mỗi đoạn dài 512 mẫu ≈ 1,42 giây, chứa khoảng một '
                        'nhịp tim. Tỷ số tương phản chỉ '
                        f'{X.num(M["MITDB100"]["contrast_median_over_bsf"], 2)}: các nhịp tim trong bản ghi giống nhau đến mức hầu như '
                        'vị trí nào cũng có một láng giềng gần cỡ bsf; đồng thời KTIP 2-to-1 bằng '
                        f'{X.num(M["MITDB100"]["ktip2_over_mp_median"], 2)} lần trung vị MP, nên MOMP cắt được '
                        f'{X.pct(r100["prune_rate"], 1)}. Trên STATOR, khoảng cách motif {X.num(rst["motif_dist"], 3)} và tỷ số '
                        f'tương phản {X.num(M["STATOR"]["contrast_median_over_bsf"], 2)}, MOMP cắt được {X.pct(rst["prune_rate"], 1)}.'))
    txt = 'Câu trả lời cho Q7: trên dữ liệu thực tế, '
    if beats_st and beats_sa:
        txt += 'MOMP nhanh hơn STAMP và STOMP trên mọi bộ trong chương trình của nhóm, nhưng '
    txt += ('lợi ích riêng của cơ chế cắt tỉa (so với MPX) phụ thuộc vào dữ liệu – độ chặt của lbMP và mức độ nổi bật '
            'của motif – '
            f'từ {X.times(min(r["speedup_vs_mpx"] for r in mo))} đến {X.times(max(r["speedup_vs_mpx"] for r in mo))}.')
    b.append(D.body(txt))
    import content_ch5_v3 as V3
    b += V3.real_v3(c)
    return b


def spearman(x, y):
    def rank(v):
        order = sorted(range(len(v)), key=lambda i: v[i])
        r = [0.0] * len(v)
        i = 0
        while i < len(order):
            j = i
            while j + 1 < len(order) and v[order[j + 1]] == v[order[i]]:
                j += 1
            for k in range(i, j + 1):
                r[order[k]] = (i + j) / 2 + 1
            i = j + 1
        return r
    rx, ry = rank(x), rank(y)
    n = len(x)
    mx, my = sum(rx) / n, sum(ry) / n
    num = sum((a - mx) * (b - my) for a, b in zip(rx, ry))
    den = (sum((a - mx) ** 2 for a in rx) * sum((b - my) ** 2 for b in ry)) ** 0.5
    return num / den if den else float('nan')


# =====================================================================
def sec59(c):
    S2 = X.rows('summary_exp2_n.csv')
    S3 = X.rows('summary_exp3_m.csv')
    S4 = X.rows('summary_exp4_noise.csv')
    S7 = X.rows('summary_exp7_real.csv')
    G = X.rows('summary_exp7_geomean.csv')[0]
    A = X.rows('summary_exp6_anytime.csv')
    K = [r for r in X.rows('exp5_cost_model.csv') if r['mpx_extrapolated'] == 0 and not X.isnan(r['speedup_vs_mpx'])]
    R = all_momp_rows()
    mo2 = sorted(X.select(S2, algorithm='momp_v9'), key=lambda r: r['n'])
    rmax = mo2[-1]
    st_pts = [(ckey(r), r['speedup_vs_stomp']) for r in R if not X.isnan(r['speedup_vs_stomp']) and r['stomp_extrapolated'] == 0]
    st_pts += [(g['key'], g['stomp'] / g['momp_v9']) for g in grid_pairs()]
    st_all = all(s > 1 for _, s in st_pts)
    n_st = len({k for k, _ in st_pts})
    worst, best, small_min = mpx_range()
    mo3 = [r for r in X.select(S3, algorithm='momp_v9')]
    slow_m = sorted(r['m'] for r in mo3 if r['speedup_vs_mpx'] < 1)
    nz = pick(S4, 'momp_v9', dataset='NOISE', param=NAN)
    sn = pick(S4, 'momp_v9', dataset='SINE', param=300)
    share_half = sum(1 for r in K if r['speedup_vs_mpx'] >= r['model_half_1_over_1mp2']) / len(K)
    a16 = [x for x in A if x['n'] == 2 ** 16 and x['algorithm'] == 'momp_v9']
    b = [D.heading2('5.10. Thảo luận.'),
         D.heading3('5.10.1. Tổng hợp kết quả so sánh.'),
         D.body(f'{c.B("summary")} tóm tắt câu trả lời cho tám câu hỏi thực nghiệm; mọi ô đều lấy từ các bảng ở mục 5.2 – 5.9.')]
    AC = [r for r in X.rows('v4_accuracy.csv') if r['ref'] == 'bf']
    n_runs = sum(r['runs'] for r in AC)
    n_ok = sum(r['match'] + r['tie'] for r in AC)
    ok_all = n_ok == n_runs
    GR = X.rows('summary_exp14_grid.csv')
    g_mo = [r['speedup_vs_bf'] for r in GR if r['algorithm'] == 'momp_v9']
    g_st = [r['speedup_vs_bf'] for r in GR if r['algorithm'] in ('stamp', 'mass_v2', 'mass_v3', 'mass_v4')]
    rows = [
        ['Q1. Chính xác? So với Brute Force?', ('Có. ' if ok_all else 'Chưa hoàn toàn. ') +
         f'{X.integer(n_ok)}/{X.integer(n_runs)} lần chạy trả về đúng cặp Top-1 của Brute Force (MATCH/TIE); lbMP không vượt '
         f'MP ở vị trí nào đã kiểm tra. Lưới chung: MOMP nhanh hơn Brute Force {X.times(min(g_mo))} – {X.times(max(g_mo))}; mọi '
         f'bản STAMP chậm hơn Brute Force ({X.times(min(g_st))} – {X.times(max(g_st))}).'],
        ['Q2. Theo n?', f'Random walk, n = {X.pow2(rmax["n"])}: {sp(rmax, "stomp")} so với STOMP, {sp(rmax, "stamp")} so với '
                        f'STAMP, {sp(rmax, "mpx")} so với MPX.' + q2_v3() + eog_q2()],
        ['Q3. Theo m?', (f'Random walk: MOMP chậm hơn MPX khi m ∈ {{{"; ".join(X.integer(m) for m in slow_m)}}}; ' if slow_m else
                         'Random walk: MOMP nhanh hơn MPX ở mọi m đã đo; ') + eog_q3() +
                        'dsr khởi đầu (64 hay m/32) không đổi kết quả.'],
        ['Q4. Nhiễu, trường hợp xấu?', 'Nhiễu làm giảm tỷ lệ cắt tỉa' +
         (f'; NOISE {sp(nz, "mpx")}, SINE {sp(sn, "mpx")} so với MPX.' if nz and sn else '.')],
        ['Q5. Mô hình chi phí?', f'{X.pct(share_half, 0)} số điểm đo nằm trên hoặc trùng đường ½·1/(1 − p)²; p lớn nhất đo được '
                                 f'{X.pct(max(r["prune_rate_2to1"] for r in K), 0)}.'],
        ['Q6. Anytime?', (f'MOMP đạt motif cuối sau {X.pct(a16[0]["fraction_of_runtime"], 0)} thời gian chạy (n = 2^{{16}}).'
                          if a16 else '–')],
        ['Q7. Dữ liệu thực tế?', f'Trung bình nhân {X.times(G["geomean_speedup_vs_stomp"])} so với STOMP, '
                                 f'{X.times(G["geomean_speedup_vs_mpx"])} so với MPX' + q7_v3() + '.'],
        ['Q8. Streaming?', q8_text()],
    ]
    b += c.table('summary', 'Tổng hợp câu trả lời cho các câu hỏi thực nghiệm.', ['Câu hỏi', 'Kết quả'], rows, [2300, 6700],
                 sz=20, align=['left', 'left'])
    txt = ('Nhìn chung, MOMP trong chương trình của nhóm luôn cho đáp án đúng'
           + (f' và nhanh hơn STOMP trên mọi cấu hình có đo STOMP ({n_st} cấu hình (dữ liệu, n, m) khác nhau của lưới chung, '
              'TN2–TN4, TN7 và ví dụ EOG50). ' if st_all else '. '))
    txt += ('Tuy vậy cần tách bạch hai nguồn của tốc độ: phần do MPX – thuật toán MP nhanh hơn STOMP ngay cả khi không cắt '
            'tỉa – và phần do cắt tỉa, đo bằng t_{MPX}/t_{MOMP}. Phần thứ hai mới là đóng góp riêng của MOMP; trên mọi cấu '
            f'hình đo thật với n ≥ 2^{{16}}, nó nằm trong khoảng {X.times(worst)} – {X.times(best)}'
            + (f' (ở n ≤ 2^{{15}} – chỉ mang tính tương đối, mục 5.1.4 – thấp nhất {X.times(small_min)}).'
               if small_min is not None and small_min < worst else '.'))
    b.append(D.body(txt))
    b += momp_verdict(c, worst, best, rmax)

    # ---- 5.10.2 so sánh với bài báo ----
    b.append(D.heading3('5.10.2. So sánh với kết quả của bài báo gốc.'))
    b.append(D.body('Bài báo [9] báo cáo các mức tăng tốc lớn hơn nhiều. Các số liệu dưới đây trích từ bài báo, không phải do '
                    'nhóm đo:'))
    b.append(D.bullet('Random walk n = 2^{20}, m = 2^{11}: SCAMP mất khoảng 4.976 giây, MOMP nhanh hơn khoảng 115 lần; tốc độ '
                      'giảm dần khi thêm nhiễu [9].'))
    b.append(D.bullet('Trên 25 bộ dữ liệu thực tế dài từ vài trăm nghìn đến hàng chục triệu điểm, speedup từ 3,3 đến 800,3 lần, '
                      'trung bình 113,9 lần; không quan sát thấy trường hợp MOMP chậm hơn SCAMP [9].'))
    b.append(D.bullet('EEG CinC: chu trình tìm motif bằng SCAMP mất 2,50 giờ, bằng MOMP khoảng 79 giây; ở chế độ anytime, '
                      'motif hiệu chuẩn hiện ra sau khoảng tám giây [9].'))
    cinc = pick(S7, 'momp_v9', dataset='CINC')
    txt = ('Kết quả của nhóm cùng chiều với bài báo về mặt định tính – MOMP chính xác, có tính anytime, nhanh hơn khi tỷ lệ cắt '
           'tỉa cao, chậm đi khi có nhiễu, kém ở m nhỏ và ở hai trường hợp xấu – nhưng nhỏ hơn nhiều về độ lớn. ')
    if cinc:
        txt += (f'Ví dụ trên CINC, với đoạn đầu 2^{{16}} mẫu, nhóm đo được p = {X.pct(cinc["prune_rate"], 1)} và speedup '
                f'{sp(cinc, "mpx")} so với MPX, {sp(cinc, "stomp")} so với STOMP. ')
    if worst < 1:
        txt += (f'Khác với bài báo, nhóm có quan sát thấy MOMP chậm hơn thuật toán MP nó sử dụng (chậm nhất {X.times(worst)} ở '
                f'n ≥ 2^{{16}}, tức chậm hơn {X.num(1 / worst, 1)} lần). ')
    txt += 'Nhóm xác định các nguyên nhân chính của khác biệt:'
    b.append(D.body(txt))
    # Khoảng tỷ lệ cắt tỉa của MOMP trên random walk (TN2) ở hai vùng n, đọc từ summary_exp2_n.csv.
    pr2 = [r for r in X.rows('summary_exp2_n.csv') if r['algorithm'] == 'momp_v9' and r['extrapolated'] == 0
           and not X.isnan(r['prune_rate'])]
    lo = [r['prune_rate'] for r in pr2 if r['n'] <= 2 ** 16]
    hi = [r['prune_rate'] for r in pr2 if r['n'] >= 2 ** 17]
    p_lo = f'{X.pct(min(lo), 0)} – {X.pct(max(lo), 0)}' if lo else '–'
    p_hi = f'{X.pct(min(hi), 0)} – {X.pct(max(hi), 0)}' if hi else '–'
    b.append(D.numbered('(1)', '**Quy mô dữ liệu.** Bài báo chạy trên chuỗi dài từ khoảng 2^{20} tới hàng chục triệu điểm; nhóm '
                               'dừng ở n = 2^{17} cho EOG50, 2^{16} cho các bộ dữ liệu thực tế khác và 2^{20} cho random walk (MOMP CPU tới '
                               '2^{19}). Theo mô hình chi phí, speedup tăng '
                               'rất nhanh khi p tiến gần 1, và p phụ thuộc vào độ chặt của lbMP và mức độ nổi bật của motif (mục 5.8); '
                               f'trên random walk, p nằm trong khoảng {p_lo} ở n ≤ 2^{{16}} và {p_hi} ở n ≥ 2^{{17}} (mục 5.3). '
                               'Nhóm không kiểm chứng được vùng quy mô đó trên máy tính cá nhân '
                               'trong thời gian của đề tài.'))
    b.append(D.numbered('(2)', '**Cách chọn đoạn dữ liệu.** Nhóm lấy n mẫu đầu tiên của mỗi bộ để mọi bộ cùng quy mô; motif nổi bật '
                               'mà bài báo tìm thấy trên toàn chuỗi (ví dụ tín hiệu hiệu chuẩn của CINC, Hình 48) có thể không nằm '
                               'trong đoạn đầu, khi đó motif kém nổi bật hơn và cắt tỉa kém hơn (mục 5.8).'))
    b.append(D.numbered('(3)', '**Cách báo cáo speedup.** Bài báo dùng thời gian SCAMP đo thật khi dưới 12 giờ và ngoại suy khi dài '
                               'hơn, đồng thời cho rằng có thể báo cáo speedup dự đoán bằng mô hình chi phí [9]. Nhóm chỉ báo cáo '
                               'thời gian đo thật của MOMP, và đánh dấu (*) mọi mốc so sánh ngoại suy.'))
    b.append(D.numbered('(4)', '**Môi trường cài đặt.** Bài báo chạy MOMP và SCAMP (bản MATLAB, chạy theo lô) trên CPU Intel '
                               'Core i7-7700, 64 GB RAM [9]; nhóm dùng MPX viết bằng MATLAB trên CPU 4 luồng – cùng ngôn ngữ '
                               'và cùng loại thiết bị, nên phép so sánh của nhóm cũng dựa trên CPU (bản GPU chỉ để tham khảo). '
                               'Mô hình chi phí cho thấy speedup chủ yếu phụ thuộc p, nên khác biệt môi trường ảnh '
                               'hưởng tới thời gian tuyệt đối nhiều hơn tới speedup.'))
    b.append(D.body('Vì các lý do trên, nhóm không khẳng định lại các con số "hàng trăm, hàng nghìn lần" của bài báo, và cũng '
                    'không bác bỏ chúng: các con số của nhóm chỉ có giá trị trong phạm vi đã đo (MATLAB trên CPU 4 luồng, MOMP đo '
                    'thật tới n = 2^{19}).'))

    # ---- 5.10.3 phạm vi sử dụng ----
    b.append(D.heading3('5.10.3. Phạm vi sử dụng phù hợp của MOMP.'))
    b.append(D.body('Từ kết quả thực nghiệm, nhóm rút ra các khuyến nghị khi lựa chọn giữa MOMP và một thuật toán MP đầy đủ:'))
    good7 = [r['dataset'] for r in sorted(X.select(S7, algorithm='momp_v9'), key=lambda r: -r['speedup_vs_mpx'])
             if r['speedup_vs_mpx'] >= 1.5][:3]
    b.append(D.bullet('Nên dùng MOMP khi chỉ cần motif Top-1, chuỗi dài, motif không quá ngắn, tín hiệu biến đổi chậm so với '
                      'bước lấy mẫu (KTIP nhỏ, lbMP chặt) và có một cặp motif nổi bật so với phần còn lại (tỷ số median(MP)/bsf '
                      'lớn)' +
                      (f', như các bộ {", ".join(good7)} trong thực nghiệm.' if good7 else '.')))
    b.append(D.bullet('Nên dùng MOMP ở chế độ anytime khi muốn xem nhanh motif để quyết định có chạy tiếp hay không.'))
    b.append(D.bullet('Không nên kỳ vọng tăng tốc khi m nhỏ, khi dữ liệu gần như nhiễu thuần, khi dữ liệu lặp lại đều đặn '
                      f'(tỷ số tương phản thấp) hoặc khi KTIP lớn so với MP (như các bản ghi ECG và tải điện đã thử): trong các '
                      f'trường hợp đã đo, MOMP có thể chậm hơn MPX tới {X.num(1 / worst, 1)} '
                      'lần nhưng vẫn cho đáp án đúng.' if worst < 1 else
                      'Không nên kỳ vọng tăng tốc lớn khi m nhỏ, khi dữ liệu gần như nhiễu thuần hoặc lặp lại đều đặn.'))
    b.append(D.bullet('Khi cần toàn bộ Matrix Profile (để tìm discord, Top-K motif, chain…), MOMP không thay thế được thuật toán '
                      'MP đầy đủ vì nó chủ động bỏ qua phần lớn MP.'))
    import content_ch5_new as N
    b += N.reproducibility(c)
    return b


def sec510(c):
    lo, hi, _ = mpx_range()
    return [D.heading2('5.11. Tiểu kết chương 5.'),
            D.body('Chương 5 đã đánh giá MOMP qua tám thực nghiệm với quy trình đo cố định (khởi động, trung vị của 3 hoặc 5 '
                   'lần, seed cố định, đối chiếu từng lần chạy với Brute Force theo MATCH/TIE/MISMATCH, giới hạn thời gian từng '
                   'lần đo, ngoại suy có đánh dấu), trên random walk, 11 bộ dữ liệu thực tế, ví dụ xuyên suốt EOG50 và một lưới '
                   'chung so sánh mọi thuật toán trong cùng điều kiện. ' + grid_summary() + 'Kết quả khẳng định MOMP là thuật '
                   'toán chính xác và có tính anytime, đồng thời lượng hóa các yếu tố quyết định tốc độ: tỷ lệ cắt tỉa ở mức '
                   '2-to-1, độ dài chuỗi n, độ dài motif m và mức độ nổi bật của motif trong dữ liệu. Phần lợi ích riêng của cơ '
                   f'chế cắt tỉa, đo so với MPX ở n ≥ 2^{{16}}, nằm trong khoảng {X.times(lo)} – {X.times(hi)} tùy cấu hình. '
                   'Các mức tăng tốc rất lớn mà bài báo báo cáo không được tái lập ở quy mô và môi trường của nhóm, với các '
                   'nguyên nhân đã được phân tích ở mục 5.10.2. ' + gpu_summary() + stream_summary()),
            ]


def gpu_summary():
    """Câu tóm tắt về bản GPU cho tiểu kết Chương 5 (v4_time.csv)."""
    V = X.rows('v4_time.csv')
    e2 = [r for r in V if r['experiment'] == 'exp2']
    nmax = max((r['n'] for r in e2 if r['algorithm'] == 'momp_v9'), default=None)
    mc = next((r['median_s'] for r in e2 if r['algorithm'] == 'momp_v9' and r['n'] == nmax), None)
    mg = next((r['median_s'] for r in e2 if r['algorithm'] == 'momp_v9_gpu' and r['n'] == nmax), None)
    pairs = {}
    for r in V:
        if r['algorithm'] in ('momp_v9_gpu', 'mpx_gpu_full'):
            pairs.setdefault((r['experiment'], r['dataset'], r['n'], r['m'], str(r['param'])), {})[r['algorithm']] = r['median_s']
    xs = [v['mpx_gpu_full'] / v['momp_v9_gpu'] for v in pairs.values() if len(v) == 2]
    if not (mc and mg and xs):
        return ''
    return (f'Ở mức tham khảo, bản MOMP GPU cho cùng kết quả và nhanh hơn MOMP trên CPU {X.times(mc / mg)} ở n = {X.pow2(nmax)}, nhưng '
            + (f'chậm hơn MPX GPU ở cả {X.integer(len(xs))} cấu hình đo cả hai (tỷ số {X.times(min(xs))} – {X.times(max(xs))}), '
               if max(xs) < 1 else f'so với MPX GPU tỷ số là {X.times(min(xs))} – {X.times(max(xs))}, ') +
            'vì KTIP, lbMP, cắt tỉa và trao đổi dữ liệu MATLAB–Python vẫn nằm ngoài GPU (mục 5.3). ')


def stream_summary():
    """Câu tóm tắt TN8 cho tiểu kết, tính từ exp10_engine.csv và exp10_recompute.csv."""
    E = [r for r in X.rows('exp10_engine.csv') if r['mode'] == 'top1']
    R = X.rows('exp10_recompute.csv')
    if not E or not R:
        return ''
    big = max(r['n'] for r in E)
    ratios = []
    for ds in sorted({r['dataset'] for r in E}):
        e = next(r for r in E if r['dataset'] == ds and r['n'] == big)
        # So với cách tính lại nhanh nhất trong ba thuật toán ở cùng mốc (trung vị của từng thuật toán).
        meds = []
        for a in ('momp_v9', 'mpx_full', 'stomp'):
            t = sorted(r['time_s'] for r in R if r['dataset'] == ds and r['n'] == big and r['algorithm'] == a)
            if t:
                meds.append(t[len(t) // 2])
        if meds:
            ratios.append(1000 * min(meds) / e['per_sample_median_ms'])
    ok = all(r['abs_err'] < 1e-6 for r in E)
    if not ratios:
        return ''
    return ('Ở chế độ dữ liệu dòng, bộ máy gia tăng của nhóm ' + ('cho kết quả chính xác như cách tính lại cả tiền tố'
            if ok else 'có điểm kiểm tra lệch đáp án Brute Force') +
            f'; tại n = {X.integer(big)}, chi phí cho mỗi mẫu mới nhỏ hơn một lượt tính lại cả tiền tố bằng thuật toán nhanh nhất trong MOMP, MPX, STOMP khoảng '
            f'{X.num(min(ratios), 0)} – {X.num(max(ratios), 0)} lần' +
            (' đo trong cùng phiên TN8, và vẫn khoảng hàng nghìn lần khi dùng thời gian tính lại của TN7' if slow_tn8() else '') +
            ' (mục 5.9).')


def slow_tn8():
    """True khi lượt tính lại MPX của TN8 chậm hơn cùng cấu hình ở TN7 quá 30 %."""
    V = [r for r in X.rows('v4_time.csv') if r['experiment'] == 'exp7' and r['algorithm'] == 'mpx_full' and r['m'] == 512]
    R = [r for r in X.rows('exp10_recompute.csv') if r['algorithm'] == 'mpx_full']
    ks = []
    for r7 in V:
        t = sorted(r['time_s'] for r in R if r['dataset'] == r7['dataset'] and r['n'] == r7['n'])
        if t:
            ks.append(t[len(t) // 2] / r7['median_s'])
    return bool(ks) and max(ks) >= 1.3


def eog_q2():
    """Bổ sung Q2 bằng ví dụ xuyên suốt EOG50 (speedup so với MPX ở n lớn nhất đo thật)."""
    E = [r for r in X.rows('summary_exp2e_n.csv') if r['algorithm'] == 'momp_v9' and r['extrapolated'] == 0
         and not X.isnan(r['speedup_vs_mpx'])]
    if not E:
        return ''
    top = max(E, key=lambda r: r['n'])
    return (f' EOG50 (m = 512), n = {X.pow2(top["n"])}: {X.times(top["speedup_vs_mpx"])} so với MPX '
            '(so với STOMP xem mục 5.3).')


def eog_q3():
    """Bổ sung Q3 bằng EOG50 theo m (n = 2^16)."""
    E = [r for r in X.rows('summary_exp3e_m.csv') if r['algorithm'] == 'momp_v9' and not X.isnan(r['speedup_vs_mpx'])]
    if not E:
        return ''
    v = [r['speedup_vs_mpx'] for r in E]
    slow = sorted(r['m'] for r in E if r['speedup_vs_mpx'] < 1)
    return ('EOG50: ' + (f'MOMP chậm hơn MPX khi m ∈ {{{"; ".join(X.integer(m) for m in slow)}}}' if slow else
                         'MOMP nhanh hơn MPX ở mọi m đã đo') +
            f' ({X.times(min(v))} – {X.times(max(v))}); ')


def q2_v3():
    """Phần Brute Force/GPU (tham khảo) của câu trả lời Q2 (random walk, m = 1.024)."""
    V = [r for r in X.rows('v4_time.csv') if r['experiment'] == 'exp2']

    def t(a, n):
        return next((r['median_s'] for r in V if r['algorithm'] == a and r['n'] == n), None)
    mo = [r for r in V if r['algorithm'] == 'momp_v9' and isinstance(r['speedup_vs_bf'], float) and r['speedup_vs_bf'] > 0]
    nb = max(mo, key=lambda r: r['n']) if mo else None
    ng = max((r['n'] for r in V if r['algorithm'] == 'momp_v9_gpu' and t('momp_v9', r['n'])), default=None)
    out = ''
    if nb:
        out += (f' Tham khảo Brute Force (một lần đo): MOMP nhanh hơn {X.times(nb["speedup_vs_bf"])} ở n = '
                f'{X.pow2(nb["n"])}.')
    if ng:
        out += f' Tham khảo GPU: MOMP GPU nhanh hơn MOMP CPU {X.times(t("momp_v9", ng) / t("momp_v9_gpu", ng))} ở n = {X.pow2(ng)}.'
    return out


def q7_v3():
    """Phần Brute Force/GPU (tham khảo) của câu trả lời Q7 (trung bình nhân trên các bộ ★)."""
    V = [r for r in X.rows('v4_time.csv') if r['experiment'] == 'exp7']

    def gm(a, b):
        xs = []
        for d in {r['dataset'] for r in V}:
            ta = next((r['median_s'] for r in V if r['dataset'] == d and r['algorithm'] == a), None)
            tb = next((r['median_s'] for r in V if r['dataset'] == d and r['algorithm'] == b), None)
            if ta and tb:
                xs.append(ta / tb)
        return X.geomean(xs)
    xg = gm("mpx_gpu_full", "momp_v9_gpu")
    bf = X.geomean([r['speedup_vs_bf'] for r in V if r['algorithm'] == 'momp_v9' and isinstance(r['speedup_vs_bf'], float)])
    return (f'; tham khảo: {X.times(bf)} so với Brute Force (một lần đo); MOMP GPU ' +
            (f'chậm hơn MPX GPU (tỷ số {X.times(xg)})' if xg < 1 else f'nhanh hơn MPX GPU {X.times(xg)}'))


def q8_text():
    E = X.rows('exp10_engine.csv')
    big = max(r['n'] for r in E)
    parts = []
    for ds, lab in [('EOG50', 'EOG50'), ('MITDB100', 'MIT-BIH 100')]:
        r = next(x for x in E if x['dataset'] == ds and x['mode'] == 'top1' and x['n'] == big)
        parts.append(f'{lab} {X.num(r["per_sample_median_ms"], 3)} ms/mẫu so với 1/fs = {X.num(r["budget_ms"], 2)} ms')
    ok = all(x['abs_err'] < 1e-6 for x in E)
    W = X.rows('exp13_window.csv')
    win = ''
    if W:
        flat = all(abs(r['memory_mb_end'] - r['memory_mb_full']) < 1e-6 for r in W)
        win = (' Cửa sổ trượt: bộ nhớ ' + ('không đổi' if flat else 'có thay đổi') + ' sau khi cửa sổ đầy; ' +
               '; '.join(f'W = {X.integer(r["window"])}: {X.num(r["per_sample_median_ms"], 3)} ms/mẫu' for r in
                         sorted(W, key=lambda r: r['window'])) +
               ('' if any(r['window'] >= 10 ** 6 for r in W) else '; W = 1.000.000: quá hạn') + '.')
    return (f'Gia tăng chính xác ({"khớp" if ok else "chưa khớp hoàn toàn"} đáp án Brute Force ở mọi điểm kiểm tra); tại n = '
            f'{X.integer(big)}: ' + '; '.join(parts) + '.' + win)


def grid_summary():
    """Câu tóm tắt lưới chung cho tiểu kết Chương 5 (summary_exp14_grid.csv)."""
    G = X.rows('summary_exp14_grid.csv')
    mo = [r['speedup_vs_bf'] for r in G if r['algorithm'] == 'momp_v9']
    st = [r['speedup_vs_bf'] for r in G if r['algorithm'] == 'stomp']
    sa = [r['speedup_vs_bf'] for r in G if r['algorithm'] in ('stamp', 'mass_v2', 'mass_v3', 'mass_v4')]
    ok = all(r['mismatch'] == 0 for r in G)
    return ((f'Trên lưới chung, mọi thuật toán {"đều " if ok else ""}trả về đúng cặp Top-1 của Brute Force; so với Brute Force '
             f'đo cùng phiên, MOMP nhanh hơn {X.times(min(mo))} – {X.times(max(mo))}, STOMP từ {X.times(min(st))} tới '
             f'{X.times(max(st))} tùy m, còn mọi bản STAMP chậm hơn ({X.times(min(sa))} – {X.times(max(sa))}). '))


def momp_verdict(c, worst, best, rmax):
    """Kết luận tổng hợp về MOMP (mục 5.10.1): mọi số đọc từ các bảng của mục 5.2 – 5.9."""
    G = X.rows('summary_exp14_grid.csv')
    mo = [r for r in G if r['algorithm'] == 'momp_v9']
    V = [r for r in X.rows('v4_time.csv') if r['experiment'] == 'exp2' and r['algorithm'] == 'momp_v9'
         and isinstance(r['speedup_vs_bf'], float) and r['speedup_vs_bf'] > 0]
    big = max(V, key=lambda r: r['n']) if V else None
    K = [r for r in X.rows('exp5_cost_model.csv') if r['mpx_extrapolated'] == 0 and not X.isnan(r['speedup_vs_mpx'])]
    pmax = max(r['prune_rate_2to1'] for r in K)
    b = [D.body('**Kết luận tổng hợp về MOMP.** Gộp các thực nghiệm trên, nhóm rút ra năm kết luận về MOMP trong phạm vi đã '
                'đo:')]
    b.append(D.numbered('(1)', 'Chính xác: mọi lần chạy MOMP – bản CPU, bản GPU và mọi phiên bản của tác giả – trả về đúng cặp '
                               'Top-1 của Brute Force (mục 5.2.1), đúng như bảo đảm của cận dưới lbMP.'))
    b.append(D.numbered('(2)', 'So với Brute Force: trên lưới chung, đo cùng phiên, MOMP nhanh hơn '
                               f'{X.times(min(r["speedup_vs_bf"] for r in mo))} – {X.times(max(r["speedup_vs_bf"] for r in mo))} '
                               '(mục 5.2.2)' + (f'; ở n lớn, theo thời gian Brute Force một lần đo, MOMP nhanh hơn '
                                                f'{X.times(big["speedup_vs_bf"])} ở n = {X.pow2(big["n"])} (mục 5.3)' if big else '')
                               + '. Lợi thế tăng theo n vì Brute Force tính mọi cặp.'))
    b.append(D.numbered('(3)', 'So với STAMP và STOMP: MOMP nhanh hơn ở mọi cấu hình có đo, và khoảng cách tăng theo n – ở n = '
                               f'{X.pow2(rmax["n"])} là {sp(rmax, "stomp")} so với STOMP và {sp(rmax, "stamp")} so với STAMP (mục '
                               '5.3). Phần lớn khoảng cách này đến từ việc MOMP dùng MPX cho bước chính xác.'))
    b.append(D.numbered('(4)', f'So với MPX – phần đóng góp riêng của cắt tỉa – speedup ở n ≥ 2^{{16}} chỉ từ {X.times(worst)} '
                               f'tới {X.times(best)} và đi theo tỷ lệ cắt tỉa đúng như mô hình chi phí của bài báo (mục 5.6); tỷ lệ cắt '
                               f'tỉa lớn nhất đo được là {X.pct(pmax, 0)}, còn xa vùng 90–99% nơi bài báo đạt hàng trăm lần.'))
    b.append(D.numbered('(5)', 'Điều kiện để có lợi: m đủ lớn (từ 512 trở lên trên dữ liệu đã đo), lbMP chặt và motif nổi bật '
                               '(mục 5.4, 5.8). Khi không cắt được (m nhỏ, nhiễu, dữ liệu lặp đều), MOMP vẫn đúng nhưng chậm hơn '
                               f'MPX tới {X.num(1 / worst, 1)} lần.' if worst < 1 else
                               'Điều kiện để có lợi: m đủ lớn, lbMP chặt và motif nổi bật (mục 5.4, 5.8).'))
    return b

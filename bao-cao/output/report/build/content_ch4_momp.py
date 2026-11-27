# -*- coding: utf-8 -*-
"""Bổ sung cho mục 4.4: các phiên bản MOMP, ví dụ KTIP/lbMP trên EOG50, bảng phân tích mã."""
import docx_lib as D
import data as X
from content_ch4_mass import analysis

TOL = 1e-6


# =====================================================================
def versions(c):
    """Các phiên bản MOMP có trong mã nguồn tác giả và lý do dùng v9 (exp8_momp_versions.m)."""
    order = ['momp_v2', 'momp_v3', 'momp_v4', 'momp_v5', 'momp_v6', 'momp_v9', 'momp_score']
    # exp8 còn đo momp_v9_gpu; bảng này chỉ so các phiên bản CPU của tác giả.
    S = [x for x in X.rows('summary_exp8_momp_versions.csv') if x['algorithm'] in order]
    label = {'momp_v2': 'v2', 'momp_v3': 'v3', 'momp_v4': 'v4', 'momp_v5': 'v5', 'momp_v6': 'v6', 'momp_v9': 'v9',
             'momp_score': 'v9_score'}
    src = {k: 'GitHub (commit 699300b)' for k in order[:5]}
    src.update({'momp_v9': 'Google Drive của tác giả', 'momp_score': 'Google Drive của tác giả'})
    sets = ['EOG50', 'RW', 'CINC', 'MITDB100']
    sname = {'EOG50': 'EOG50', 'RW': 'RW', 'CINC': 'CinC', 'MITDB100': 'MIT 100'}
    b = [D.body('Mã nguồn công khai của tác giả có nhiều phiên bản MOMP: momp.m cùng các bản v2–v6 trên GitHub (commit '
                '699300b) và hai bản v9, v9_score trên Google Drive của trang hỗ trợ [25]; không có bản v1, v7, v8 và không '
                'có nhật ký thay đổi giữa các bản. README chỉ ghi một dòng lệnh mẫu gọi momp_v9. Để lựa chọn không chỉ dựa '
                'vào README, nhóm tích hợp cả bảy bản v2–v6, v9, v9_score qua cùng hợp đồng dữ liệu và đo trên bốn bộ dữ '
                f'liệu (script exp8_momp_versions.m, n = 2^{{16}}, m = 512, quy tắc 3/5 lần). Kết quả ở {c.B("mompver")} '
                f'và {c.H("mompver")}.')]
    rows = []
    for v in order:
        cells = [label[v], src[v]]
        exact = total = 0
        for d in sets:
            r = next((x for x in S if x['algorithm'] == v and x['dataset'] == d), None)
            if r is None:
                cells.append('–')
                continue
            total += 1
            ok = r['same_pair_as_bf'] == 1
            exact += ok
            cells.append(X.num(r['median_s'], 2) + ('' if ok else ' (×)'))
        cells.append(f'{exact}/{total}')
        rows.append(cells)
    b += c.table('mompver', 'Thời gian (giây, trung vị) và độ đúng của các phiên bản MOMP (n = 2^{16}, m = 512); (×): '
                 'không trả về đúng cặp motif của Brute Force.',
                 ['Bản', 'Nguồn'] + [sname[d] for d in sets] + ['Đúng'], rows,
                 [900, 2300, 1050, 1050, 1050, 1050, 900], sz=19, align=['center', 'left'] + ['center'] * 5)
    ratio = {}
    for v in order:
        rs = [x['ratio_to_base'] for x in S if x['algorithm'] == v]
        rs = [x for x in rs if x == x and x > 0]
        ratio[v] = X.geomean(rs) if rs else float('nan')
    exact9 = all(x['abs_err_vs_bf'] < TOL for x in S if x['algorithm'] == 'momp_v9')
    # "Nhanh hơn" chỉ khi trung bình nhân thấp hơn v9 quá 5 %; trong ±5 % coi là tương đương.
    faster = [label[v] for v in order if v != 'momp_v9' and ratio[v] == ratio[v] and ratio[v] < 0.95]
    similar = [label[v] for v in order if v != 'momp_v9' and ratio[v] == ratio[v] and 0.95 <= ratio[v] <= 1.05]
    wrong = sorted({label[x['algorithm']] for x in S if not (x['abs_err_vs_bf'] < TOL)})
    if not wrong:
        txt = 'Mọi bản, kể cả v9, đều cho đúng khoảng cách của đáp án Brute Force trên cả bốn bộ. '
    else:
        txt = (('Bản v9 cho đúng khoảng cách của đáp án Brute Force trên cả bốn bộ. ' if exact9 else
                'Bản v9 chưa cho đúng khoảng cách trên mọi bộ. ') +
               'Các bản có ít nhất một kết quả lệch đáp án: ' + ', '.join(wrong) + '. ')
    txt += ('Về thời gian, tỷ số so với v9 (trung bình nhân trên bốn bộ) là: ' +
            '; '.join(f'{label[v]} {X.num(ratio[v], 2)}' for v in order if v != 'momp_v9') + '. ')
    rounds = {}
    for v in order:
        rs = sorted({int(x['rounds']) for x in S if x['algorithm'] == v and x['rounds'] == x['rounds']})
        if rs:
            rounds[v] = rs
    if rounds:
        txt += ('Các bản cũng khác nhau ở số vòng (số mức độ phân giải ghi trong lịch sử cắt tỉa, cột rounds của file kết quả): ' +
                '; '.join(f'{label[v]} {"/".join(str(k) for k in rounds[v])}' for v in order if v in rounds) +
                ' vòng. ')
    if similar:
        txt += 'Các bản ' + ', '.join(similar) + ' có thời gian tương đương v9 (trong khoảng ±5 % theo trung bình nhân). '
    if faster:
        best = min((v for v in order if v != 'momp_v9' and ratio[v] == ratio[v]), key=lambda v: ratio[v])
        rb = [x for x in S if x['algorithm'] == best and x['ratio_to_base'] == x['ratio_to_base']]
        worst = min(rb, key=lambda x: x['ratio_to_base']) if rb else None
        txt += ('Các bản nhanh hơn v9 rõ rệt là ' + ', '.join(faster) +
                (f'; chênh lệch tập trung ở bộ {sname.get(worst["dataset"], worst["dataset"])}, nơi {label[best]} chỉ '
                 f'tốn {X.num(worst["ratio_to_base"], 2)} lần thời gian của v9' if worst else '') +
                '; tuy vậy nhóm vẫn chọn v9 làm bản '
                'chính vì đây là bản README hướng dẫn, còn các bản cũ không có mô tả thay đổi để biết vì sao tác giả thay '
                'thế chúng.')
    else:
        txt += 'Không bản nào nhanh hơn v9 theo trung bình nhân, nên lựa chọn v9 vừa khớp README vừa được số liệu ủng hộ.'
    b.append(D.body(txt))
    b += c.figure('mompver', 'ch4_momp_versions.png',
                  'Thời gian của các phiên bản MOMP trên bốn bộ dữ liệu (thang logarit); dấu × đánh dấu kết quả lệch đáp '
                  'án Brute Force.')
    return b


# =====================================================================
def ktip_example(c):
    E = {r['key']: r['value'] for r in X.rows('ex_canonical.csv')}
    b = analysis(c, 'an_ktip', 'Phân tích mã KTIP (ktip_v1).',
                 'Duyệt các đường chéo diag = 1 … dsr khởi đầu của ma trận tương quan; trên mỗi đường chéo cập nhật tương '
                 'quan của mọi cặp (row, row + diag − 1) và giữ tương quan nhỏ nhất cho cả hai đầu; chốt một cột mỗi khi '
                 'diag là lũy thừa của 2.',
                 'Một lần duyệt cho mọi mức dsr, tổng chi phí O(n·dsr) chỉ trả một lần ở đầu thuật toán; mọi vòng của MOMP '
                 'tra lại KTIP theo chỉ số gốc.',
                 'Công thức cập nhật theo đường chéo dạng df, dg của MPX/SCAMP [19]: cov(row, col) = cov(row − 1, col − 1) '
                 '+ df(row)·dg(col) + df(col)·dg(row); làm việc trên tương quan, chỉ đổi sang khoảng cách ở cuối; 1/σ tính '
                 'bằng movstd.',
                 'Mã gốc chỉ đánh dấu NaN cho đoạn chứa NaN/Inf, không xử lý riêng đoạn hằng (1/σ vô hạn); lớp tích hợp dựa '
                 'vào mặt nạ valid để đoạn hằng không thể thành motif. Các vị trí gần cuối chuỗi có ít láng giềng phía sau '
                 'hơn nên KTIP ở đó xét ít cặp hơn.')
    b.append(D.body(f'{c.H("ktipcmp")} so sánh mức KTIP điển hình của EOG50 với bản ghi ECG MIT-BIH 100 ở cùng n và m, tính '
                    'bằng tỷ số giữa trung vị KTIP_{dsr} và trung vị MP của từng chuỗi.'))
    b += c.figure('ktipcmp', 'ch4_ktip_compare.png',
                  'Trung vị KTIP_{dsr} so với trung vị MP trên EOG50 và MIT-BIH 100 (n = 2^{16}, m = 512).')
    lv = [2, 4, 8, 16, 32, 64]
    re = [E[f'ktip_med_eog_{d}'] / E['mp_med_eog'] for d in lv]
    rm = [E[f'ktip_med_mit_{d}'] / E['mp_med_mit'] for d in lv]
    b.append(D.body(f'Ở dsr = 64, trung vị KTIP bằng {X.num(re[-1], 2)} lần trung vị MP trên EOG50 và {X.num(rm[-1], 2)} lần '
                    f'trên MIT-BIH 100; ở dsr = 2 các tỷ số là {X.num(re[0], 2)} và {X.num(rm[0], 2)}. KTIP lớn so với MP '
                    'nghĩa là phần bù trong lbMP lớn, cận dưới lỏng và cắt tỉa kém ở mức thô; KTIP chỉ trở nên nhỏ khi dsr '
                    'đủ nhỏ. Đây là cơ chế giải thích vì sao hiệu quả của MOMP phụ thuộc vào dữ liệu, được kiểm tra định '
                    'lượng ở mục 5.8.'))
    return b


def lbmp_example(c):
    E = {r['key']: r['value'] for r in X.rows('ex_canonical.csv')}
    lv = [64, 32, 16, 8, 4, 2]
    b = [D.body('Để đo cận dưới chặt tới mức nào, nhóm dùng độ chặt TLB (tightness of lower bound) trên toàn chuỗi, với '
                'P là MP chính xác:'),
         D.equation(r'TLB_{dsr} = 1 - \frac{\lVert P - \max(0, lbMP_{dsr}) \rVert_{2}}{\lVert P \rVert_{2}}'),
         D.body('TLB = 1 nghĩa là cận dưới trùng MP, TLB càng nhỏ thì cận càng lỏng. '
                f'{c.B("lbex")} cho các đại lượng của công thức lbMP tại đoạn A của ví dụ EOG50 ở từng mức dsr, so với MP '
                f'tại A (bằng {X.num(E["MP_A"], 4)}, chính là khoảng cách motif).')]
    rows = []
    for d in lv:
        rows.append([f'{d}-to-1', X.num(E[f'amp_{d}'], 3), X.num(E[f'ktip_{d}'], 3), X.num(E[f'lbmp_{d}'], 3),
                     'có' if E[f'lbmp_{d}'] <= E['MP_A'] + 1e-9 else 'không', X.num(E[f'tlb_{d}'], 3)])
    b += c.table('lbex', 'AMP, KTIP và lbMP tại đoạn A của EOG50 theo từng mức dsr, và TLB trên toàn chuỗi (m = 512).',
                 ['Mức dsr', 'AMP_{dsr}(A)', 'KTIP_{dsr}(A)', 'lbMP_{dsr}(A)', 'lbMP ≤ P(A)', 'TLB_{dsr}'], rows,
                 [1300, 1450, 1450, 1450, 1350, 1300])
    allok = all(E[f'lbmp_{d}'] <= E['MP_A'] + 1e-9 for d in lv)
    b.append(D.body(('Ở mọi mức, lbMP tại A không vượt MP tại A, đúng vai trò cận dưới. ' if allok else
                     'Có mức mà lbMP tại A vượt MP tại A – trường hợp vi phạm được phân tích ở mục 4.5.2. ') +
                    f'TLB thay đổi từ {X.num(E["tlb_64"], 3)} ở dsr = 64 tới {X.num(E["tlb_2"], 3)} ở dsr = 2. '
                    f'{c.H("lbex")} vẽ MP, lbMP và bsf trên toàn chuỗi ở ba mức.'))
    b += c.figure('lbex', 'ch4_lbmp_eog50.png',
                  'MP chính xác (vùng xám), lbMP (xanh) và bsf (đỏ) trên EOG50 ở dsr = 64, 16 và 2; tỷ lệ ghi trên mỗi ô là '
                  'phần vị trí có lbMP vượt bsf, tức bị cắt nếu bsf đã đạt giá trị cuối.')
    b += analysis(c, 'an_lbmp', 'Phân tích mã tính lbMP (momp_v9_ui).',
                  'Giảm mẫu phần sống sót bằng PAA, tính MP trên chuỗi giảm mẫu bằng mpx_v2, nhân √dsr, trừ KTIP của '
                  'anchor và KTIP nhỏ nhất của các cohort khác, rồi tăng mẫu về độ dài gốc.',
                  'Chi phí ở mức dsr chỉ cỡ (n/dsr)² thay vì n²; cận dưới cho phép loại cả một cohort dsr vị trí mà không '
                  'tính khoảng cách nào trên chuỗi gốc.',
                  'Giữ vòng lặp của compLB trong mã gốc: với mỗi anchor, lấy max theo các anchor khác, tức tính '
                  '√dsr·AMP(i) − KTIP(i) − min_{j≠i} KTIP(j) bằng vòng lặp O((n/dsr)²) (kiểm thử U8 đối chiếu vòng lặp '
                  'này với biểu thức đóng tương ứng, nhưng mã không dùng biểu thức đóng); KTIP tra theo map(starts) – chỉ '
                  'số gốc của anchor – vì KTIP chỉ tính một lần trên chuỗi ban đầu.',
                  'AMP không xác định khi chuỗi giảm mẫu có đoạn hằng: gán 0, cho cận dưới không mang thông tin nhưng an '
                  'toàn; giá trị âm của lbMP không bao giờ cắt được vị trí nào; lbMP chưa được chứng minh chặt chẽ là cận '
                  'dưới cho cách cài đặt này (AMP do MPX tính trên chuỗi PAA, chuẩn hóa Z lại theo từng đoạn; trừ KTIP nhỏ '
                  'nhất của cohort khác) nên được kiểm chứng bằng thực nghiệm ở mục 4.5.2 – tính chính xác của MOMP trong '
                  'đồ án là kết luận thực nghiệm.')
    return b


def refine_analysis(c):
    return analysis(c, 'an_refine', 'Phân tích mã tinh chỉnh bsf (refineOriginal).',
                    'Xét mọi điểm bắt đầu trong khoảng ±(dsr − 1) quanh hai anchor của cặp ứng viên, tính trực tiếp khoảng '
                    'cách mọi cặp thỏa vùng loại trừ theo chỉ số gốc, cập nhật bsf khi tìm được cặp tốt hơn.',
                    'Mọi bsf trả về là khoảng cách thật của một cặp thật, nên luôn là cận trên hợp lệ của motif; bsf giảm '
                    'sớm ở các mức thô giúp các mức sau cắt tỉa mạnh hơn.',
                    'Chi phí O(dsr²·m) cho mỗi lần gọi, không phụ thuộc n; chỉ dùng đoạn hợp lệ theo mặt nạ valid.',
                    'Thay cách ghép hai đoạn của mã gốc (có thể sinh đoạn nhân tạo vắt qua chỗ ghép và kéo bsf xuống sai); '
                    'anchor gần đầu hoặc cuối chuỗi được cắt khoảng xét cho nằm trong [1, n − m + 1].')

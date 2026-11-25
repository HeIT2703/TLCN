# -*- coding: utf-8 -*-
"""Nội dung Chương 5: thực nghiệm và đánh giá (mục 5.1 – 5.5).

Mọi con số đọc từ bao-cao/output/results_v3/*.csv qua module data (X). Các file
summary_*.csv do experiments/summarize_results.m sinh ra từ các lần đo thô.
"""
import math
import docx_lib as D
import data as X
import content_ch5_new as N

ALG = {'momp_v9': 'MOMP', 'mpx_full': 'MPX', 'stomp': 'STOMP', 'stamp': 'STAMP'}
NAN = float('nan')


# ------------------------------------------------------------------ tiện ích
def tcell(r):
    """Ô thời gian: trung vị (min–max); số ngoại suy gắn dấu (*)."""
    if r is None:
        return '–'
    if r.get('extrapolated') == 1:
        return X.sec(r['median_s']) + ' (*)'
    if r['runs'] <= 1:
        return X.sec(r['median_s'])
    return f'{X.sec(r["median_s"])} ({X.sec(r["min_s"])}–{X.sec(r["max_s"])})'


def pick(S, alg, **kw):
    s = X.select(S, algorithm=alg, **kw)
    return s[0] if s else None


def sp(r, other):
    """Speedup của MOMP so với thuật toán khác; gắn (*) nếu mốc so sánh là ngoại suy."""
    if r is None:
        return '–'
    v = r.get(f'speedup_vs_{other}')
    if v is None or X.isnan(v):
        return '–'
    star = ' (*)' if r.get(f'{other}_extrapolated') == 1 else ''
    return X.times(v) + star


def minutes(S, alg, n):
    r = pick(S, alg, n=n)
    return X.num(r['median_s'] / 60, 0) if r else '–'


def build(c):
    b = [D.heading1('CHƯƠNG 5 : THỰC NGHIỆM VÀ ĐÁNH GIÁ'),
         D.body('Chương 4 đã xây dựng và kiểm chứng chương trình. Chương này dùng chương trình đó để trả lời bằng số đo '
                'các câu hỏi đặt ra từ Chương 3: MOMP có thật sự cho kết quả chính xác, nhanh hơn các thuật toán Matrix '
                'Profile cổ điển bao nhiêu, và nhanh hơn trong những điều kiện nào. Mọi số liệu trong chương được đo mới '
                'trên cùng một máy, ghi vào các file CSV trong thư mục results_v3 và có thể chạy lại bằng bộ điều phối '
                'run_v3.py. '
                'Số liệu trích từ bài báo gốc [9] chỉ dùng để đối chiếu và luôn ghi rõ nguồn.')]
    b += N.key_points(c)
    b += sec51(c)
    b += N.sec52(c)
    b += sec53(c)
    b += sec54(c)
    b += sec55(c)
    import content_ch5b
    b += content_ch5b.build(c)
    return b


def supp_text():
    """Thời lượng các bước của đợt đo bổ sung (steps_done.csv, không có dòng tiêu đề)."""
    import csv
    import os
    with open(os.path.join(X.RES, 'steps_done.csv'), encoding='utf-8-sig') as f:
        rows = list(csv.reader(f))
    dur = {r[0]: float(r[2]) for r in rows if len(r) >= 3 and r[1] == 'OK'}
    parts = [('exp0_mass_grid', 'bốn bản MASS'), ('bf_ref_v4', 'đáp án Brute Force'), ('exp14_grid', 'lưới chung')]
    tot = sum(dur.get(k, 0) for k, _ in parts)
    return (', '.join(f'{lab} {X.num(dur[k], 0)} phút' for k, lab in parts if k in dur)
            + f'; tổng khoảng {X.num(tot / 60, 1)} giờ')


# =====================================================================
def sec51(c):
    e = X.env()
    S2 = X.rows('summary_exp2_n.csv')
    b = [D.heading2('5.1. Thiết lập thực nghiệm.'),
         D.heading3('5.1.1. Câu hỏi thực nghiệm.'),
         D.body('Nhóm tổ chức thực nghiệm quanh tám câu hỏi, mỗi câu tương ứng với một thực nghiệm (TN):')]
    qs = [
        ('Q1', 'MOMP và các thuật toán so sánh có trả về đúng cặp motif Top-1 của Brute Force trên mọi cấu hình đo không, và '
               'trên lưới chung, mỗi thuật toán nhanh hơn Brute Force bao nhiêu? (TN1, mục 5.2)'),
        ('Q2', 'Thời gian thực thi của MOMP trên CPU tăng theo độ dài chuỗi n như thế nào so với STAMP, STOMP và MPX? '
               '(TN2, mục 5.3; Brute Force và bản GPU để tham khảo)'),
        ('Q3', 'Độ dài motif m và tỷ lệ giảm mẫu khởi đầu ảnh hưởng thế nào tới MOMP? (TN3, mục 5.4)'),
        ('Q4', 'Nhiễu và hai trường hợp xấu "không gì là motif", "mọi thứ đều là motif" làm MOMP chậm đi bao nhiêu? (TN4, mục 5.5)'),
        ('Q5', 'Tốc độ tăng đo được có khớp mô hình chi phí theo tỷ lệ cắt tỉa ở mục 3.4.6 không? (TN5, mục 5.6)'),
        ('Q6', 'MOMP tìm ra motif cuối cùng sớm đến mức nào, tức tính anytime có giá trị thực tế không? (TN6, mục 5.7)'),
        ('Q7', 'Trên các bộ dữ liệu thực tế ★, MOMP cắt tỉa được bao nhiêu và nhanh hơn bao nhiêu (so với MPX, STOMP, STAMP '
               'trên CPU; Brute Force và bản GPU để tham khảo)? (TN7, mục 5.8)'),
        ('Q8', 'Ở chế độ dữ liệu dòng, bộ máy gia tăng có theo kịp dữ liệu thời gian thực, hơn cách tính lại cả tiền tố bao '
               'nhiêu, và chế độ cửa sổ trượt có giữ được chi phí và bộ nhớ cố định không? (TN8, mục 5.9)'),
    ]
    for q, t in qs:
        b.append(D.numbered(q + '.', t))

    # ---- 5.1.2 dữ liệu ----
    b.append(D.heading3('5.1.2. Dữ liệu thực nghiệm.'))
    b.append(D.body('Dữ liệu gồm hai nhóm như Lời mở đầu đã nêu (mục 4d). Nhóm thứ nhất là dữ liệu tổng hợp sinh bằng '
                    f'script make_dataset.m với seed cố định, mô tả ở {c.B("syn")}; ưu điểm của dữ liệu tổng hợp là kiểm '
                    'soát được độ dài, mức nhiễu và biết trước đáp án khi cần.'))
    rows = [
        ['RW', 'Random walk: T = cumsum(ε), ε ~ N(0, 1)', 'n = 2^{14}…2^{20}', 'TN1–TN3, TN5, TN6'],
        ['RWN(σ)', 'Random walk cộng nhiễu: T = RW + σ·ε', 'σ ∈ {0; 0,1; 0,25; 0,5; 1; 2}', 'TN4, TN5'],
        ['NOISE', 'Nhiễu thuần: T = ε ("không gì là motif")', 'n = 2^{16}', 'TN4'],
        ['SINE', 'Sóng sin: T = sin(2πt/P) + 0,01·ε ("mọi thứ đều là motif")', 'P = 300 (không chia hết m)', 'TN4'],
        ['PLANT', 'Random walk cấy hai bản sao một hình dạng; bản 2 lệch mức, gấp 3 biên độ', 'n = 8.192, m = 256', 'Mục 4.5.3'],
    ]
    b += c.table('syn', 'Các bộ dữ liệu tổng hợp.', ['Tên', 'Cách sinh', 'Tham số', 'Dùng ở'], rows,
                 [1200, 4100, 2200, 1500], sz=20, align=['center', 'left', 'left', 'left'])
    b.append(D.body('Hai trường hợp NOISE và SINE tái lập đúng hai "trường hợp xấu" mà mục 3.4.6 (phần b) mô tả; chu kỳ '
                    'P = 300 được chọn không chia hết m để các đoạn con không trùng khít tuyệt đối. Nhóm thứ hai là các bộ '
                    f'dữ liệu thực tế được đánh dấu ★ trong MOMP Lab, liệt kê ở {c.B("star")}.'))
    I = X.rows('exp7_datasets.csv')
    rows = []
    for r in I:
        fs = r['sampling_hz']
        if X.isnan(fs):
            fs_s = 'không ghi'
        elif fs >= 1:
            fs_s = f'{X.num(fs, 0)} Hz'
        else:
            fs_s = f'1 mẫu/{X.num(1 / fs / 60, 0)} phút'
        rows.append([r['key'], r['label'], X.integer(r['total_n']), f'{X.integer(r["first"])}–{X.integer(r["last"])}', fs_s,
                     r['source']])
    b += c.table('star', 'Các bộ dữ liệu thực tế ★ và đoạn được dùng (n = 2^{16} mẫu đầu, m = 512).',
                 ['Mã', 'Bộ dữ liệu', 'Tổng số mẫu', 'Đoạn dùng', 'Tần số lấy mẫu', 'Nguồn'], rows,
                 [1150, 2550, 1250, 1250, 1300, 1900], sz=18, align=['left', 'left', 'right', 'center', 'center', 'left'])
    b.append(D.body('Danh sách ★ lấy đúng từ file ui/+motifdemo/featuredDatasets.m của MOMP Lab: chín file đơn lẻ và hai '
                    'thư mục MIT-BIH Arrhythmia [21], [22] và MIT-BIH Long-Term ECG [22], [24]. Với hai thư mục MIT-BIH, nhóm '
                    'dùng một bản ghi đại diện cho mỗi thư mục (bản ghi 100, kênh MLII và bản ghi 14046, kênh ECG1); bộ '
                    'Electricity Load lấy khách hàng MT_182 của UCI [23]. Năm bộ CINC, EOG50, WIND, STATOR, RESP thuộc bộ '
                    'dữ liệu thực nghiệm đi kèm bài báo MOMP [9], [25], nên một phần có thể đối chiếu với Hình 47; Penguin '
                    'lấy từ trang Matrix Profile của UCR [26]; EOG và INSECT lấy từ bộ bài tập "100 Time Series Data Mining '
                    'Questions" của UCR [27]. Để mọi bộ '
                    'cùng một quy mô, nhóm lấy đoạn liên tục n = 2^{16} = 65.536 mẫu đầu tiên của mỗi bộ, không nội suy, '
                    'không lấy mẫu lại, và dùng chung m = 512. Tần số lấy mẫu chỉ ghi khi nguồn dữ liệu ghi rõ; nhóm không '
                    'suy đoán tần số cho các bộ còn lại.'))
    b += N.dataset_rationale(c)

    # ---- 5.1.3 cấu hình ----
    b.append(D.heading3('5.1.3. Cấu hình phần cứng và tham số.'))
    b.append(D.body(f'Mọi thực nghiệm chạy trên máy tính đã mô tả ở {c.B("env")} (mục 4.1.1): {e["CPU"]}, RAM {e["RAM"]}, '
                    f'MATLAB R2025a, số luồng tính toán cố định {e["maxNumCompThreads (dùng chung cho mọi thuật toán)"]} cho '
                    'mọi thuật toán chạy trên CPU. Các bản GPU chạy trên ' + e.get('GPU', '–').split(';')[0] +
                    ' với số thực độ chính xác kép (CuPy, mục 4.4.8). Các lần đo chạy tuần tự, không có tiến trình tính '
                    f'toán nào khác chạy song song. Tham số của từng thực nghiệm được tóm tắt ở {c.B("config")}; mỗi dòng '
                    'ghi dữ liệu, dải n và m, các thuật toán được đo và số lần đo của chúng.'))
    rows = [
        ['TN1', 'Lưới chung: RW, EOG50; mọi cấu hình của TN2–TN7, EOG50', '2^{15}, 2^{16}; mọi n', '128; 512; 1.024',
         'Lưới: Brute Force, MOMP, MPX, STOMP (3/5 lần), STAMP · MASS V1–V3 (3 lần), STAMP · MASS V4 (1 lần; ở 2^{16} chỉ '
         'm = 512). Đáp án Brute Force cho mọi cấu hình tới 2^{19} (1 lần, bf_ref_v4.m); 2^{20}: không xếp loại'],
        ['TN2', 'RW, seed 1', '2^{14}…2^{20}', '1.024', 'MOMP GPU, MPX GPU mọi n; MOMP tới 2^{19} (lần đo ở 2^{20} dừng khi hết 15 giờ); MPX tới 2^{18} (+1 lần ở 2^{19}); STOMP tới '
                                                      '2^{17}; STAMP tới 2^{16}; Brute Force tới 2^{19} (1 lần, phiên riêng)'],
        ['TN3', 'RW, seed 1', '2^{16}', '128…2.048', 'MOMP, MOMP GPU, MPX, MPX GPU (3/5 lần); STOMP 1 lần; Brute Force 1 lần (phiên '
                                                   'riêng); thêm thử dsr khởi đầu'],
        ['TN4', 'RWN(σ), NOISE, SINE', '2^{16}', '1.024', 'MOMP, MOMP GPU, MPX (3/5 lần); STOMP 1 lần; Brute Force 1 lần (phiên riêng)'],
        ['TN5', 'Tổng hợp từ TN2, TN3, TN4, TN7', '–', '–', 'Không đo thêm'],
        ['TN6', 'RW, seed 1 (log của TN2)', '2^{16}, 2^{17}', '1.024', 'Log checkpoint của các lần đo TN2'],
        ['TN7', '11 bộ ★', '2^{16}', '512', 'MOMP, MOMP GPU, MPX, MPX GPU (3/5 lần); STOMP 3 lần; STAMP 1 lần; Brute Force 1 lần '
                                           '(phiên riêng)'],
        ['EOG50', 'Ví dụ xuyên suốt', '2^{14}…2^{17}; 2^{16}', '512; 128…2.048', 'MOMP, MOMP GPU, MPX, MPX GPU (3/5 lần); STOMP 3 lần '
                                                                                 '(theo m: 1 lần); STAMP tới 2^{16}; Brute Force 1 lần '
                                                                                 '(phiên riêng)'],
        ['TN8', 'EOG50, MIT-BIH 100; RW', '1.024…65.536; 650.000; 1,1·10⁶', '512',
         'Gia tăng (mọi mẫu); MOMP, MPX, STOMP tính lại cả tiền tố (3/5 lần); giao diện; cửa sổ trượt W = 10⁴, 10⁵ (W = 10⁶ quá hạn)'],
    ]
    b += c.table('config', 'Cấu hình các thực nghiệm (dữ liệu, dải n, m, thuật toán và số lần đo).',
                 ['TN', 'Dữ liệu', 'n', 'm', 'Thuật toán và số lần đo'], rows,
                 [850, 2050, 1500, 1200, 3200], sz=19, align=['center', 'left', 'center', 'center', 'left'])
    b.append(D.body('Ngoài STAMP và STOMP, mọi thực nghiệm đo thêm MPX chạy trên toàn chuỗi (mpx_v2 với cùng bước chuẩn bị '
                    'dữ liệu). MPX không phải thuật toán so sánh của đề tài mà là mốc kiểm soát: nó chính là thuật toán '
                    'MOMP gọi ở bước chính xác (mục 4.4.6), nên tỷ số t_{MPX}/t_{MOMP} đo đúng phần lợi ích do cắt tỉa mang '
                    'lại, tương ứng với cách bài báo so MOMP với SCAMP [9]. Các giới hạn n của STAMP, STOMP và MPX ở TN2 '
                    f'xuất phát từ quỹ thời gian: theo mô hình ngoại suy, một lần STOMP ở n = 2^{{18}} mất khoảng '
                    f'{minutes(S2, "stomp", 2 ** 18)} phút, STAMP ở n = 2^{{17}} khoảng {minutes(S2, "stamp", 2 ** 17)} phút và MPX ở '
                    f'n = 2^{{20}} khoảng {minutes(S2, "mpx_full", 2 ** 20)} phút; nhân với 3 lần đo, các cấu hình này vượt quỹ '
                    'thời gian của toàn bộ thực nghiệm. Vì vậy nhóm đo thật tới mức vừa đủ để ước lượng hệ số, phần còn lại '
                    'được ngoại suy (mục 5.1.5).'))

    # ---- 5.1.4 độ đo ----
    b.append(D.heading3('5.1.4. Độ đo đánh giá.'))
    b.append(D.body('**Thời gian thực thi** (giây) là thời gian đồng hồ (wall-clock) của riêng lời gọi thuật toán, đo bằng '
                    'tic/toc trong motifdemo.runAlgorithm; không gồm nạp dữ liệu, kiểm tra đầu vào, vẽ hình. Với MOMP, thời '
                    'gian gồm cả tính KTIP và mọi vòng cắt tỉa. **Tốc độ tăng** (speedup) của MOMP so với thuật toán A trên '
                    'cùng một chuỗi và cùng m:', indent=True))
    b.append(D.equation(r'S_{A} = \frac{t_{A}}{t_{\text{MOMP}}}'))
    b.append(D.body('Khi tổng hợp nhiều bộ dữ liệu, nhóm dùng trung bình nhân (geometric mean) thay cho trung bình cộng, vì '
                    'speedup là một tỷ số và trung bình cộng bị chi phối bởi giá trị lớn:'))
    b.append(D.equation(r'GM = \left( \prod_{k=1}^{K} S_{k} \right)^{1/K}'))
    b.append(D.body('**Tỷ lệ cắt tỉa** p là phần dữ liệu đã bị loại khi MOMP chuyển sang bước MP chính xác, tức sau mức '
                    '2-to-1 – đúng đại lượng mà mô hình chi phí ở mục 3.4.6 sử dụng:'))
    b.append(D.equation(r'p = 1 - \frac{n_{\text{còn lại}}}{n}'))
    b.append(D.body('trong đó n_{còn lại} là số điểm dữ liệu đi vào bước chính xác (cột thứ hai của detail.history ở vòng '
                    'cuối). Ngoài ra nhóm dùng độ chặt TLB của lbMP (mục 2.3.6) và **thời điểm đạt motif cuối cùng**: thời '
                    'điểm sớm nhất mà bsf của thuật toán bằng khoảng cách của motif sẽ được trả về khi chạy xong.'))
    b += N.metrics_extra(c)

    # ---- 5.1.5 quy trình ----
    O = X.rows('summary_exp6_overhead.csv')
    b.append(D.heading3('5.1.5. Quy trình đo.'))
    b.append(D.body('Quy trình đo được cố định trước khi chạy và áp dụng như nhau cho mọi thuật toán:'))
    steps = [
        'Khởi động: đầu mỗi phiên MATLAB, mỗi thuật toán (kể cả các bản GPU) chạy một lần trên một chuỗi nhỏ (n = 2^{13}) '
        'và bỏ kết quả, để loại thời gian nạp, biên dịch mã và khởi tạo GPU lần đầu.',
        'Lặp lại: mỗi cấu hình đo 3 lần, hoặc 5 lần nếu lần đầu dưới 10 giây; báo cáo trung vị kèm khoảng min–max. Các '
        'cấu hình chạy rất lâu (STOMP ở TN3, TN4; STAMP ở TN7; STAMP · MASS V4 trên lưới chung) đo ít lần hơn và được ghi '
        'rõ ở từng bảng. Đáp án Brute Force (bf_ref_v4.m) được tính một lần cho mỗi cấu hình trong một phiên riêng.',
        'Tái lập: dữ liệu tổng hợp sinh với seed cố định; bộ sinh số ngẫu nhiên của thuật toán đặt seed 21 (STAMP dùng '
        'thứ tự truy vấn ngẫu nhiên). Mỗi lần đo ghi ngay một dòng vào CSV và một file log riêng (checkpoint), nên khi bị '
        'ngắt, chạy lại sẽ tiếp tục từ lần đo kế tiếp (resume).',
        'Giới hạn thời gian: bộ điều phối run_v3.py chạy từng thực nghiệm trong một phiên MATLAB riêng và theo dõi lần đo '
        'đang chạy. Mỗi lần đo có một thời hạn bằng 6 lần thời gian dự kiến theo bậc n² (tối thiểu 15 phút, tối đa 1,5 '
        'giờ ở đợt đo chính và 4 giờ ở đợt đo bổ sung, vì một lần STAMP · MASS V4 mất hơn 1 giờ); quá hạn (TIMEOUT), tràn '
        'bộ nhớ (OOM) hay lỗi GPU thì lần đo bị dừng, ghi vào run_status.csv, và thuật toán '
        'đó được bỏ qua ở mọi n lớn hơn của cùng dữ liệu. Mỗi thực nghiệm còn có một giới hạn riêng cho cả bước (ví dụ 6 '
        'giờ cho exp13_window), và tổng thời gian của toàn đợt đo giới hạn 15 giờ; bước nào chạm giới hạn được ghi '
        'vào steps_done.csv (STEP_TIMEOUT hoặc BUDGET). TN8 được đo trong một phiên riêng sau đợt đo chính, cùng máy và '
        'cùng script (mục 5.9). Lưới chung và đáp án Brute Force được đo trong một đợt bổ sung sau đó, cùng máy và '
        f'cùng bộ điều phối ({supp_text()}).',
        'Thiết bị và bộ nhớ: mỗi lần đo ghi thiết bị thực sự đã chạy (CPU/GPU), thời gian theo pha của bản GPU (chuẩn bị, '
        'chép dữ liệu, tính, chép kết quả) và bộ nhớ GPU lớn nhất vào run_details.csv; bộ điều phối lấy mẫu RAM của tiến '
        'trình MATLAB (và tiến trình Python của GPU) mỗi 0,5 giây, ghi RAM đỉnh vào run_memory.csv. Các bản GPU chạy ở chế '
        'độ nghiêm ngặt: lỗi GPU được ghi lại chứ không âm thầm chuyển sang CPU.',
        'Kiểm tra kết quả: mỗi lần đo lưu cặp (i, j) và khoảng cách; TN1 đối chiếu toàn bộ với Brute Force (mục 4.3.4) ở '
        'mọi n ≤ 2^{19}; ở n = 2^{20} không có đáp án Brute Force nên các lần chạy không được xếp loại.',
        'Ngoại suy: khi không đo thật được, thời gian được ước lượng theo mô hình độ phức tạp t = c·n² (STOMP, MPX) hoặc '
        't = c·n²·log₂n (STAMP), hệ số c ước lượng bằng bình phương tối thiểu trên thang log từ các điểm đo thật có ít '
        'nhất 3 lần đo. Mọi số ngoại suy được đánh dấu (*).',
    ]
    for k, s in enumerate(steps, 1):
        b.append(D.numbered(f'({k})', s))
    b.append(D.body(f'{c.H("workflow")} tóm tắt quy trình này và đường đi của đáp án Brute Force tới TN1.'))
    b += c.figure('workflow', 'ch5_workflow.png', 'Quy trình đo của Chương 5: từ cấu hình máy tới bảng số liệu trong báo cáo.')
    b.append(D.body('Có một yếu tố có thể làm lệch phép so sánh: chương trình ghi log anytime qua hàm motifdemo.checkpoint '
                    '(mục 4.3.2), được gọi bên trong vòng lặp của cả bốn thuật toán. Để đo chi phí này, nhóm chạy mỗi thuật '
                    'toán theo hai chế độ xen kẽ nhau: có ghi log (hàm thật) và không ghi log (một hàm checkpoint rỗng đặt '
                    f'trước trên đường dẫn, script exp6_anytime.m). Kết quả ở {c.B("overhead")}.'))
    rows = []
    order = ['momp_v9', 'mpx_full', 'stomp', 'stamp']
    for a in order:
        r = pick(O, a)
        if r is None:
            continue
        rows.append([ALG[a], X.pow2(r['n']), X.sec(r['median_with_log_s']), X.sec(r['median_without_log_s']),
                     ('+' if r['relative_overhead'] >= 0 else '') + X.pct(r['relative_overhead'], 1), X.integer(r['runs_per_mode'])])
    b += c.table('overhead', 'Chi phí ghi log anytime: trung vị thời gian khi có và không ghi log (RW, m = 1.024); cột '
                 '"Chênh lệch" là (có log − không log)/không log.',
                 ['Thuật toán', 'n', 'Có ghi log (s)', 'Không ghi log (s)', 'Chênh lệch', 'Số lần/chế độ'], rows,
                 [1500, 1000, 1600, 1700, 1400, 1400])
    ov = {r['algorithm']: r['relative_overhead'] for r in O}
    others = [a for a in order if a != 'momp_v9' and a in ov]
    lo_o, hi_o = min(ov[a] for a in others), max(ov[a] for a in others)
    b.append(D.body(f'Với MPX, STOMP và STAMP, chênh lệch nằm trong khoảng {X.pct(lo_o, 1)} đến {X.pct(hi_o, 1)}, cùng cỡ '
                    'dao động giữa các lần đo, nên chi phí ghi log của ba thuật toán này không đo được. Với MOMP, thời gian '
                    f'khi có ghi log lớn hơn {X.pct(ov["momp_v9"], 1)}. Nhóm giữ nguyên chế độ có ghi log cho mọi phép đo ở các '
                    'mục sau, vì đây là cấu hình thực tế của chương trình và là điều kiện để vẽ đường hội tụ anytime ở TN6. '
                    'Do đó, nếu có sai lệch thì thời gian của MOMP trong chương này bị đo lớn hơn chứ không nhỏ hơn thực tế, '
                    'tức các speedup báo cáo cho MOMP là ước lượng thận trọng.'))
    return b


# =====================================================================


# =====================================================================
def sec53(c):
    S = X.rows('summary_exp2_n.csv')
    F = X.rows('fit_exp2.csv')
    ns = sorted({r['n'] for r in S})
    b = [D.heading2('5.3. Thực nghiệm 2: Ảnh hưởng của độ dài chuỗi n.'),
         D.body('Thực nghiệm này trả lời Q2. Chuỗi là random walk seed 1 với m = 1.024 (giá trị bài báo dùng nhiều nhất), '
                f'n tăng gấp đôi từ 2^{{14}} tới 2^{{20}}. {c.H("time_n")} biểu diễn thời gian thực thi trên thang log–log.')]
    b += c.figure('time_n', 'ch5_time_n.png',
                  'Thời gian thực thi theo độ dài chuỗi n (random walk, m = 1.024); thanh lỗi là min–max, nét chấm là ngoại suy (*).')
    fit = {r['algorithm']: r for r in F}
    mo = sorted(X.select(S, algorithm='momp_v9'), key=lambda r: r['n'])
    mo_meas = [r for r in mo if r['extrapolated'] == 0]
    slope_mo = loglog_slope([r['n'] for r in mo_meas], [r['median_s'] for r in mo_meas])
    slopes = [fit[a]['loglog_slope'] for a in ('stomp', 'stamp', 'mpx_full')]
    near2 = all(1.85 <= s <= 2.3 for s in slopes)
    txt = (f'Độ dốc của đường thẳng trên thang log–log cho biết bậc tăng của thời gian theo n. Độ dốc ước lượng từ các điểm '
           f'đo thật là {X.num(fit["stomp"]["loglog_slope"], 2)} với STOMP, {X.num(fit["stamp"]["loglog_slope"], 2)} với STAMP '
           f'và {X.num(fit["mpx_full"]["loglog_slope"], 2)} với MPX')
    txt += (', đều gần 2 như độ phức tạp O(n²). ' if near2 else '; độ phức tạp lý thuyết của cả ba là O(n²) (STAMP có thêm thừa số log n). ')
    txt += (f'Mô hình ngoại suy khớp các điểm đo với sai lệch tương đối lớn nhất '
            f'{X.pct(max(fit[a]["max_rel_residual"] for a in fit), 0)}, nên các số ngoại suy chỉ nên đọc như ước lượng bậc độ '
            f'lớn. Đường của MOMP có độ dốc {X.num(slope_mo, 2)} trên toàn '
            f'dải n đo được. {c.B("time_n")} ghi lại số liệu chi tiết.')
    b.append(D.body(txt))
    rows = []
    for n in ns:
        rr = {a: pick(S, a, n=n) for a in ALG}
        m_ = rr['momp_v9']
        rows.append([X.pow2(n), tcell(m_), X.pct(m_['prune_rate'], 1) if m_ else '–', tcell(rr['mpx_full']),
                     tcell(rr['stomp']), tcell(rr['stamp']), sp(m_, 'mpx'), sp(m_, 'stomp'), sp(m_, 'stamp')])
    b += c.table('time_n', 'Thời gian thực thi (giây, trung vị và min–max) và speedup của MOMP theo n (random walk, m = 1.024).',
                 ['n', 'MOMP', 'p', 'MPX', 'STOMP', 'STAMP', 'so với MPX', 'so với STOMP', 'so với STAMP'], rows,
                 [700, 1350, 700, 1300, 1150, 1150, 900, 950, 950], sz=16)
    b.append(D.body('(*) Giá trị ngoại suy theo mục 5.1.5, không phải số đo; speedup gắn (*) được tính với mốc ngoại suy.',
                    indent=True))
    # ---- nhận xét, mọi khẳng định đều tính từ bảng ----
    vs_st = [r['speedup_vs_stomp'] for r in mo if not X.isnan(r['speedup_vs_stomp'])]
    vs_sa = [r['speedup_vs_stamp'] for r in mo if not X.isnan(r['speedup_vs_stamp'])]
    meas_st = [r for r in mo if not X.isnan(r['speedup_vs_stomp']) and r['stomp_extrapolated'] == 0]
    r16 = pick(S, 'momp_v9', n=2 ** 16)
    rmax = mo[-1]
    if X.all_true(v > 1 for v in vs_st + vs_sa):
        txt = 'Bảng cho thấy hai điều. Thứ nhất, so với STOMP và STAMP, MOMP nhanh hơn ở mọi n trong bảng'
    else:
        k = sum(1 for v in vs_st if v > 1)
        txt = f'Bảng cho thấy hai điều. Thứ nhất, so với STOMP, MOMP nhanh hơn ở {k}/{len(vs_st)} mức n'
    up = X.monotone_up([r['speedup_vs_stomp'] for r in meas_st], tol=0.0)
    txt += (', và khoảng cách tăng dần khi n tăng: ' if up else ', và khoảng cách lớn hơn ở n lớn: ')
    txt += (f'tại n = 2^{{16}} MOMP nhanh hơn STOMP {sp(r16, "stomp")} và STAMP {sp(r16, "stamp")}; tại n = {X.pow2(rmax["n"])} '
            f'con số này là {sp(rmax, "stomp")} và {sp(rmax, "stamp")}. ')
    faster = [r for r in mo if not X.isnan(r['speedup_vs_mpx']) and r['speedup_vs_mpx'] > 1 and r['mpx_extrapolated'] == 0]
    slower = [r for r in mo if not X.isnan(r['speedup_vs_mpx']) and r['speedup_vs_mpx'] <= 1 and r['mpx_extrapolated'] == 0]
    txt += 'Thứ hai, so với MPX – thuật toán mà MOMP dùng ở bước cuối – lợi thế nhỏ hơn nhiều: '
    if faster and slower:
        txt += (f'trong các mức có MPX đo thật, MOMP chậm hơn hoặc ngang MPX ở n = {", ".join(X.pow2(r["n"]) for r in slower)} '
                f'và nhanh hơn ở n = {", ".join(X.pow2(r["n"]) for r in faster)}; ')
    elif faster:
        txt += 'MOMP nhanh hơn MPX ở mọi n, nhưng '
    else:
        txt += 'MOMP không nhanh hơn MPX ở mức n nào; '
    txt += f'tại n = {X.pow2(rmax["n"])} speedup so với MPX là {sp(rmax, "mpx")}. '
    gap = [r['speedup_vs_stomp'] / r['speedup_vs_mpx'] for r in mo
           if not X.isnan(r['speedup_vs_stomp']) and not X.isnan(r['speedup_vs_mpx'])
           and r['stomp_extrapolated'] == 0 and r['mpx_extrapolated'] == 0]
    txt += ('Speedup so với STOMP bằng tích t_{STOMP}/t_{MPX} × t_{MPX}/t_{MOMP}; thừa số thứ nhất (MPX nhanh hơn STOMP trong '
            f'MATLAB, không liên quan tới cắt tỉa) đo được từ {X.times(min(gap))} đến {X.times(max(gap))}, nên phần lớn speedup '
            f'so với STOMP không đến từ cơ chế cắt tỉa. {c.H("prune_n")} tách hai thành phần này bằng cách vẽ tỷ lệ cắt '
            'tỉa và speedup theo n.')
    b.append(D.body(txt))
    b += c.figure('prune_n', 'ch5_prune_n.png',
                  'Tỷ lệ cắt tỉa của MOMP tại mức 2-to-1 (a) và speedup của MOMP so với từng thuật toán (b) theo n; '
                  'ở (b), ký hiệu rỗng nối bằng nét chấm là các mốc dùng thời gian ngoại suy (*).')
    pr = [(r['n'], r['prune_rate']) for r in mo if not X.isnan(r['prune_rate'])]
    pr_up = X.monotone_up([p for _, p in pr], tol=0.02)
    if pr_up:
        txt = (f'Tỷ lệ cắt tỉa tăng theo n, từ {X.pct(pr[0][1], 1)} ở n = {X.pow2(pr[0][0])} lên {X.pct(pr[-1][1], 1)} ở '
               f'n = {X.pow2(pr[-1][0])}. Điều này phù hợp với nhận định ở mục 3.4.6 (phần b) rằng MOMP kém hiệu quả khi n '
               'nhỏ: chuỗi càng dài thì càng có khả năng chứa một cặp rất giống nhau (bsf nhỏ), trong khi MP của phần lớn '
               'các vị trí khác không giảm theo, nên lbMP vượt bsf ở nhiều vị trí hơn. ')
    else:
        txt = (f'Tỷ lệ cắt tỉa thay đổi theo n trong khoảng {X.pct(min(p for _, p in pr), 1)} – '
               f'{X.pct(max(p for _, p in pr), 1)} ({", ".join(X.pow2(n) + ": " + X.pct(p, 1) for n, p in pr)}). ')
    best_mpx = max((r for r in mo if not X.isnan(r['speedup_vs_mpx'])), key=lambda r: r['speedup_vs_mpx'])
    txt += (f'Speedup so với MPX lớn nhất là {sp(best_mpx, "mpx")} (n = {X.pow2(best_mpx["n"])}, p = '
            f'{X.pct(best_mpx["prune_rate"], 1)}). Các tỷ số ở hai mức n nhỏ nhất ({X.pow2(pr[0][0])}, {X.pow2(pr[1][0])}) '
            'chỉ mang tính tương đối: mỗi lần chạy chỉ vài giây và chi phí cố định chiếm tỷ trọng lớn (mục 5.1.4). Câu trả '
            'lời cho Q2, dựa trên các mức n lớn: so với STAMP và STOMP, lợi thế của MOMP lớn và tăng '
            'theo n; phần lợi thế do riêng cơ chế cắt tỉa (so với MPX) trên random walk với n tới '
            f'{X.pow2(max(n for n, _ in pr))} ở mức {X.times(best_mpx["speedup_vs_mpx"])} trở xuống.')
    b.append(D.body(txt))
    import content_ch5_v3 as V3
    b += V3.gpu_n(c)
    b += N.eog50_scaling(c)
    return b


def loglog_slope(xs, ys):
    lx = [math.log2(x) for x in xs]
    ly = [math.log2(y) for y in ys]
    mx, my = sum(lx) / len(lx), sum(ly) / len(ly)
    return sum((a - mx) * (b - my) for a, b in zip(lx, ly)) / sum((a - mx) ** 2 for a in lx)


# =====================================================================
def sec54(c):
    S = X.rows('summary_exp3_m.csv')
    A = X.rows('exp3_dsr_ablation.csv')
    L = X.rows('exp3_dsr_levels.csv')
    ms = sorted({r['m'] for r in S if r['algorithm'] != 'stamp'})
    st = X.select(S, algorithm='stamp')
    st = st[0] if st else None
    b = [D.heading2('5.4. Thực nghiệm 3: Ảnh hưởng của độ dài motif m.'),
         D.body('Thực nghiệm này trả lời Q3 trên random walk seed 1, n = 2^{16}, với m từ 128 tới 2.048. Theo mục 3.4.6 '
                '(phần b), MOMP kém hiệu quả khi m nhỏ vì không có đủ mức phân giải. '
                f'{c.H("time_m")} và {c.B("time_m")} là kết quả đo.')]
    b += c.figure('time_m', 'ch5_time_m.png',
                  'Thời gian thực thi (a) và tỷ lệ cắt tỉa của MOMP (b) theo độ dài motif m (random walk, n = 2^{16}).')
    rows = []
    for m in ms:
        rr = {a: pick(S, a, m=m) for a in ['momp_v9', 'mpx_full', 'stomp']}
        mo = rr['momp_v9']
        rows.append([X.integer(m), tcell(mo), X.pct(mo['prune_rate'], 1), tcell(rr['mpx_full']), tcell(rr['stomp']),
                     sp(mo, 'mpx'), sp(mo, 'stomp')])
    b += c.table('time_m', 'Thời gian thực thi (giây) và speedup của MOMP theo m (random walk, n = 2^{16}).',
                 ['m', 'MOMP', 'p', 'MPX', 'STOMP (1 lần)', 'so với MPX', 'so với STOMP'], rows,
                 [800, 1850, 900, 1850, 1300, 1200, 1200], sz=18)
    mo = [pick(S, 'momp_v9', m=m) for m in ms]
    slow = [r for r in mo if r['speedup_vs_mpx'] < 1]
    fast = [r for r in mo if r['speedup_vs_mpx'] >= 1]
    stomp_t = [r['median_s'] for r in X.select(S, algorithm='stomp')]
    mpx_t = [r['median_s'] for r in X.select(S, algorithm='mpx_full')]
    flat = max(stomp_t) / min(stomp_t) < 1.15 and max(mpx_t) / min(mpx_t) < 1.15
    txt = (f'Thời gian của MPX (từ {X.sec(min(mpx_t))} đến {X.sec(max(mpx_t))} giây) và STOMP (từ {X.sec(min(stomp_t))} đến '
           f'{X.sec(max(stomp_t))} giây) ')
    txt += ('gần như không đổi theo m, đúng với độ phức tạp O(n²) không phụ thuộc m. ' if flat else
            'thay đổi theo m dù độ phức tạp lý thuyết không phụ thuộc m. ')
    if st:
        txt += (f'STAMP không được đo lại theo m vì độ phức tạp O(n² log n) cũng không phụ thuộc m; ở n = 2^{{16}}, '
                f'm = 1.024 STAMP mất {X.sec(st["median_s"])} giây (TN2). ')
    if slow:
        txt += (f'Ngược lại, MOMP phụ thuộc mạnh vào m. Với m = {", ".join(X.integer(r["m"]) for r in slow)}, tỷ lệ cắt tỉa '
                f'chỉ {", ".join(X.pct(r["prune_rate"], 1) for r in slow)} và MOMP chậm hơn MPX '
                f'({", ".join(sp(r, "mpx") for r in slow)}): chi phí các mức thô và KTIP trở thành chi phí phụ. ')
    if fast:
        txt += (f'Với m = {", ".join(X.integer(r["m"]) for r in fast)}, tỷ lệ cắt tỉa là '
                f'{", ".join(X.pct(r["prune_rate"], 1) for r in fast)} và MOMP nhanh hơn MPX '
                f'({", ".join(sp(r, "mpx") for r in fast)}). ')
    # số mức thô không loại được mẫu nào, từ bản ghi vết (lịch trình của mã v9)
    nz = {}
    for m in ms:
        lv = sorted([r for r in L if r['m'] == m and r['schedule'] == 'ma_v9'], key=lambda r: -r['dsr'])
        coarse = [r for r in lv if r['dsr'] > 1]
        none = 0
        for k, r in enumerate(coarse):
            nxt = lv[k + 1]
            if nxt['samples_in'] >= r['samples_in']:
                none += 1
        nz[m] = (none, len(coarse))
    small = [m for m in ms if m <= 256]
    if small:
        txt += ('Bản ghi vết (exp3_dsr_levels.csv) cho thấy nguyên nhân: số mức thô không loại được mẫu dữ liệu nào là '
                + ', '.join(f'{nz[m][0]}/{nz[m][1]} với m = {X.integer(m)}' for m in ms) + '. Ở m nhỏ, đoạn con trên '
                'chuỗi giảm mẫu chỉ còn m/dsr điểm (với m = 256 và dsr = 64 chỉ còn 4 điểm), KTIP lớn và lbMP âm ở hầu '
                'hết vị trí, như bảng TLB ở mục 4.5.2 đã cho thấy.')
    b.append(D.body(txt))

    # ---- dsr khởi đầu ----
    b.append(D.body('Một câu hỏi liên quan là dsr khởi đầu. Bài báo dùng m/32 và cho rằng thay 32 bằng 16, 64 hay 128 không tạo '
                    'khác biệt đáng kể [9], còn mã v9 luôn bắt đầu ở 64 (mục 4.4.7, điểm 1). Nhóm chạy bản ghi vết với cả hai '
                    f'lịch trình trên cùng chuỗi; kết quả ở {c.B("dsr")}.'))
    rows, diffs, same_all = [], [], True
    for m in sorted({r['m'] for r in A}):
        v9 = X.one(A, m=m, schedule='ma_v9')
        p32 = X.one(A, m=m, schedule='m_chia_32')
        same = abs(v9['motif_dist'] - p32['motif_dist']) < 1e-6
        same_all = same_all and same
        diffs.append(abs(v9['prune_rate_final'] - p32['prune_rate_final']))
        rows.append([X.integer(m), f'{v9["initial_dsr"]} / {v9["rounds"]}', X.pct(v9['prune_rate_final'], 1), X.sec(v9['time_trace_s']),
                     f'{p32["initial_dsr"]} / {p32["rounds"]}', X.pct(p32['prune_rate_final'], 1), X.sec(p32['time_trace_s']),
                     'Có' if same else 'Không'])
    b += c.table('dsr', 'So sánh dsr khởi đầu của mã v9 (64) và của bài báo (m/32) – một lần chạy bản ghi vết mỗi cấu hình.',
                 ['m', 'v9: dsr₀ / số vòng', 'v9: p', 'v9: thời gian (s)', 'm/32: dsr₀ / số vòng', 'm/32: p',
                  'm/32: thời gian (s)', 'Cùng motif?'], rows, [700, 1300, 900, 1150, 1400, 950, 1250, 1050], sz=17)
    txt = ('Hai lịch trình cho cùng motif ở mọi m. ' if same_all else 'Hai lịch trình không cho cùng motif ở mọi m – cần xem lại. ')
    txt += ((f'Tỷ lệ cắt tỉa cuối cùng chênh nhau nhiều nhất {X.num(100 * max(diffs), 1)} điểm phần trăm. ' if max(diffs) > 0
             else 'Tỷ lệ cắt tỉa cuối cùng trùng nhau ở mọi m. ') + 'Lý do là tỷ lệ cắt tỉa '
            'được quyết định ở các mức mịn (4 và 2), có mặt trong cả hai lịch trình; các mức thô hơn chủ yếu giúp hạ bsf sớm. ')
    if max(diffs) < 0.05:
        txt += 'Số liệu này ủng hộ nhận định của bài báo rằng dsr khởi đầu không quan trọng. '
    txt += ('Bảng chỉ có một lần chạy mỗi cấu hình nên nhóm không kết luận về chênh lệch thời gian giữa hai lịch trình. ')
    if slow:
        txt += (f'Câu trả lời cho Q3: m là tham số quan trọng với MOMP – trên random walk này, với m ≤ '
                f'{X.integer(max(r["m"] for r in slow))} MOMP không có lợi so với MPX.')
    else:
        txt += 'Câu trả lời cho Q3: trên random walk này MOMP nhanh hơn MPX ở mọi m đã đo, mức độ tùy tỷ lệ cắt tỉa.'
    b.append(D.body(txt))
    return b


# =====================================================================
def sec55(c):
    S = X.rows('summary_exp4_noise.csv')
    Tl = X.rows('exp4_tlb.csv')
    b = [D.heading2('5.5. Thực nghiệm 4: Ảnh hưởng của nhiễu và các trường hợp xấu.'),
         D.body('Thực nghiệm này trả lời Q4, theo hai hướng. Hướng thứ nhất tái lập ý tưởng thí nghiệm nhiễu của bài báo '
                '(Hình 46): thêm nhiễu Gauss với độ lệch chuẩn σ tăng dần vào một random walk. Hướng thứ hai đo hai trường '
                'hợp xấu của mục 3.4.6 (phần b). Bài báo dùng n = 2^{20}, m = 2^{11} [9]; nhóm dùng n = 2^{16}, m = 1.024 '
                f'để đo được cả STOMP. Kết quả ở {c.H("noise")} và {c.B("noise")}.')]
    b += c.figure('noise', 'ch5_noise.png',
                  'Ảnh hưởng của nhiễu: (a) 256 điểm đầu của chuỗi ở từng mức σ; (b) thời gian thực thi theo σ (n = 2^{16}, m = 1.024).')
    rows = []
    cases = [('RWN', s) for s in (0, 0.1, 0.25, 0.5, 1, 2)] + [('NOISE', NAN), ('SINE', 300)]

    def tlb_of(name, prm, dsr=2):
        t = [r for r in Tl if r['dataset'] == name and r['dsr'] == dsr and
             ((X.isnan(prm) and X.isnan(r['param'])) or r['param'] == prm)]
        return t[0] if t else None

    for name, prm in cases:
        rr = {a: pick(S, a, dataset=name, param=prm) for a in ['momp_v9', 'mpx_full', 'stomp']}
        mo = rr['momp_v9']
        if mo is None:
            continue
        tl = tlb_of(name, prm)
        label = {'RWN': f'RW + nhiễu σ = {X.num(prm, 2).rstrip("0").rstrip(",")}', 'NOISE': 'NOISE (nhiễu thuần)',
                 'SINE': 'SINE (P = 300)'}[name]
        rows.append([label, X.num(mo['motif_dist'], 2), X.num(tl['tlb'], 3) if tl else '–', X.pct(mo['prune_rate'], 1),
                     tcell(mo), tcell(rr['mpx_full']), tcell(rr['stomp']), sp(mo, 'mpx'), sp(mo, 'stomp')])
    b += c.table('noise', 'Ảnh hưởng của nhiễu và các trường hợp xấu (n = 2^{16}, m = 1.024; thời gian tính bằng giây).',
                 ['Dữ liệu', 'bsf cuối', 'TLB 2-to-1', 'p', 'MOMP', 'MPX', 'STOMP (1 lần)', 'so với MPX', 'so với STOMP'], rows,
                 [1750, 750, 800, 700, 1350, 1350, 950, 850, 900], sz=16)
    rw = [pick(S, 'momp_v9', dataset='RWN', param=s) for s in (0, 0.1, 0.25, 0.5, 1, 2)]
    rw = [r for r in rw if r]
    nz = pick(S, 'momp_v9', dataset='NOISE', param=NAN)
    sn = pick(S, 'momp_v9', dataset='SINE', param=300)
    mpx_t = [r['median_s'] for r in X.select(S, algorithm='mpx_full')]
    flat = max(mpx_t) / min(mpx_t) < 1.15
    txt = f'Thời gian của MPX nằm trong khoảng {X.sec(min(mpx_t))} – {X.sec(max(mpx_t))} giây'
    txt += (', gần như không phụ thuộc dữ liệu, giống SCAMP trong Hình 46. ' if flat else '. ')
    txt += 'Thời gian của MOMP thì phụ thuộc vào dữ liệu. '
    if len(rw) >= 2:
        sp_rw = [r['speedup_vs_mpx'] for r in rw]
        dec = all(b_ <= a_ * 1.05 for a_, b_ in zip(sp_rw, sp_rw[1:]))
        txt += (f'Khi σ tăng từ 0 lên {X.num(rw[-1]["param"], 0)}, khoảng cách motif Top-1 tăng từ {X.num(rw[0]["motif_dist"], 2)} '
                f'lên {X.num(rw[-1]["motif_dist"], 2)}, tỷ lệ cắt tỉa từ {X.pct(rw[0]["prune_rate"], 1)} thành '
                f'{X.pct(rw[-1]["prune_rate"], 1)} và speedup so với MPX từ {sp(rw[0], "mpx")} thành {sp(rw[-1], "mpx")}')
        txt += (' – giảm dần theo mức nhiễu, cùng xu hướng với Hình 46. ' if dec else '. ')
    if nz and sn:
        both_slow = nz['speedup_vs_mpx'] < 1 and sn['speedup_vs_mpx'] < 1
        txt += (f'Ở hai trường hợp xấu, MOMP cắt tỉa được {X.pct(nz["prune_rate"], 1)} (NOISE) và {X.pct(sn["prune_rate"], 1)} '
                f'(SINE); speedup so với MPX là {sp(nz, "mpx")} và {sp(sn, "mpx")}. ')
        if both_slow:
            txt += ('Cả hai đều chậm hơn MPX: đây chính là chi phí phụ trong trường hợp xấu nhất của mục 3.4.6, khi MOMP làm '
                    'mọi việc của MPX cộng thêm các mức thô không cắt được gì.')
    b.append(D.body(txt))
    b.append(D.body(f'Để thấy vì sao, {c.H("dist")} vẽ lại theo cách của Hình 44 trên dữ liệu của nhóm: phân phối của MP chính '
                    'xác, của lbMP ở mức 2-to-1 và vị trí của bsf cuối cùng cho ba chuỗi.'))
    b += c.figure('dist', 'ch5_distributions.png',
                  'Phân phối MP chính xác (xám) và lbMP 2-to-1 (xanh) so với bsf cuối cùng (đỏ) trên random walk, nhiễu thuần và sóng sin.')
    fr = {k: (tlb_of(k, p) or {}).get('frac_lb_above_bsf', NAN) for k, p in [('RWN', 0), ('NOISE', NAN), ('SINE', 300)]}
    viol = max(r['lb_violation_rate'] for r in Tl)
    txt = (f'Tỷ lệ vị trí có lbMP 2-to-1 vượt bsf cuối cùng – phần chắc chắn bị cắt ở vòng cuối – là {X.pct(fr["RWN"], 1)} '
           f'trên random walk, {X.pct(fr["NOISE"], 1)} trên nhiễu thuần và {X.pct(fr["SINE"], 1)} trên sóng sin. ')
    if fr['NOISE'] < fr['RWN']:
        txt += ('Trên nhiễu thuần, không có cặp nào thật sự giống nhau nên bsf lớn và nằm ngay trong khối phân phối của MP – '
                'trường hợp "không gì là motif". ')
    if fr['SINE'] < fr['RWN']:
        txt += ('Trên sóng sin, bsf rất nhỏ nhưng MP của mọi vị trí cũng nhỏ tương tự vì mỗi đoạn con đều có một bản gần '
                'giống cách nó một chu kỳ – trường hợp "mọi thứ đều là motif". ')
    txt += ('Trên mọi chuỗi của thực nghiệm này, không có vị trí nào lbMP vượt MP. ' if viol == 0 else
            f'Trên mọi chuỗi của thực nghiệm này, tỷ lệ vị trí lbMP vượt MP lớn nhất là {X.pct(viol, 2)}. ')
    if nz and sn and nz['speedup_vs_mpx'] < 1 and sn['speedup_vs_mpx'] < 1:
        txt += ('Câu trả lời cho Q4: nhiễu và tính tuần hoàn làm giảm tỷ lệ cắt tỉa; ở hai thái cực MOMP chậm hơn chính '
                'thuật toán MP nó sử dụng, nhưng vẫn cho kết quả chính xác.')
    else:
        txt += 'Câu trả lời cho Q4: nhiễu và tính tuần hoàn làm giảm tỷ lệ cắt tỉa và do đó giảm speedup của MOMP.'
    b.append(D.body(txt))
    return b

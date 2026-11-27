# -*- coding: utf-8 -*-
"""Nội dung Chương 4: cài đặt MOMP và các thuật toán Matrix Profile trên MATLAB."""
import docx_lib as D
import data as X
from build_report import find_line, code_ranges
from content_ch4_momp import versions, ktip_example, lbmp_example, refine_analysis

UI = 'ui/integrations'
MOMP = f'{UI}/MOMP/momp_v9_ui.m'
MPX = f'{UI}/MOMP/mpx_v2.m'
KTIP = f'{UI}/MOMP/ktip_v1.m'
STAMP = f'{UI}/STAMP/Time_series_Self_Join_Fast.m'
STOMP = f'{UI}/STOMP/stomp_mstamp_ui.m'


def build(c):
    b = []
    b += intro(c)
    b += sec41(c)
    b += sec42(c)
    b += sec43(c)
    b += sec44(c)
    import content_ch4b
    b += content_ch4b.build(c)
    return b


# =====================================================================
def intro(c):
    return [
        D.heading1('CHƯƠNG 4 : CÀI ĐẶT THUẬT TOÁN MOMP VÀ CÁC THUẬT TOÁN MATRIX PROFILE TRÊN MATLAB'),
        D.body('Chương 3 đã trình bày nguyên lý của MASS, STAMP, STOMP và MOMP cùng giả mã của MOMP ở Bảng 2–6. '
               'Mục tiêu của chương này là đưa các thuật toán đó vào một chương trình MATLAB chạy được, kiểm chứng '
               'được và so sánh được với nhau. Nhóm không viết lại các thuật toán từ đầu mà sử dụng mã nguồn công khai '
               'của chính các tác giả: MOMP của Shahcheraghi và cộng sự [9], [18], STAMP của Yeh và cộng sự [15], '
               'STOMP qua bản mSTAMP của Yeh [20], MASS của Mueen [11] và MPX của Kamgar [19]. Phần việc của nhóm là '
               'xây dựng lớp tích hợp để các thuật toán dùng chung một hợp đồng dữ liệu, sửa các điểm chưa chặt chẽ '
               'khi ghép nối, kiểm thử từng thành phần, đo đạc và xây dựng giao diện minh họa MOMP Lab.'),
        D.body('Chương được tổ chức như sau: mục 4.1 mô tả môi trường và cấu trúc chương trình; mục 4.2 trình bày các '
               'quy ước dùng chung; mục 4.3 và 4.4 lần lượt trình bày phần cài đặt các thuật toán nền tảng và MOMP, '
               'đối chiếu từng bước với giả mã ở mục 3.4.4; mục 4.5 kiểm thử tính đúng; mục 4.6 minh họa quá trình '
               'thực thi của MOMP trên một chuỗi cụ thể; mục 4.7 giới thiệu chương trình minh họa MOMP Lab, gồm cả '
               'chế độ dữ liệu dòng với bộ máy cập nhật gia tăng chính xác do nhóm xây dựng.'),
    ] + canonical(c)


def canonical(c):
    """Bảng ký hiệu và ví dụ xuyên suốt EOG50 dùng chung cho Chương 4-5."""
    E = {r['key']: r['value'] for r in X.rows('ex_canonical.csv')}
    b = [D.body('Để người đọc theo dõi được mọi công thức trên cùng một chuỗi, nhóm chọn một ví dụ xuyên suốt cho cả '
                'Chương 4 và Chương 5: đoạn đầu n = '
                f'{X.integer(E["n"])} mẫu của bộ dữ liệu ★ EOG one hour 50 Hz (điện nhãn đồ, dữ liệu đi kèm bài báo MOMP '
                f'[25]), với m = {X.integer(E["m"])}. Tần số lấy mẫu 50 Hz được ghi theo tên tệp và theo mục V của bài báo '
                '[18] (ví dụ hai người ghi cùng một tín hiệu điện nhãn đồ ở 50 Hz và 400 Hz); tệp nguồn SOURCES.json '
                'không có trường tần số cho bộ này, nên giao diện MOMP Lab không tự đổi chỉ số sang giây. Với fs = 50 Hz, '
                f'm = {X.integer(E["m"])} mẫu tương ứng {X.num(E["len_s"], 2)} giây tín hiệu, đủ dài để chứa một chuỗi cử '
                'động mắt hoàn chỉnh. Lý do chọn bộ này và so sánh với các bộ khác được trình bày ở mục 5.1.2.'),
         D.body(f'{c.B("glossary")} tập hợp các ký hiệu dùng trong hai chương; mỗi ký hiệu được định nghĩa lại khi xuất '
                'hiện lần đầu.')]
    rows = [
        ['T = (t_{1}, …, t_{n})', 'Chuỗi thời gian n điểm; chỉ số bắt đầu từ 1 như MATLAB'],
        ['m, L = n − m + 1', 'Độ dài motif; số đoạn con độ dài m'],
        ['T_{i,m}', 'Đoạn con (t_{i}, …, t_{i+m−1}); μ_{i}, σ_{i} là trung bình và độ lệch chuẩn quần thể của nó'],
        ['QT_{i,j}', 'Tích vô hướng thô của T_{i,m} và T_{j,m}'],
        ['r_{i,j}, d_{i,j}', 'Hệ số tương quan Pearson và khoảng cách Euclid chuẩn hóa Z của hai đoạn'],
        ['E = ⌊m/2⌋', 'Bán kính vùng loại trừ: cặp hợp lệ khi |i − j| > E'],
        ['D_{i}, P, I', 'Distance profile của đoạn i; Matrix Profile và Matrix Profile Index'],
        ['dsr', 'Tỷ lệ giảm mẫu PAA (64, 32, …, 2, 1)'],
        ['AMP_{dsr}, KTIP_{dsr}, lbMP_{dsr}', 'MP xấp xỉ trên chuỗi PAA (đã nhân √dsr), bán kính cohort, cận dưới của MP'],
        ['bsf', 'Khoảng cách nhỏ nhất tìm được tới thời điểm đang xét (best-so-far)'],
        ['p', 'Tỷ lệ cắt tỉa: phần mẫu dữ liệu đã bị loại trước bước tính chính xác, p = 1 − n_{còn lại}/n'],
        ['fs, t', 'Tần số lấy mẫu (Hz); thời điểm của chỉ số i: t = (i − 1)/fs'],
        ['S_{A}, GM', 'Speedup của MOMP so với thuật toán A; trung bình nhân của nhiều speedup'],
        ['e_{max}, e_{rel}', 'Sai số tuyệt đối và tương đối lớn nhất của distance profile so với tính theo định nghĩa (kiểm tra số học của MASS, mục 4.3.1)'],
    ]
    b += c.table('glossary', 'Bảng ký hiệu dùng trong Chương 4 và Chương 5.', ['Ký hiệu', 'Ý nghĩa'], rows,
                 [2900, 5700], sz=21, align=['left', 'left'])
    b.append(D.body('Các ký hiệu được giữ đúng như ở Chương 2–3; riêng KTIP luôn được viết kèm chỉ số dsr để nhắc rằng mỗi '
                    'mức giảm mẫu có một profile riêng.'))
    return b


# =====================================================================
def sec41(c):
    e = X.env()
    b = [D.heading2('4.1. Môi trường và tổ chức chương trình.'),
         D.heading3('4.1.1. Môi trường cài đặt.'),
         D.body(f'Toàn bộ chương trình và thực nghiệm được thực hiện trên một máy tính xách tay duy nhất, cùng một '
                f'phiên bản MATLAB và cùng số luồng tính toán cho mọi thuật toán. Cấu hình được ghi tự động vào file '
                f'results_v3/env.txt khi chạy run_v3.py và được tóm tắt ở {c.B("env")}.')]
    rows = [
        ['Bộ xử lý (CPU)', e['CPU']],
        ['Số nhân / luồng', e['Số nhân/luồng']],
        ['Bộ nhớ RAM', e['RAM']],
        ['Hệ điều hành', e['Hệ điều hành']],
        ['Phần mềm', 'MATLAB ' + e['MATLAB']],
        ['Toolbox', e['Toolbox']],
        ['Số luồng tính toán', e['maxNumCompThreads (dùng chung cho mọi thuật toán)'] + ' (maxNumCompThreads, đặt cố định cho mọi thuật toán)'],
        ['Bộ xử lý đồ họa (GPU)', e.get('GPU', '–')],
        ['Python cho GPU', e.get('Python (cho GPU)', '–').split(' tại ')[0] + ' (gọi từ MATLAB qua pyenv, chế độ OutOfProcess)'],
        ['Ngôn ngữ dựng báo cáo, hình', 'MATLAB (hình, số liệu); Python 3 thư viện chuẩn (điều phối đợt đo, tổng hợp, ghép bảng '
                                        'vào báo cáo)'],
    ]
    b += c.table('env', 'Cấu hình phần cứng và phần mềm dùng cho cài đặt và thực nghiệm.',
                 ['Thành phần', 'Cấu hình'], rows, [2600, 6000], align=['left', 'left'])
    b.append(D.body(f'Bộ xử lý i5-12500H là loại lai gồm nhân hiệu năng cao và nhân tiết kiệm điện. Mặc định MATLAB dùng '
                    f'số luồng bằng số nhân vật lý cho các phép toán vector và FFT; nhóm đặt cố định '
                    f'{e["maxNumCompThreads (dùng chung cho mọi thuật toán)"]} luồng (maxNumCompThreads) cho mọi lần đo để '
                    'kết quả ổn định và mọi thuật toán dùng cùng một giới hạn tài nguyên. Cần lưu ý rằng vòng lặp vô hướng '
                    'của MATLAB (như trong MPX và KTIP) chỉ chạy trên một luồng, còn các phép toán trên cả vector (như '
                    'trong STOMP và FFT của STAMP) được thư viện của MATLAB song song hóa. Điểm này ảnh hưởng tới hằng số '
                    'thời gian của từng thuật toán: cùng 4 luồng nhưng Brute Force (phép nhân ma trận của BLAS), STOMP và '
                    'STAMP tận dụng được cả 4 luồng, còn MPX và KTIP – phần lớn thời gian của MOMP – chỉ chạy trên một luồng. '
                    'Thiết lập này bất lợi cho MOMP, nên các speedup của MOMP ở Chương 5 là ước lượng thận trọng. GPU của máy là loại '
                    'dành cho máy xách tay với 4 GB bộ nhớ; các nhân GPU của nhóm dùng số thực độ chính xác kép (float64), '
                    'loại phép tính mà GPU tiêu dùng chạy chậm hơn nhiều so với độ chính xác đơn, nên mức tăng tốc GPU ở '
                    'Chương 5 là cận dưới so với GPU dành cho tính toán khoa học.'))

    b.append(D.heading3('4.1.2. Tổ chức mã nguồn.'))
    b.append(D.body(f'Mã nguồn được chia thành ba lớp, thể hiện ở {c.B("dirs")}: mã gốc của tác giả được giữ nguyên từng byte '
                    'trong thư mục src/; lớp tích hợp của nhóm nằm trong ui/integrations/ (mỗi file ghi rõ nguồn và các thay '
                    'đổi); giao diện và các hàm dùng chung nằm trong ui/+motifdemo/; mã kiểm thử và thực nghiệm phục vụ '
                    'báo cáo nằm trong bao-cao/output/experiments/.'))
    rows = [
        ['src/MOMP/, src/STAMP/, src/STOMP/, src/MASS/', 'Mã gốc của tác giả, giữ nguyên, có mã băm SHA-256 trong SOURCES.json'],
        ['ui/integrations/MOMP/', 'momp_v9_ui.m (MOMP), ktip_v1.m (KTIP), paa.m (PAA), mpx_v2.m (MPX)'],
        ['ui/integrations/STAMP/', 'Time_series_Self_Join_Fast.m (STAMP gốc, có hàm con MASS V1 fastfindNN); '
                                   'stamp_mass_ui.m (vòng lặp STAMP với MASS V2/V3/V4)'],
        ['ui/integrations/STOMP/', 'stomp_mstamp_ui.m (STOMP, rút từ mSTAMP về một chiều)'],
        ['ui/integrations/MASS/', 'MASS_V2.m, MASS_V3.m, MASS_V4.m (mục 4.3.1, 4.3.2)'],
        ['ui/integrations/BRUTEFORCE/', 'brute_force_ui.m (Brute Force theo định nghĩa, chuẩn đối chiếu, mục 4.3.4)'],
        ['ui/+motifdemo/', 'Hàm dùng chung: runAlgorithm, validateInput, normalize, checkpoint, IncrementalMotif '
                           '(streaming gia tăng); giao diện MOMP Lab'],
        ['ui/tests/', 'Bộ kiểm thử của giao diện và các bộ máy tính (chạy bằng runtests)'],
        ['bao-cao/output/experiments/', 'run_v3.py (bộ điều phối), run_step_v3.m, test_*.m (mục 4.5), bf_ref_v4.m (đáp án Brute Force), '
                                        'exp14_grid.m (lưới chung), exp0–exp13 (Chương 4–5), make_figures*.m'],
        ['bao-cao/output/results_v3/', 'env.txt, kết quả đo dạng CSV (mỗi dòng một lần đo), log anytime (logs/), trạng thái và bộ nhớ của từng lần đo'],
        ['bao-cao/output/figures_v3/', 'Hình của Chương 4–5 (PNG 300 dpi)'],
    ]
    b += c.table('dirs', 'Cấu trúc thư mục của chương trình.', ['Thư mục', 'Nội dung'], rows, [3600, 5000],
                 align=['left', 'left'])
    b.append(D.body(f'Việc tách mã gốc và lớp tích hợp giúp mọi thay đổi của nhóm đều truy vết được: thư mục '
                    'ui/integrations/patches/ lưu bản so sánh (diff) giữa mã gốc và mã tích hợp. '
                    f'{c.H("arch")} cho thấy quan hệ giữa các lớp và đường đi của số liệu từ phép đo tới báo cáo.'))
    b += c.figure('arch', 'ch4_architecture.png',
                  'Kiến trúc chương trình và đường đi của số liệu từ phép đo tới bảng, hình trong báo cáo.', width_cm=15.0)
    b.append(D.body('Hai điểm của kiến trúc này quyết định độ tin cậy của số liệu. Thứ nhất, giao diện và các script thực '
                    'nghiệm gọi cùng một hàm runAlgorithm, nên một cặp motif hiện trên giao diện và một dòng trong bảng '
                    'số liệu là kết quả của cùng một đoạn mã. Thứ hai, không có con số nào được gõ tay vào báo cáo: mỗi '
                    'phép đo được ghi thành một dòng của một file CSV trong results_v3/, các bảng tổng hợp do '
                    'summarize_results.m tạo ra, còn bảng và hình của Chương 4–5 được dựng tự động từ các file đó; chú '
                    'thích của từng bảng, hình ghi rõ script và file nguồn. Chức năng, đầu vào và đầu ra của các file '
                    f'chính được liệt kê ở {c.B("files")}.'))
    rows = [
        ['motifdemo.runAlgorithm', 'Điều phối: kiểm tra dữ liệu, biến đổi chung, gọi thuật toán, đo thời gian, tính lại khoảng cách', 'T, m, mã thuật toán', 'cặp (i, j), d, runtime, detail'],
        ['motifdemo.validateInput', 'Kiểm tra dữ liệu, lập mặt nạ đoạn hằng', 'T, m', 'T (cột), valid'],
        ['motifdemo.normalize', 'Chuẩn hóa Z một đoạn (độ lệch chuẩn quần thể)', 'đoạn x', 'z'],
        ['momp_v9_ui', 'MOMP: vòng lặp cắt tỉa rồi tăng độ mịn', 'T, m, valid', 'bsf, cặp, lịch sử từng vòng'],
        ['ktip_v1', 'Tính KTIP cho mọi mức dsr', 'T, m, dsr khởi đầu', 'ma trận KTIP'],
        ['paa', 'Giảm mẫu bằng trung bình từng khối', 'T, số khối', 'chuỗi giảm mẫu'],
        ['mpx_v2', 'Matrix Profile chính xác theo đường chéo (MPX)', 'T, minlag, m, map', 'MP, MPI, cặp motif'],
        ['Time_series_Self_Join_Fast', 'STAMP gốc: MASS V1 cho từng truy vấn theo thứ tự ngẫu nhiên', 'T, m', 'MP, MPI'],
        ['stamp_mass_ui', 'STAMP với MASS V2/V3/V4 (cùng vòng lặp, chỉ thay MASS)', 'T, m, phiên bản, valid', 'MP, MPI'],
        ['stomp_mstamp_ui', 'STOMP: truy hồi tích vô hướng theo hàng', 'T, m, valid', 'MP, MPI'],
        ['brute_force_ui', 'Brute Force: mọi cặp theo định nghĩa (nhân ma trận theo khối), kiểm chứng trực tiếp, cặp '
                           'đồng hạng – chuẩn đối chiếu', 'T, m, valid', 'd, cặp, danh sách đồng hạng'],
        ['IncrementalMotif', 'Motif Top-1 chính xác trên chuỗi tăng dần, cập nhật O(n) mỗi mẫu', 'từng mẫu x, m',
         'bsf, cặp, (MP)'],
    ]
    b += c.table('files', 'Các file chính: chức năng, đầu vào và đầu ra.', ['Hàm / file', 'Chức năng', 'Đầu vào', 'Đầu ra'],
                 rows, [2900, 2800, 1450, 1550], sz=20, align=['left', 'left', 'left', 'left'])
    b.append(D.body(f'Mọi thuật toán đều được gọi qua một giao tiếp thống nhất: đầu vào là chuỗi T và độ dài motif m; '
                    f'đầu ra là cặp chỉ số (i, j) của motif Top-1, khoảng cách d, thời gian chạy và các thông tin riêng '
                    f'của thuật toán (ví dụ lịch sử từng vòng của MOMP). {c.B("conv")} tóm tắt các quy ước dùng chung. '
                    'Nhờ giao tiếp thống nhất này, chương trình thực nghiệm chỉ cần đổi mã thuật toán là chạy được '
                    'cùng một cấu hình cho MOMP, STAMP và STOMP.'))
    rows = [
        ['Đầu vào', 'T: vector số thực hữu hạn (n điểm); m: số nguyên, 4 ≤ m ≤ ⌊n/2⌋; báo cáo dùng m là lũy thừa của 2'],
        ['Đầu ra', 'Cặp (i, j) với i < j, khoảng cách d, runtime (giây), detail (lịch sử, log anytime)'],
        ['Chỉ số', 'Bắt đầu từ 1 (quy ước của MATLAB); đoạn con thứ i là T(i : i+m−1)'],
        ['Chuẩn hóa Z', 'Độ lệch chuẩn quần thể (chia m); đoạn hằng (σ = 0) không được tham gia cặp nào'],
        ['Vùng loại trừ', 'Cặp hợp lệ khi |i − j| > ⌊m/2⌋, áp dụng cho mọi thuật toán'],
        ['Khoảng cách trả về', 'Tính lại trên hai đoạn gốc bằng motifdemo.normalize; sai khác lớn sẽ báo lỗi'],
        ['Đo thời gian', 'tic/toc bao quanh đúng lời gọi thuật toán, không gồm kiểm tra dữ liệu, vẽ hình, ghi file'],
    ]
    b += c.table('conv', 'Quy ước dùng chung cho mọi thuật toán.', ['Mục', 'Quy ước'], rows, [2000, 6600],
                 align=['left', 'left'])
    b.append(D.body('Quy ước tính lại khoảng cách trên hai đoạn gốc có ý nghĩa kiểm soát chất lượng: nếu một thuật '
                    'toán trả về cặp (i, j) mà khoảng cách thực của cặp đó khác khoảng cách thuật toán báo cáo, '
                    'runAlgorithm dừng với lỗi thay vì đưa kết quả sai vào bảng số liệu. Mọi con số khoảng cách trong '
                    'Chương 4–5 vì vậy là khoảng cách thật giữa hai đoạn con của chuỗi đầu vào.'))
    return b


# =====================================================================
def sec42(c):
    b = [D.heading2('4.2. Các hàm nền tảng dùng chung.'),
         D.body('Lời mở đầu nêu yêu cầu so sánh công bằng giữa các thuật toán. Vì mã của từng thuật toán đến từ các '
                'tác giả khác nhau, mỗi bản tự tính trung bình và độ lệch chuẩn trượt theo cách riêng của nó. Điều '
                'nhóm thống nhất được là hợp đồng dữ liệu bao quanh chúng: cùng một bước kiểm tra và biến đổi dữ '
                'liệu, cùng định nghĩa chuẩn hóa Z, cùng vùng loại trừ và cùng cách tính lại khoảng cách kết quả. '
                'Các mục dưới đây trình bày từng thành phần đó.'),
         D.heading3('4.2.1. Chuẩn hóa Z và khoảng cách Euclid chuẩn hóa.'),
         D.body('Với đoạn con bắt đầu tại i, trung bình và độ lệch chuẩn được tính theo đúng định nghĩa ở mục 2.1.2 '
                '(độ lệch chuẩn quần thể, chia cho m):'),
         D.equation(r'\mu_{i} = \frac{1}{m}\sum_{k=0}^{m-1} t_{i+k}, \quad \sigma_{i}^{2} = \frac{1}{m}\sum_{k=0}^{m-1} t_{i+k}^{2} - \mu_{i}^{2}'),
         D.body('Để tính cho mọi i trong thời gian O(n), STAMP và STOMP dùng tổng tích lũy của t và t² (kỹ thuật '
                'chuẩn hóa đúng lúc ở mục 3.1.2), MPX dùng trung bình trượt có bù sai số làm tròn, còn KTIP dùng '
                'hàm movstd của MATLAB. Từ tích vô hướng $QT_{i,j}$ của hai đoạn, khoảng cách Euclid chuẩn hóa Z được '
                'tính mà không cần chuẩn hóa từng đoạn:'),
         D.equation(r'd_{i,j} = \sqrt{2m\left(1 - \frac{QT_{i,j} - m\mu_{i}\mu_{j}}{m\sigma_{i}\sigma_{j}}\right)} = \sqrt{2m(1 - r_{i,j})}'),
         D.body('trong đó $r_{i,j}$ là hệ số tương quan Pearson của hai đoạn, đúng như quan hệ đã nêu ở mục 2.1.2. '
                'Công thức cho thấy trực giác của khoảng cách chuẩn hóa Z: nó chỉ phụ thuộc vào mức tương quan về hình '
                'dạng, không phụ thuộc vào mức nền hay biên độ của hai đoạn. Hai đoạn cùng hình dạng (r = 1) có d = 0; '
                'hai đoạn không tương quan (r = 0) có d = √(2m); hai đoạn ngược pha (r = −1) có d = 2√m.'),
         ]
    b += canonical_pair(c)
    b.append(D.body('Từ khoảng cách giữa hai đoạn, các đối tượng của bài toán được định nghĩa thống nhất cho mọi thuật '
                    'toán. Distance profile của đoạn i là vector khoảng cách từ đoạn i tới mọi đoạn khác, trong đó các '
                    'đoạn nằm trong vùng loại trừ (mục 4.2.2) được gán vô cùng:'))
    b.append(D.equation(r'D_{i}(j) = d_{i,j} \text{ nếu } |i-j| > E, \quad D_{i}(j) = \infty \text{ nếu } |i-j| \le E, \quad E = \lfloor m/2 \rfloor'))
    b.append(D.body('Matrix Profile P và Matrix Profile Index I lưu giá trị nhỏ nhất và vị trí đạt giá trị nhỏ nhất của '
                    'từng distance profile; motif Top-1 là cặp có khoảng cách nhỏ nhất trên toàn bộ ma trận:'))
    b.append(D.equation(r'P(i) = \min_{j} D_{i}(j), \quad I(i) = \arg\min_{j} D_{i}(j), \quad d^{*} = \min_{i} P(i)'))
    b.append(D.body(f'{c.H("dprofile")} là distance profile của đoạn A trong ví dụ EOG50. Vùng xám quanh A là vùng loại '
                    'trừ; điểm thấp nhất ngoài vùng này là láng giềng gần nhất của A, tức giá trị P(A).'))
    b += c.figure('dprofile', 'ch4_distance_profile.png',
                  'Distance profile của đoạn A trên EOG50 (n = 2^{16}, m = 512), tính theo định nghĩa.')
    E = {r['key']: r['value'] for r in X.rows('ex_canonical.csv')}
    same = 'trùng với' if int(E['nn_idx']) == int(E['i_B']) else 'khác'
    b.append(D.body(f'Láng giềng gần nhất của A nằm ở vị trí {X.integer(E["nn_idx"])}, {same} vị trí của B, với khoảng cách '
                    f'{X.num(E["nn_dist"], 4)}; trung vị của distance profile là {X.num(E["dp_median"], 2)}. Khoảng cách tới '
                    'láng giềng nhỏ hơn nhiều so với mức điển hình chính là dấu hiệu của một motif nổi bật. Đây cũng là lý '
                    'do một cặp motif luôn gồm hai đoạn là láng giềng gần nhất của nhau: d* nhỏ nhất trên toàn ma trận nên '
                    'cũng nhỏ nhất trên hàng của A và hàng của B. '
                    f'Hàm motifdemo.normalize ở {c.M("normalize")} là định nghĩa gốc mà nhóm dùng để tính lại khoảng cách '
                    'của mọi cặp kết quả và để làm đáp án đối chiếu.'))
    b += c.code('normalize', 'Hàm chuẩn hóa Z dùng chung.', 'ui/+motifdemo/normalize.m', 1, 9)
    b.append(D.body('Hàm từ chối đoạn có độ lệch chuẩn bằng 0 thay vì trả về một khoảng cách tùy ý. Đây là cách nhóm xử '
                    'lý đoạn phẳng (σ ≈ 0) – nguồn lỗi số học thứ hai đã nêu ở mục 3.1.8. Ở mức cả chuỗi, hàm '
                    f'validateInput ({c.M("validate")}) lập mặt nạ valid đánh dấu các đoạn chứa ít nhất một thay đổi '
                    'giá trị; mọi thuật toán gán khoảng cách vô cùng cho các đoạn hằng, nên không thuật toán nào có thể '
                    'chọn chúng làm motif.'))
    b += c.code('validate', 'Kiểm tra đầu vào và lập mặt nạ đoạn hằng.', 'ui/+motifdemo/validateInput.m', 1, 20)
    a = find_line('ui/+motifdemo/runAlgorithm.m', '[T,valid]=motifdemo.validateInput(T,m);')
    b.append(D.body('Ngoài ra, trước khi gọi thuật toán, runAlgorithm trừ toàn chuỗi cho T(1) và chia cho biên độ lớn '
                    f'nhất (dòng {a}–{a + 4} của runAlgorithm.m). Phép biến đổi affine chung này không làm thay đổi bất kỳ '
                    'đoạn con nào sau chuẩn hóa Z. Về lý thuyết, trừ T(1) hạn chế triệt tiêu số học khi chuỗi có mức nền '
                    'rất lớn so với dao động; trên các chuỗi của đồ án (mức nền nhỏ) bước này không làm giảm sai số khoảng '
                    'cách (mục 4.3.1). Nguồn lỗi thứ ba ở mục 3.1.8 – bình phương khoảng cách âm rất nhỏ '
                    'do làm tròn – được xử lý bằng cách chặn dưới max(0, ·) trước khi lấy căn ở cả STAMP, STOMP và MPX.'))
    from content_ch4_mass import analysis
    b += analysis(c, 'an_common', 'Phân tích mã các hàm dùng chung (runAlgorithm, validateInput, normalize).',
                  'runAlgorithm kiểm tra đầu vào, biến đổi affine toàn chuỗi, nạp đúng thư mục tích hợp của thuật toán, đặt '
                  'seed, bấm giờ quanh đúng lời gọi thuật toán rồi tính lại d_{z} của cặp trả về bằng normalize trên dữ liệu gốc.',
                  'Một hợp đồng chung cho mọi thuật toán, nên khác biệt về kết quả chỉ có thể đến từ thuật toán; cặp có '
                  'khoảng cách báo cáo sai lệch khoảng cách thật bị chặn lại; đồng hồ không gồm kiểm tra dữ liệu, vẽ hay ghi file.',
                  'Mặt nạ đoạn hằng trong O(n) bằng tổng tích lũy số lần đổi giá trị: changes = [0; cumsum(diff(T) ≠ 0)], '
                  'đoạn i hợp lệ khi changes(i+m−1) − changes(i) > 0; onCleanup khôi phục đường dẫn MATLAB và trạng thái '
                  'bộ sinh số ngẫu nhiên sau mỗi lần chạy, tránh gọi nhầm hàm trùng tên giữa các thư mục tích hợp.',
                  'NaN/Inf bị từ chối (chương trình không tự thay dữ liệu); m ngoài [4, ⌊n/2⌋] báo lỗi; chuỗi không có hai '
                  'đoạn không hằng thỏa vùng loại trừ báo lỗi; đoạn hằng tuyệt đối bị loại mà không cần ngưỡng biên độ, '
                  'còn đoạn gần hằng (σ nhỏ nhưng khác 0) vẫn hợp lệ và được chuẩn hóa bình thường.')

    b.append(D.heading3('4.2.2. Vùng loại trừ (Exclusion Zone).'))
    b.append(D.body('Mã gốc của các tác giả dùng các bán kính khác nhau: STAMP gốc dùng round(m/4), mSTAMP dùng '
                    'round(m/2). Nếu giữ nguyên, hai thuật toán có thể trả về hai cặp khác nhau chỉ vì định nghĩa khác '
                    'nhau về cặp hợp lệ. Nhóm thống nhất một quy tắc cho mọi thuật toán, khớp với mục 1.2.2:'))
    b.append(D.equation(r'\left|i - j\right| > \lfloor m/2 \rfloor'))
    lo = find_line(STOMP, 'D=sqrt(max(0,real(squared)));')
    b.append(D.body(f'Với các thuật toán duyệt theo distance profile (STAMP, STOMP), vùng loại trừ được áp dụng bằng '
                    f'cách gán vô cùng cho đoạn [i − ⌊m/2⌋, i + ⌊m/2⌋] của distance profile, như {c.M("excl")}. Với '
                    'MPX, điều kiện được kiểm tra trực tiếp theo chỉ số gốc của hai đoạn (mục 4.4.6), nhờ đó vẫn đúng '
                    'khi chuỗi đã bị cắt tỉa và ghép nối.'))
    b += c.code('excl', 'Áp dụng vùng loại trừ trong distance profile của STOMP.', STOMP, lo, lo + 3)
    b.append(D.body('Kiểm thử U12 ở mục 4.5.1 xác nhận cả ba thuật toán đều trả về cặp thỏa |i − j| > ⌊m/2⌋. Do '
                    'mọi thuật toán dùng chung định nghĩa này, mọi khác biệt về cặp motif (nếu có) chỉ có thể đến từ '
                    'chính thuật toán, không đến từ quy ước.'))

    b.append(D.heading3('4.2.3. Giảm mẫu PAA và tăng mẫu (upsample).'))
    b.append(D.body('PAA với tỷ lệ dsr thay mỗi khối dsr điểm liên tiếp bằng trung bình của khối (mục 2.3.2):'))
    b.append(D.equation(r"T'_{k} = \frac{1}{dsr}\sum_{l=(k-1)dsr+1}^{k \cdot dsr} t_{l}, \quad k = 1, \ldots, \lceil n/dsr \rceil"))
    b.append(D.body(f'Hàm paa.m của tác giả ({c.M("paa")}) giả định độ dài chia hết cho số khối. Khi n không chia hết '
                    'cho dsr, mã gốc momp_v9.m đệm randn tới bội của dsr rồi gọi paa với ⌊n/dsr⌋ khối. Khi số khối lớn '
                    'hơn dsr (trường hợp thường gặp), paa chỉ lấy ⌊n/dsr⌋·dsr mẫu đầu: phần đệm bị bỏ, kéo theo n mod dsr '
                    'mẫu cuối của dữ liệu thật cũng bị bỏ; chỉ khi chuỗi ngắn (số khối không quá dsr) thì độ dài khối lớn '
                    'hơn dsr và giá trị randn đi vào PAA. Với n và dsr đều là lũy thừa của 2 như trong thực nghiệm, trường '
                    'hợp này không xảy ra. Bản '
                    'tích hợp của nhóm đệm bằng cách lặp lại điểm cuối cho đủ khối (kiểm thử U3.2: T = 1..10, dsr = 4 '
                    'cho [2,5; 6,5; 9,75]). Cách này không tạo dữ liệu nhân tạo có thể trở thành motif và cho kết quả '
                    'xác định.'))
    b += c.code('paa', 'Hàm PAA của tác giả (giữ nguyên).', f'{UI}/MOMP/paa.m', 1, 13)
    b.append(D.body('Chiều ngược lại, mỗi giá trị tính trên chuỗi giảm mẫu được lặp lại dsr lần bằng repelem rồi cắt '
                    'về đúng n − m + 1 phần tử (kiểm thử U4). Vị trí i của chuỗi gốc vì vậy nhận giá trị của khối '
                    '⌈i/dsr⌉ – khối có điểm neo (anchor) là ⌊(i−1)/dsr⌋·dsr + 1.'))
    b.append(D.body(f'{c.H("paa")} minh họa PAA trên đoạn A của ví dụ EOG50 ở ba mức dsr. Ở dsr = 4, đường bậc thang '
                    'vẫn bám sát hình dạng gốc; ở dsr = 64, đoạn 512 điểm chỉ còn 8 giá trị nên chỉ giữ được xu hướng chính. '
                    'Đây là lý do MP trên chuỗi giảm mẫu chỉ là xấp xỉ và cần được bù bằng KTIP để trở thành cận dưới '
                    '(mục 4.4.3).'))
    b += c.figure('paa', 'ch4_paa_levels.png', 'PAA của đoạn A (EOG50, m = 512) ở ba mức dsr; đường xám là đoạn gốc.')
    b.append(D.body('Tóm lại, mọi thuật toán dùng chung bước chuẩn bị dữ liệu, định nghĩa chuẩn hóa Z, mặt nạ đoạn '
                    'hằng, vùng loại trừ và bước tính lại khoảng cách. Đây là cơ sở để các so sánh ở Chương 5 phản ánh '
                    'khác biệt của thuật toán chứ không phải của quy ước. Phần chưa thống nhất được là cách mỗi mã '
                    'gốc tự tính thống kê trượt; ảnh hưởng của nó lên sai số được đo ở mục 4.5.3.'))
    return b


# =====================================================================
def sec43(c):
    import content_ch4_mass
    return content_ch4_mass.build(c)


# =====================================================================
def sec44(c):
    b = [D.heading2('4.4. Cài đặt thuật toán MOMP.'),
         D.heading3('4.4.1. Kiến trúc tổng thể và ánh xạ giả mã sang chương trình.')]
    b.append(D.body(f'Bản MOMP được dùng là momp_v9 – README của mã nguồn chính thức hướng dẫn chạy MOMP bằng momp_v9 '
                    f'(lý do chọn phiên bản và số liệu so sánh các phiên bản ở cuối mục này). '
                    f'Nhóm tích hợp bản này thành momp_v9_ui.m với cùng luồng xử lý: KTIP → MP gần đúng trên PAA → tinh '
                    f'chỉnh bsf → cận dưới → cắt tỉa → giảm dsr. {c.H("flow")} là sơ đồ luồng xử lý, mỗi khối ghi kèm '
                    'dòng giả mã tương ứng.'))
    b += c.figure('flow', 'ch4_flowchart.png', 'Sơ đồ luồng xử lý của MOMP trong chương trình của nhóm (momp_v9_ui).',
                  width_cm=13.0)
    b.append(D.body('Sơ đồ cho thấy MOMP là một vòng lặp đơn giản: mỗi vòng chỉ làm việc với phần dữ liệu còn sống sót '
                    'từ vòng trước, nên chi phí của các vòng sau phụ thuộc vào hiệu quả cắt tỉa của các vòng trước – đúng '
                    f'cơ chế "cắt tỉa rồi tăng độ mịn" ở mục 3.4.3. Ánh xạ chi tiết giữa giả mã và chương trình ở {c.B("map")}.'))
    l_kt = find_line(MOMP, 'ktip=ktip_v1(T,m,dd);')
    l_dd = find_line(MOMP, 'dd=min(cap,2^floor(log2(m/2)));')
    l_paa = find_line(MOMP, 'nw=numel(work); padded=')
    l_amp = find_line(MOMP, '[amp,~,locations]=mpx_v2(down,')
    l_ref = find_line(MOMP, '[best,pair]=refineOriginal(T,m,anchors,dd,valid,best,pair);')
    l_lb = find_line(MOMP, 'lowerCoarse=sqrt(dd)*amp(1:numel(starts))-k;')
    l_up = find_line(MOMP, 'lower=repelem(lower,dd);')
    l_tg = find_line(MOMP, 'targets=find(lower<=best')
    l_pr = find_line(MOMP, '[work,map]=pruneOriginal(T,m,map,targets);')
    l_fin = find_line(MOMP, '[P,~,locations]=mpx_v2(work,exclusion+1,m,map);')
    rows = [
        ['Bảng 2, dòng 1–3', 'Khởi tạo T₀, dsr, bsf', f'momp_v9_ui dòng {l_dd}–{l_dd + 3}'],
        ['Bảng 2, dòng 4 / Bảng 3', 'computeKTIP', f'ktip_v1 (gọi ở dòng {l_kt})'],
        ['Bảng 2, dòng 5–6', 'Vòng lặp, chọn cột KTIP', f'while true …; current = ktip(:, log2(dd))'],
        ['Bảng 4, dòng 2–3', 'PAA và MP trên chuỗi giảm mẫu', f'dòng {l_paa}–{l_amp} (paa, mpx_v2)'],
        ['Bảng 4, dòng 4–6', 'lbMP và upsample', f'dòng {l_lb}–{l_up}'],
        ['Bảng 2, dòng 8 / Bảng 5', 'refineBSFloc', f'refineOriginal (gọi ở dòng {l_ref})'],
        ['Bảng 2, dòng 9–10 / Bảng 6', 'prune, T = prnT', f'dòng {l_tg}; pruneOriginal (dòng {l_pr})'],
        ['Bảng 2, dòng 11', 'dsr = dsr/2', f'dòng {l_pr + 1}'],
        ['Bảng 2, dòng 12–14', 'MP chính xác, trả kết quả', f'dòng {l_fin} (mpx_v2 trên phần sống sót)'],
    ]
    b += c.table('map', 'Ánh xạ giả mã MOMP (Bảng 2–6, mục 3.4.4) sang chương trình MATLAB.',
                 ['Giả mã', 'Bước', 'Vị trí trong mã (ui/integrations/MOMP)'], rows, [2700, 2700, 3300], sz=21,
                 align=['left', 'left', 'left'])
    b.append(D.body('Có hai điểm cần lưu ý ngay từ ánh xạ này. Thứ nhất, dsr khởi đầu trong mã không phải m/32 như dòng '
                    '2 của Bảng 2: mã gốc momp_v9.m tính dsr theo m ở dòng 48 nhưng ghi đè bằng hằng số 64 ở dòng 49; bản '
                    'tích hợp giữ hành vi này dưới dạng min(64, m/2). Với mọi m ≥ 128, MOMP vì vậy luôn chạy sáu mức thô '
                    '(64, 32, 16, 8, 4, 2) rồi tới bước chính xác. Thứ hai, thuật toán MP ở dòng 13 của Bảng 2 là MPX '
                    '(mpx_v2) chứ không phải SCAMP. MPX dùng cùng công thức cập nhật theo đường chéo như SCAMP [19] nhưng '
                    'chạy trên CPU bằng vòng lặp MATLAB. Cả hai điểm đều được giữ nguyên và tổng hợp ở mục 4.4.7.'))
    b += versions(c)

    # ---- 4.4.2 KTIP ----
    b.append(D.heading3('4.4.2. Tính K-Triangular Inequality Profile (KTIP).'))
    a = find_line(KTIP, 'for diag = minlag + 1 : dsrate')
    b.append(D.body('KTIP đo "bán kính" của mỗi cohort: với vị trí i và mức dsr, KTIP là khoảng cách lớn nhất từ đoạn i '
                    'tới các đoạn lệch nó ít hơn dsr vị trí:'))
    b.append(D.equation(r'KTIP_{dsr}(i) = \max_{0 \le |l| < dsr} d_{i,i+l}'))
    b.append(D.body('Cần lưu ý điều kiện |l| < dsr là hai phía: mã ktip_v1 cập nhật giá trị ở cả hai đầu của mỗi cặp '
                    '(row và col), nên KTIP_{dsr}(i) xét cả các đoạn đứng trước lẫn đứng sau i. Mục 2.3.4 viết định nghĩa '
                    'theo một phía (l = 0, …, dsr − 1); bản hai phía cho giá trị lớn hơn hoặc bằng, tức cận dưới lbMP ở mục '
                    '4.4.3 thận trọng hơn. Nhóm theo mã của tác giả và dùng định nghĩa hai phía trong mọi kiểm thử.'))
    b.append(D.body(f'Hàm ktip_v1 của tác giả ({c.M("ktip")}) tính đồng thời mọi mức dsr trong một lần duyệt: biến diag '
                    'chạy từ 1 tới dsr khởi đầu; với mỗi diag, hệ số tương quan của mọi cặp (row, row + diag − 1) được '
                    'cập nhật theo công thức hiệp phương sai của MPX, và giá trị nhỏ nhất theo từng vị trí được giữ trong '
                    'curr_kTriangIneqProfile. Mỗi khi diag là lũy thừa của 2, cột tương ứng của ma trận KTIP được chốt. '
                    'Cuối cùng tương quan được đổi sang khoảng cách bằng $d = \\sqrt{2m(1 - r)}$.'))
    b += c.code('ktip', 'Vòng lặp tính KTIP cho mọi mức dsr (mã gốc của tác giả).', KTIP, a, a + 21, drop_blank=True)
    b.append(D.body('Đoạn mã khớp với các dòng 4–13 của Bảng 3: hai vòng lặp diag và row (rr trong Bảng 3), phép so sánh '
                    'cập nhật giá trị tạm ở cả hai phía (row và col, tức rr và cc), và lệnh lưu cột khi diag là lũy thừa của 2 '
                    '(điều kiện ispow2(diag) của Bảng 3 được viết thành log2(diag) là số nguyên). Khác biệt là mã tính trên '
                    'tương quan rồi mới đổi sang khoảng cách, tránh phải lấy căn ở mỗi bước. Cần lưu ý chiều so sánh: mã giữ '
                    'tương quan nhỏ nhất, tức khoảng cách lớn nhất, đúng với định nghĩa KTIP ở trên; nếu đọc phép so sánh '
                    '"dist < temp" ở dòng 8 và 10 của Bảng 3 theo nghĩa đen trên khoảng cách thì sẽ được khoảng cách nhỏ nhất. '
                    'Nhóm theo định nghĩa và mã gốc của tác giả. Chi phí là '
                    'O(n·dsr) và KTIP chỉ được tính một lần ở đầu thuật toán. Kiểm thử U7 so sánh ktip_v1 với định nghĩa '
                    'trên một chuỗi 600 điểm: sai lệch lớn nhất cỡ 10⁻¹³.'))
    b += ktip_example(c)

    # ---- 4.4.3 lbMP ----
    b.append(D.heading3('4.4.3. Tính cận dưới Matrix Profile (lbMP).'))
    b.append(D.body('Ở mỗi mức dsr, lbMP được tính qua năm bước: (1) giảm mẫu phần dữ liệu còn sống sót bằng PAA; '
                    '(2) tính MP trên chuỗi giảm mẫu với độ dài đoạn m/dsr; (3) nhân √dsr để được AMP; (4) trừ phần bù '
                    'KTIP theo bất đẳng thức tam giác áp dụng hai lần; (5) tăng mẫu về độ dài ban đầu. Gọi P^{(dsr)} là MP '
                    'của chuỗi PAA; AMP tại anchor k của mỗi khối là:'))
    b.append(D.equation(r'AMP_{dsr}(k) = \sqrt{dsr} \cdot P^{(dsr)}(k)'))
    b.append(D.body('Công thức cận dưới trong mã (giống hàm compLB của mã gốc) là:'))
    b.append(D.equation(r'lbMP_{dsr}(i) = \max_{j \neq i}\left(AMP_{dsr}(i) - KTIP_{dsr}(i) - KTIP_{dsr}(j)\right) = AMP_{dsr}(i) - KTIP_{dsr}(i) - \min_{j \neq i} KTIP_{dsr}(j)'))
    lo = find_line(MOMP, 'amp(~isfinite(amp))=0;')
    b.append(D.body(f'{c.M("lbmp")} là phần mã tương ứng. Hệ số nhân là √dsr chứ không phải dsr: khoảng cách Euclid trên '
                    'chuỗi PAA có m/dsr điểm, mỗi điểm đại diện dsr điểm gốc, nên bình phương khoảng cách phải nhân dsr, '
                    'tức khoảng cách nhân √dsr. Biến starts chứa vị trí các anchor trong chuỗi đang xét, còn '
                    'map(starts) là chỉ số gốc của chúng – KTIP được tra theo chỉ số gốc vì KTIP chỉ tính một lần trên '
                    'chuỗi ban đầu.'))
    b += c.code('lbmp', 'Tính lbMP từ AMP và KTIP, rồi tăng mẫu.', MOMP, lo, lo + 13)
    b.append(D.body('Đoạn mã khớp các dòng 4–6 của Bảng 4. Kiểm thử U8 xác nhận vòng lặp max_{j≠i} trong mã đúng bằng '
                    'biểu thức đóng bên phải của công thức trên. Biểu thức này trừ KTIP nhỏ nhất của các cohort khác, '
                    'khác với cách suy luận thận trọng nhất từ bất đẳng thức tam giác (trừ KTIP lớn nhất). Vì vậy nhóm '
                    'không mặc nhiên coi lbMP là cận dưới mà kiểm chứng bằng thực nghiệm ở mục 4.5.2. Trường hợp chuỗi '
                    'giảm mẫu có đoạn hằng, AMP không xác định và được gán 0 – một cận dưới không mang thông tin nhưng '
                    'luôn an toàn.'))
    b += lbmp_example(c)

    # ---- 4.4.4 refine ----
    b.append(D.heading3('4.4.4. Tinh chỉnh best-so-far cục bộ.'))
    lo = find_line(MOMP, 'function [best,pair]=refineOriginal(')
    b.append(D.body(f'Cặp nhỏ nhất của MP trên chuỗi giảm mẫu chỉ đại diện cho các đoạn bắt đầu tại anchor. Bảng 5 tinh '
                    f'chỉnh bsf bằng cách xét các cohort quanh hai anchor đó trên chuỗi gốc. {c.M("refine")} là hàm '
                    'refineOriginal của nhóm.'))
    b += code_ranges(c, 'refine', 'Tinh chỉnh bsf trên chuỗi gốc quanh cặp ứng viên (bỏ dòng chú thích đầu hàm).', MOMP,
                     [(lo, lo), (lo + 2, lo + 17)])
    b.append(D.body('Hàm refine của mã gốc ghép hai đoạn T(i − dsr + 1 : i + m + dsr − 1) và T(j − dsr + 1 : j + m + dsr − 1) '
                    'thành một chuỗi rồi chạy MPX trên chuỗi '
                    'ghép. Cách làm đó sinh ra các "đoạn con" vắt qua chỗ ghép, không tồn tại trong chuỗi gốc; nếu một '
                    'đoạn nhân tạo như vậy có khoảng cách nhỏ, bsf có thể bị kéo xuống dưới khoảng cách của motif thật và '
                    'làm cắt tỉa sai. Bản của nhóm xét mọi điểm bắt đầu trong khoảng ±(dsr − 1) quanh mỗi anchor, chỉ giữ '
                    'đoạn hợp lệ, tính khoảng cách trực tiếp giữa các cặp thỏa vùng loại trừ theo chỉ số gốc và chỉ cập '
                    'nhật khi tìm được cặp tốt hơn (dòng 5–6 của Bảng 5). Mọi bsf do hàm này trả về vì vậy là khoảng cách '
                    'thật của một cặp thật – một cận trên hợp lệ của motif Top-1. Kiểm thử U13 đối chiếu hàm với phép '
                    'duyệt mọi cặp trên cùng tập điểm bắt đầu.'))
    b += refine_analysis(c)
    return b


# =====================================================================
def canonical_pair(c):
    """Ví dụ số của công thức chuẩn hóa Z và khoảng cách trên cặp motif EOG50 (ex_canonical.m)."""
    E = {r['key']: r['value'] for r in X.rows('ex_canonical.csv')}
    S = X.rows('ex_canonical_samples.csv')
    m = int(E['m'])
    b = [D.body(f'Ví dụ trên EOG50. Đáp án Brute Force (mục 5.2) cho cặp motif Top-1 của ví dụ xuyên suốt bắt đầu tại '
                f'i_{{A}} = {X.integer(E["i_A"])} và i_{{B}} = {X.integer(E["i_B"])}. Thời điểm của một chỉ số được tính theo '
                'quy ước:'),
         D.equation(r't = \frac{i - 1}{f_{s}}'),
         D.body(f'nên với fs = 50 Hz, A bắt đầu ở giây {X.num(E["t_A"], 2)} và B ở giây {X.num(E["t_B"], 2)} kể từ đầu tệp, '
                f'cách nhau khoảng {X.num((E["t_B"] - E["t_A"]) / 60, 1)} phút. {c.H("eogpair")} vẽ vị trí của hai đoạn trên '
                'chuỗi, hai đoạn theo biên độ gốc và sau chuẩn hóa Z.')]
    b += c.figure('eogpair', 'ch4_eog50_pair.png',
                  'Cặp motif Top-1 của ví dụ xuyên suốt EOG50: (a) vị trí trên chuỗi; (b) hai đoạn theo biên độ gốc; '
                  '(c) hai đoạn sau chuẩn hóa Z.')
    b.append(D.body(f'Theo biên độ gốc, hai đoạn có mức nền và độ lớn khác nhau (μ_{{A}} = {X.num(E["mu_A"], 2)}, σ_{{A}} = '
                    f'{X.num(E["sigma_A"], 2)}; μ_{{B}} = {X.num(E["mu_B"], 2)}, σ_{{B}} = {X.num(E["sigma_B"], 2)}), nhưng sau khi '
                    'trừ trung bình và chia độ lệch chuẩn thì hai đường gần như trùng nhau. '
                    f'{c.B("canon")} cho tám mẫu đầu của mỗi đoạn trước và sau chuẩn hóa Z.'))
    rows = [[X.integer(r['k']), X.num(r['a_raw'], 3), X.num(r['a_z'], 4), X.num(r['b_raw'], 3), X.num(r['b_z'], 4)] for r in S]
    b += c.table('canon', 'Tám mẫu đầu của hai đoạn motif EOG50 trước và sau chuẩn hóa Z.',
                 ['k', 'A (gốc)', 'A (chuẩn hóa Z)', 'B (gốc)', 'B (chuẩn hóa Z)'], rows, [900, 1900, 1900, 1900, 1900])
    b.append(D.body(f'Thay các giá trị của cặp này vào công thức: tích vô hướng thô QT_{{A,B}} = {X.num(E["QT"], 2)}, nên'))
    b.append(D.equation(r'r_{A,B} = \frac{QT_{A,B} - m\mu_{A}\mu_{B}}{m\sigma_{A}\sigma_{B}} = ' + X.num(E['r'], 6) +
                        r', \quad d_{A,B} = \sqrt{2 \cdot ' + str(m) + r'(1 - r_{A,B})} = ' + X.num(E['d_formula'], 6)))
    diff = abs(E['d_formula'] - E['d_direct'])
    b.append(D.body(f'Tính trực tiếp ‖z_{{A}} − z_{{B}}‖ từ hai vector đã chuẩn hóa cho {X.num(E["d_direct"], 6)}, chênh lệch '
                    f'{X.sci(diff)} so với công thức, chỉ ở mức làm tròn. Để hình dung độ lớn, cặp hai đoạn không tương quan '
                    f'có d = √(2m) = {X.num((2 * m) ** 0.5, 2)}; d_{{A,B}} = {X.num(E["d_direct"], 2)} ứng với r = '
                    f'{X.num(E["r"], 3)}, tức hai đoạn có hình dạng rất giống nhau.'))
    return b

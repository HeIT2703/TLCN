# -*- coding: utf-8 -*-
"""Các mục thiết kế bổ sung của Chương 4: Brute Force – chuẩn đối chiếu (4.3.4), tăng tốc GPU (4.4.8, tham khảo),
cửa sổ trượt (4.7.5) và chế độ Batch đối chiếu với Brute Force (4.7.6)."""
import os

import docx_lib as D
import data as X
from build_report import find_line
from content_ch4_mass import analysis

BF = 'ui/integrations/BRUTEFORCE/brute_force_ui.m'
GPU_PY = 'ui/integrations/GPU/motif_gpu.py'
MPXG = 'ui/integrations/GPU/mpx_gpu.m'
MOMPG = 'ui/integrations/MOMP/momp_v9_gpu_ui.m'
INC = 'ui/+motifdemo/IncrementalMotif.m'
ROWS = 'ui/+motifdemo/resultRows.m'


# =====================================================================
def brute_force(c):
    b = [D.heading3('4.3.4. Brute Force: chuẩn đối chiếu của đồ án.')]
    b.append(D.body('Mọi phép so sánh độ chính xác ở Chương 4, Chương 5 và trong chế độ Batch của MOMP Lab cần một đáp án đúng '
                    'theo định nghĩa. Nhóm dùng Brute Force – thuật toán đã trình bày ở mục 3.1.1 – làm chuẩn đối chiếu duy '
                    'nhất: xét mọi cặp đoạn con (i, j) với |i − j| > ⌊m/2⌋, tính khoảng cách Euclid chuẩn hóa Z của từng cặp '
                    'và lấy cặp nhỏ nhất. Brute Force không dùng FFT, công thức truy hồi hay cận dưới, nên kết quả của nó độc '
                    'lập với mọi thuật toán được đánh giá. Hàm brute_force_ui (ui/integrations/BRUTEFORCE) được gọi qua cùng '
                    'đường chạy motifdemo.runAlgorithm với mọi thuật toán khác, cả trong giao diện lẫn trong thực nghiệm. '
                    'Các bước:'))
    b.append(D.bullet('Bước 1 – Chuẩn hóa Z trực tiếp: mỗi đoạn T_{i,m} được trừ trung bình và chia độ lệch chuẩn quần thể, '
                      'cho vector z_{i}; các vector xếp thành ma trận Z kích thước m × L (L = n − m + 1). Đoạn có độ lệch chuẩn '
                      'bằng 0 (đoạn hằng) bị loại.'))
    b.append(D.bullet('Bước 2 – Mọi cặp: vì z_{i} có trung bình 0 và ‖z_{i}‖^{2} = m, ta có ‖z_{i} − z_{j}‖^{2} = 2m − 2⟨z_{i}, z_{j}⟩. '
                      'Mọi tích vô hướng ⟨z_{i}, z_{j}⟩ của một khối hàng được tính bằng một phép nhân ma trận '
                      'Z(:, hàng)^{T}·Z; khoảng cách của vùng loại trừ |i − j| ≤ ⌊m/2⌋ và của đoạn hằng được gán vô cùng.'))
    b.append(D.bullet('Bước 3 – Kiểm chứng trực tiếp: gọi d* là khoảng cách nhỏ nhất của Bước 2. Mọi cặp có bình phương khoảng '
                      'cách thỏa d^{2} ≤ d*^{2}(1 + 10⁻⁶) + 2m·10⁻⁷ được tính lại bằng cách chuẩn hóa hai đoạn gốc và lấy chuẩn '
                      'Euclid của hiệu, đúng như định nghĩa; cặp có khoảng cách trực tiếp nhỏ nhất là đáp án.'))
    b.append(D.bullet('Bước 4 – Đồng hạng: các cặp có khoảng cách trực tiếp chênh không quá 10⁻⁹·max(1, d*) được xem là đồng '
                      'hạng; Brute Force chọn cặp (i, j) nhỏ nhất theo thứ tự từ điển và ghi lại danh sách cặp đồng hạng '
                      '(tối đa 10.000 cặp), để khi đối chiếu, một thuật toán trả về cặp đồng hạng khác vẫn được tính là đúng.'))
    b.append(D.body('Công thức ở Bước 2 là một đẳng thức, không phải xấp xỉ: nó cho đúng khoảng cách mà vòng lặp từng cặp ở mục '
                    '3.1.1 tính, chỉ khác ở cách sắp xếp phép tính. Phép nhân ma trận vẫn có sai số làm tròn của số thực '
                    'độ chính xác kép; Bước 3 loại ảnh hưởng đó, vì dải 2m·10⁻⁷ tương ứng sai số 10⁻⁷ của hệ số tương quan, '
                    f'lớn hơn nhiều lần sai số làm tròn. {c.M("bf_loop")} là vòng tính mọi cặp theo khối hàng.'))
    a = find_line(BF, 'for b0 = 1:blockRows:L')
    b += c.code('bf_loop', 'Brute Force: tính mọi cặp theo khối hàng bằng phép nhân ma trận.', BF, a, a + 12)
    a2 = find_line(BF, 'band2 = best0^2')
    b.append(D.body(f'{c.M("bf_check")} là bước kiểm chứng trực tiếp và liệt kê cặp đồng hạng. Với mỗi hàng có khoảng cách nhỏ '
                    'nhất nằm trong dải, mã tính lại cả hàng và lấy mọi đối tác trong dải, vì một hàng chỉ giữ một láng giềng '
                    'nên các cặp đồng hạng có chung một đoạn có thể bị che.'))
    b += c.code('bf_check', 'Brute Force: kiểm chứng trực tiếp và cặp đồng hạng.', BF, a2,
                find_line(BF, 'pair = ties(1, :);', a2))
    b.append(D.body('Chi phí thời gian là O(L^{2}·m) phép nhân – cộng, tăng tuyến tính theo m; bộ nhớ gồm ma trận Z (8·m·L byte) '
                    'và hai ma trận khối khoảng 256 MiB. Hàm kiểm tra RAM trống trước khi cấp phát và báo lỗi nếu không đủ. '
                    'Về lý thuyết, Brute Force tốn nhiều phép tính nhất trong các thuật toán chính xác của đồ án; trên MATLAB, '
                    'phép nhân ma trận được thư viện BLAS thực hiện theo khối, bằng lệnh vector và trên nhiều luồng, nên thời '
                    'gian thực tế của Brute Force nhỏ hơn của STAMP và, ở m nhỏ, nhỏ hơn cả STOMP (mục 4.3.2, 4.3.3). '
                    f'{c.B("bfcost")} ghi thời gian và bộ nhớ của Brute Force theo n trên random walk với m = 1.024 (script '
                    'bf_ref_v4.m, mỗi cấu hình một lần đo; cùng các cấu hình làm đáp án cho Chương 5).'))
    R = [r for r in X.rows('bf_ref_v4.csv') if r['dataset'] == 'RW' and r['m'] == 1024 and r['seed'] == 1]
    rc = X.rows('bf_ref_v4_recheck.csv') if os.path.isfile(os.path.join(X.RES, 'bf_ref_v4_recheck.csv')) else []
    for r0 in rc:                                   # cấu hình đo lại (bf_recheck_n18.m): cùng cặp, dùng thời gian đo lại
        for i, r in enumerate(R):
            if r['n'] == r0['n'] and r['m'] == r0['m'] and r['seed'] == r0['seed']:
                assert {r['bf_i'], r['bf_j']} == {r0['bf_i'], r0['bf_j']}, r0
                R[i] = dict(r, time_s=r0['time_s'])
    R.sort(key=lambda r: r['n'])
    rows, prev, growth = [], None, {}
    for r in R:
        g = r['time_s'] / prev['time_s'] if prev else float('nan')
        growth[r['n']] = g
        rows.append([X.pow2(r['n']), X.integer(r['n'] - r['m'] + 1), X.num(r['memory_gb'], 2), X.sec(r['time_s']),
                     X.num(g, 2) if prev else '–'])
        prev = r
    b += c.table('bfcost', 'Thời gian và bộ nhớ của Brute Force theo n (random walk seed 1, m = 1.024; một lần đo mỗi n).',
                 ['n', 'L = n − m + 1', 'Bộ nhớ cần (GiB)', 'Thời gian (s)', 'Tăng so với n/2 (lần)'],
                 rows, [1300, 1700, 1800, 1700, 2100], sz=19)
    ns = sorted(growth)[1:]
    gs = [growth[n] for n in ns]
    txt = ('Khi n tăng gấp đôi, số cặp tăng bốn lần; thời gian đo được tăng '
           + ', '.join(f'{X.num(growth[n], 2)} lần (n = {X.pow2(n)})' for n in ns)
           + (' – xấp xỉ bậc n². ' if all(3.5 <= g <= 4.6 for g in gs) else '. '))
    L20 = 2 ** 20 - 1024 + 1
    gib20 = (8 * 1024 * L20 + 2 * 8 * (2 ** 25 // L20) * L20) / 2 ** 30
    txt += (f'Ở n = {X.pow2(R[-1]["n"])}, Brute Force cần khoảng {X.num(R[-1]["memory_gb"], 1)} GiB RAM và '
            f'{X.num(R[-1]["time_s"] / 60, 0)} phút – đây là cỡ lớn nhất mà nhóm có đáp án Brute Force. Ở n = 2^{{20}}, theo '
            f'cùng công thức bộ nhớ cần khoảng {X.num(gib20, 1)} GiB và thời gian dự kiến nhiều giờ, nên nhóm không chạy; '
            'các lần chạy ở cỡ này không được xếp loại đúng/sai (mục 5.2).')
    b.append(D.body(txt))
    old = {}
    for r in X.rows('bf_reference.csv'):
        old[(r['dataset'], str(r['seed']), str(r['param']), r['n'], r['m'])] = r
    new = {(r['dataset'], str(r['seed']), str(r['param']), r['n'], r['m']): r for r in X.rows('bf_ref_v4.csv')}
    both = [k for k in old if k in new]
    same = sum(1 for k in both if sorted((old[k]['bf_i'], old[k]['bf_j'])) == [new[k]['bf_i'], new[k]['bf_j']])
    dmax = max(abs(old[k]['bf_dist'] - new[k]['bf_dist']) for k in both)
    b.append(D.body(X.claim(same == len(both),
                    'Để kiểm tra chính hàm brute_force_ui, nhóm so kết quả của nó với hàm brute_force_motif – một bản cài '
                    'đặt lại theo cùng phương pháp (ma trận Gram theo khối), viết riêng trong thư mục thực nghiệm từ đợt đo '
                    'trước (bf_reference.csv) – trên '
                    f'{len(both)} cấu hình chung: {same}/{len(both)} cấu hình cho cùng cặp motif, khoảng cách lệch lớn nhất '
                    f'{X.sci(dmax) if dmax else "0"}. Ở mọi cấu hình của Chương 5, Brute Force chỉ tìm thấy một cặp tối ưu '
                    '(không có cặp đồng hạng).')))
    b += analysis(c, 'an_bf', 'Phân tích mã Brute Force.',
                  'Chuẩn hóa Z mọi đoạn, tính khoảng cách của mọi cặp ngoài vùng loại trừ bằng phép nhân ma trận theo khối, '
                  'lấy cặp nhỏ nhất rồi kiểm chứng lại bằng khoảng cách trực tiếp.',
                  'Đúng theo định nghĩa và độc lập với mọi thuật toán được đánh giá; tất định (không ngẫu nhiên, quy tắc chọn '
                  'cặp đồng hạng cố định); có danh sách cặp đồng hạng để đối chiếu công bằng.',
                  'Chuẩn hóa theo khối cột bằng phép toán vector; khối hàng chọn sao cho mỗi ma trận khối khoảng 256 MiB; '
                  'đẳng thức 2m − 2⟨z_{i}, z_{j}⟩ thay cho phép trừ từng phần tử; tính lại trực tiếp bằng motifdemo.normalize.',
                  'Đoạn hằng không tạo cặp; dữ liệu tuần hoàn có thể có rất nhiều cặp đồng hạng – danh sách giới hạn 10.000 '
                  'cặp và đánh dấu bị cắt; thiếu RAM thì báo lỗi trước khi chạy; không có cặp hợp lệ thì báo lỗi.')
    return b


# =====================================================================
def gpu(c):
    b = [D.heading3('4.4.8. Tăng tốc bằng GPU (tham khảo).')]
    b.append(D.body('Phần tính toán lớn của MOMP là các lời gọi MPX – trên chuỗi giảm mẫu ở các mức thô và trên các đoạn '
                    'sống sót ở bước chính xác (mục 4.4.6) – gồm rất nhiều phép tính độc lập theo đường chéo, phù hợp với '
                    'GPU; KTIP, lbMP và cắt tỉa vẫn ở lại CPU. Bản GPU là phần mở rộng để tham khảo: bài '
                    'báo MOMP đo trên CPU [9], nên mọi kết luận của Chương 5 dựa trên bản CPU. MATLAB của nhóm không có Parallel '
                    'Computing Toolbox, nên phần GPU được viết bằng Python với thư viện CuPy (mô-đun '
                    'ui/integrations/GPU/motif_gpu.py, nhân CUDA biên dịch khi chạy) và gọi từ MATLAB qua pyenv ở chế độ '
                    'OutOfProcess. Mọi phép tính dùng số thực độ chính xác kép (float64) và tắt phép nhân – cộng gộp (FMA) khi '
                    'biên dịch, để thứ tự làm tròn gần với bản CPU. Hai nhân tính toán được cài đặt:'))
    b.append(D.bullet('mp_cols – MPX trên GPU: mỗi luồng phụ trách một đường chéo của ma trận khoảng cách và đi dọc đường '
                      'chéo với đúng công thức cập nhật của mpx_v2. Tương quan lớn nhất của mỗi cột được ghi bằng atomicMax '
                      'trên khóa 64 bit có thứ tự (ánh xạ đơn điệu từ số double sang số nguyên không dấu), nên phép so sánh '
                      'chính xác chứ không xấp xỉ; phía hàng của Matrix Profile được tính bằng một lượt nữa trên chuỗi đảo '
                      'ngược.'))
    b.append(D.bullet('diag_best – quét đường chéo cho motif Top-1: chỉ giữ tương quan lớn nhất của từng đường chéo, dùng làm '
                      'số liệu tham khảo ở các cỡ n mà các bản CPU cần quá nhiều thời gian (mục 5.3).'))
    b.append(D.body(f'{c.M("gpu_kernel")} là nhân mp_cols. Trên Windows, một lần gọi nhân chạy quá 2 giây sẽ bị hệ điều hành '
                    'ngắt (cơ chế TDR), nên các hàng được chia thành từng khúc nhỏ; giá trị tích lũy của mỗi đường chéo được '
                    'giữ lại giữa các khúc.'))
    a = find_line(GPU_PY, '__global__ void mp_cols(')
    b += c.code('gpu_kernel', 'Nhân mp_cols: MPX theo đường chéo trên GPU.', GPU_PY, a,
                find_line(GPU_PY, '    cov[d] = c;', a) + 1)
    b.append(D.body('MOMP v9 GPU (bản "v9 · GPU" trong MOMP Lab, tệp ui/integrations/MOMP/momp_v9_gpu_ui.m) giữ nguyên toàn bộ '
                    'thuật toán v9 – KTIP, lbMP, cắt tỉa và ghép đoạn vẫn chạy trên CPU – và chỉ thay hai lời gọi mpx_v2 bằng '
                    'mpx_gpu có cùng giao diện và cho cùng Matrix Profile. mpx_gpu chỉ trả chỉ số láng giềng ở cặp tốt nhất '
                    '(đối tác các vị trí khác được chọn lại bằng tương quan trực tiếp), nên cặp ứng viên ở các mức thô có '
                    'thể khác bản CPU: đường bsf và tỷ lệ cắt tỉa có thể khác, còn kết quả cuối vẫn trùng Brute Force (mục '
                    '5.2.1). Chuỗi dưới 4.096 đoạn vẫn dùng CPU vì chi phí chép dữ liệu '
                    'lớn hơn phần tính. Mỗi lời gọi ghi riêng thời gian chuẩn bị trên CPU, chép dữ liệu, tính toán và bộ nhớ GPU '
                    'lớn nhất; lần gọi đầu (biên dịch nhân, khởi tạo CUDA) được làm trước khi đo. Khi không có GPU hoặc tràn '
                    'bộ nhớ, bản GPU tự chạy lại trên CPU và ghi lý do; trong thực nghiệm, chế độ nghiêm ngặt '
                    '(MOMP_GPU_STRICT=1) tắt cơ chế này để một lần đo ghi nhãn GPU chắc chắn đã chạy trên GPU.'))
    return b


# =====================================================================
def window(c):
    b = [D.heading3('4.7.5. Cửa sổ trượt: giới hạn N mẫu gần nhất.')]
    b.append(D.body('Bộ máy gia tăng ở mục 4.7.4 giữ toàn bộ phần đã nhận, nên khi dòng dữ liệu kéo dài vô hạn, bộ nhớ và chi '
                    'phí mỗi mẫu (O(n)) tăng không giới hạn. Chế độ cửa sổ trượt giải quyết điều này: chỉ giữ W mẫu mới nhất '
                    '(trong MOMP Lab chọn 100.000, 1.000.000 hoặc tự nhập) và motif là cặp tốt nhất trong các đoạn nằm trọn '
                    'trong W mẫu đó. Khi W lớn hơn số mẫu đã nhận, kết quả trùng với chế độ không giới hạn.'))
    b.append(D.body('Khó khăn là khi đoạn cũ nhất rời cửa sổ, cặp motif hiện tại có thể chứa đoạn đó và cần biết ngay cặp '
                    'tốt nhất kế tiếp. Nhóm dùng ý tưởng láng giềng gần nhất bên phải của Mueen và Keogh [28]: mỗi đoạn j '
                    'nhớ'))
    b.append(D.equation(r'rightNN(j) = \min_{k > j + \lfloor m/2 \rfloor} d(j, k), \quad '
                        r'motif = \arg\min_{j \in W} rightNN(j)'))
    b.append(D.body('Khi đoạn mới k đến, khoảng cách d(j, k) tới mọi đoạn j trong cửa sổ được tính bằng cùng công thức cập '
                    'nhật theo đường chéo như mục 4.7.4 (O(W)), và rightNN(j) chỉ có thể giảm. Khi đoạn cũ nhất rời cửa sổ, '
                    'rightNN của các đoạn còn lại không sai, vì láng giềng bên phải của chúng mới hơn nên vẫn còn trong cửa '
                    'sổ; mọi cặp có đoạn cũ được tính ở chính đoạn cũ và rời đi cùng nó. Vì vậy cặp tốt nhất luôn là min '
                    'của rightNN trên cửa sổ, không cần tính lại.'))
    b.append(D.body('Bộ nhớ dùng một bộ đệm cố định 2W mẫu. Khi bộ đệm đầy, W mẫu cuối được dồn về đầu (O(W) mỗi W mẫu, '
                    'trung bình O(1) mỗi mẫu) và biến Offset ghi độ lệch giữa chỉ số cục bộ trong bộ đệm và chỉ số toàn cục '
                    'tính từ mẫu đầu của dòng dữ liệu; cặp motif luôn được báo theo chỉ số toàn cục. Lúc dồn, mốc trừ của '
                    'dữ liệu được neo lại vào mẫu mới nhất để giá trị không trôi xa theo thời gian, và cơ chế tính lại định '
                    f'kỳ chống trôi số của mục 4.7.4 vẫn áp dụng. {c.M("window")} là phần dồn bộ đệm và cập nhật rightNN.'))
    a = find_line(INC, 'if nl==B')
    b += c.code('window', 'Dồn bộ đệm 2W và neo lại mốc trừ trong chế độ cửa sổ trượt.', INC, a, a + 11)
    a2 = find_line(INC, 'lastj=k-ex-1;')
    b.append(D.body(f'{c.M("window_nn")} cập nhật rightNN của các đoạn trong cửa sổ bằng khoảng cách tới đoạn mới và lấy cặp '
                    'tốt nhất.'))
    b += c.code('window_nn', 'Cập nhật rightNN và cặp tốt nhất trong cửa sổ.', INC, a2,
                find_line(INC, 'if isfinite(v),best=v', a2))
    b.append(D.body('Chi phí mỗi mẫu là O(W) và bộ nhớ O(W) cố định, không phụ thuộc độ dài dòng dữ liệu – đúng yêu cầu chạy '
                    'liên tục. Bộ kiểm thử ui/tests/testIncrementalMotif.m có năm kiểm thử riêng cho chế độ này: motif sau '
                    'mỗi mẫu khớp Brute Force trên đúng W mẫu cuối; bộ nhớ không tăng sau nhiều lần dồn; dòng dữ liệu dài có xu '
                    'hướng tăng mạnh vẫn đúng nhờ neo lại mốc; W lớn hơn dòng dữ liệu cho kết quả như không giới hạn; tham '
                    'số không hợp lệ bị từ chối. Hiệu năng đo ở mục 5.9.'))
    return b


# =====================================================================
def batch(c):
    b = [D.heading3('4.7.6. Chế độ Batch đối chiếu với Brute Force.')]
    b.append(D.body('Ở chế độ Batch (so sánh nhiều thuật toán hoặc nhiều phiên bản trên cùng dữ liệu), Brute Force (mục 4.3.4) '
                    'luôn được chọn sẵn (ô chọn bị khóa, nhãn "Brute Force (chạy đầu)") và luôn chạy đầu tiên. Bảng kết quả có '
                    'thêm hai cột: "Khớp Brute Force" và "× Brute Force". Cột thứ nhất ghi "Mốc" ở dòng Brute Force; ở các dòng '
                    'khác ghi "Khớp" khi cặp {i, j} trùng cặp của Brute Force, "Khớp (đồng hạng)" khi cặp nằm trong danh sách '
                    'cặp đồng hạng của Brute Force, và "Khác" kèm chênh lệch khoảng cách trong trường hợp còn lại. Cột thứ hai '
                    'là speedup t_{BF}/t_{thuật toán}. Dòng tóm tắt phía trên bảng ghi số thuật toán khớp Brute Force trên tổng '
                    f'số thuật toán đã chạy xong. {c.H("ui_table")} ở mục 4.7.2 là ví dụ của chế độ này trên EOG50: Brute Force, '
                    'MOMP, STAMP và STOMP cho cùng cặp motif, dòng tóm tắt ghi "khớp Brute Force 3/3". Các bản GPU có nhãn '
                    '"· GPU" trong tên; khi bản GPU phải chạy trên CPU, nhãn ghi rõ việc chuyển về CPU.'))
    return b

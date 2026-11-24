# -*- coding: utf-8 -*-
"""Các mục thiết kế bổ sung của Chương 4: Baseline vét cạn MASS v1 (4.3.4), tăng tốc GPU (4.4.8),
cửa sổ trượt (4.7.5) và chế độ Batch đối chiếu Baseline (4.7.6)."""
import docx_lib as D
import data as X
from build_report import find_line
from content_ch4_mass import analysis

BASE = 'ui/integrations/BASELINE/baseline_mass_v1.m'
GPU_PY = 'ui/integrations/GPU/motif_gpu.py'
MPXG = 'ui/integrations/GPU/mpx_gpu.m'
MOMPG = 'ui/integrations/MOMP/momp_v9_gpu_ui.m'
INC = 'ui/+motifdemo/IncrementalMotif.m'
ROWS = 'ui/+motifdemo/resultRows.m'


# =====================================================================
def baseline(c):
    b = [D.heading3('4.3.4. Baseline: vét cạn dùng MASS v1.')]
    b.append(D.body('Mọi phép so sánh độ chính xác ở Chương 5 và trong chế độ Batch của MOMP Lab cần một đáp án chuẩn chính '
                    'xác tuyệt đối. Nhóm chọn cách vét cạn dùng MASS v1 làm Baseline: duy trì toàn bộ n − m + 1 đoạn con, '
                    'lần lượt lấy từng đoạn làm truy vấn, tính distance profile tới mọi đoạn khác bằng MASS v1 (hàm '
                    'fastfindNN trong mã STAMP, mục 4.3.1) rồi lấy cặp có khoảng cách nhỏ nhất. Khác với STAMP, thứ tự truy '
                    'vấn là 1, 2, …, n − m + 1 (không ngẫu nhiên) và không có điểm dừng sớm, nên kết quả hoàn toàn tất định. '
                    'Các bước của Baseline:'))
    b.append(D.bullet('Bước 1 – Chuẩn bị một lần: fastfindNNPre tính FFT của T (đệm tới 2n) và các tổng tích lũy để có μ_{i}, '
                      'σ_{i} của mọi đoạn trong O(1).'))
    b.append(D.bullet('Bước 2 – Duyệt truy vấn: với q = 1, …, n − m + 1, tính d_{q} = |fastfindNN(T_{q,m})|; gán vô cùng cho '
                      'vùng loại trừ |q − j| ≤ ⌊m/2⌋, cho đoạn hằng và giá trị NaN; ghi láng giềng gần nhất NN(q) và khoảng '
                      'cách d_{NN}(q).'))
    b.append(D.bullet('Bước 3 – Kiểm chứng số học: gọi d* = min_{q} d_{NN}(q). Mọi cặp (q, j) có bình phương khoảng cách theo '
                      'MASS thỏa d^{2} ≤ d*^{2}(1 + 10⁻⁶) + 2m·10⁻⁷ được tính lại trực tiếp theo định nghĩa (chuẩn hóa Z hai '
                      'đoạn rồi lấy chuẩn Euclid, mục 4.2.1). Cặp có khoảng cách trực tiếp nhỏ nhất là đáp án.'))
    b.append(D.bullet('Bước 4 – Đồng hạng: hai cặp được xem là đồng hạng khi khoảng cách trực tiếp chênh không quá '
                      '10⁻⁹·max(1, d*); Baseline chọn cặp có (i, j) nhỏ nhất theo thứ tự từ điển và ghi lại toàn bộ danh sách '
                      'cặp đồng hạng (tối đa 10.000 cặp) để bước đối chiếu biết một cặp khác vẫn đúng.'))
    b.append(D.body('Ngưỡng ở Bước 3 được chọn rộng có chủ ý. Vì d^{2} = 2m(1 − ρ), số hạng 2m·10⁻⁷ tương ứng sai số 10⁻⁷ của '
                    'hệ số tương quan ρ, lớn hơn nhiều lần sai số làm tròn của FFT độ chính xác kép; nên mọi cặp mà khoảng '
                    'cách thật có thể là nhỏ nhất đều chắc chắn nằm trong tập được tính lại. Nhờ bước này, sai số số học của '
                    f'MASS không thể làm Baseline chọn nhầm cặp. {c.M("baseline")} là vòng duyệt truy vấn trên CPU.'))
    a = find_line(BASE, 'if used == "cpu"')
    b += c.code('baseline', 'Vòng duyệt truy vấn của Baseline (CPU).', BASE, a, a + 13)
    a2 = find_line(BASE, 'band2 = massBest^2')
    b.append(D.body(f'{c.M("baseline_check")} là bước kiểm chứng số học và phát hiện đồng hạng. Mỗi truy vấn ở Bước 2 chỉ giữ '
                    'một láng giềng, nên các cặp đồng hạng có chung một đoạn có thể bị che; vì vậy với mọi truy vấn nằm '
                    'trong dải, mã tính lại distance profile đầy đủ và lấy mọi đối tác trong dải.'))
    b += c.code('baseline_check', 'Kiểm chứng số học và phát hiện cặp đồng hạng của Baseline.', BASE, a2,
                find_line(BASE, 'pair = tiePairs(1, :);', a2))
    b.append(D.body('Chi phí thời gian là n − m + 1 lần MASS, mỗi lần O(n log n), tổng O(n^{2} log n), không phụ thuộc m; bộ nhớ '
                    'O(n). Đây là thuật toán chậm nhất trong các thuật toán chính xác của đồ án (STOMP và MPX chỉ O(n^{2})), '
                    'nhưng mỗi khoảng cách được tính độc lập từ dữ liệu, không qua truy hồi tích lũy như STOMP/MPX hay cắt '
                    'tỉa như MOMP, nên dùng làm đáp án là phù hợp. Để đáp án có được ở n lớn, Baseline có thêm bản chạy '
                    'trên GPU (mục 4.4.8) với cùng công thức: phần duyệt truy vấn chạy trên GPU, Bước 3 và Bước 4 vẫn chạy '
                    'trên CPU như trên.'))
    b += analysis(c, 'an_baseline', 'Phân tích mã Baseline vét cạn dùng MASS v1.',
                  'Lấy lần lượt mọi đoạn làm truy vấn, tính distance profile bằng MASS v1, giữ láng giềng gần nhất của '
                  'từng truy vấn; cặp tốt nhất được kiểm chứng lại bằng khoảng cách trực tiếp.',
                  'Tất định (thứ tự truy vấn cố định, quy tắc chọn cặp đồng hạng cố định); mỗi khoảng cách độc lập với các '
                  'khoảng cách khác; có danh sách cặp đồng hạng để đối chiếu công bằng.',
                  'Tái dùng fastfindNNPre/fastfindNN của STAMP (MASS v1); vùng loại trừ và đoạn hằng gán vô cùng; dải '
                  'kiểm chứng tính theo bình phương khoảng cách; tính lại trực tiếp bằng motifdemo.normalize.',
                  'Đoạn hằng (σ = 0) không tạo cặp; dữ liệu tuần hoàn tuyệt đối có thể có rất nhiều cặp đồng hạng – danh '
                  'sách được giới hạn 10.000 cặp và đánh dấu bị cắt; không có cặp hợp lệ thì báo lỗi.')
    return b


# =====================================================================
def gpu(c):
    b = [D.heading3('4.4.8. Tăng tốc bằng GPU.')]
    b.append(D.body('Phần tốn thời gian nhất của MOMP là bước tính Matrix Profile chính xác bằng MPX trên các đoạn sống sót '
                    '(mục 4.4.6); của Baseline là n − m + 1 lần MASS. Cả hai đều gồm rất nhiều phép tính độc lập, phù hợp với '
                    'GPU. MATLAB của nhóm không có Parallel Computing Toolbox, nên phần GPU được viết bằng Python với thư viện '
                    'CuPy (mô-đun ui/integrations/GPU/motif_gpu.py, nhân CUDA biên dịch khi chạy) và gọi từ MATLAB qua pyenv ở '
                    'chế độ OutOfProcess. Mọi phép tính dùng số thực độ chính xác kép (float64) và tắt phép nhân-cộng gộp '
                    '(FMA) khi biên dịch, để thứ tự làm tròn gần với bản CPU. Bản GPU là phần mở rộng để tham khảo: bài báo '
                    'MOMP đo trên CPU [9], nên Chương 5 kết luận dựa trên bản CPU; bản GPU dùng làm đáp án Baseline ở n lớn '
                    'và cho số liệu tham khảo về khả năng tăng tốc.'))
    b.append(D.body('Ba nhân tính toán được cài đặt:'))
    b.append(D.bullet('mp_cols – MPX trên GPU: mỗi luồng phụ trách một đường chéo d của ma trận khoảng cách và đi dọc đường '
                      'chéo với đúng công thức cập nhật của mpx_v2, cov ← cov − drb_{r}·dcb_{c} + drf_{r}·dcf_{c}. Tương quan '
                      'lớn nhất của cột c được ghi bằng atomicMax trên khóa 64 bit có thứ tự (ánh xạ đơn điệu từ số double '
                      'sang số nguyên không dấu), nên phép so sánh là chính xác chứ không xấp xỉ. Phía hàng của Matrix '
                      'Profile được tính bằng một lượt nữa trên chuỗi đảo ngược (hàng i của chuỗi gốc là cột n − m − i của '
                      'chuỗi đảo), tránh hai luồng cùng ghi một ô.'))
    b.append(D.bullet('mass_v1_nn – Baseline trên GPU: cùng công thức MASS v1, FFT thực (rfft) cho một lô nhiều truy vấn một '
                      'lúc; với mỗi truy vấn, áp vùng loại trừ, bỏ đoạn hằng và lấy láng giềng gần nhất ngay trên GPU, chỉ '
                      'chép về CPU hai vector d_{NN} và NN. Kích thước lô tự giảm một nửa khi thiếu bộ nhớ GPU.'))
    b.append(D.bullet('diag_best – vét cạn theo đường chéo: giữ tương quan lớn nhất của từng đường chéo, dùng làm phép kiểm '
                      'tra chéo độc lập ở các cỡ n mà Baseline cần quá nhiều thời gian (mục 5.3).'))
    b.append(D.body(f'{c.M("gpu_kernel")} là nhân mp_cols. Trên Windows, một lần gọi nhân chạy quá 2 giây sẽ bị hệ điều hành '
                    'ngắt (cơ chế TDR), nên các hàng được chia thành từng khúc sao cho mỗi lần gọi xử lý khoảng 6·10⁸ cặp '
                    '(dưới 0,3 giây); giá trị cov của mỗi đường chéo được giữ lại giữa các khúc.'))
    a = find_line(GPU_PY, '__global__ void mp_cols(')
    b += c.code('gpu_kernel', 'Nhân mp_cols: MPX theo đường chéo trên GPU.', GPU_PY, a,
                find_line(GPU_PY, '    cov[d] = c;', a) + 1)
    b.append(D.body('MOMP v9 GPU (bản "v9 · GPU" trong MOMP Lab, tệp ui/integrations/MOMP/momp_v9_gpu_ui.m) giữ nguyên toàn bộ '
                    'thuật toán v9 – KTIP, lbMP, cắt tỉa và ghép đoạn vẫn chạy trên CPU – và chỉ thay hai lời gọi mpx_v2 bằng '
                    'mpx_gpu có cùng giao diện và cùng ngữ nghĩa (vùng loại trừ theo chỉ số gốc của các đoạn ghép, đoạn hằng, '
                    'giá trị khởi đầu −∞). Phần chuẩn bị (trung bình, chuẩn, các vector drb, dcb, drf, dcf) vẫn do MATLAB tính '
                    'để dùng chung công thức với bản CPU. Khi chuỗi đầu vào có dưới 4.096 đoạn, chi phí chép dữ liệu lớn hơn '
                    'phần tính, nên mpx_gpu dùng CPU.'))
    b.append(D.body('Để thời gian GPU được báo cáo trung thực, mỗi lời gọi ghi riêng thời gian chuẩn bị trên CPU, chép dữ liệu '
                    'sang GPU, tính toán và chép kết quả về, cùng bộ nhớ GPU lớn nhất mà lời gọi dùng. Lần gọi đầu tiên trong '
                    'phiên phải biên dịch nhân và khởi tạo CUDA; phần này được làm trong bước khởi động trước khi đo và '
                    'không tính vào thời gian. Khi máy không có GPU, CuPy không nạp được hoặc tràn bộ nhớ GPU, các bản GPU '
                    'tự chạy lại trên CPU và ghi lý do; trong thực nghiệm, biến môi trường MOMP_GPU_STRICT=1 tắt cơ chế này '
                    'để một lần đo được ghi nhãn GPU chắc chắn đã chạy trên GPU.'))
    b += analysis(c, 'an_gpu', 'Phân tích mã tăng tốc GPU.',
                  'Song song theo đường chéo (MPX, vét cạn) hoặc theo lô truy vấn (MASS v1); chỉ chép về CPU kết quả cuối '
                  '(profile hoặc láng giềng gần nhất).',
                  'Cùng công thức và cùng độ chính xác kép với bản CPU nên kết quả có thể so trực tiếp; thuật toán MOMP '
                  'không đổi, chỉ bước MPX được tăng tốc.',
                  'Khóa có thứ tự cho atomicMax trên số double; lượt chuỗi đảo cho phía hàng; chia khúc tránh TDR; tắt FMA; '
                  'giảm lô khi thiếu bộ nhớ; tách thời gian chép dữ liệu, tính toán và khởi động.',
                  'Chuỗi ngắn dùng CPU; lỗi GPU hoặc tràn bộ nhớ chuyển về CPU (hoặc báo lỗi ở chế độ nghiêm ngặt); NaN '
                  'của đoạn hằng không được ghi vào profile.')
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
                    'mỗi mẫu khớp vét cạn trên đúng W mẫu cuối; bộ nhớ không tăng sau nhiều lần dồn; dòng dữ liệu dài có xu '
                    'hướng tăng mạnh vẫn đúng nhờ neo lại mốc; W lớn hơn dòng dữ liệu cho kết quả như không giới hạn; tham '
                    'số không hợp lệ bị từ chối. Hiệu năng đo ở mục 5.9.'))
    return b


# =====================================================================
def batch(c):
    b = [D.heading3('4.7.6. Chế độ Batch đối chiếu với Baseline.')]
    b.append(D.body('Ở chế độ Batch (so sánh nhiều thuật toán hoặc nhiều phiên bản trên cùng dữ liệu), Baseline vét cạn MASS '
                    'v1 luôn được chọn sẵn (ô chọn bị khóa) và luôn chạy đầu tiên. Bảng kết quả có thêm hai cột: "Khớp '
                    'Baseline" và "× Baseline". Cột thứ nhất ghi "Mốc" ở dòng Baseline; ở các dòng khác ghi "Khớp" khi cặp '
                    '{i, j} trùng cặp của Baseline, "Khớp (đồng hạng)" khi cặp nằm trong danh sách cặp đồng hạng của '
                    'Baseline, và "Khác" kèm chênh lệch khoảng cách trong trường hợp còn lại. Cột thứ hai là speedup '
                    't_{Baseline}/t_{thuật toán}. Dòng tóm tắt cuối bảng ghi số thuật toán khớp Baseline trên tổng số thuật '
                    'toán đã chạy xong. Các bản GPU có nhãn "· GPU" trong tên; khi bản GPU phải chạy trên CPU (không có '
                    'GPU hoặc tràn bộ nhớ), nhãn ghi rõ việc chuyển về CPU.'))
    return b

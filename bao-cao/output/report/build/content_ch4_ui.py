# -*- coding: utf-8 -*-
"""Mục 4.7: chương trình minh họa MOMP Lab và bộ máy streaming gia tăng chính xác (4.7.4)."""
import docx_lib as D
import data as X
from build_report import find_line, code_ranges
from content_ch4_mass import analysis

ENGINE = 'ui/+motifdemo/IncrementalMotif.m'


def build(c):
    import content_ch4_new
    return sec47(c) + sec474(c) + content_ch4_new.window(c) + content_ch4_new.batch(c)


# =====================================================================
def sec47(c):
    U = X.rows('ui_capture.csv')
    bt = [r for r in U if r['mode'] == 'batch']
    st = next(r for r in U if r['mode'] == 'stream')
    same = len({(r['motif_i'], r['motif_j']) for r in bt}) == 1 and \
        max(r['distance'] for r in bt) - min(r['distance'] for r in bt) < 1e-6
    r0 = bt[0]
    fs = 50
    tm = {r['family']: r['runtime_s'] for r in bt}
    b = [D.heading2('4.7. Chương trình minh họa MOMP Lab.'),
         D.body('Để trình bày kết quả trực quan và để người không trực tiếp đọc mã cũng kiểm tra được, nhóm xây dựng '
                'giao diện MATLAB MOMP Lab (ui/MotifDemoApp.m, khởi chạy bằng lệnh app = run_motif_demo tại thư mục dự '
                'án). Giao diện gọi đúng hàm motifdemo.runAlgorithm dùng trong thực nghiệm, nên kết quả trên giao diện '
                'và trong báo cáo là một. Ở chế độ chạy theo lô, mỗi lần chạy được thực hiện trong một tiến trình MATLAB '
                'riêng, nên giao diện không bị treo khi tính và có thể dừng giữa chừng. Các hình trong mục này được chụp '
                'tự động bằng script capture_ui.m (hàm exportapp của MATLAB) trên ví dụ xuyên suốt EOG50; kết quả của lần '
                'chạy dùng để chụp được ghi vào results_v3/ui_capture.csv.'),
         D.heading3('4.7.1. Bố cục và chức năng chính.'),
         D.body(f'{c.H("ui_main")} là màn hình chính sau khi chạy Brute Force và ba thuật toán ở chế độ "Batch thuật toán" trên '
                f'{X.integer(r0["n"])} mẫu đầu của bộ ★ EOG one hour 50 Hz, m = {r0["m"]}.')]
    b += c.figure('ui_main', 'ui_main.png',
                  'Màn hình chính của MOMP Lab sau khi chạy Brute Force, MOMP, STAMP, STOMP trên EOG50.', width_cm=15.5)
    b.append(D.body('Hàng trên cùng chứa các lựa chọn: bộ dữ liệu (các bộ ★ được đánh dấu sao và in đậm), độ dài m, chế độ '
                    'chạy (Chạy đơn, Batch thuật toán, Batch phiên bản), thuật toán và bản mã, nút Chạy và Dừng tính. Hàng '
                    'thứ hai chọn biến, kênh, điểm bắt đầu và số mẫu n, seed, số lần lặp, kèm dòng thông tin đoạn dữ liệu. '
                    'Ở chế độ Batch thuật toán, mỗi thuật toán có một ô chọn bản mã riêng (ví dụ STAMP chọn được MASS V1–V4, '
                    'MOMP chọn được bản CPU hoặc GPU), và Brute Force luôn được chọn, chạy đầu tiên (mục 4.7.6). Biểu đồ lớn là chuỗi thời gian '
                    'với vùng motif được tô nền và nhãn vị trí; dải bản đồ toàn chuỗi bên dưới cho biết đoạn đang xem và vị '
                    'trí của A, B; các nút "Tới A", "Tới B", "Xem A+B" di chuyển nhanh tới motif. Phía dưới là một thẻ kết quả '
                    'cho mỗi thuật toán, gồm vị trí của A, B, ô chồng A/B sau chuẩn hóa Z, khoảng cách d_{z}, hệ số tương quan '
                    'r và thời gian chạy. Nút "?" cạnh từng vùng mở cửa sổ giải thích bằng tiếng Việt (bài toán, vùng loại '
                    'trừ, cách đọc biểu đồ, các bước của từng thuật toán), và nút "Xuất CSV" ghi kết quả ra file.'))
    b.append(D.heading3('4.7.2. Xem vị trí, thời gian và so sánh cặp motif.'))
    b.append(D.body(f'Chế độ xem "Bảng vị trí & thời gian" ({c.H("ui_table")}) liệt kê cho từng thuật toán: vị trí đầu – cuối '
                    'của A và B theo chỉ số trong file, khoảng cách giữa hai vị trí, thời điểm t_{A}, t_{B} (chỉ khi tệp mô tả '
                    'dữ liệu có tần số lấy mẫu), khoảng cách d_{z}, hệ số tương quan r, thời gian chạy, và hai cột đối chiếu '
                    'với Brute Force: khớp cặp và speedup (mục 4.7.6).'))
    b += c.figure('ui_table', 'ui_table.png', 'Bảng vị trí và thời gian của cặp motif theo từng thuật toán trên MOMP Lab (EOG50).',
                  width_cm=15.5)
    gap = r0['motif_j'] - r0['motif_i']
    txt = ('Trong lần chạy này, '
           + (f'cả {len(bt)} dòng (Brute Force và ba thuật toán) trả về cùng cặp A = {X.integer(r0["motif_i"])}, B = '
              f'{X.integer(r0["motif_j"])} (cách nhau '
              f'{X.integer(gap)} mẫu) với cùng d_{{z}} = {X.num(r0["distance"], 4)} và r = {X.num(r0["correlation"], 5)} – cách '
              'trình bày trực quan của kết quả kiểm chứng ở mục 4.5.3. ' if same else
              'các thuật toán không trả về cùng một cặp. '))
    txt += ('Vì SOURCES.json không ghi tần số lấy mẫu của EOG50, cột t_{A}, t_{B} trên giao diện để trống: chương trình không '
            'tự suy ra tần số từ tên tệp. Theo quy ước 50 Hz của báo cáo, A bắt đầu ở giây '
            f'{X.num((r0["motif_i"] - 1) / fs, 2)} và B ở giây {X.num((r0["motif_j"] - 1) / fs, 2)}. Thời gian chạy hiển '
            f'thị là của một lần chạy đơn lẻ (Brute Force {X.num(tm["BRUTEFORCE"], 2)} s, MOMP '
            f'{X.num(tm["MOMP"], 2)} s, STAMP {X.num(tm["STAMP"], 2)} s, STOMP {X.num(tm["STOMP"], 2)} s) và chỉ để minh họa; số liệu so sánh của báo cáo là các phép đo có lặp lại ở '
            f'Chương 5. Nhấn nút Chi tiết trên thẻ mở cửa sổ riêng của từng thuật toán ({c.H("ui_detail")}).')
    b.append(D.body(txt))
    b += c.figure('ui_detail', 'ui_detail.png',
                  'Cửa sổ chi tiết của MOMP: hai đoạn A, B, ô chồng A/B, các bước của thuật toán và lịch sử bsf đo thực.',
                  width_cm=15.5)
    b.append(D.body('Cửa sổ chi tiết hiển thị hai đoạn A, B theo biên độ gốc trên trục chỉ số của file, ô chồng A/B căn theo '
                    'vị trí 1..m, danh sách các bước của thuật toán kèm giải thích (với MOMP: chuẩn bị và KTIP, giảm mẫu PAA, '
                    'motif ứng viên, tinh chỉnh trên chuỗi gốc, cận dưới và cắt tỉa, bước chính xác) và đường lịch sử đo '
                    'thực của bsf theo thời gian; kéo mốc trên thanh trượt để xem cặp tạm thời và bsf tại thời điểm đó. Đây '
                    'chính là log anytime đã trình bày ở mục 4.3.2 và 4.4.6, được trực quan hóa ngay trên giao diện.'))
    b.append(D.heading3('4.7.3. Chế độ dữ liệu dòng (streaming).'))
    b.append(D.body('Ở chế độ Chạy đơn, MOMP Lab có thể phát dữ liệu như một dòng tín hiệu: mỗi nhịp nhận thêm đúng một mẫu '
                    '(mặc định 0,5 giây/mẫu, chỉnh được ở ô "Nhịp (s)"), phần tín hiệu mới xuất hiện ở mép phải và trôi dần '
                    'sang trái như màn hình điện tim; biểu đồ chỉ vẽ phần dữ liệu đã nhận. Ô chọn cơ chế tính có hai lựa chọn:'))
    b.append(D.bullet('**Gia tăng chính xác** (mặc định): mỗi mẫu mới được đưa ngay vào bộ máy IncrementalMotif chạy trong '
                      'chính tiến trình giao diện; motif Top-1 luôn chính xác trên toàn bộ phần đã nhận. Thuật toán được '
                      'trình bày ở mục 4.7.4.'))
    b.append(D.bullet('**Tính lại bằng worker**: một tiến trình MATLAB con chạy lại thuật toán đã chọn (MOMP, STAMP hoặc STOMP) '
                      'trên toàn bộ phần đã nhận ở mỗi lượt; nếu tính lâu hơn nhịp phát, lượt sau dùng phần dữ liệu mới nhất. '
                      'Cơ chế này dùng để kiểm chứng chéo với các thuật toán theo lô.'))
    eng = 'gia tăng chính xác' if str(st.get('engine', '')) == 'incremental' else 'tính lại bằng worker'
    b.append(D.body(f'{c.H("ui_stream")} là giao diện trong lúc phát dữ liệu với cơ chế {eng}: {X.integer(st["n"])} mẫu đã nhận '
                    f'của EOG50, nhịp 0,02 giây/mẫu, m = {X.integer(st["m"])}, ô "Cửa sổ" (khung nhìn của biểu đồ, khác giới hạn mẫu của cửa sổ trượt ở mục 4.7.5) chỉnh thành 512 mẫu trước khi Chạy '
                    '(mặc định khi bật streaming là 64).'))
    b += c.figure('ui_stream', 'ui_stream.png',
                  'Chế độ streaming của MOMP Lab với cơ chế gia tăng chính xác: dữ liệu đến từng mẫu, motif luôn chính xác '
                  'trên phần đã nhận.', width_cm=15.5)
    b.append(D.body(f'Ở thời điểm chụp, thẻ ghi "Exact trên {X.integer(st["n"])} mẫu": trên tiền tố đó cặp motif bắt đầu tại '
                    f'{X.integer(st["motif_i"])} và {X.integer(st["motif_j"])} với d = {X.num(st["distance"], 4)}. Dòng trạng '
                    'thái của thẻ ghi thời gian xử lý trung bình cho mỗi mẫu; chú thích khi rê chuột ghi số lần tính lại chống '
                    'trôi số và độ trôi lớn nhất. Khác với chế độ worker (tính lại cả tiền tố mỗi lượt), kết quả không bị trễ '
                    'một lượt tính lại: mỗi mẫu đến là có ngay motif của tiền tố mới. So sánh định lượng hai chế độ ở '
                    'mục 5.9.'))
    return b


# =====================================================================
def sec474(c):
    b = [D.heading3('4.7.4. Streaming gia tăng chính xác.'),
         D.body('Gọi T_{1..N} là N mẫu đã nhận. Bài toán streaming đặt ra là: sau mỗi mẫu mới t_{N+1}, trả về motif Top-1 '
                'chính xác của tiền tố T_{1..N+1}. Cơ chế worker giải bài toán này bằng cách chạy lại thuật toán theo lô trên '
                'toàn bộ tiền tố. Các điểm nghẽn của cách làm đó, đọc từ mã nguồn của MOMP Lab, gồm:')]
    b.append(D.bullet('Mỗi lượt Chạy khởi động một tiến trình matlab -batch; thời gian khởi động không tính vào runtime '
                      'nhưng người dùng phải chờ trước khi có kết quả đầu tiên.'))
    b.append(D.bullet('Mỗi lượt tính lại cả tiền tố: chi phí O(N²) với STOMP hay MPX, O(N² log N) với STAMP, nên khi N tăng '
                      'thì mỗi lượt chậm dần và có thể dài hơn nhịp phát; khi đó các mẫu ở giữa bị bỏ qua và kết quả luôn '
                      'trễ hơn dữ liệu.'))
    b.append(D.bullet('Mỗi lượt ghi hai file MAT và một dòng nhật ký; giao diện đọc lại toàn bộ nhật ký bốn lần mỗi giây.'))
    b.append(D.body('Một hướng khắc phục tự nhiên là "chỉ giữ motif của quá khứ": khi có dữ liệu mới thì không tính '
                    'lại từ đầu mà chỉ so phần mới với kết quả đã có. Nhóm phân tích tính chính xác của ý tưởng này như sau. '
                    'Thêm một mẫu chỉ sinh đúng một đoạn con mới, bắt đầu tại k = N + 1 − m + 1. Chuẩn hóa Z của một đoạn chỉ '
                    'phụ thuộc vào chính đoạn đó, nên mọi cặp đoạn cũ giữ nguyên khoảng cách. Do đó:'))
    b.append(D.equation(r'bsf_{N+1} = \min\left(bsf_{N}, \min_{j \le k - E - 1} d_{j,k}\right)'))
    b.append(D.body('Công thức xác nhận phần đúng của ý tưởng: motif của quá khứ (bsf_{N} và cặp tương ứng) đã tóm tắt đầy đủ '
                    'mọi cặp cũ, không cần tính lại. Nhưng số hạng thứ hai đòi hỏi so đoạn mới với mọi đoạn cũ j, nên vẫn '
                    'phải giữ dữ liệu thô (hoặc đủ thống kê của mọi đoạn cũ). Nếu chỉ giữ cặp motif cũ và bỏ dữ liệu thô, '
                    'thuật toán không còn chính xác. Phản ví dụ: giả sử motif cũ có khoảng cách δ, một đoạn cũ X không thuộc '
                    'motif, và đoạn mới C giống X với d(C, X) < δ; motif đúng của tiền tố mới là (X, C), nhưng nếu X đã bị '
                    'bỏ thì không có cách nào phát hiện. Kết luận: "giữ motif quá khứ cùng dữ liệu thô" là chính xác; "chỉ '
                    'giữ motif quá khứ" là một phép xấp xỉ có thể bỏ sót motif.'))
    b.append(D.body('Thuật toán của nhóm hiện thực công thức trên với chi phí O(N) cho mỗi mẫu. Với mỗi đoạn mới k, cần '
                    'khoảng cách tới mọi đoạn cũ, tức một hàng của ma trận hiệp phương sai. Hàng này được suy ra từ hàng của '
                    'đoạn k − 1 bằng công thức cập nhật theo đường chéo dạng df, dg của MPX/SCAMP [19] – cùng công thức '
                    'ktip_v1 dùng (mục 4.4.2):'))
    b.append(D.equation(r'cov_{j,k} = cov_{j-1,k-1} + df_{j-1} \cdot dg_{k-1} + df_{k-1} \cdot dg_{j-1}'))
    b.append(D.equation(r'df_{i} = \frac{t_{i+m} - t_{i}}{2}, \quad dg_{i} = (t_{i+m} - \mu_{i+1}) + (t_{i} - \mu_{i})'))
    b.append(D.equation(r'r_{j,k} = \frac{cov_{j,k}}{\lVert T_{j,m} - \mu_{j} \rVert \, \lVert T_{k,m} - \mu_{k} \rVert}'))
    b.append(D.body('Phần tử đầu cov_{1,k} và thống kê μ_{k}, chuẩn của đoạn mới được tính trực tiếp trong O(m). Sau mỗi '
                    'R = 1024 đoạn, hàng hiện tại được tính lại chính xác bằng truy vấn đã trừ trung bình c = T_{k,m} − μ_{k}: '
                    'cov_{j,k} = Σ_{l} t_{j+l}·c_{l} (đúng vì Σ_{l} c_{l} = 0, nên không cần trừ μ_{j}), và độ lệch lớn nhất giữa giá trị '
                    'truy hồi và giá trị chính xác (đổi sang đơn vị tương quan) được ghi lại để kiểm soát sai số tích lũy. '
                    'Tùy chọn TrackProfile duy trì thêm cả Matrix Profile của tiền tố theo cách cập nhật của STAMPI [15]: '
                    'P(k) = min_{j} d_{j,k} và P(j) = min(P(j), d_{j,k}) với mọi j hợp lệ. '
                    f'{c.M("incr")} là phần lõi của bộ máy.'))
    lo = find_line(ENGINE, 'k=N-m+1;w=T(k:N);mu(k)=sum(w)/m;c=w-mu(k);nrm=norm(c);')
    a2 = find_line(ENGINE, 'newRow(2:k)=cov(1:k-1)+df(1:k-1)*dg(k-1)+df(k-1)*dg(1:k-1);')
    a3 = find_line(ENGINE, 'r=cov(1:last_j).*inv(1:last_j)*inv(k);')
    b += code_ranges(c, 'incr', 'Lõi của bộ máy streaming gia tăng (IncrementalMotif.append, đã lược phần tính lại chống trôi).',
                     ENGINE, [(lo, lo + 5), (a2 - 2, a2 + 1), (a3 - 2, a3 + 4)])
    b += analysis(c, 'an_incr', 'Phân tích mã bộ máy streaming gia tăng (IncrementalMotif).',
                  'Mỗi mẫu mới tạo một đoạn k; hàng hiệp phương sai của k được suy từ hàng của k − 1 theo đường chéo; '
                  'khoảng cách tới mọi đoạn cũ ngoài vùng loại trừ được so với bsf; định kỳ tính lại hàng chính xác.',
                  'Chính xác trên mọi tiền tố, không cần tiến trình phụ hay file trung gian; chi phí mỗi mẫu O(N) thay vì '
                  'O(N²) của việc tính lại cả tiền tố; tùy chọn duy trì cả Matrix Profile.',
                  'Chuỗi được trừ mẫu đầu tiên khi lưu (giảm triệt tiêu số học với dữ liệu có mức nền lớn); các mảng được '
                  'cấp phát trước theo dung lượng; trong append, thuộc tính được tách khỏi đối tượng để ghi tại chỗ, tránh '
                  'sao chép O(N) mỗi lần gọi; đếm số lần đổi giá trị để nhận đoạn hằng trong O(1).',
                  'Cặp đầu tiên chỉ có khi N ≥ m + ⌊m/2⌋ + 1; đoạn hằng không bao giờ tạo cặp; dữ liệu NaN/Inf và vượt dung '
                  'lượng bị từ chối với thông báo lỗi; sai số truy hồi được chặn bằng tính lại mỗi 1024 đoạn.')
    b.append(D.body(f'Về độ phức tạp, mỗi mẫu tốn O(N) phép tính (một hàng hiệp phương sai và một phép lấy min), cộng O(m) cho '
                    'thống kê của đoạn mới và O(N·m/R) trung bình cho phần tính lại định kỳ; bộ nhớ O(N) cho dữ liệu thô, '
                    'thống kê từng đoạn và một hàng hiệp phương sai. Tổng chi phí cho cả dòng n mẫu là O(n²), bằng đúng chi '
                    'phí một lần tính MP theo lô, nhưng được rải đều theo thời gian thay vì lặp lại ở mỗi lượt. '
                    f'{c.B("streamcmp")} đặt cách làm của nhóm cạnh các hướng tiếp cận khác.'))
    rows = [
        ['Tính lại cả tiền tố (worker cũ)', 'Có', 'O(N²) mỗi lượt (STAMP: O(N² log N))', 'Toàn bộ', 'Trễ tăng theo N; bỏ qua mẫu khi chậm'],
        ['STAMPI [15]', 'Có (cả MP)', 'O(N log N) mỗi mẫu (MASS cho đoạn mới)', 'Toàn bộ', 'Thêm hàng và cột mới của MP'],
        ['Gia tăng theo đường chéo (nhóm)', 'Có (Top-1; cả MP nếu bật)', 'O(N) mỗi mẫu', 'Toàn bộ', 'Cùng công thức với MPX; tính lại định kỳ'],
        ['Cửa sổ trượt [28] (nhóm, mục 4.7.5)', 'Có, trong cửa sổ W', 'O(W) mỗi mẫu, không phụ thuộc N', 'W mẫu gần nhất', 'Motif của W mẫu gần nhất; bộ nhớ cố định'],
        ['Chỉ giữ motif quá khứ', 'Không', 'O(1) mỗi mẫu', 'Không giữ', 'Có thể bỏ sót motif (phản ví dụ ở trên)'],
    ]
    b += c.table('streamcmp', 'So sánh các hướng giải bài toán motif trên dữ liệu dòng.',
                 ['Cách làm', 'Chính xác trên tiền tố', 'Chi phí', 'Dữ liệu giữ lại', 'Ghi chú'], rows,
                 [2150, 1450, 2100, 1250, 1800], sz=18, align=['left', 'left', 'left', 'left', 'left'])
    b.append(D.body('Cửa sổ trượt của Mueen và Keogh [28] giải một bài toán khác: duy trì motif chính xác trong W mẫu gần nhất, '
                    'chấp nhận quên dữ liệu cũ để giới hạn bộ nhớ. MOMP Lab có cả hai: mặc định là motif của toàn bộ phần đã '
                    'nhận (mục này), và khi dòng dữ liệu kéo dài vô hạn thì bật cửa sổ trượt (mục 4.7.5). '
                    f'{c.H("streamarch")} so sánh kiến trúc của chế độ worker và chế độ gia tăng.'))
    b += c.figure('streamarch', 'ch4_streaming_arch.png',
                  'Hai chế độ streaming của MOMP Lab: (a) worker – tính lại cả tiền tố trong tiến trình phụ; (b) gia tăng – '
                  'cập nhật trong giao diện.')
    T = X.rows('test_incremental.csv')
    npass = sum(1 for r in T if r['passed'])
    b.append(D.body('Ở chế độ gia tăng, giao diện tự đưa mỗi mẫu vừa đến vào bộ máy trong cùng vòng hẹn giờ dùng để vẽ, '
                    'nên không cần tiến trình phụ, file trung gian hay bước đọc nhật ký; chế độ worker dùng để kiểm '
                    f'chứng chéo. Bộ kiểm thử ui/tests/testIncrementalMotif.m ({npass}/{len(T)} kiểm thử đạt, kết quả ghi ở '
                    'results_v3/test_incremental.csv) kiểm tra: (1) sau mỗi mẫu, motif khớp đáp án Brute Force của tiền tố; (2) nạp '
                    'từng mẫu hay nạp theo khối cho cùng kết quả; (3) Matrix Profile duy trì gia tăng khớp MP tính theo định nghĩa; (4) '
                    'đoạn hằng, tính lại rất thường xuyên và chuỗi có mức nền 10⁶ không làm sai kết quả – chuỗi thử có một '
                    'cặp hình bậc thang với d = 0 đúng, và tại đó căn bậc hai trong d = √(2m(1 − r)) khuếch đại sai số làm '
                    'tròn (sai lệch δ của r cho sai lệch cỡ √(2mδ) của d), nên phép kiểm tra so sánh cặp và d² thay vì d; (5) kết '
                    'quả trên chuỗi '
                    '3.000 điểm trùng STOMP; (6) dữ liệu không hữu hạn và vượt dung lượng bị từ chối; (7) chạy thật giao diện '
                    'ở chế độ gia tăng: không tạo tiến trình phụ hay thư mục tạm, mọi kết quả công bố đúng bằng đáp án Brute '
                    'Force của tiền tố tương ứng. Hiệu năng và độ chính xác trên dữ liệu thực được đo ở mục 5.9.'))
    return b

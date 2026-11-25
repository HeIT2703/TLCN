# -*- coding: utf-8 -*-
"""Phần KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN (không đánh số chương)."""
import docx_lib as D
import data as X
from content_ch5 import pick, sp


def build(c):
    S2 = X.rows('summary_exp2_n.csv')
    G = X.rows('summary_exp7_geomean.csv')[0]
    U = X.rows('test_units.csv')
    mo2 = sorted(X.select(S2, algorithm='momp_v9'), key=lambda r: r['n'])
    rmax = mo2[-1]
    npass = sum(1 for r in U if r['pass'])
    b = [D.heading1('KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN'),
         D.heading2('1. Kết quả đạt được.'),
         D.body('Đối chiếu với các nhiệm vụ đặt ra ở Lời mở đầu, đề tài đã đạt được các kết quả sau.')]
    b.append(D.body('**Về cơ sở lý thuyết (nhiệm vụ 1, 2).** Đề tài đã hệ thống hóa các khái niệm về chuỗi thời gian, đoạn '
                    'con, vùng loại trừ, motif Top-1, Matrix Profile, chuẩn hóa Z, PAA, AMP, KTIP, lbMP và TLB (Chương 1, 2), '
                    'đồng thời giới thiệu các công trình nghiên cứu về motif chuỗi thời gian từ năm 2021 đến nay.'))
    b.append(D.body('**Về phân tích thuật toán (nhiệm vụ 3).** Đề tài đã trình bày và phân tích MASS (bốn phiên bản), STAMP, '
                    'STOMP và MOMP (Chương 3), làm rõ vị trí của MOMP: không thay thế thuật toán tính Matrix Profile mà bao '
                    'quanh nó bằng một cơ chế cắt tỉa đa phân giải có bảo đảm tính chính xác. Khi đối chiếu giả mã với mã '
                    'nguồn của tác giả (Chương 4), nhóm đã chỉ ra các điểm mã khác mô tả: dsr khởi đầu cố định 64, bước MP '
                    'chính xác dùng MPX, hệ số √dsr của AMP, và phần cắt tỉa – ghép nối bị lược bỏ trong giả mã.'))
    b.append(D.body('**Về cài đặt và kiểm thử (nhiệm vụ 4).** Nhóm đã xây dựng một chương trình MATLAB thống nhất cho Brute '
                    'Force, MASS, STAMP, STOMP và MOMP trên cùng một hợp đồng dữ liệu, trong đó tự cài đặt đầy đủ phần ghép nối '
                    f'các đoạn sống sót với mảng chỉ số gốc. Chương trình vượt qua {npass}/{len(U)} kiểm thử đơn vị, lbMP không '
                    'vượt MP ở bất kỳ vị trí nào trên dữ liệu tổng hợp và 11 bộ dữ liệu thực tế, và MOMP trả về đúng motif của '
                    'Brute Force, STAMP, STOMP trên mọi chuỗi thử. Brute Force – xét mọi cặp đoạn con theo định nghĩa bằng phép '
                    'nhân ma trận theo khối, có bước kiểm chứng trực tiếp và danh sách cặp đồng hạng – là đáp án cho mọi so '
                    'sánh; STAMP được cài đặt với cả bốn phiên bản MASS (V1–V4) trên cùng một vòng lặp. Kèm theo là giao diện '
                    'MOMP Lab cho phép chạy, so sánh, xem vị trí – thời gian của motif, lịch sử anytime và chế độ dữ liệu dòng; '
                    'chế độ Batch luôn chạy Brute Force trước và đối chiếu từng thuật toán với nó. Bước MPX của MOMP có thêm bản '
                    'GPU để tham khảo (CuPy, số thực độ chính xác kép), có cơ chế quay về CPU và tách thời gian chép dữ liệu với '
                    'thời gian tính. Các lựa chọn cài đặt (phiên bản MASS, phiên bản MOMP, chương trình con MASS của STAMP) '
                    'được quyết định bằng số đo thay vì chỉ dựa vào mã mặc định.'))
    E = X.rows('exp10_engine.csv')
    WW = [r for r in X.rows('exp13_window.csv') if r['dataset'] == 'MITDB100']
    WW = sorted(WW, key=lambda r: r['window'])
    A = [r for r in X.rows('v4_accuracy.csv') if r['ref'] == 'bf']
    GR = X.rows('summary_exp14_grid.csv')
    big = max(r['n'] for r in E)
    eog = next(r for r in E if r['dataset'] == 'EOG50' and r['mode'] == 'top1' and r['n'] == big)
    b.append(D.body('**Về dữ liệu dòng.** Với ý tưởng "chỉ giữ motif của quá khứ", nhóm chứng minh rằng ý tưởng này chính xác khi '
                    'giữ kèm dữ liệu thô (vì các cặp cũ không đổi khoảng cách) và chỉ ra phản ví dụ khi bỏ dữ liệu thô. Trên '
                    'cơ sở đó, nhóm cài đặt bộ máy cập nhật gia tăng chính xác với chi phí O(N) mỗi mẫu bằng công thức cập '
                    f'nhật theo đường chéo; trên EOG50, ở n = {X.integer(big)} mỗi mẫu mới chỉ tốn '
                    f'{X.num(eog["per_sample_median_ms"], 3)} ms, motif '
                    + ('khớp đáp án Brute Force của tiền tố ở mọi điểm kiểm tra' if all(r['abs_err'] < 1e-6 for r in E) else
                       'có điểm kiểm tra lệch đáp án Brute Force (mục 5.9)') + ', và chế độ '
                    'streaming gia tăng của MOMP Lab không phải chờ tiến trình phụ tính lại từ đầu. Để chạy được với dòng '
                    'dữ liệu kéo dài vô hạn, nhóm cài đặt thêm chế độ cửa sổ trượt giữ W mẫu gần nhất (100.000, 1.000.000 '
                    'hoặc tự chọn) dựa trên láng giềng gần nhất bên phải: chi phí O(W) mỗi mẫu, bộ nhớ cố định'
                    + ((', trên ' + X.integer(WW[0]['n']) + ' mẫu MIT-BIH 100 đo được ' +
                        ', '.join(f'{X.num(r["per_sample_median_ms"], 3)} ms mỗi mẫu với W = {X.integer(r["window"])}'
                                  for r in WW) +
                        f' (khoảng giữa hai mẫu ở 360 Hz là {X.num(WW[0]["budget_ms"], 2)} ms)') if WW else '') +
                    '; cấu hình W = 1.000.000 không đo xong trong giới hạn thời gian của thực nghiệm (mục 5.9).'))
    runs = sum(r['runs'] for r in A)
    ok = sum(r['match'] + r['tie'] for r in A)
    g_mo = [r['speedup_vs_bf'] for r in GR if r['algorithm'] == 'momp_v9']
    g_sa = [r['speedup_vs_bf'] for r in GR if r['algorithm'] in ('stamp', 'mass_v2', 'mass_v3', 'mass_v4')]
    b.append(D.body('**Về đánh giá thực nghiệm (nhiệm vụ 5).** Tám thực nghiệm với quy trình đo có kiểm soát (checkpoint, '
                    f'timeout từng lần đo, ghi thiết bị và bộ nhớ), đối chiếu từng lần chạy với Brute Force: {X.integer(ok)}/'
                    f'{X.integer(runs)} lần chạy trả về đúng cặp motif Top-1. Trên lưới chung so sánh mọi thuật toán trong cùng '
                    f'điều kiện, MOMP nhanh hơn Brute Force {X.times(min(g_mo))} – {X.times(max(g_mo))}, còn mọi bản STAMP chậm '
                    f'hơn Brute Force ({X.times(min(g_sa))} – {X.times(max(g_sa))}) vì phép nhân ma trận của Brute Force tận dụng '
                    'thư viện BLAS. MOMP '
                    f'nhanh hơn STOMP {sp(rmax, "stomp")} và STAMP {sp(rmax, "stamp")} trên random walk n = {X.pow2(rmax["n"])}, '
                    f'trung bình nhân {X.times(G["geomean_speedup_vs_stomp"])} so với STOMP trên 11 bộ dữ liệu thực tế. Đề tài '
                    'cũng lượng hóa được phần đóng góp riêng của cơ chế cắt tỉa (so với chính thuật toán MPX mà MOMP sử dụng, '
                    f'trung bình nhân {X.times(G["geomean_speedup_vs_mpx"])} trên dữ liệu thực tế) và xác nhận bằng số đo các '
                    'yếu tố bài báo nêu định tính: tỷ lệ cắt tỉa, độ dài chuỗi, độ dài motif, nhiễu và tính chu kỳ của dữ liệu. '
                    'Các kết luận về tốc độ này dựa trên số đo CPU ở các mức n lớn – cùng điều kiện với bài báo; số liệu GPU '
                    'và số đo ở n nhỏ chỉ để tham khảo.'))

    b.append(D.heading2('2. Hạn chế.'))
    lim = [
        'Quy mô thực nghiệm vẫn nhỏ hơn bài báo: dữ liệu thực tế dừng ở n = 2^{17} (EOG50) và 2^{16} (các bộ khác), random '
        'walk ở n = 2^{20} (MOMP trên CPU tới 2^{19}, lần đo ở 2^{20} dừng khi hết 15 giờ); Brute Force có đáp án tới n = '
        '2^{19} (ở 2^{20} cần khoảng 8,5 GiB RAM), nên các lần chạy GPU ở 2^{20} không được xếp loại; lưới chung so sánh mọi '
        'thuật toán chỉ tới n = 2^{16}; thời gian Brute Force ngoài lưới chung là một lần đo; một phần thời gian của STAMP, '
        'STOMP, MPX trên CPU là ngoại suy; chế độ cửa sổ trượt với W = 10⁶ không đo xong trong giới hạn 6 giờ của bước đo.',
        'Chương trình viết bằng MATLAB, phần CPU chạy với 4 luồng; thứ hạng thời gian giữa các thuật toán phụ thuộc cách '
        'MATLAB thực hiện phép tính (ví dụ Brute Force nhanh hơn STAMP nhờ phép nhân ma trận của BLAS), nên không suy ra '
        'trực tiếp cho ngôn ngữ khác. Bản GPU chỉ đưa bước MPX lên GPU, còn KTIP, '
        'lbMP và cắt tỉa của MOMP vẫn chạy trên CPU và mỗi lời gọi GPU phải trao đổi dữ liệu giữa MATLAB và Python; vì vậy '
        'MOMP GPU chậm hơn MPX GPU ở mọi cấu hình đã đo, và chậm hơn cả quét đường chéo trên GPU cho motif Top-1. Thời '
        'gian tuyệt đối không so trực tiếp được với SCAMP của bài báo; '
        'tỷ lệ cắt tỉa đo được chưa đạt vùng 90–99% nên các mức tăng tốc rất lớn mà bài báo báo cáo chưa được tái lập.',
        'Mỗi bộ dữ liệu thực tế chỉ dùng đoạn đầu và một giá trị m = 512; với hai thư mục MIT-BIH chỉ dùng một bản ghi đại '
        'diện, nên kết luận theo từng bộ chưa bao quát toàn bộ dữ liệu.',
        'Phạm vi bài toán giới hạn ở motif Top-1, self-join và m là lũy thừa của 2, như mục Giới hạn đã nêu.',
        'Bộ máy dữ liệu dòng ở chế độ không giới hạn có chi phí mỗi mẫu tăng tuyến tính theo số mẫu đã nhận; chế độ cửa sổ '
        'trượt giới hạn chi phí theo W nhưng chỉ trả về motif của W mẫu gần nhất, và cả hai chế độ mới hỗ trợ motif Top-1 '
        '(và MP).',
    ]
    for t in lim:
        b.append(D.bullet(t))

    b.append(D.heading2('3. Hướng phát triển.'))
    fut = [
        '**Mở rộng bài toán:** Top-K motif và range motif (dùng bsf của cặp thứ K làm ngưỡng cắt tỉa), AB-join giữa hai chuỗi '
        'và bài toán MISTS trên tập nhiều chuỗi – các hướng mà mục 3.4.5 cho thấy MOMP về nguyên tắc tăng tốc được.',
        '**Độ dài motif tổng quát:** xử lý m và n bất kỳ (không cần lũy thừa của 2) bằng PAA với khối không đều hoặc đệm '
        'thích hợp mà vẫn giữ tính chất cận dưới.',
        '**Dữ liệu dòng:** xử lý theo khối nhiều mẫu một lần và đưa bộ máy cửa sổ trượt lên GPU; nghiên cứu dùng cận dưới '
        'kiểu lbMP để bỏ qua phần lớn phép so sánh của đoạn mới. Lưu ý iMOMP trong bài báo gốc là MOMP xen kẽ (interleaved) cho bài toán MISTS trên một tập nhiều chuỗi, '
        'không phải thuật toán dữ liệu dòng; đây là một hướng mở rộng riêng.',
        '**Hiệu năng:** đưa cả KTIP, lbMP và bước cắt tỉa của MOMP lên GPU (hiện chỉ bước MPX chạy trên GPU) và giảm chi '
        'phí trao đổi dữ liệu giữa MATLAB và tiến trình Python của GPU (gộp các lời gọi, giữ dữ liệu trên GPU giữa các '
        'vòng), rồi lặp lại các '
        'thực nghiệm ở quy mô hàng triệu điểm trên dữ liệu thực tế để kiểm chứng các mức tăng tốc của bài báo.',
        '**Cận dưới mới:** tìm cận dưới chặt hơn lbMP ở các mức thô, đặc biệt cho m nhỏ và dữ liệu có tính chu kỳ – hai trường '
        'hợp mà thực nghiệm cho thấy MOMP hiện không có lợi.',
    ]
    for t in fut:
        b.append(D.bullet(t))
    return b

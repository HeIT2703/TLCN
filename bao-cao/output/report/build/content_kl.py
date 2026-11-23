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
    b.append(D.body('**Về cài đặt và kiểm thử (nhiệm vụ 4).** Nhóm đã xây dựng một chương trình MATLAB thống nhất cho MASS, '
                    'STAMP, STOMP và MOMP trên cùng một hợp đồng dữ liệu, trong đó tự cài đặt đầy đủ phần ghép nối các đoạn '
                    f'sống sót với mảng chỉ số gốc. Chương trình vượt qua {npass}/{len(U)} kiểm thử đơn vị, lbMP không vượt '
                    'MP ở bất kỳ vị trí nào trên dữ liệu tổng hợp và 11 bộ dữ liệu thực tế, và MOMP trả về đúng motif của '
                    'brute force, STAMP, STOMP trên mọi chuỗi thử. Kèm theo là giao diện MOMP Lab cho phép chạy, so sánh, '
                    'xem vị trí – thời gian của motif, lịch sử anytime và chế độ dữ liệu dòng. Các lựa chọn cài đặt (phiên '
                    'bản MASS, phiên bản MOMP, chương trình con MASS của STAMP) được quyết định bằng số đo đối chiếu với đáp '
                    'án vét cạn thay vì chỉ dựa vào mã mặc định.'))
    E = X.rows('exp10_engine.csv')
    big = max(r['n'] for r in E)
    eog = next(r for r in E if r['dataset'] == 'EOG50' and r['mode'] == 'top1' and r['n'] == big)
    b.append(D.body('**Về dữ liệu dòng.** Từ góp ý "chỉ giữ motif của quá khứ", nhóm chứng minh rằng ý tưởng này chính xác khi '
                    'giữ kèm dữ liệu thô (vì các cặp cũ không đổi khoảng cách) và chỉ ra phản ví dụ khi bỏ dữ liệu thô. Trên '
                    'cơ sở đó, nhóm cài đặt bộ máy cập nhật gia tăng chính xác với chi phí O(N) mỗi mẫu bằng công thức cập '
                    f'nhật theo đường chéo; trên EOG50, ở n = {X.integer(big)} mỗi mẫu mới chỉ tốn '
                    f'{X.num(eog["per_sample_median_ms"], 3)} ms, motif '
                    + ('khớp đáp án vét cạn của tiền tố ở mọi điểm kiểm tra' if all(r['abs_err'] < 1e-6 for r in E) else
                       'có điểm kiểm tra lệch đáp án vét cạn (mục 5.9)') + ', và chế độ '
                    'streaming của MOMP Lab không còn phải chờ tiến trình phụ tính lại từ đầu.'))
    b.append(D.body('**Về đánh giá thực nghiệm (nhiệm vụ 5).** Tám thực nghiệm với quy trình đo có kiểm soát, đối chiếu '
                    'với đáp án vét cạn cho mọi cấu hình n ≤ 2^{17}, cho thấy MOMP '
                    f'nhanh hơn STOMP {sp(rmax, "stomp")} và STAMP {sp(rmax, "stamp")} trên random walk n = {X.pow2(rmax["n"])}, '
                    f'trung bình nhân {X.times(G["geomean_speedup_vs_stomp"])} so với STOMP trên 11 bộ dữ liệu thực tế. Đề tài '
                    'cũng lượng hóa được phần đóng góp riêng của cơ chế cắt tỉa (so với chính thuật toán MPX mà MOMP sử dụng, '
                    f'trung bình nhân {X.times(G["geomean_speedup_vs_mpx"])} trên dữ liệu thực tế) và xác nhận bằng số đo các '
                    'yếu tố bài báo nêu định tính: tỷ lệ cắt tỉa, độ dài chuỗi, độ dài motif, nhiễu và tính chu kỳ của dữ liệu.'))

    b.append(D.heading2('2. Hạn chế.'))
    lim = [
        'Quy mô thực nghiệm còn nhỏ so với bài báo: dữ liệu thực tế dừng ở n = 2^{17} (EOG50) và 2^{16} (các bộ khác), random '
        'walk ở n = 2^{20}; với n > 2^{17} đáp án đối chiếu là STOMP hoặc MPX thay vì vét cạn, và một phần thời gian của '
        'STAMP, STOMP, MPX là ngoại suy.',
        'Chương trình viết bằng MATLAB, chạy trên CPU với 4 luồng, nên thời gian tuyệt đối không so trực tiếp được với '
        'SCAMP của bài báo; tỷ lệ cắt tỉa đo được chưa đạt vùng 90–99% nên các mức tăng tốc rất lớn mà bài báo báo cáo '
        'chưa được tái lập.',
        'Mỗi bộ dữ liệu thực tế chỉ dùng đoạn đầu và một giá trị m = 512; với hai thư mục MIT-BIH chỉ dùng một bản ghi đại '
        'diện, nên kết luận theo từng bộ chưa bao quát toàn bộ dữ liệu.',
        'Phạm vi bài toán giới hạn ở motif Top-1, self-join và m là lũy thừa của 2, như mục Giới hạn đã nêu.',
        'Bộ máy dữ liệu dòng có chi phí mỗi mẫu tăng tuyến tính theo số mẫu đã nhận và giữ toàn bộ dữ liệu thô, nên với '
        'dòng dữ liệu rất dài sẽ không còn theo kịp tần số lấy mẫu (mục 5.9); bộ máy mới hỗ trợ motif Top-1 (và MP), chưa có '
        'cửa sổ trượt.',
    ]
    for t in lim:
        b.append(D.bullet(t))

    b.append(D.heading2('3. Hướng phát triển.'))
    fut = [
        '**Mở rộng bài toán:** Top-K motif và range motif (dùng bsf của cặp thứ K làm ngưỡng cắt tỉa), AB-join giữa hai chuỗi '
        'và bài toán MISTS trên tập nhiều chuỗi – các hướng mà mục 3.4.5 cho thấy MOMP về nguyên tắc tăng tốc được.',
        '**Độ dài motif tổng quát:** xử lý m và n bất kỳ (không cần lũy thừa của 2) bằng PAA với khối không đều hoặc đệm '
        'thích hợp mà vẫn giữ tính chất cận dưới.',
        '**Dữ liệu dòng dài vô hạn:** bổ sung cửa sổ trượt theo hướng của Mueen và Keogh [28] (giữ motif chính xác trong W mẫu '
        'gần nhất) và xử lý theo khối nhiều mẫu một lần; nghiên cứu dùng cận dưới kiểu lbMP để bỏ qua phần lớn phép so sánh '
        'của đoạn mới. Lưu ý iMOMP trong bài báo gốc là MOMP xen kẽ (interleaved) cho bài toán MISTS trên một tập nhiều chuỗi, '
        'không phải thuật toán dữ liệu dòng; đây là một hướng mở rộng riêng.',
        '**Hiệu năng:** viết lại bước MP chính xác và KTIP bằng mã biên dịch (MEX/C++), tận dụng đa luồng hoặc GPU, rồi lặp lại '
        'các thực nghiệm ở quy mô hàng triệu điểm để kiểm chứng các mức tăng tốc của bài báo.',
        '**Cận dưới mới:** tìm cận dưới chặt hơn lbMP ở các mức thô, đặc biệt cho m nhỏ và dữ liệu có tính chu kỳ – hai trường '
        'hợp mà thực nghiệm cho thấy MOMP hiện không có lợi.',
    ]
    for t in fut:
        b.append(D.bullet(t))
    return b

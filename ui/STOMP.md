# STOMP trong phạm vi chuyên ngành

Cập nhật 04/11/2026. Dự án giữ **một lựa chọn chạy STOMP**, có nhãn
`mSTAMP 1D · tích hợp`. Đây là bản đối chứng self-join một chiều cho MOMP.
Nguồn song song tiếp tục được lưu để tham khảo.

## Các file và vai trò

| File | Vai trò | Trạng thái |
| --- | --- | --- |
| [mstamp.m](../src/STOMP/mstamp.m) | Mã tác giả: STOMP-based mSTAMP đa chiều, có ràng buộc chiều bắt buộc/loại trừ | Nguồn của bản tích hợp một chiều |
| [mstamp_par.m](../src/STOMP/mstamp_par.m) | Mã tác giả: mSTAMP song song bằng parfor, nhận số worker n_work | Chỉ tham khảo, chưa bật trên UI |
| [stomp_mstamp_ui.m](integrations/STOMP/stomp_mstamp_ui.m) | Adapter một chiều, giữ FFT khởi tạo và truy hồi của mstamp.m | Đang chạy, ID stomp |

Hai file nguồn gốc và một adapter không tạo thành ba thuật toán độc lập.
UI không có lựa chọn song song hoặc nhãn tự đặt STOMP v1/v2. MATLAB con
giúp ứng dụng chạy nền; lõi STOMP hiện tại không gọi parfor/parpool và
không cần Parallel Computing Toolbox.

## Nguồn và tác giả

Nguồn mã là [kho mcyeh/mstamp](https://github.com/mcyeh/mstamp), ghim commit
`b40961528493d369bf03d8b0fbc4be48201b2594`. Header ghi **STOMP Based mSTAMP**
và credit **Chin-Chia Michael Yeh**. URL tải, SHA-256 và credit từng file
được lưu trong [SOURCES.json](../SOURCES.json).

- STOMP / Matrix Profile II (ICDM 2016): Yan Zhu, Zachary Zimmerman,
  Nader Shakibay Senobari, Chin-Chia Michael Yeh, Gareth Funning,
  Abdullah Mueen, Philip Brisk và Eamonn Keogh.
  [Bài nghiên cứu](https://doi.org/10.1109/ICDM.2016.0085).
- Bài gắn với kho mã: *Matrix Profile VI: Meaningful Multidimensional
  Motif Discovery* (ICDM 2017), Chin-Chia Michael Yeh, Nickolas Kavantzas
  và Eamonn Keogh. [Trang tác giả](https://sites.google.com/view/mstamp/).

Khi trình bày, ghi rõ: **bản tích hợp một chiều từ mã mSTAMP dựa trên STOMP
của tác giả**. Không mô tả adapter là một release MATLAB riêng của bài
STOMP năm 2016. Trong một chiều, sắp xếp/tổng hợp các chiều của mSTAMP
trở thành phép đồng nhất, nên giữ được lõi truy hồi để so sánh self-join.

## Các bước thực hiện

1. Chuẩn bị mean và std population của các cửa sổ; khởi tạo profile Inf
   và các chỉ số láng giềng. Runner điều kiện hóa toàn chuỗi bằng một phép
   affine chung để giảm mất chính xác, bảo toàn khoảng cách z-normalized.
2. Tính hàng tích vô hướng đầu tiên bằng FFT. Với self-join, hàng này
   cũng cung cấp giá trị biên đầu cho các hàng tiếp theo.
3. Duyệt query theo vị trí tăng dần. Với i,j > 1:

   ```text
   QT(i,j) = QT(i-1,j-1)
             - T(i-1)*T(j-1)
             + T(i+m-1)*T(j+m-1)
   ```

   Các query hằng vẫn đi qua bước cập nhật trạng thái truy hồi, nhưng
   không được chọn làm motif. Không cần thực hiện FFT mới tại mỗi query.
4. Từ tích vô hướng và thống kê cửa sổ, tính distance profile:

   ```text
   D²(i,j) = 2*(m - (QT(i,j)-m*mu_i*mu_j)/(sigma_i*sigma_j))
   ```

   Bản tích hợp kiểm tra hữu hạn ở cửa sổ hợp lệ và dùng
   `sqrt(max(0,real(D²)))` theo hành vi hiện tại.
5. Loại cửa sổ hằng và cặp có abs(i-j) <= floor(m/2). Lưu khoảng cách nhỏ
   nhất mỗi hàng cùng MPI; cập nhật cặp tốt nhất đã gặp.
6. Khi duyệt đủ L=n-m+1 hàng, lấy min(profile) và MPI để chọn hai start.
   Runner tính lại khoảng cách trực tiếp trên hai đoạn gốc trước khi lưu.

## Tham số và khác biệt

- Input là một kênh hữu hạn; m nguyên trong [4, floor(n/2)], population
  z-normalization. Cặp hợp lệ có abs(i-j) > floor(m/2); chỉ số từ 1.
- n là độ dài đoạn được chọn. File nhiều kênh dùng ô Cột trên UI để chọn
  một kênh; bản chạy hiện tại không tìm motif đồng thời trên nhiều chiều.
- Seed được lưu trong kết quả chung nhưng lõi STOMP không dùng ngẫu nhiên
  và không đổi lịch query theo Seed.
- Không có tham số khối k của MASS V3/V4, số worker n_work của bản song
  song hoặc must_dim/exc_dim của mSTAMP đa chiều trong lựa chọn này.
- STAMP dùng lịch query ngẫu nhiên và MASS/FFT theo từng query. STOMP
  dùng lịch tuần tự cùng truy hồi tích vô hướng.
- MOMP tập trung tìm cặp motif với PAA/KTIP, refinement và pruning.
  Bản STOMP này tính toàn bộ Matrix Profile và MPI, không có các bước
  cắt tỉa theo lower bound của MOMP.

## Điều chỉnh tích hợp và giới hạn

Nguồn gốc trong src không bị sửa. Adapter đổi exclusion round(m/2) thành
floor(m/2), dùng mask cửa sổ hằng chung, bỏ xử lý chọn/tổng hợp chiều và
in terminal. Runner từ chối input NaN/Inf. Nếu phương sai tích lũy mất
thành 0 tại cửa sổ đã xác nhận không hằng, adapter tính lại sigma bằng
std trực tiếp. Có thêm checkpoint/hủy và detail chứa profile,
profileIndex, fftRows, recurrenceRows.

Hành vi số học hiện tại chặn phần thực D² âm về 0; chưa có ngưỡng từ chối
âm lớn riêng như lớp bao MASS. Việc mở rộng trợ giúp không thay đổi
công thức hay cơ chế số học này. Kiểm tra lại cặp cuối xác nhận khoảng
cách của cặp đó; đối chiếu với vét cạn đánh giá thêm tính tối ưu trên các
trường hợp thử. Không suy ra bảo đảm thực nghiệm cho mọi input.

Kết quả đang tính dở là tạm thời; exact chỉ được ghi sau khi chạy đầy đủ
và kiểm tra kết quả. Runtime là thời gian bản tích hợp có checkpoint,
không phải số đo nguyên bản trong bài báo. Bản song song chưa có benchmark
UI; không kết luận nhanh hơn từ tên hoặc số worker.

Streaming của UI tính lại trên prefix đã nhận. Truy hồi giữa các query
trong một lượt STOMP không có nghĩa ứng dụng đã cập nhật Matrix Profile
tăng dần giữa các nhịp dữ liệu đến.

## Trợ giúp và kiểm chứng

Nút `?` ở ô chọn phiên bản, mục batch và thẻ kết quả mở bốn tab: ý tưởng
và các bước, khác biệt và tham số, bản tích hợp và giới hạn, tác giả và
nguồn. Các bước sau khi chạy dùng cùng metadata với trợ giúp, đồng thời
giữ số hàng FFT/truy hồi đo được trong result. Các bước khái niệm không
được ghi thành checkpoint giả.

Kiểm thử hiện có gồm đối chiếu toàn bộ profile với vét cạn độc lập,
exclusion với m lẻ, cửa sổ hằng, offset lớn và hủy chạy. Bản ghi thay đổi,
kết quả kiểm tra và ảnh UI của đợt trợ giúp nằm tại
[stomp_help/COMPLETION.md](../review_output/2026-11-04/stomp_help/COMPLETION.md).
Chi tiết hợp đồng chung ở [INTEGRATIONS.md](INTEGRATIONS.md).

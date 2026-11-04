# Hoàn tất trợ giúp STOMP — 04/11/2026

Đã thực hiện ba điểm người dùng duyệt: giữ một lựa chọn chạy STOMP một
chiều, giữ mstamp_par làm nguồn tham khảo và mở rộng trợ giúp STOMP.
Hai điểm về lựa chọn đã đúng trong hệ thống trước đợt này; được kiểm
chứng lại, không cần thay catalog hay bật thêm bản mã.

## Thay đổi

- [algorithmInfo.m](../../../ui/+motifdemo/algorithmInfo.m): phần STOMP có
  sáu bước, bốn điểm khác biệt, hợp đồng và tham số, nguồn mSTAMP ghim
  commit, các điều chỉnh tích hợp và giới hạn. Giải thích lịch query,
  Seed, FFT/truy hồi, một kênh, mstamp_par chỉ tham khảo và phân biệt
  bài STOMP năm 2016 với bài mSTAMP năm 2017. URL nguồn trỏ đúng file
  mstamp.m tại commit đã tải.
- [algorithmSteps.m](../../../ui/+motifdemo/algorithmSteps.m): phần STOMP
  dùng cùng nội dung với trợ giúp, tiếp tục thêm fftRows/recurrenceRows
  thực từ result. Không tạo checkpoint khái niệm.
- [STOMP.md](../../../ui/STOMP.md): tài liệu riêng về các file, nguồn,
  công thức, tham số, điều chỉnh và giới hạn; UI README và INTEGRATIONS
  đã liên kết tới tài liệu này.

Trợ giúp phản ánh đúng hành vi số học hiện tại: adapter chặn phần thực
D² âm về 0 trước căn; chưa có ngưỡng từ chối âm lớn riêng như MASS.
Đợt này chỉ sửa mô tả, không sửa công thức hay xử lý số học của lõi.
Version tích hợp vẫn là 2.2.0; không tạo release STOMP mới.

## Kiểm chứng đã chạy

1. Hai suite có sẵn, testAlgorithmHelp và testAlgorithms:
   **14 Passed, 0 Failed, 0 Incomplete**, tổng 22.0009673 giây trên
   MATLAB R2025a 25.1.0.2943329. Có kiểm tra oracle độc lập, toàn bộ
   profile STOMP, biên, cửa sổ hằng, offset, hủy và nội dung trợ giúp
   các nhóm khác. [Kết quả](regression_tests.json).
2. Native UI: đúng một STOMP mặc định, cả ô chọn phiên bản và batch
   đều chỉ có stomp; nút ? ở ô chọn, batch phiên bản, batch thuật toán
   và thẻ kết quả đều mở đúng ID. Bốn tab trợ giúp được mở và xuất ảnh;
   đã xem bố cục, chữ và thanh cuộn.
3. Dữ liệu đi qua app.loadData thật: MIT-BIH record 100, kênh 1, mẫu
   1:4096, m=180. Hai lần chạy trực tiếp STOMP với Seed 21 và 777 trả
   cùng profile và cặp **[660, 3280]**, d_z **0.9483537208092343**.
   Detail ghi **1 hàng FFT, 3916 hàng truy hồi**; cửa sổ kết quả hiển
   thị đúng các số này. [Bằng chứng](native_verification.json),
   [result MAT](stomp_ecg_result.mat).
4. Code Analyzer của hai file MATLAB thay đổi: **0 thông báo**.
   [Kết quả](static_analysis.json).
5. **92 hash được bảo vệ** khớp trước thay đổi: 86 file nguồn/bản tích
   hợp và 6 file catalog, runner, manifest, tài liệu nguồn. Bốn file
   backup khớp hash. Đã xem diff toàn bộ thay đổi hiện hành và tài liệu
   mới; không sửa lõi, nguồn gốc hay lựa chọn chạy.
   [Bằng chứng](integrity_verification.json), [diff](reviewed_changes.diff),
   [manifest backup và hash](manifest.json).

Các ảnh đã kiểm tra:

- [Ý tưởng và sáu bước](stomp-help-steps.png)
- [Khác biệt và tham số](stomp-help-parameters.png)
- [Bản tích hợp và giới hạn](stomp-help-integration.png)
- [Tác giả và nguồn](stomp-help-sources.png)
- [Kết quả ECG và bước truy hồi](stomp-result-recurrence.png)

Kịch bản chụp kết quả ban đầu đọc trực tiếp ADC số nguyên từ MAT, bỏ qua
chuyển đổi double của loadDataset; constructor popup gặp lỗi số học
trên kiểu nguyên. 14 test hồi quy đã đạt trước lỗi này. Đã sửa kịch bản
để dùng app.loadData cùng T/Metadata của UI, rồi chạy lại riêng phần
native và xác nhận đạt; không sửa mã sản phẩm để xử lý lỗi fixture.
[Chẩn đoán](verification_diagnosis.json),
[script chạy lại](verify_stomp_help.m).

## Phạm vi và giới hạn

Không xóa mstamp_par, không bật parallel, không sửa src, adapter số học,
catalog, manifest, bộ dữ liệu, báo cáo Word/PDF hay kết quả lịch sử.
Không chạy lại worker/streaming/force-stop hoặc toàn bộ suite dữ liệu
trong đợt trợ giúp; các đường này không bị sửa. Các kết quả trên chưa
phải benchmark đủ mọi dữ liệu/m để xếp hạng tốc độ hoặc chứng minh
tính đúng số học trên mọi input.

Thư mục dự án không có Git; tiếp tục phương án backup có hash đã được
người dùng đồng ý, không khởi tạo Git hoặc tạo commit.

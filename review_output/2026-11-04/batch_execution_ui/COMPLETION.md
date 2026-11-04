# Hiển thị cơ chế batch tuần tự — 04/11/2026

Đã thực hiện phần người dùng duyệt: ghi rõ **Chạy tuần tự** trong cả hai chế độ batch, thêm trợ giúp về thứ tự chạy và runtime, kiểm tra bố cục và mở lại giao diện để người dùng kiểm tra.

## Thay đổi

- `ui/+motifdemo/buildMainUI.m`: nhãn **Chạy tuần tự** và nút **?** nằm ở bên trái danh sách batch. Tooltip và hộp thoại dùng cùng nội dung giải thích thứ tự hiển thị, hoàn tất các lần lặp của từng mục, runtime/trung vị, chi phí khởi động/nạp/vẽ tách riêng và phân biệt tuần tự giữa thuật toán với giới hạn một luồng CPU.
- `ui/MotifDemoApp.m`: chiều cao batch phiên bản tối thiểu là 56 pixel để nhãn và nút trợ giúp hiển thị đủ khi chỉ có một hàng. Batch MOMP bảy lựa chọn vẫn dùng 72 pixel như trước.
- `ui/README.md`: đồng bộ cách sử dụng nhãn/trợ giúp và ý nghĩa runtime.

Cơ chế đã có từ trước vẫn giữ nguyên: `batchWorker` chạy lần lượt từng job và các lần lặp trong một phiên MATLAB tính toán. Không thêm chế độ song song, không sửa vòng thực thi, công thức, cách đo runtime hoặc giới hạn luồng. Lựa chọn chạy vẫn là MOMP 7, STAMP/MASS 4, STOMP 1.

## Kiểm chứng

1. Hai suite hiện có `testAlgorithmHelp` và `testUIState`: **12 Passed, 0 Failed, 0 Incomplete**, tổng **20.6663 giây**. Không thêm unit test chỉ để kiểm tra các chuỗi nhãn tĩnh. [Kết quả](regression_tests.json), [log](regression.log).
2. Native UI: kiểm tra batch thuật toán ba lựa chọn và batch phiên bản của MOMP/STAMP/STOMP với 7/4/1 lựa chọn. Nhãn rộng 169 pixel, nút ? rộng 26 pixel, không bị cắt trong khung batch. Chạy đơn ẩn khu vực batch và giữ streaming khả dụng. [Bằng chứng](native_verification.json).
3. Đã xem ảnh ở 1180 × 780 cho batch thuật toán, MOMP bảy lựa chọn và STOMP một lựa chọn. Có thêm ảnh STAMP và kích thước 1460 × 900. [Batch thuật toán](families-1180.png), [MOMP](momp-versions-1180.png), [STAMP](stamp-versions-1180.png), [STOMP](stomp-versions-1180.png).
4. Callback ? chạy thành công. `exportapp` không ghi lại hộp thoại `uialert` trong ảnh, nên đã dùng Computer Use xem trực tiếp cửa sổ MATLAB: nội dung hiện đúng, cuộn xuống đọc được đoạn cuối về một luồng CPU, bấm OK đóng bình thường và trở lại giao diện. File `execution-help.png` chỉ là ảnh nền UI sau callback, không dùng làm bằng chứng hình ảnh của hộp thoại. [Ghi nhận kiểm tra trực tiếp](dialog_visual_verification.json).
5. Code Analyzer hai file MATLAB: builder không có thông báo; ba thông báo trong `MotifDemoApp` có sẵn trong baseline, chỉ dịch số dòng. Không có lỗi cú pháp hoặc thông báo mới. [Kết quả](static_analysis.json).
6. Đã xem toàn bộ diff ba file và kiểm tra kiểu xuống dòng. **132 file được bảo vệ khớp SHA-256**, gồm worker, mã thuật toán/bản tích hợp, manifest và kiểm thử. Ba file backup đều khớp hash. [Diff](reviewed_changes.diff), [toàn vẹn](integrity_verification.json), [backup](backup/manifest.json).

Giao diện mới được để mở ở **Batch thuật toán**, synthetic, 4096 mẫu, m=128. Chưa bắt đầu một lượt tính mới; người dùng có thể bấm ? cạnh **Chạy tuần tự** hoặc bấm Chạy để kiểm tra tiếp.

## Phạm vi và giới hạn

Đợt này chỉ thay đổi nhãn, trợ giúp, bố cục nhỏ và tài liệu hiện hành; không chạy lại toàn bộ 41 kiểm thử hoặc worker/streaming/force-stop vì các đường đó không thay đổi. Kết quả 12/12 và kiểm tra UI nêu trên là bằng chứng mới của đợt này. Không sửa dataset, Word/PDF hoặc ảnh báo cáo lịch sử.

Tiếp tục phương án backup thủ công đã được duyệt vì thư mục dự án không có Git; không khởi tạo Git hoặc tạo commit.

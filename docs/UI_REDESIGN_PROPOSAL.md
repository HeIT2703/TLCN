# Đề xuất thay đổi demo motif · 2026-10-11

Trạng thái: người dùng đã duyệt ngày 11/10/2026; mã đã được triển khai.
Kiểm chứng runtime/UI còn chờ giấy phép MATLAB, xem UI_STOMP_VERIFICATION.md.
Người dùng đã chọn streaming là phát dataset có sẵn bằng cửa sổ trượt.

## Thuật toán và nguồn

Nhóm thực thi sẽ là MOMP, STAMP (bao gồm MASS exhaustive), STOMP. MOMP
giữ vị trí ưu tiên và bản v9 mặc định. SCRIMP/SCRIMP++ được bỏ khỏi lựa chọn
thực thi; các nguồn đã tải và kết quả lịch sử được giữ để không mất dữ liệu.

Nguồn STOMP đã kiểm tra: kho của Chin-Chia Michael Yeh,
https://github.com/mcyeh/mstamp, commit
`b40961528493d369bf03d8b0fbc4be48201b2594`.
Trang nghiên cứu https://sites.google.com/view/mstamp/ trỏ đến kho này.
Header `MATLAB/mstamp.m` ghi “STOMP Based mSTAMP with Constrained Search
Implemented” và credit Chin-Chia Michael Yeh; bài báo đi kèm là Matrix
Profile VI, Yeh / Kavantzas / Keogh (ICDM 2017).

Đây là mã mSTAMP đa chiều dựa trên STOMP. Khi chạy đúng một cột, phép sắp
xếp/gộp chiều không đổi distance profile; vòng lặp cập nhật tích vô hướng
thực hiện STOMP một chiều. Tên UI đề xuất: “STOMP · mSTAMP 1D · tích hợp”.
Không gọi đây là bản phát hành MATLAB STOMP nguyên bản của Matrix Profile II.
Tác giả STOMP / Matrix Profile II được ghi riêng: Yan Zhu, Zachary Zimmerman,
Nader Shakibay Senobari, Chin-Chia Michael Yeh, Gareth Funning, Abdullah
Mueen, Philip Brisk, Eamonn Keogh.

Mã nguồn gốc sẽ được tải nguyên byte vào `src/STOMP/`; adapter ở
`ui/integrations/STOMP/`. Ghi URL, commit, tác giả và SHA-256 vào catalog/
manifest. Chuẩn hóa exclusion từ round(m/2) của nguồn sang floor(m/2) của
demo; thêm kiểm tra, checkpoint và hủy trong adapter, không sửa file gốc.
Mặc định tích hợp một bản tuần tự; không tự tạo tên v1/v2 cho sửa đổi dự án.
Kho không khai báo license toàn kho tại thời điểm kiểm tra; giữ credit và
ghi rõ điều này trong provenance, không suy ra giấy phép từ việc public.

Kho `mcyeh/matrix_profile_gui` cũng đã kiểm tra: header ghi rõ nó dùng
SCRIMP, không dùng STAMP/STOMP; không lấy mã GUI đó để đổi nhãn thành STOMP.

## Bố cục chính

Giữ các điều khiển dữ liệu, m, bản mã, seed, lặp và ba chế độ chạy.
Thay vùng biểu đồ bằng:

1. Biểu đồ chuỗi rộng toàn hàng, có cửa sổ xem giới hạn mẫu, phần đang xem
   và thanh kéo ngang. Mặc định khoảng nhìn dựa trên m và độ dài dữ liệu,
   đủ thấy hình dạng tín hiệu; có lựa chọn độ rộng cửa sổ.
2. Hàng thẻ so sánh A/B bên dưới, một thẻ cho mỗi job được chọn. Mỗi thẻ
   có tên thuật toán/bản mã, vị trí A/B, d_z, tương quan và runtime (median
   nếu lặp), hai đường đỏ liền/nét đứt. Chưa xong thì hiện trạng thái rõ.
3. Bật/tắt z-normalize và chồng A/B; khi tách, hai đường nằm trong hai ô
   của thẻ để vẫn thấy cả hai. Click biểu đồ hoặc nút chi tiết mở popup.

Bỏ toàn bộ hai ô phóng to, khung/mũi tên nối bên ngoài và biểu đồ runtime
khỏi màn hình chính. Không bỏ runtime khỏi kết quả và CSV. Chọn thẻ sẽ
đổi cặp đỏ trên overview; có nút tới A/B để tìm motif nằm ngoài cửa sổ xem.

## Phát dataset và trạng thái

Tick “Phát dataset” trước khi Chạy: cửa sổ xem tự tiến từ trái sang phải
trên input snapshot. Đây là phát lại dữ liệu, không thêm mẫu mới vào phép
tính và không tìm motif trên từng prefix. Mỗi thuật toán vẫn nhận cùng T/m.
Tiến độ thuật toán và vị trí phát là hai trạng thái riêng.

Nút “Dừng phát” dừng cửa sổ tại vị trí hiện tại; không hủy thuật toán.
Nút “Dừng tính” giữ hành vi hủy tại checkpoint, lần hai buộc dừng đúng
tiến trình con. Phát tới cuối thì tự dừng; có thể phát lại sau khi xong.
Thanh kéo/tới A/tới B chỉ cho thao tác khi toàn batch đã kết thúc và
animation đang dừng. Các vùng motif ngoài cửa sổ được clip theo trục.
Đóng app hoặc nạp/chạy dữ liệu khác phải dọn timer phát và popup của run cũ.

## Popup chi tiết

Mỗi popup thuộc một kết quả/bản mã cụ thể, giữ đúng m và input snapshot.
Hiện motif A, B riêng với chỉ số theo file và cùng thang biên độ gốc; có
biểu đồ chồng đã căn vị trí 1:m, tùy chọn z-normalize, vị trí/distance/runtime.

Phần “Cách thuật toán chạy” giải thích đúng triển khai đang dùng:

- MOMP: PAA đa mức → motif ứng viên → refine trên dữ liệu gốc → lower bound
  và pruning → bước exact cuối. Hiện remainingSamples và lịch sử đa mức.
- STAMP: thứ tự query → distance profile bằng MASS/FFT → exclusion → cập
  nhật Matrix Profile → chọn min. Bản MASS exhaustive được mô tả riêng.
- STOMP: thống kê cửa sổ/FFT khởi tạo → công thức truy hồi tích vô hướng →
  distance profile → exclusion → lưu nearest neighbor → chọn min profile.

Tách phần giải thích khái niệm khỏi lịch sử đo của lần chạy. Thu lịch sử
checkpoint có giới hạn; chỉ lưu tiến độ, khoảng cách tốt nhất/cặp tạm thời,
elapsed và số liệu nhỏ. Có thể chọn mốc để xem motif tạm thời và đường
best-so-far. Không dựng trace giả hoặc lưu ma trận khoảng cách O(n^2).
Nếu chạy lặp, trace gắn với một lần cụ thể; runtime median và từng lần đo
ghi rõ, không coi trace của lần cuối là trace của median.

## Phạm vi kỹ thuật và kiểm chứng

Sửa main UI, catalog/dispatcher, checkpoint và kết quả worker; thêm STOMP
adapter/popup; cập nhật manifest, nguồn/tác giả, README và tests liên quan.
Giữ poll kiểm tra worker exit trước snapshot JSONL (chống mất event cuối),
cancel an toàn và điều kiện exact của job hoàn tất.

Kiểm tra STOMP với oracle trực tiếp độc lập, dữ liệu public, m chẵn/lẻ,
constant windows, offset lớn và hủy. So d_z ba nhóm trên cùng input, chấp
nhận cặp khác khi có ties hợp lệ. Smoke test UI thẻ/popup, trích m mẫu/chỉ
số theo file, thanh kéo/biên/cửa sổ, streaming/dừng/timer cleanup, batch
đơn/thuật toán/phiên bản, repeat và final-event regression. Chụp ảnh thật
MATLAB ở kích thước thường/nhỏ để kiểm tra bố cục.

Rủi ro chính: timer và worker chạy độc lập; stale input khi mở chi tiết;
sai chỉ số local/global; tốn thời gian/memory khi vẽ nhiều trace; sai lệch
exclusion/normalization khi đưa STOMP vào. Các kiểm tra trên nhắm trực tiếp
vào những điểm này. Runtime demo bao gồm instrumentation giới hạn, không
được diễn giải là số đo nguyên bản trong bài báo.

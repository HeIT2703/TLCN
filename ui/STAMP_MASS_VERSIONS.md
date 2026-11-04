# STAMP và MASS trong phạm vi chuyên ngành

Cập nhật 04/11/2026. Nhóm STAMP trên UI giữ bốn lựa chọn: STAMP self-join,
MASS V2, MASS V3 và MASS V4. STAMP self-join là mặc định. MASS V2 là baseline
chính được đề xuất khi viết báo cáo; V3/V4 dùng so sánh bổ sung, vẫn được
chọn chạy như trước. STAMP self-join Parfor chỉ giữ nguồn tham khảo.

## Khác biệt thực thi

| Lựa chọn | Primitive và lịch query | Đầu ra nội bộ để chọn motif |
| --- | --- | --- |
| STAMP | FFT của chuỗi tính trước; query theo randperm do Seed điều khiển; cập nhật profile bằng MASS/FFT | Matrix Profile và MPI |
| MASS V2 exhaustive | FFT trên toàn chuỗi ở mỗi query; query theo vị trí tăng dần | Cặp tốt nhất toàn cục |
| MASS V3 exhaustive | FFT theo các khối chồng lấn; ghép profile có xử lý phần đuôi; lịch query tăng dần | Cặp tốt nhất toàn cục |
| MASS V4 exhaustive | DCT Type II/Type I theo khối với padding của nguồn; lịch query tăng dần | Cặp tốt nhất toàn cục |

MASS một query chỉ tính distance profile. Vòng ngoài exhaustive của ứng dụng
mới tìm cặp motif toàn cục. Runtime của lựa chọn MASS bao gồm vòng ngoài này.
V2/V3/V4 là nhãn MASS của nguồn, không phải các release STAMP.

## Tham số và hợp đồng

- Một chuỗi hữu hạn T, m nguyên từ 4 tới floor(n/2), z-normalize population.
- Cặp hợp lệ có abs(i-j)>floor(m/2), không có cửa sổ hằng. Chỉ số từ 1.
- Seed đổi randperm của STAMP; MASS exhaustive duyệt query theo vị trí.
- V2 không có tham số k. V3 chọn k=min(n,2^nextpow2(max(4*m,256))).
- V4 dùng k0 như V3 rồi truyền max(k0,ceil((3*m+1)/2)); mã nguồn tự suy ra
  batch DCT. k là kích thước khối mục tiêu, khác độ dài motif m; hiện chưa
  có ô tùy chỉnh k trên UI.
- V4 cần Signal Processing Toolbox. Helper zNorm của ứng dụng dùng std(Q,1).
- Nguồn STAMP dùng round(m/4); adapter dùng floor(m/2) theo hợp đồng chung.

## Sửa lỗi kiểm tra ứng viên MASS

Trước thay đổi, massSearch kiểm tra hữu hạn và sai số âm trên mọi cửa sổ
không hằng trước khi loại self-match/exclusion/cặp đã duyệt. Trên Stator,
32768 mẫu đầu, m=512, query 4216 có bình phương self-distance FFT khoảng
-0.000559279, vượt ngưỡng -0.000512, dù cặp này phải loại và khoảng cách
trực tiếp bằng 0.

Lớp bao hiện dựng eligible từ các target không hằng, j>i+floor(m/2), trước
khi kiểm tra số học. Chỉ các phần tử eligible được lấy căn và xét min.
Các query không còn ứng viên được bỏ qua. Giá trị không hữu hạn hoặc bình
phương khoảng cách dưới -1e-6*m tại một ứng viên hợp lệ vẫn gây lỗi; chỉ
sai số âm nhỏ được chặn về 0. Công thức primitive V2/V3/V4 không thay đổi.

testMassCandidateMask kiểm tra các giá trị lỗi ở vùng loại trừ được bỏ qua,
lỗi tại ứng viên hợp lệ vẫn bị từ chối ở cả ba primitive, và chạy self-join
Stator đầy đủ đối chiếu với STOMP. Các kiểm tra oracle, biên và cửa sổ hằng
hiện có tiếp tục áp dụng cho bốn lựa chọn.

## Trợ giúp và nguồn

Nút ? ở ô chọn bản, từng mục batch và thẻ kết quả mở bốn tab tiếng Việt.
Nội dung riêng từng lựa chọn gồm các bước, thứ tự query, FFT/DCT, k, Seed,
điều chỉnh tích hợp, phụ thuộc, giới hạn và nguồn. Popup diễn tiến sau khi
chạy dùng cùng nội dung; checkpoint vẫn là số đo thực, không phải các bước
khái niệm được tạo thành log.

STAMP: mã Chin-Chia Michael Yeh, header 26/01/2016; nhóm tác giả bài
[Matrix Profile I](https://doi.org/10.1109/ICDM.2016.0179).
MASS V2/V3: Abdullah Mueen và cộng sự, credit đầy đủ theo header trong
src/MASS và danh mục nguồn. V4 DCT: Sheng Zhong và Abdullah Mueen;
[bài MASS](https://doi.org/10.1007/s10618-024-01005-2).
URL tải, snapshot lịch sử UNM, credit và SHA-256 của các file còn giữ nằm
trong SOURCES.json. Các file nguồn còn giữ và adapter primitive nguyên byte.

Tám bản ngoài phạm vi đã được loại khỏi src và danh mục, có bản sao/hash
phục hồi riêng trong review_output/2026-11-04/stamp_cleanup. Công cụ nhập
nguồn tôn trọng tools/excluded_variants.json để tránh tự thêm lại.

Chưa xếp hạng bản nhanh nhất. Cặp tạm thời chưa bảo đảm tối ưu trước khi
duyệt đủ; kết quả hủy không ghi exact. Runtime đo bản tích hợp và phụ thuộc
dữ liệu, m, k, phần cứng và instrumentation. Streaming UI tính lại trên
prefix đã nhận, khác tính anytime trên một input cố định.

# Hoàn tất tinh gọn nguồn và rà soát STAMP/MASS — 04/11/2026

Đã thực hiện phạm vi người dùng duyệt: bỏ tám bản nguồn ngoài phạm vi;
giữ bốn lựa chọn STAMP/MASS; sửa kiểm tra số học MASS sau khi loại ứng viên;
giải thích riêng từng bản trong trợ giúp `?` và phần các bước sau khi chạy.

## Phạm vi thực thi

| Lựa chọn trong nhóm STAMP | Cách tính | Trạng thái |
| --- | --- | --- |
| STAMP self-join | MASS/FFT, tái sử dụng FFT chuỗi, thứ tự query ngẫu nhiên | Mặc định |
| MASS V2 exhaustive | FFT toàn chuỗi tại mỗi query | Giữ chạy |
| MASS V3 exhaustive | FFT theo khối chồng lấn | Giữ chạy |
| MASS V4 exhaustive | DCT theo khối | Giữ chạy; cần Signal Processing Toolbox |

MASS là primitive tính distance profile; vòng exhaustive của dự án mới
tìm cặp motif toàn cục. Tên V2/V3/V4 thuộc MASS. STAMP self-join Parfor
vẫn giữ nguồn tham khảo, chưa thêm làm lựa chọn chạy. Sáu bản MOMP
v2/v3/v4/v5/v6/v9 cùng v9_score bổ sung vẫn giữ theo phạm vi đã chốt.

Tám đường dẫn đã loại khỏi `src`, SOURCES.json và SOURCE_CATALOG.json:

- src/MASS/extensions/MASS_weighted.m
- src/MASS/extensions/MASS_absolute.m
- src/STAMP/ab_join/Time_series_Join_Fast_Parfor.m
- src/STAMP/ab_join/Time_series_Join_Fast.m
- src/STAMP/anytime_gui/interactiveMatrixProfile.m
- src/MOMP/github_699300b/momp_v4_AB.m
- src/MOMP/github_699300b/momp_v5_AB.m
- src/MOMP/momp_v9_global.m

Bản sao trước thay đổi và SHA-256 nằm tại
[backup_214747Z](backup_214747Z/manifest.json). Công cụ nhập và làm mới
danh mục dùng [excluded_variants.json](../../../tools/excluded_variants.json)
để tránh đưa lại tám bản này. Danh mục nguồn còn 30 mục; SOURCES còn 978
record; `src` còn 68 file MATLAB. Tài liệu hiện hành đã đồng bộ; khảo sát
cũ và kết quả thí nghiệm cũ giữ lại với ngữ cảnh lịch sử.

## Lỗi MASS và cách sửa

`massSearch.m` trước đây xét NaN/Inf và squared distance âm tại mọi cửa sổ
không hằng trước khi loại self-match, exclusion và cặp đã duyệt. Vì vậy
sai số FFT ở một cặp cần loại cũng làm hỏng toàn bộ lần chạy.

Đã tái hiện trên Stator 32768 mẫu đầu, m=512: tại query 4216,
self-distance bình phương khoảng -0.000559279 vượt ngưỡng -0.000512,
dù khoảng cách tính trực tiếp bằng 0 và cặp này không được xét.

Lớp bao hiện dựng tập ứng viên `eligible` trước, chỉ gồm cửa sổ không hằng
và `j > i + floor(m/2)`. Kiểm tra số học, lấy căn và tìm min đều trên tập
này. Lỗi nghiêm trọng tại ứng viên hợp lệ vẫn bị từ chối; ngưỡng số học và
công thức primitive gốc không đổi. Query không còn cặp cần xét được bỏ qua.

## Trợ giúp và tính nhất quán

Mỗi lựa chọn có nội dung riêng: sáu bước, khác biệt, lịch query, k, Seed,
điều chỉnh tích hợp, phụ thuộc, giới hạn, tác giả và nguồn. Nút `?` có ở
ô chọn bản, mục batch và thẻ kết quả. Các bước sau khi chạy dùng cùng
metadata; trace vẫn là sự kiện đo thật. Không suy ra bản nhanh nhất từ
tên phiên bản hoặc từ một dataset.

Các file chính:

- [massSearch.m](../../../ui/+motifdemo/massSearch.m)
- [algorithmInfo.m](../../../ui/+motifdemo/algorithmInfo.m)
- [algorithmSteps.m](../../../ui/+motifdemo/algorithmSteps.m)
- [STAMP_MASS_VERSIONS.md](../../../ui/STAMP_MASS_VERSIONS.md)
- [testMassCandidateMask.m](../../../ui/tests/testMassCandidateMask.m)

Version bản tích hợp và kết quả là **2.2.0**. Đây là version dự án, không
phải một release mới của tác giả thuật toán. Hai công cụ tạo manifest đã
đồng bộ version; hash và 22 patch có thể đối chiếu lại từ nguồn đang giữ.

## Kiểm chứng đã thực hiện

1. Sáu suite MATLAB: testAlgorithms, testDataAndPublicRuns,
   testImportedDatasets, testMompVersions, testAlgorithmHelp,
   testMassCandidateMask. Kết quả **34 Passed, 0 Failed, 0 Incomplete**,
   tổng thời gian 96.6996 giây; có oracle độc lập, cửa sổ hằng, biên,
   cancellation, MOMP, dữ liệu công khai và nạp mặc định 71 đoạn dữ liệu.
   [Kết quả máy đọc](regression_tests.json).
2. Regression MASS: lỗi nằm trong vùng loại trừ không làm dừng cả ba
   primitive; NaN/Inf/squared distance âm lớn tại ứng viên hợp lệ vẫn gây
   lỗi. Stator đầy đủ: MASS V2 trả **[361, 30815]**, d_z =
   **0.767746828348054**, khớp STOMP trong sai số cho phép 2e-6.
   [Bằng chứng trước sửa](mass_red_tests.json).
3. Worker thật: MIT-BIH record 100, kênh 1, 4096 mẫu đầu, m=180, hai lần
   mỗi lựa chọn. Cả bốn trả **[660, 3280]**, d_z =
   **0.9483537208092343**. Runtime kết quả là median hai lần; trace thuộc
   lần cuối. Đã xác nhận source hash, version manifest, lưu MAT/CSV,
   thẻ kết quả và cửa sổ nguồn có 30 mục.
   [Bằng chứng worker](worker_ui_verification.json),
   [CSV so sánh](stamp_worker_comparison.csv).
4. Đã xem ảnh UI native ở 1460×900 và 1180×780, trợ giúp STAMP, MASS V3
   (các bước và tham số), MASS V4. Bài kiểm tra MATLAB cũng xác nhận nút
   `?` mở đúng ID cho cả bốn lựa chọn. Ảnh MASS V4 được chụp lại sau khi
   grid hoàn tất layout; lần export đầu xảy ra trước layout native
   (textarea từ [100,100,150,60] sang [13,13,888,521]). Đây là thời điểm
   chụp ảnh, không phải sửa logic giao diện.
   [Bằng chứng layout](help_layout_verification.json).
5. SHA-256 của **86 file nguồn/bản tích hợp còn giữ** khớp baseline;
   **29 file backup** khớp manifest. Tám đường dẫn không còn; 903 record
   dữ liệu giữ nguyên metadata, các record còn lại đúng bằng baseline
   trừ tám mục bị loại. 18 bản tích hợp và 22 patch khớp nguồn; SCRIMP
   tiếp tục inactive. Fixture nhập nguồn cô lập bỏ qua đủ tám tên và
   nhập được một nguồn còn giữ. Không chạy importer trên dự án thật.
   [Bằng chứng toàn vẹn](integrity_verification.json),
   [script kiểm tra](verify_integrity.py).
6. Code Analyzer trên bảy file MATLAB thay đổi: không có lỗi cú pháp;
   có năm thông báo kiểu mã không chặn chạy (sort transpose, biến giữ
   onCleanup và annotation cũ). Đã xem toàn bộ diff có ý nghĩa và rà
   tham chiếu tên bị loại trong các đường chạy hiện hành.
   [Kết quả phân tích](static_analysis.json),
   [diff các file có baseline](reviewed_changes.diff).

Lượt smoke đầu có deadline 55 giây bị hết trong lúc MATLAB con khởi động
chậm. Event log ghi STAMP hoàn tất và MASS V2 đang tiến triển; không phát
sinh lỗi thuật toán. Bài kiểm tra dùng lại mức 180 giây của smoke_async
sẵn có và sau đó hoàn tất. Không thay thời gian chờ trong sản phẩm.
[Chẩn đoán](worker_timeout_diagnosis.json).

## Giới hạn và ngoài phạm vi

Các phép chạy trên chứng minh các trường hợp đã kiểm tra; chưa có benchmark
đủ mọi dataset/m/k để xếp hạng hiệu năng. MASS V4 cần toolbox đã nêu.
Không khẳng định các file nguồn tham khảo chưa tích hợp đều chạy độc lập.

Không chỉnh Word/PDF trong thesis_output, nội dung dataset, kết quả lịch
sử hay thuật toán SCRIMP đang đóng băng. Không chạy lại các smoke streaming,
import dữ liệu và force-stop không bị thay đổi trong đợt này. Kiểm tra
toàn vẹn dataset ở đây là so metadata; không băm lại toàn bộ 8 GB dữ liệu.

Thư mục làm việc không có Git; theo phương án đã được người dùng đồng ý,
không khởi tạo Git hay tạo commit. Khôi phục dựa trên backup có hash.

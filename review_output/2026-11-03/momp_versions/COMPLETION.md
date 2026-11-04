# Tích hợp MOMP v2, v3, v4, v5, v6 và trợ giúp từng bản

Hoàn thành ngày **03/11/2026**, sau khi người dùng duyệt phương án bằng “yes”.
Môi trường kiểm tra: MATLAB R2025a trên Windows, Signal Processing Toolbox.

## Kết quả bàn giao

- UI chạy được sáu bản chính **v2, v3, v4, v5, v6, v9**; v9 tiếp tục mặc định.
  Lựa chọn v9_score có sẵn được giữ làm bản bổ sung.
- Năm adapter mới gọi engine chung có các nhánh thực thi riêng: lịch giảm,
  khởi tạo BSF, vùng refinement, cách ghép vùng và KTIP theo từng nguồn.
  Chi tiết tại [MOMP_VERSIONS.md](../../../ui/MOMP_VERSIONS.md).
- Nút **?** có cạnh ô chọn bản, từng lựa chọn batch và thẻ kết quả. Bốn tab
  trình bày các bước, khác biệt/tham số, điều chỉnh/giới hạn, tác giả/nguồn.
  Người dùng có thể mở mã gốc, trang nguồn và bài nghiên cứu từ cửa sổ này.
- Batch chia lựa chọn thành nhiều hàng. Kết quả có tối đa ba cột và cuộn dọc
  để đọc các thẻ còn lại. Đã kiểm tra ở 1460×900 và 1180×780.
- Danh mục nguồn, manifest 2.1.0, các patch đối chiếu và README đã đồng bộ.

## Bằng chứng kiểm chứng

| Kiểm tra | Kết quả | Bằng chứng |
| --- | --- | --- |
| Hồi quy 5 bộ test | 28 Passed, 0 Failed, 0 Incomplete | [regression_tests.json](regression_tests.json) |
| Vét cạn độc lập | Cả sáu bản khớp trên các input được thử; có kiểm tra cắt tỉa, biên, cửa sổ hằng, offset lớn, seed và hủy | testMompVersions trong kết quả hồi quy |
| Dữ liệu chuẩn bị sẵn | Nạp thành công 71 đoạn mặc định | testImportedDatasets trong kết quả hồi quy |
| So sánh dữ liệu công khai | Sáu bản thống nhất cặp và khoảng cách trên 3 đoạn, tổng 18 lượt | [public_comparison.json](public_comparison.json) |
| Luồng thực thi thực | UI → MATLAB con → event → MAT → thẻ kết quả: 6 job × 2 lần lặp đạt; median, trace và hash nguồn hợp lệ | [worker_ui_verification.json](worker_ui_verification.json) |
| Callback trợ giúp | Ô chọn bản, batch và thẻ kết quả mở đúng nội dung; đóng app dọn đúng cửa sổ | testAlgorithmHelp trong kết quả hồi quy |
| Code Analyzer | Đã phân tích 17 file MATLAB; không phát hiện lỗi cú pháp, còn 7 thông báo style/performance | [static_analysis.json](static_analysis.json) |
| Đối chiếu nguồn/manifest | 24 file MOMP gốc và 11 file tích hợp cũ nguyên hash; đủ 18 file tích hợp, 22 patch đúng nội dung | [integrity_review.json](integrity_review.json) |

Các thông báo Code Analyzer gồm một gợi ý logical indexing ở helper KTIP v2
giữ theo nguồn; bốn thông báo trong phần code cũ không đổi; hai chỉ thị
suppress không còn cần thiết trong test. Không chỉnh công thức helper hoặc
refactor code cũ chỉ để xóa các thông báo này.

Ba phép đối chiếu công khai đều dùng **4096 mẫu đầu, kênh 1, Seed=21**:

| Dữ liệu | m | Cặp chỉ số bắt đầu, đánh số từ 1 | d_z, làm tròn |
| --- | --- | --- | --- |
| EOG eog_sample | 400 | [1617, 2562] | 9.70733514167 |
| Penguin penguin_sample | 800 | [2199, 3226] | 22.0907155577 |
| MIT-BIH record 100 | 180 | [660, 3280] | 0.948353720809 |

Mỗi hàng có cùng kết quả ở cả sáu bản; ngưỡng so sánh khoảng cách là 1e-5.
Các bộ hồi quy hiện có cũng đối chiếu v9 với STAMP và STOMP trên các đoạn này.
Thời gian trong JSON là số đo kiểm tra tích hợp, không phải benchmark để
kết luận phiên bản nhanh nhất.

Ảnh native đã xem trực tiếp:

- [Màn hình 1460×900](momp-six-versions-1460.png).
- [Màn hình 1180×780](momp-six-versions-1180.png) và [cuộn tới cuối](momp-six-versions-1180-bottom.png).
- Trợ giúp v6: [các bước](momp-v6-help-steps.png), [khác biệt](momp-v6-help-differences.png),
  [điều chỉnh/giới hạn](momp-v6-help-integration.png), [tác giả/nguồn](momp-v6-help-source.png).

Script tái kiểm tra worker và xuất ảnh: [verify_worker_and_ui.m](verify_worker_and_ui.m).
Script tạo một phiên kết quả mới trong results và đóng các cửa sổ do chính
nó tạo khi kết thúc; không ghi đè các kết quả lịch sử.

## Giới hạn và phạm vi

Các adapter thực thi bản tích hợp của dự án. Những điều chỉnh về exclusion,
biên, refinement trên cửa sổ gốc, ánh xạ chỉ số và lịch giảm được ghi rõ trong
MOMP_VERSIONS.md; không coi runtime này là tái lập nguyên trạng runtime bài báo.
v6 trên UI dùng memory_efficient=0; chưa có lựa chọn riêng cho chế độ 1.
Các test xác nhận những trường hợp đã thử, không thay cho chứng minh hình thức
về tính tối ưu trên mọi đầu vào. Chưa đo đầy đủ để xếp hạng hiệu năng các bản.

Không chỉnh báo cáo Word/PDF, dữ liệu, mã gốc src hay kết quả thí nghiệm cũ.
MASS vẫn thuộc STAMP; không sửa lỗi MASS ngoài phạm vi đã duyệt. SCRIMP tiếp
tục bị vô hiệu hóa; không thêm AB/global vào lựa chọn thực thi.

Bản sao lưu trước chỉnh sửa: [backup_124418Z](backup_124418Z/), kèm manifest
SHA-256. Dự án không có kho Git; theo phương án đã duyệt, không khởi tạo Git
và không tạo commit. Đã xem diff với bản sao lưu và kiểm tra hash/patch thay
cho quy trình review bằng Git.

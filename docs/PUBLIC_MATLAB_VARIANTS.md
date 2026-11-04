# Danh mục MATLAB hiện hành

Cập nhật **04/11/2026** sau khi tinh gọn phạm vi theo yêu cầu người dùng.
SOURCE_CATALOG.json còn **30 mục**, gồm nguồn tích hợp, bản tham khảo và
helper có ghi rõ trạng thái. Danh mục thực thi khác danh mục file nguồn.

| Nhóm | Lựa chọn chạy | Tham khảo còn giữ |
| --- | --- | --- |
| MOMP | v2, v3, v4, v5, v6, v9 mặc định; v9_score bổ sung | momp đời đầu, helper và script theo nguồn |
| STAMP | Self-join tuần tự, mặc định của nhóm | Self-join Parfor; chưa tích hợp pool |
| MASS, thuộc STAMP | V2 FFT, V3 FFT theo khối, V4 DCT theo khối; đều có vòng exhaustive | findNN lịch sử trong UCR |
| STOMP | Adapter mSTAMP một chiều | mstamp_par chưa bật chạy |
| SCRIMP/SCRIMP++ | Không bật chạy | Nguồn đóng băng và kết quả lịch sử |

Tám bản được người dùng yêu cầu bỏ đã rời src và danh mục. Chính sách trong
[excluded_variants.json](../tools/excluded_variants.json) ngăn công cụ nhập
lại các bản này. Mã gốc còn giữ, dữ liệu và kết quả lịch sử không bị sửa.
Bản sao trước thay đổi ở review_output/2026-11-04/stamp_cleanup.

- [MOMP: nguồn, khác biệt và điều chỉnh](../ui/MOMP_VERSIONS.md).
- [STAMP/MASS: nguồn, khác biệt, tham số và số học](../ui/STAMP_MASS_VERSIONS.md).
- [Nguồn và hợp đồng tích hợp](../ui/INTEGRATIONS.md).
- [Lịch sử nhập nguồn và dữ liệu](RESEARCH_IMPORT.md).

Khảo sát chi tiết ngày 10/09/2026 đã được lưu nguyên bản trong bản sao
[PUBLIC_MATLAB_VARIANTS.md](../review_output/2026-11-04/stamp_cleanup/backup_214747Z/docs/PUBLIC_MATLAB_VARIANTS.md).
Những mô tả có/chưa có ở khảo sát đó phản ánh thời điểm khảo sát.

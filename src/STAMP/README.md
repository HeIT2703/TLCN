# STAMP — bộ nguồn self-join

Phạm vi hiện hành ngày **04/11/2026**: giữ hai file MATLAB gốc của
Chin-Chia Michael Yeh, header ngày 26/01/2016, từ [Matrix Profile I](https://sites.google.com/site/icdmstamp).

- [Time_series_Self_Join_Fast.m](Time_series_Self_Join_Fast.m): bản tuần tự,
  có adapter đang chạy trên UI, là mặc định của nhóm STAMP.
- [Time_series_Self_Join_Fast_Parfor.m](Time_series_Self_Join_Fast_Parfor.m):
  cùng bài toán self-join, chia query cho nhiều worker và hợp nhất profile.
  Giữ để tham khảo; chưa bật quản lý pool hoặc benchmark UI.

Hai file còn lại giữ nguyên nội dung tác giả. Nguồn gốc, tác giả bài báo,
URL tải và hash nằm trong [SOURCES.json](../../SOURCES.json).
Bản nguồn dùng exclusion round(m/4); adapter thống nhất floor(m/2), bỏ
cửa sổ hằng và thêm checkpoint. Không đặt tên giả STAMP v1/v2/v3.

MASS V2/V3/V4 tiếp tục thuộc nhóm STAMP trên UI, có vòng exhaustive của
ứng dụng để tìm cặp motif toàn cục. Mã primitive nằm ở [src/MASS](../MASS).
Xem [giải thích các bản đang chạy](../../ui/STAMP_MASS_VERSIONS.md).
Các bản ngoài phạm vi đã được loại khỏi src và danh mục theo yêu cầu;
bản sao phục hồi nằm trong review_output ngày 04/11/2026.

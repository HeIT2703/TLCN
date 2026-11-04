# STAMP — các bản MATLAB public gốc

Nguồn: [Matrix Profile I](https://sites.google.com/site/icdmstamp).
Ngày tải: 10/09/2026. Có đủ **5 file MATLAB** từ liên kết trang tác giả.
Header credit **Chin-Chia Michael Yeh, 26/01/2016**; danh sách tác giả bài
Matrix Profile I được giữ trong từng file và [REFERENCES.bib](../../docs/REFERENCES.bib).

- [Time_series_Self_Join_Fast.m](https://www.dropbox.com/s/r4oeg58xdxuzjb7/Time_series_Self_Join_Fast.m?dl=1).
- [Time_series_Self_Join_Fast_Parfor.m](https://www.dropbox.com/s/vq4zb8lnoucbmpv/Time_series_Self_Join_Fast_Parfor.m?dl=1).
- `ab_join/` — [Time_series_Join_Fast.m](https://www.dropbox.com/s/qnphc5vrrqlj91o/Time_series_Join_Fast.m?dl=1) và [Time_series_Join_Fast_Parfor.m](https://www.dropbox.com/s/z0g6747z8ekh15v/Time_series_Join_Fast_Parfor.m?dl=1).
- `anytime_gui/` — [interactiveMatrixProfile.m](https://www.dropbox.com/s/9fqk5x24jxx5nru/interactiveMatrixProfile.m?dl=1).

Bản thường trả về `[MatrixProfile, MPindex]` từ `(A, SubsequenceLength)`.
Bản Parfor có thêm tham số `workerNum`.
Mã gốc đặt exclusion zone bằng `round(SubsequenceLength/4)`;
quy tắc này cần được xét khi thiết kế benchmark với các thuật toán khác.

Nội dung file, chú thích tác giả và tên hàm được giữ nguyên.
Bản self-join có bản tích hợp UI đã được kiểm tra; Parfor và ba file mới
được lưu để nghiên cứu, chưa tích hợp thực thi. Đây là các kiểu triển khai,
không đặt lại thành các release `STAMP_v1/v2/v3`.

MASS là distance-profile primitive của STAMP. UI xếp baseline exhaustive
MASS V2/V3/V4 vào nhóm STAMP. Nguồn MASS tiếp tục ở [src/MASS](../MASS)
để giữ đường dẫn đã có; không cần sao chép hay di chuyển file vào đây.

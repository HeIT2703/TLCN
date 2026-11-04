# SCRIMP++ — mã MATLAB interactive gốc

Nguồn: [UCR Matrix Profile](https://www.cs.ucr.edu/~eamonn/MatrixProfile.html).
File: [interactiveMatrixProfileVer3_website.m](https://www.cs.ucr.edu/~eamonn/interactiveMatrixProfileVer3_website.m).
Ngày tải: 10/09/2026. Nội dung file được giữ nguyên.

Phần đầu file xác nhận đây là prototype SCRIMP++ do Yan Zhu cập nhật
tháng 02/2018, dựa trên công cụ của Chin-Chia Michael Yeh và Eamonn Keogh.

- `anytimeMode = 3` chọn SCRIMP++ trong mã gốc.
- Mã gốc đặt `excZoneLen = round(subLen)`.
- Công cụ có GUI; chú thích tác giả nói thời gian trong bài báo được đo bằng
  bản không GUI.
- File được tác giả phát hành dưới tên `interactiveMatrixProfileVer3_website.m`
  nhưng khai báo hàm bên trong là `interactiveMatrixProfileVer3`.
  Tên file và khai báo được giữ nguyên như nguồn public.

Dữ liệu mẫu đi kèm nằm ở
[dataset/Penguin/MP_first_test_penguin_sample.mat](../../dataset/Penguin/MP_first_test_penguin_sample.mat).
File [dataset/EOG/eog_sample.mat](../../dataset/EOG/eog_sample.mat)
được lấy từ gói bài thực hành UCR.

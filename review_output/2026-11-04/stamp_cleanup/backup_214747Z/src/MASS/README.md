# MASS — các phiên bản gốc của UNM

Ngày tải: 10/09/2026. Máy chủ trực tiếp của
[Abdullah Mueen / UNM](https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html)
không kết nối được trong phiên tải. Các file dưới đây được lấy từ bản lưu
của **chính URL gốc UNM** trên Internet Archive và giữ nguyên nội dung.

| File | Khai báo hàm trong nguồn | Bản lưu đã dùng |
| --- | --- | --- |
| `MASS_V2.m` | `MASS_V2(x, y)` | [13/08/2017 14:24:19 UTC](https://web.archive.org/web/20170813142419id_/http://www.cs.unm.edu:80/~mueen/MASS_V2.m) |
| `MASS_V3.m` | `MASS_V3(x, y, k)` | [13/08/2017 14:32:20 UTC](https://web.archive.org/web/20170813143220id_/http://www.cs.unm.edu:80/~mueen/MASS_V3.m) |
| `MASS_V4.m` | `MASS_V4(T, Q, k)` | [18/04/2024 16:36:56 UTC](https://web.archive.org/web/20240418163656id_/https://www.cs.unm.edu/~mueen/MASS_V4.m) |
| `extensions/MASS_weighted.m` | Distance profile có trọng số | [18/04/2024 17:11:41 UTC](https://web.archive.org/web/20240418171141id_/https://www.cs.unm.edu/~mueen/MASS_weighted.m) |
| `extensions/MASS_absolute.m` | Distance profile không z-normalize | [18/04/2024 17:26:20 UTC](https://web.archive.org/web/20240418172620id_/https://www.cs.unm.edu/~mueen/MASS_absolute.m) |

Credit giữ theo header từng bản:

- V2, V3, absolute: **Abdullah Mueen, Yan Zhu, Michael Yeh, Kaveh Kamgar,
  Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh**.
- V4 DCT: **Sheng Zhong, Abdullah Mueen**.
- Weighted: **Abdullah Mueen, Krishnamurthy Viswanathan, Chetan Kumar Gupta,
  Eamonn Keogh**.

MASS đời đầu `findNN.m` đã nằm trong
`src/UCR_HundredQuestions/Have we ever seen a pattern that looks just like this/`.
Đã đối chiếu với khối source trong trang `findNN.html` của UNM sau khi khôi
phục ký tự `--` do MATLAB publish thay thế và chuẩn hóa khoảng trắng; không
tải thêm bản sao. Đây là đối chiếu nội dung source, không phải byte-identical.

[Bản lưu trang giới thiệu của tác giả ngày 28/02/2024](https://web.archive.org/web/20240228200438id_/https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html)
mô tả V3 là phiên bản chia khối và V4 sử dụng DCT. Nội dung hai file đã tải
phù hợp với mô tả đó. Đây là các bản lưu lịch sử; chưa đối chiếu được với
nội dung hiện tại của máy chủ UNM đang không truy cập được.

## Phụ thuộc và phân biệt phiên bản

- **MASS_V4 gọi `zNorm(Q)` nhưng không định nghĩa `zNorm` trong file.**
  Không có định nghĩa hàm này trong bộ nguồn đã thu thập; trang tác giả được
  lưu cũng không cung cấp liên kết helper. URL bản lưu ứng viên
  `https://www.cs.unm.edu/~mueen/zNorm.m` không có file tại thời điểm kiểm tra.
  Cần giải quyết phụ thuộc này trước khi chạy V4 độc lập. Mã gốc được giữ nguyên.
- V4 sử dụng `dct(..., 'Type', ...)`; cần kiểm tra hỗ trợ của môi trường
  MATLAB khi tích hợp.
- `k` là tham số kích thước khối trong V3/V4; xem các chú thích đầu file gốc
  để biết điều kiện của từng phiên bản.
- Gói `src/UCR_HundredQuestions/` cũng chứa file tên `MASS_V4.m`, nhưng
  đó là bản FFT có hai tham số. Giữ riêng bản bài thực hành để bảo toàn gói
  gốc và tránh nhầm với bản DCT trong thư mục này.

MASS tính distance profile cho một query; UI có lớp exhaustive self-join
cho V2/V3/V4, đặt trong **nhóm STAMP**. Phụ thuộc/tích hợp V4 được xử lý bên
ngoài `src/`, xem [INTEGRATIONS.md](../../ui/INTEGRATIONS.md).
Weighted/absolute mới được tải để nghiên cứu, chưa bật làm phiên bản benchmark
vì chúng thay đổi khoảng cách so với hợp đồng z-normalized đang dùng.

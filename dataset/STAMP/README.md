# Dataset STAMP (`dataset/STAMP/`)

Thư mục chứa **4 bộ dữ liệu mẫu kinh điển** (tổng dung lượng ~**1,45 MiB**) gắn với các bài thực hành Matrix Profile I / STAMP và *100 Time Series Data Mining Questions* của nhóm UCR.

## Danh sách dữ liệu

| Thư mục / File | Đặc điểm | Nguồn |
| --- | --- | --- |
| `EOG/eog_sample.mat` ★ | Chuỗi điện nhãn đồ mẫu (`eog_sample`, 360.000 mẫu) | [UCR 100 Questions](https://www.cs.ucr.edu/~eamonn/HundredQuestions.zip) |
| `Penguin/MP_first_test_penguin_sample.mat` ★ | Chuỗi hành vi lặn của chim cánh cụt (`penguin_sample`, 109.839 mẫu) | [UCR Matrix Profile](https://www.cs.ucr.edu/~eamonn/MP_first_test_penguin_sample.mat) |
| `InsectEPG/insectVolts.mat` ★ | Tín hiệu điện thế ăn của côn trùng (`insectvolts`) | [UCR 100 Questions](https://www.cs.ucr.edu/~eamonn/HundredQuestions.zip) |
| `NYC_Taxi/taxi_3_months.txt` | Lượng hành khách taxi NYC trong 3 tháng (dạng văn bản số) | [UCR 100 Questions](https://www.cs.ucr.edu/~eamonn/HundredQuestions.zip) |

## Mục đích sử dụng và lưu ý

- **Mục đích sử dụng:** Chạy demo đối chứng nhanh giữa STAMP, STOMP, MOMP và Brute Force trong MOMP Lab (`testDataAndPublicRuns.m`); đánh giá các bộ đánh dấu ★ (`EOG`, `PENGUIN`, `INSECT`) ở thực nghiệm **TN7** ($n = 2^{16}$, $m = 512$).
- **Lưu ý:** Khi nạp file `.mat` bằng `motifdemo.loadDataset` hoặc UI, chọn đúng tên biến đã đăng ký trong [SOURCES.json](../../SOURCES.json) (`eog_sample`, `penguin_sample`, `insectvolts`).

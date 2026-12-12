# Dataset Dùng chung & Đa lĩnh vực (`dataset/other/`)

Thư mục chứa các bộ dữ liệu công khai đa lĩnh vực (năng lượng, hoạt động thể chất, bộ bài tập UCR tổng hợp) dùng chung cho nhiều thuật toán (`MOMP`, `STAMP`, `STOMP`, `Brute Force`) và các phép kiểm chứng liên quan tới `MASS`.

## Danh sách dữ liệu

| Thư mục | Nội dung | Quy mô bản `.mat` / dữ liệu | Giấy phép & Nguồn |
| --- | --- | --- | --- |
| `Electricity_Load_Diagrams/` ★ | Công suất tiêu thụ điện 370 khách hàng, 15 phút/mẫu (`matlab/electricity_load.mat`) | 140.256 mẫu × 370 kênh (~227 MiB `.mat`) | CC BY 4.0 · [UCI #321](https://archive.ics.uci.edu/dataset/321/electricityloaddiagrams20112014) · DOI `10.24432/C58C86` |
| `Household_Power/` | Tiêu thụ điện hộ gia đình, 1 phút/mẫu (`matlab/household_power.mat`) | 2.075.259 mẫu × 7 kênh (~34,6 MiB `.mat`) | CC BY 4.0 · [UCI #235](https://archive.ics.uci.edu/dataset/235/individual+household+electric+power+consumption) · DOI `10.24432/C58K54` |
| `PAMAP2/` | Giám sát hoạt động thể chất (9 phiên Protocol + 5 Optional, 52 kênh cảm biến IMU 100 Hz) | 28 file `.mat` (~1,11 GiB) | CC BY 4.0 · [UCI #231](https://archive.ics.uci.edu/dataset/231/pamap2+physical+activity+monitoring) · DOI `10.24432/C5NW2H` |
| `UCR_HundredQuestions/` | 15 file dữ liệu kèm bộ bài tập *100 Time Series Data Mining Questions* | ~14,5 MiB (`.mat`, `.txt`, `.mp3`) | [UCR HundredQuestions](https://www.cs.ucr.edu/~eamonn/HundredQuestions.zip) |

## Lưu ý sử dụng

- **Dữ liệu khuyết (`NaN`) và đoạn hằng:** `Household_Power` giữ nguyên dấu `?` thành `NaN`; `PAMAP2` giữ nguyên `NaN` và các hàng chuyển hoạt động; `Electricity_Load_Diagrams` mặc định chọn cột `182` (`MT_182`), cột `1` giữ nguyên đoạn toàn số 0 ở đầu chuỗi. Khi đoạn được chọn chứa `NaN`/`Inf`, giao diện và `motifdemo.validateInput` từ chối tính thay vì tự ý nội suy.
- **Dữ liệu thô.** Các tệp gốc `LD2011_2014.txt`, `household_power_consumption.txt` và các tệp `.dat` của `PAMAP2` có tại các nguồn UCI ở trên. Bản `.mat` dùng trong MATLAB tải qua Git LFS.

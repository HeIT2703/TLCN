# Thư mục Dataset

Thư mục `dataset/` được tổ chức thành **5 thư mục chính** theo thuật toán, kịch bản thực nghiệm và mục đích sử dụng thực tế trong project:

| Thư mục | Nội dung chính | Tổng dung lượng | Ghi chú lưu trữ |
| --- | --- | --- | --- |
| [MOMP/](MOMP/README.md) | 26 bộ benchmark MOMP và bộ `human/` (22 chuỗi `.mat` + `HumanY.txt`) | ~3,56 GiB | Git LFS |
| [STAMP/](STAMP/README.md) | 4 bộ mẫu UCR kinh điển (`EOG`, `Penguin`, `InsectEPG`, `NYC_Taxi`) | ~1,45 MiB | Git LFS (`.mat`/`.txt`) |
| [STOM/](STOM/README.md) | 2 bộ ECG dài / đa kênh PhysioNet (`MIT_BIH_Arrhythmia`, `MIT_BIH_Long_Term_ECG`) cho STOMP và streaming | ~165 MiB (`.mat`) / +310 MiB (`raw/`) | Bản `.mat` trên Git LFS; `raw/` giữ local |
| [BF/](BF/README.md) | 5 bộ dữ liệu tổng hợp kích thước nhỏ kiểm chứng Brute Force thuần và chạy thử nhanh | ~0,29 MiB | Git LFS |
| [other/](other/README.md) | 3 bộ công khai đa lĩnh vực (`Electricity_Load_Diagrams`, `Household_Power`, `PAMAP2`) và `UCR_HundredQuestions` (15 file) | ~1,35 GiB (`.mat` + UCR) / +2,39 GiB (`raw/`) | Bản `.mat` & UCR trên Git LFS; `raw/` giữ local |

## Quản lý dữ liệu lớn với Git LFS

- **Git LFS.** Tổng dung lượng của 144 tệp là **5,07 GiB**. Xem [hướng dẫn clone và tải chọn lọc](../README.md#tải-mã-nguồn-và-dữ-liệu-git-lfs) để chạy demo với bộ mẫu nhỏ hoặc tải toàn bộ dữ liệu để chạy kiểm thử.
- **Dữ liệu thô.** MIT-BIH Arrhythmia, MIT-BIH Long-Term ECG, Electricity Load, Household Power và PAMAP2 có bản nguồn trong các thư mục `raw/` giữ cục bộ. Các bản `.mat` đã chuẩn bị sẵn cho MATLAB nằm trong Git LFS. Thông tin nguồn và checksum được ghi trong [SOURCES.json](../SOURCES.json).

## Vai trò của MASS và chuẩn dữ liệu chung

- **MASS** (`MASS V1`–`V4`) là chương trình con tính *distance profile* cho một truy vấn trên chuỗi thời gian (không phải thuật toán tìm cặp motif tự hoàn chỉnh độc lập), do đó không cần thư mục dataset riêng. Trong project, MASS được tích hợp bên trong vòng lặp STAMP và được đo độ chính xác số học trên các bộ dùng chung (`RW`, `EOG50`, `MITDB100`).
- **Quy ước lưu trữ bản `.mat` chuyển định dạng (`matlab/`):** Lưu định dạng MATLAB v7.3 (HDF5) với biến tín hiệu `T` (`mẫu × kênh`), giữ nguyên giá trị số gốc (ECG ở dạng `ADC counts`, giữ nguyên `NaN` và không nội suy/làm mượt). Nguồn gốc, checksum SHA-256 và giấy phép chi tiết xem trong [SOURCES.json](../SOURCES.json).

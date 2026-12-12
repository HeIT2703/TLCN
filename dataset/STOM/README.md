# Dataset STOM (`dataset/STOM/`)

Thư mục `STOM` lưu **2 bộ dữ liệu ECG dài và đa kênh từ PhysioNet** phục vụ đánh giá thuật toán **STOMP** (bản tích hợp một chiều từ `mSTAMP`), so sánh hiệu năng với MOMP/STAMP trên tín hiệu gần tuần hoàn và kiểm thử chế độ streaming / cửa sổ trượt.

## Danh sách dữ liệu

| Bộ dữ liệu | Nội dung bản `.mat` | Tần số & quy mô | Giấy phép & Nguồn |
| --- | --- | --- | --- |
| `MIT_BIH_Arrhythmia/` ★ | 48 bản ghi (`matlab/record_*.mat`), 650.000 mẫu × 2 kênh/bản ghi | 360 Hz | ODC-By v1.0 · [PhysioNet mitdb](https://physionet.org/content/mitdb/1.0.0/) · DOI `10.13026/C2F305` |
| `MIT_BIH_Long_Term_ECG/` ★ | 7 bản ghi (`matlab/record_*.mat`), 6,42M–11,00M mẫu/bản ghi, 2–3 kênh | 128 Hz | ODC-By v1.0 · [PhysioNet ltdb](https://physionet.org/content/ltdb/1.0.0/) · DOI `10.13026/C2KS3F` |

## Định dạng và mục đích sử dụng

- **Định dạng.** Bản `.mat` v7.3 trong `matlab/` chứa ma trận tín hiệu `T` (hàng là mẫu, cột là kênh, giữ nguyên giá trị `ADC counts` từ giải mã WFDB, không làm mượt hay thay đổi giá trị gốc). Bản gốc WFDB (`.dat`, `.hea`, `.atr`) có tại các nguồn PhysioNet ở trên.
- **Mục đích sử dụng:**
  - Đại diện **MITDB100** (`record_100.mat`, kênh 1 MLII) và **LTDB14046** (`record_14046.mat`, kênh 1 ECG1) trong **TN7**, **exp0** (kiểm tra sai số số học MASS), **TN8** (streaming `exp10` và cửa sổ trượt `exp13_window` toàn bộ 650.000 mẫu của bản ghi 100), và kiểm thử tích hợp UI (`testImportedDatasets.m`, `smoke_imports.m`).
- **Lưu ý:** Hai bộ dữ liệu ECG có tính chu kỳ nhịp tim chặt nên có rất nhiều đoạn con tương tự nhau; đây là trường hợp kiểm chứng quan trọng cho tính chất cắt tỉa của MOMP so với STOMP và độ ổn định khi cửa sổ trượt chạy qua hàng trăm nghìn mẫu.

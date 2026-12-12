# Dataset MOMP (`dataset/MOMP/`)

Thư mục chứa **49 file** (tổng dung lượng ~**3,56 GiB**) thuộc bộ benchmark chính thức của bài báo MOMP (*Matrix Profile XXXI: Motif-Only Matrix Profile*, Shahcheraghi và cộng sự, ICKG 2024).

## Danh sách dữ liệu

- **26 bộ đơn chuỗi (`.mat`):**
  - Sinh lý & y sinh: `Challenge2009Respiration500HZ` ★, `Challenge2009TestSetA_101a`, `CinC_Challenge` ★, `EOG_one_hour_400_Hz`, `EOG_one_hour_50_Hz` ★ *(ví dụ xuyên suốt của Chương 4–5)*, `FingerFlexionECoG`, `MGHSleepElectromyography`, `sc4002e0`, `st7132j0`.
  - Công nghiệp, năng lượng & cảm biến: `HAR_Ambient_Sensor_Data`, `Lab_FD_061014`, `Lab_K_060314`, `SpainishEnergyDataset`, `SpainishEnergyDataset5sec`, `SynchrophasorEventsLarge`, `WindTurbine` ★, `house`, `recorddata`, `solarwind`, `stator_winding` ★, `swtAttack38`, `swtAttack7`, `water`.
  - Sinh học & động lực: `Bird12-Week3_2018_1_10`, `BlackLeggedKittiwake`, `lorenzAttractorsLONG`.
- **Bộ `human/` (23 file, ~2,64 GiB):** Gồm `1.mat`–`22.mat` theo từng đối tượng và file nhãn `HumanY.txt` (`HumanY.txt` chỉ là nhãn, không phải chuỗi đầu vào tìm motif).

## Nguồn gốc, định dạng và mục đích sử dụng

- **Nguồn phân phối:** [MOMP Official Benchmark Datasets (Google Drive)](https://drive.google.com/drive/folders/1aKjBtu88tuLpv4xaiYEfFm3ZUtfEYmh5). Tác giả gốc của từng chuỗi đơn lẻ không được ghi riêng trong kho phân phối MOMP; danh mục [SOURCES.json](../SOURCES.json) phân biệt rõ người phân phối với tác giả gốc.
- **Định dạng:** File `.mat` chứa biến vector số thực (tên biến trùng tên thư mục, ví dụ `EOG_one_hour_50_Hz`).
- **Mục đích sử dụng:**
  - Dùng trong **TN1** (`exp14_grid`), **TN2e/TN3e** (`exp_eog50`), **TN7** (`exp7_real` trên `CINC`, `EOG50`, `WIND`, `STATOR`, `RESP`), minh họa Chương 4 (`ex_canonical`, `illus_momp_trace`, `capture_ui`) và mở rộng kích thước lớn $n = 2^{17}\text{–}2^{19}$ (`exp7_real_scale`).
- **Lưu ý:** Tên thư mục giữ nguyên chính tả của bộ dữ liệu gốc (ví dụ `SpainishEnergyDataset`). Tần số lấy mẫu của `EOG_one_hour_50_Hz` là 50 Hz theo tên tệp và mục V của bài báo MOMP (không ghi trường `sampling_hz` trong `SOURCES.json`).

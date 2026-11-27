# Dữ liệu public

Ngày tải: 10/09/2026. Giữ **68 file dữ liệu của đợt đầu** và bổ sung **5 bộ
public đầy đủ**. File gốc giữ nguyên byte; 71 bản MAT chuyển định dạng được
đặt riêng để MATLAB đọc từng kênh/đoạn mà không nạp toàn bộ file lớn.

## Năm bộ mới: nguồn và tác giả

| Thư mục | Nội dung đã tải và chuyển sang MAT | Tác giả dataset | Nguồn / DOI |
| --- | --- | --- | --- |
| [MIT_BIH_Arrhythmia](MIT_BIH_Arrhythmia) | 48 record; 650.000 mẫu × 2 kênh/record; 360 Hz | George Moody, Roger Mark | [PhysioNet](https://physionet.org/content/mitdb/1.0.0/) · [10.13026/C2F305](https://doi.org/10.13026/C2F305) |
| [MIT_BIH_Long_Term_ECG](MIT_BIH_Long_Term_ECG) | 7 record; 6.420.480–10.997.760 mẫu/record theo header; 2–3 kênh; 128 Hz | George Moody | [PhysioNet](https://physionet.org/content/ltdb/1.0.0/) · [10.13026/C2KS3F](https://doi.org/10.13026/C2KS3F) |
| [Electricity_Load_Diagrams](Electricity_Load_Diagrams) | 140.256 mẫu × 370 khách hàng; 15 phút/mẫu | Artur Trindade | [UCI](https://archive.ics.uci.edu/dataset/321/electricityloaddiagrams20112014) · [10.24432/C58C86](https://doi.org/10.24432/C58C86) |
| [Household_Power](Household_Power) | 2.075.259 mẫu × 7 kênh; 1 phút/mẫu | Georges Hebrail, Alice Berard | [UCI](https://archive.ics.uci.edu/dataset/235/individual+household+electric+power+consumption) · [10.24432/C58K54](https://doi.org/10.24432/C58K54) |
| [PAMAP2](PAMAP2) | 9 session Protocol + 5 Optional; 52 cột cảm biến/session; IMU 100 Hz | Attila Reiss; bài giới thiệu: Attila Reiss, Didier Stricker | [UCI](https://archive.ics.uci.edu/dataset/231/pamap2+physical+activity+monitoring) · [10.24432/C5NW2H](https://doi.org/10.24432/C5NW2H) |

Hai bộ PhysioNet dùng **Open Data Commons Attribution License v1.0**; ba
bộ UCI dùng **CC BY 4.0**, theo metadata publisher lúc tải. Citation đã thêm
vào [REFERENCES.bib](../docs/REFERENCES.bib). Annotation, README và giấy phép
trong archive vẫn nằm trong `raw/`; số file raw không phải số record.

```text
dataset/<collection>/
  raw/           Nội dung gốc, gồm cả header/annotation/tài liệu đi kèm
  matlab/        Từng record/session .mat v7.3 + .json nguồn tương ứng
  import.json    URL archive, CRC, hash file gốc, tác giả và license
  prepared.json  Kênh, đơn vị, sampling, hash MAT và lựa chọn gợi ý
```

Tổng phần mới: **764 file raw** (2.901.521.511 byte) và **71 file MAT**
(1.609.040.086 byte). Archive được cache ngoài workspace tại
`%LOCALAPPDATA%/MompLab/downloads/`.

## Cách chọn trong UI và ý nghĩa dữ liệu

- Mặc định mở app là Synthetic; record 100 của MIT-BIH đứng đầu nhóm public.
  Tiếp theo là EOG/Penguin/Taxi/Insect, benchmark MOMP, các record ECG còn lại,
  điện năng và PAMAP2. Trong cùng mức ưu tiên, tên được sắp alphabet.
- Biến `T` chứa **một hàng cho mỗi mẫu, một cột cho mỗi kênh**. Chọn `Cột`
  trong UI; tooltip liệt kê tên/đơn vị. Timestamp và nhãn hoạt động được lưu
  riêng, không xuất hiện trong lựa chọn biến tín hiệu. Các session không nối nhau.
- ECG được giải mã WFDB thành **ADC counts**, giữ nguyên giá trị số nguyên;
  không gán đơn vị mV khi header không có gain hợp lệ (LTDB). Header gốc còn
  gain/baseline để nghiên cứu calibration. Z-normalize mỗi motif bất biến
  với đổi đơn vị affine có hệ số dương.
- Electricity giữ zero-prefix và giá trị DST do UCI cung cấp; decimal comma
  được đọc đúng. Mặc định cột **182 / MT_182**, có biến thiên ngay đầu chuỗi.
  Cột MT_001 vẫn chọn được và giữ nguyên đoạn zero đầu file.
- Household: `?` thành **NaN**. PAMAP2: giữ NaN, timestamp, activity_id và
  các hàng chuyển hoạt động. Không nội suy/xóa hàng/làm mượt. Orientation
  của PAMAP2 được publisher ghi là không hợp lệ; tên đơn vị đánh dấu điều này.
  Nhịp tim khoảng 9 Hz trên bảng IMU 100 Hz, không xem là kênh 100 Hz đầy đủ.
- PAMAP2 mặc định kênh `chest_acc16g_x`. `Đầu` hiển thị vị trí gợi ý của
  đoạn hữu hạn đầu tiên dài 4096 mẫu, có thể lớn hơn 1. File vẫn giữ đủ mẫu;
  người dùng có thể đổi vị trí. Nếu đoạn chọn chứa NaN/Inf, UI báo số mẫu
  thiếu và runner từ chối tính, không âm thầm làm sạch.
- `n=4096` là độ dài **đoạn chạy demo**, không phải tải thiếu dữ liệu.
  `n=0` đọc từ `Đầu` đến cuối record; thao tác này có thể dùng nhiều RAM.
  `m` luôn do người dùng nhập, không bị tự đổi khi chọn dataset.

| Dataset | Gợi ý m để khảo sát |
| --- | --- |
| MIT-BIH Arrhythmia | 180, 360, 720, 1800 |
| Long-Term ECG | 128, 256, 512, 1024, 2048 |
| Electricity | 24, 48, 96, 192, 672 |
| Household | 60, 180, 360, 1440, 2880, 10080 |
| PAMAP2 IMU | 100, 200, 300, 500, 1000 |

Các m trên dựa theo thời lượng/sampling để thí nghiệm, không phải nhãn motif
tối ưu từ publisher. Cần chọn n đủ dài và cùng input khi so các thuật toán.

## Bộ đã có từ đợt đầu

| Thư mục | Nội dung | Nguồn |
| --- | --- | --- |
| [MOMP](MOMP) | 49 file: 26 file benchmark riêng và bộ `human` gồm 23 file; tổng cộng 27 thư mục bộ dữ liệu | [MOMP official benchmarks](https://drive.google.com/drive/folders/1aKjBtu88tuLpv4xaiYEfFm3ZUtfEYmh5) |
| [EOG](EOG) | `eog_sample.mat` | UCR HundredQuestions |
| [Penguin](Penguin) | `MP_first_test_penguin_sample.mat` | [File mẫu UCR](https://www.cs.ucr.edu/~eamonn/MP_first_test_penguin_sample.mat) |
| [NYC_Taxi](NYC_Taxi) | `taxi_3_months.txt` | UCR HundredQuestions |
| [InsectEPG](InsectEPG) | `insectVolts.mat` — giữ đúng chữ hoa/thường của file gốc | UCR HundredQuestions |
| [UCR_HundredQuestions](UCR_HundredQuestions) | 15 file còn lại, chia theo bài thực hành; gồm dữ liệu số, MAT và một mẫu âm thanh | [ZIP của UCR](https://www.cs.ucr.edu/~eamonn/HundredQuestions.zip) |

Thư mục MOMP giữ nguyên tên bộ dữ liệu của tác giả, kể cả các tên như
`SpainishEnergyDataset`. Mỗi file benchmark ở cấp gốc được đặt trong thư mục
cùng tên, ví dụ `MOMP/solarwind/solarwind.mat`. Bộ `human` giữ chung 22 file
MAT theo đối tượng và file `HumanY.txt` trong `MOMP/human/`.

Dữ liệu MOMP có tổng kích thước **3.822.541.505 byte**. File `.DS_Store`
của macOS được loại khỏi danh sách vì không chứa dữ liệu thí nghiệm.

UI đặt tên hiển thị dễ đọc (ví dụ `Spanish` thay lỗi chính tả `Spainish`),
giữ nguyên tên file gốc và URL trong provenance. `HumanY.txt` là nhãn,
không được đưa vào danh sách chuỗi để tìm motif. Tác giả gốc của từng chuỗi
cũ chưa được xác minh riêng; manifest phân biệt người tuyển chọn/phân phối
benchmark với người tạo dữ liệu, không gán toàn bộ cho nhóm MOMP/UCR.

Kích thước, SHA-256, URL gốc và vị trí gốc trong ZIP được ghi cho từng file
trong [SOURCES.json](../SOURCES.json). Mã MATLAB đi kèm các bài thực hành nằm
trong `src/`; tài liệu PDF và PowerPoint nằm trong `docs/`.

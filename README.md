# MOMP Lab · Tìm cặp Motif giống nhau nhất trên MATLAB

Đề tài Tiểu luận Chuyên ngành nghiên cứu, triển khai, kiểm chứng và thực nghiệm so sánh năm thuật toán / phương pháp tìm cặp motif Top-1 trên chuỗi thời gian:

- **MOMP** (Motif-Only Matrix Profile — bản chính `v9`, kèm `v2`–`v6`, `v9_score` và tùy chọn tăng tốc GPU `MOMP v9 · GPU`).
- **STAMP** (Self-Join `fastfindNN` với **MASS V1**, cùng các biến thể thay bộ tính distance profile bằng **MASS V2 / V3 / V4** trong `stamp_mass_ui.m`).
- **STOMP** (rút từ `mSTAMP` về một chiều với truy hồi tích vô hướng).
- **MASS** (V1–V4: kiểm tra độc lập từng distance profile – mục 4.3.1 của báo cáo – và làm chương trình con cho STAMP).
- **Brute Force (BF)** (bản nhân ma trận khối BLAS-3 `brute_force_ui.m` làm chuẩn đối chiếu chính xác kèm kiểm tra đồng hạng).

Thực nghiệm của Chương 4–5 chạy **mã gốc của các tác giả** qua lớp bọc chung
[`ui/integrations/ORIGINAL/run_original.m`](ui/integrations/ORIGINAL/run_original.m) với 8 thuật toán:

- Brute Force hai vòng lặp (`bf_pure_2loop.m`, đáp án theo định nghĩa);
- STAMP với MASS V1, V2, V3, V4;
- STOMP (mSTAMP một chiều);
- MPX;
- MOMP v9.

Các chỗ sửa tối thiểu (FIX 1–6) và tối ưu theo môi trường chạy (OPT 1–2) so với mã gốc được ghi ở
[`ui/integrations/ORIGINAL/README.md`](ui/integrations/ORIGINAL/README.md), kèm `manifest.json` (SHA-256) và
`patches/`. Các bản tích hợp nêu ở trên (MOMP v2–v6, GPU, Brute Force nhân ma trận khối) dùng trong giao diện MOMP Lab.

Báo cáo nằm trong `final_report/` (bản viết lại Chương 4–5 ngày 13/12/2026: chín thực nghiệm, mỗi thực nghiệm dùng cả
lưới cấu hình và năm chuỗi thật dài). Ngoài lưới chính (lưới m = 4.096, n = 2^18, EOG50 ở n = 2^17 và chuỗi thật dài)
chỉ MPX và MOMP được đo ở mọi ô; trong các bảng, "–" là chưa đo, "k.a.d." là không áp dụng (STAMP · MASS V3 khi
m ≥ 4.096). Thực nghiệm 7 có thêm một thí nghiệm có kiểm soát mức nhiễu (random walk có cấy motif, n = 2^16, m = 512).
Thực nghiệm 8 có thêm mục 5.9.2 (bổ sung ngày 14/12/2026): MPX và MOMP ở n = 2^21 trên hai chuỗi được chuẩn bị để MOMP
cắt tỉa thuận lợi; số liệu của mục này không tính vào các số tổng hợp.

- [`final_report/TIEU_LUAN_CHUYEN_NGANH_CH4_CH5.docx`](final_report/TIEU_LUAN_CHUYEN_NGANH_CH4_CH5.docx)
- [`final_report/TIEU_LUAN_CHUYEN_NGANH_CH4_CH5.pdf`](final_report/TIEU_LUAN_CHUYEN_NGANH_CH4_CH5.pdf)

---

## Yêu cầu môi trường

- **MATLAB R2025a** trên Windows (hoặc phiên bản MATLAB tương đương kèm **Signal Processing Toolbox** cho hàm `dct` của MASS V4).
- **Git** và **[Git LFS](https://git-lfs.com/)** để tải các tệp dữ liệu lớn (`.mat`, `.dat`, `.txt`, `.rec`, `.mp3`).
- *(Tùy chọn cho nhánh GPU)* Python 3.11 với `cupy` trong `.venv-gpu/` cho `MOMP v9 · GPU` / `MPX · GPU` (dùng số thực `float64`; tự động chuyển về CPU khi chạy demo thường nếu không có GPU).

---

## Tải mã nguồn và dữ liệu (Git LFS)

Các tệp mô tả, danh mục và báo cáo đi cùng bản clone. Dữ liệu Synthetic có sẵn trong ứng dụng. Khi cần dữ liệu thực, Git LFS tải các bản đã chuẩn bị cho MATLAB trong `dataset/` (144 tệp, khoảng **5,07 GiB**). Dữ liệu thô `dataset/**/raw/` được giữ cục bộ.

```powershell
git lfs install
$env:GIT_LFS_SKIP_SMUDGE = '1'
git clone "https://github.com/HeIT2703/TLCN.git" momp-lab
Remove-Item Env:GIT_LFS_SKIP_SMUDGE
Set-Location momp-lab
```

Lệnh dưới đây tải mẫu EOG, Penguin, MIT-BIH 100 và các tập Brute Force tổng hợp để chạy thử với dữ liệu thực (khoảng 1,87 MiB).

```powershell
git lfs pull --include="dataset/BF/*,dataset/STAMP/EOG/eog_sample.mat,dataset/STAMP/Penguin/MP_first_test_penguin_sample.mat,dataset/STOM/MIT_BIH_Arrhythmia/matlab/record_100.mat"
```

Để tải toàn bộ dữ liệu cho bộ kiểm thử, chạy `git lfs pull`. Dùng `git lfs fsck` để kiểm tra các đối tượng LFS sau khi tải toàn bộ.

---

## Tổ chức thư mục

| Đường dẫn | Nội dung |
| --- | --- |
| [`run_motif_demo.m`](run_motif_demo.m), [`ui/`](ui/) | Điểm vào giao diện MOMP Lab, điều phối `runAlgorithm`, lớp tích hợp (`ui/integrations/`), streaming gia tăng `IncrementalMotif` và bộ kiểm thử `ui/tests/` |
| [`src/`](src/) | Mã nghiên cứu gốc của các tác giả (giữ nguyên từng byte theo `SOURCES.json`) |
| [`dataset/`](dataset/) | Dữ liệu tổ chức thành 5 thư mục theo thuật toán/mục đích: `MOMP/`, `STAMP/`, `STOM/`, `BF/`, `other/` (chi tiết tại [`dataset/README.md`](dataset/README.md)) |
| [`final_report/`](final_report/) | Báo cáo (`TIEU_LUAN_CHUYEN_NGANH_CH4_CH5.docx` và `.pdf`) |
| [`SOURCES.json`](SOURCES.json), [`SOURCE_CATALOG.json`](SOURCE_CATALOG.json) | Nguồn gốc, giấy phép và SHA-256 của mã tác giả và dữ liệu |

### Những gì không có trong repository

Các thư mục sau được giữ cục bộ (xem `.gitignore`), không đưa lên GitHub:

| Đường dẫn | Lý do |
| --- | --- |
| `bao-cao/` | Mã dựng báo cáo, script thực nghiệm, số đo thô (CSV) và ghi chú làm việc. Kết quả cuối nằm trong `final_report/` |
| `docs/`, `tools/` | Tài liệu tham khảo và công cụ cá nhân |
| `review_output/` | Bản lưu tạm các lần kiểm tra và đối chiếu |
| `/results/`, `ui/tests/last_results.mat` | File do MOMP Lab và bộ kiểm thử sinh ra khi chạy |
| `/.venv-gpu/`, `/.codegraph/` | Môi trường Python cục bộ cho GPU và cache công cụ |
| `dataset/**/raw/` | Dữ liệu thô tải về từ nguồn ngoài; `dataset/` chỉ giữ bản đã chuẩn bị cho MATLAB |

### Cấu trúc 5 thư mục trong `dataset/`

- `dataset/MOMP/` — 26 bộ benchmark thực tế đi kèm bài báo MOMP và bộ `human/`; báo cáo dùng `CinC_Challenge` (CINC),
  `EOG_one_hour_50_Hz` (EOG50), `EOG_one_hour_400_Hz` (EOG400) và `BlackLeggedKittiwake` (KITTIWAKE). Danh sách đầy đủ ở
  [`dataset/MOMP/README.md`](dataset/MOMP/README.md).
- `dataset/STAMP/` — dữ liệu gắn với các bài thực nghiệm / nghiên cứu Matrix Profile I & UCR (`EOG`, `Penguin`, `InsectEPG`, `NYC_Taxi`).
- `dataset/STOM/` — các bộ nhịp tim kinh điển dài nhiều giờ dùng minh họa/đánh giá truy hồi và streaming (`MIT_BIH_Arrhythmia`, `MIT_BIH_Long_Term_ECG`).
- `dataset/BF/` — các chuỗi tổng hợp sinh tất định phục vụ kiểm thử và đối chiếu trực tiếp với Brute Force (`rw_n4096_s1.mat`, `rw_n8192_s1.mat`, `plant_n8192_m256_s1.mat`, `noise_n8192_s1.mat`, `sine_n8192_p300_s1.mat`).
- `dataset/other/` — các bộ dữ liệu công khai bổ sung (`Electricity_Load_Diagrams`, `Household_Power`, `PAMAP2`, `UCR_HundredQuestions`).

---

## Cách chạy nhanh

### 1. Chạy giao diện minh họa MOMP Lab

Mở MATLAB tại thư mục gốc repository và chạy:

```matlab
app = run_motif_demo;
```

- **Chạy đơn:** Chọn dữ liệu (có sẵn `Synthetic` ngay khi mới clone, và nhóm ưu tiên ★ từ [`ui/+motifdemo/featuredDatasets.m`](ui/+motifdemo/featuredDatasets.m)), thiết lập `m`, chạy đơn từng thuật toán và xem biểu đồ + popup *Chi tiết*.
- **Batch thuật toán / Batch phiên bản:** Luôn chạy Brute Force đầu tiên làm mốc đối chiếu chính xác và tính speedup.
- **Streaming:** Hỗ trợ chế độ *Gia tăng chính xác* ($O(n)$ mỗi mẫu hoặc cửa sổ trượt $O(W)$ giới hạn bộ nhớ) và chế độ *Tính lại bằng worker*. Chi tiết xem [`ui/README.md`](ui/README.md).

### 2. Chạy kiểm thử tự động trong MATLAB

Tải toàn bộ dữ liệu bằng `git lfs pull`, rồi chạy bộ kiểm thử từ thư mục gốc. Một số ca nạp dữ liệu benchmark và cần Signal Processing Toolbox.

```matlab
addpath(pwd, fullfile(pwd, 'ui'));
results = runtests('ui/tests');
assertSuccess(results);
```

Hoặc từ PowerShell với MATLAB R2025a:

```powershell
matlab -batch "addpath(pwd, fullfile(pwd, 'ui')); results = runtests('ui/tests'); assertSuccess(results);"
```

---

## Nguồn thuật toán và sửa đổi tích hợp

Chi tiết nguồn gốc, SHA-256 và các chỉnh sửa tích hợp so với mã tác giả được ghi đầy đủ trong [`SOURCES.json`](SOURCES.json), [`SOURCE_CATALOG.json`](SOURCE_CATALOG.json), [`ui/integrations/ORIGINAL/README.md`](ui/integrations/ORIGINAL/README.md) (mã gốc dùng cho thực nghiệm), [`ui/INTEGRATIONS.md`](ui/INTEGRATIONS.md), [`ui/MOMP_VERSIONS.md`](ui/MOMP_VERSIONS.md), [`ui/STAMP_MASS_VERSIONS.md`](ui/STAMP_MASS_VERSIONS.md) và [`ui/STOMP.md`](ui/STOMP.md).

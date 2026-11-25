# Brute Force trong chế độ Batch, ảnh giao diện, kiểm lại cửa sổ trượt (25/11/2026)

Tiếp theo `review_output/2026-11-24/brute_force/NOTES.md`.

## Lỗi Batch với Brute Force

- Triệu chứng: bước `capture_ui_v4` của đợt đo bổ sung báo FAILED (06:01, `results_v3/steps_done.csv`).
  Worker Batch dừng khi chạy Brute Force.
- Nguyên nhân: `batchWorker.m` tra mã băm SHA-256 của file nguồn trong `SOURCES.json`, nhưng
  `ui/integrations/BRUTEFORCE/brute_force_ui.m` (mã do nhóm viết) không có trong manifest, nên `files{index}`
  rỗng và lời gọi lỗi.
- Sửa (không đụng `SOURCES.json`): thêm `ui/+motifdemo/sourceSHA256.m`. Hàm lấy mã băm từ manifest nếu file có
  trong đó; nếu không, tự tính SHA-256 của file (java.security.MessageDigest). `batchWorker.m` và
  `realtimeWorker.m` gọi hàm này thay cho đoạn tra manifest cũ.
- Kiểm thử mới `testBruteForce/testBatchWorkerCompletesBruteForce`: chạy `motifdemo.batchWorker` với
  `{'brute_force','stamp'}` trên RW 1.200 điểm, m = 64; kiểm tra cả hai job hoàn thành, cùng cặp, mã băm đúng
  dạng 64 ký tự hex, mã băm của Brute Force bằng giá trị hàm mới tính, của STAMP bằng giá trị trong `SOURCES.json`.

## Sửa hiển thị giao diện

- `ui/+motifdemo/familyName.m`: hiện "Brute Force" thay cho tên họ thô "BRUTEFORCE" (bảng kết quả, thẻ tổng
  quan, tiêu đề cửa sổ chi tiết, trang thông tin thuật toán).
- `MotifDemoApp.m`: nhãn Batch ngắn lại ("Các phiên bản sẽ chạy", "Các phiên bản + Brute Force",
  "Các thuật toán sẽ chạy"); giải thích chuyển vào tooltip. `buildMainUI.m`: cột tên thuật toán rộng hơn (205 px).

## Kiểm thử (MATLAB R2025a, `matlab -batch`)

| Script | Kết quả |
|---|---|
| `run_suites.m` (bản sao runner 24/11, thêm `addpath(root)`) | 70/70 đạt; smoke 2/2 đạt (`suites.log`, `suite_results.csv`, `smoke_results.csv`) |

- Lần chạy đầu báo "Undefined function run_motif_demo" do runner thiếu `addpath(root)`; sửa runner và chạy lại,
  không phải lỗi mã.
- Không ghi `ui/tests/last_results.mat`, không chạy `smoke_ui.m`.

## Ảnh giao diện (figures_v3/ui_*.png)

- Bộ điều phối bỏ qua `capture_ui_v4` ("đã xong trước đó") nên ảnh được chụp lại bằng cách gọi `run_step_v3`
  trực tiếp; log `results_v3/logs/step_capture_ui_v4b.log`, số liệu `results_v3/ui_capture.csv`.

## Cửa sổ trượt: đối chiếu với Brute Force

- `experiments/exp13_window.m` dùng `motifdemo.runAlgorithm(seg, m, "brute_force")` làm đáp án khi W < 10⁶.
- Các mốc đã ghi trước đó (`exp13_window_check.csv`) được kiểm lại sau đợt đo bằng
  `experiments/exp13_window_bfcheck.m`: chạy Brute Force trên đúng đoạn [window_first, window_last] của MITDB100.
  Kết quả `results_v3/exp13_window_check_bf.csv`: 4/4 MATCH (W = 10⁴: 0,96 s mỗi mốc; W = 10⁵: 88,6 s và 86,6 s).

## Brute Force n = 2^18: đo lại

- Trong `bf_ref_v4.csv` (một lần đo), thời gian Brute Force RW m = 1.024 tăng 8,5 lần từ 2^17 lên 2^18
  (252,2 s → 2.143,0 s), trong khi bậc O(n²) dự đoán khoảng 4 lần.
- `experiments/bf_recheck_n18.m` chạy lại đúng cấu hình đó (khởi động trước, một phiên MATLAB riêng, không có
  việc nặng khác), ghi `results_v3/bf_ref_v4_recheck.csv`; log `results_v3/logs/step_bf_recheck_n18.log`.
- Kết quả (06:23–06:42): 1.135,9 s, cùng cặp (8007, 74646), d = 5,234111423 như lần đầu. Lần đo đầu chậm
  gần gấp đôi, chưa rõ nguyên nhân (không đại diện). Với số đo lại, thời gian tăng 4,50 lần (2^17 → 2^18) và 4,50 lần
  (2^18 → 2^19), gần bậc n². `bf_ref_v4.csv` giữ nguyên (sổ ghi thô).
- Theo yêu cầu của Huy (báo cáo không kể lần đo lỗi): `summarize_v4.py` lấy thời gian Brute Force của cấu hình
  này từ `bf_ref_v4_recheck.csv` (kiểm tra cùng cặp motif); Bảng 20, Bảng 47, Hình 77 dùng 1.135,9 s và không
  nhắc lần đo đầu. Câu kể phiên TN8 đầu chậm (mục 5.1.5, 5.9) cũng đã bỏ; báo cáo chỉ ghi TN8 đo trong phiên
  riêng và khớp TN7. Số của lần đầu vẫn lưu ở `bf_ref_v4.csv` và `review_output/2026-11-24/exp10_rerun/`.

## Hình vẽ lại (figures_v3, MATLAB R2025a)

- `ch4_mass_error_time`, `ch4_momp_versions`, `ch5_star_thumbs` (make_figures_v2) và `ch5_time_n_gpu`,
  `ch5_real_v3`, `ch5_window_trace` (make_figures_v3); log `results_v3/logs/figs_v4*.log`.
- Sửa nhãn: "MASS_V2/V3/V4" → "MASS V2/V3/V4"; "Vét cạn GPU (đường chéo)" → "Quét đường chéo GPU";
  "đáp án vét cạn" → "đáp án Brute Force"; chú giải Hình 86 không còn bị cắt; Hình 77 thêm điểm đo lại.

## Báo cáo

- `build_report.py` + `check_report.py`: ĐẠT (Hình 53–88, Bảng 7–60, Đoạn mã 1–21). PDF xuất bằng Word: 239 trang.
- Bảng 44 (bảng tổng hợp lưới chung) thêm cột "Khớp Top-1" (số thuật toán khớp Brute Force / số được đo).
- Khoảng MOMP so với MPX trong 5.10–5.11 chỉ tính n ≥ 2^16 (0,68× – 6,42×); điểm 0,65× của lưới ở
  n = 2^15 được ghi riêng là tương đối. Số cấu hình STOMP ở 5.10.1 đếm không trùng (38, khớp Bảng 43).

## Khác

- Một số file bị đổi kiểu xuống dòng (CRLF/LF) khi sửa bằng script; đã đưa về đúng kiểu của HEAD.
- Đã dừng MATLABWindow.exe mồ côi sau mỗi lần chạy giao diện.

# Thay Baseline MASS v1 bằng Brute Force theo định nghĩa (24/11/2026)

Theo kế hoạch Huy duyệt ("Duyệt theo khuyến nghị"):

- Giao diện: họ thuật toán `BASELINE` ("Vét cạn · MASS v1", CPU và GPU) được thay bằng `BRUTEFORCE`
  ("Brute Force · Theo định nghĩa", `ui/integrations/BRUTEFORCE/brute_force_ui.m`). Batch luôn chạy Brute Force
  đầu tiên; cột "Khớp Brute Force", "× Brute Force".
- Đã xóa: `ui/integrations/BASELINE/baseline_mass_v1.m`, phần MASS v1 GPU trong `ui/integrations/GPU/motif_gpu.py`
  (`mass_v1_nn` và lời gọi khởi động), `ui/+motifdemo/massSearch.m`, `ui/tests/testBaselineGpu.m`.
  Bản cũ còn trong git (commit 5763322).
- STAMP với MASS V2/V3/V4: vòng lặp STAMP thật (`ui/integrations/STAMP/stamp_mass_ui.m`: randperm, vùng loại
  trừ floor(m/2), cập nhật hai chiều), chỉ thay chương trình con MASS. Trước đây là `massSearch` (duyệt tuần tự,
  chỉ giữ cặp tốt nhất).

## Kiểm thử (MATLAB R2025a, `matlab -batch`)

| Lần | Script | Kết quả |
|---|---|---|
| 1 | `run_suites.m` (smoke_realtime, smoke_smoothing + 10 bộ test, có `testBruteForce` thay `testBaselineGpu`) | 69/69 đạt; 2/2 smoke đạt (`suites.log`, `suite_results.csv`) |
| 2 | `run_recheck.m` (testMassCandidateMask, testBruteForce) sau khi gộp kiểm tra số học của `stamp_mass_ui` vào một lượt | 10/10 đạt (`recheck.log`, `recheck_results.csv`) |

Ghi chú:
- Lần 1 có một thông báo lỗi callback nội bộ của App Designer (`contains` trong `isInDirtyProperties`, nhãn
  `InnerPosition`) in ra trong `testIncrementalMotif/testUIIncrementalStreaming`; bài test vẫn đạt. Lỗi nằm
  trong mã MATLAB của khung giao diện, không trong mã của nhóm, và không xuất hiện ở lần chạy 23/11.
- Hồi quy STATOR (n = 2^15, m = 512, STAMP với MASS V2): cùng cặp [361 30815], d = 0.767746828348054
  như trước; thời gian 108,8 s ở lần 1 (chạy giữa bộ test giao diện) và 32,6 s ở lần 2.
- Không ghi `ui/tests/last_results.mat`, không chạy `smoke_ui.m`. Đã dừng MATLABWindow.exe mồ côi sau khi chạy.

## Đợt đo bổ sung (results_v3)

`python run_v3.py --resdir results_v3 --steps exp0_mass_grid,bf_ref_v4,exp14_grid,capture_ui_v4 --budget-h 15 --max-timeout 14400`
(lần khởi động đầu lỗi cú pháp ở `run_v3.py` – `MAX_TIMEOUT` dùng trước khai báo `global` – chưa đo gì; đã sửa
và chạy lại lúc 17:47).

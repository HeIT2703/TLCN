# Cổng smoke trước thực nghiệm results_v3 (23/11/2026)

- Lần 2 (`suites.log`, `suite_results.csv`, `smoke_results.csv`): 69/69 kiểm thử UI đạt, 0 lỗi, 0 chưa hoàn tất;
  smoke_realtime và smoke_smoothing (luồng worker) đạt.
  Gồm testBaselineGpu (Baseline khớp vét cạn, cặp đồng hạng, bản GPU khớp CPU 100%, MPX GPU khớp mpx_v2,
  quay về CPU khi tắt GPU, Batch chạy Baseline đầu tiên) và testIncrementalMotif (5 kiểm thử cửa sổ trượt:
  khớp đáp án, bộ nhớ phẳng, dòng dài có xu hướng, W lớn hơn dòng, chặn tham số sai).
- Lần 1 (`suites_run1.log`, `suite_results_run1.csv`): 64/69, 5 lỗi do kỳ vọng cũ của test UI khi Batch có thêm
  Baseline; đã cập nhật kỳ vọng.
- Sau lần 2: thêm nhãn "→ CPU (dự phòng)/(chuỗi ngắn)" cho bản GPU chạy trên CPU (resultRows.m) và một kiểm
  tra trong testGpuFallsBackToCpu; chạy lại testBaselineGpu + testMainView: 16/16 đạt.

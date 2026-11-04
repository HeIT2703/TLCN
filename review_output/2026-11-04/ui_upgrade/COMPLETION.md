# Nâng cấp trình bày MOMP Lab — 04/11/2026

Triển khai theo [PLAN.md](../ui_upgrade_plan/PLAN.md), dùng các mặc định D1–D5:

- **D1:** ★ toàn bộ 55 record MIT-BIH và 9 file đơn.
- **D2:** giữ nguyên thứ tự danh sách dataset.
- **D3:** B màu xanh đậm nét đứt.
- **D4:** cho duyệt dữ liệu trước khi chạy ở chế độ offline.
- **D5:** không đổi schema CSV.

> **Khoảng trống còn lại về "thời gian":** trong 11 nhóm dataset ★, chỉ MIT-BIH Arrhythmia, MIT-BIH Long-Term ECG và Electricity Load Diagrams có `sampling_hz` trong `SOURCES.json`. Tám bộ sau chỉ hiện chỉ số mẫu, chưa có giây: EOG sample, Penguin, CinC Challenge, EOG one hour 50 Hz, WindTurbine, stator winding, Insect EPG, Challenge2009 Respiration 500 Hz. Ứng dụng cố ý không đoán fs từ tên file. Muốn hiện giây, cần xác minh tần số từ nguồn/bài báo rồi thêm vào `SOURCES.json`; file này là hồ sơ provenance nên cần người dùng duyệt riêng.

Bài toán, các thuật toán và cơ chế thực thi không đổi. Không sửa thuật toán, worker, `runAlgorithm`, adapter, dataset, catalog JSON, `thesis_output/` hay `docs/images/`.

## Trạng thái Git

- Kho Git được khởi tạo theo yêu cầu của người dùng.
  - `main` @ `a71c6d0` là trạng thái gốc trước nâng cấp.
  - Thay đổi nằm trên nhánh `ui-upgrade`.
- `.gitignore` bỏ qua `dataset/` (khoảng 7,8 GB, SHA-256 đã có trong `SOURCES.json`), `results/` và `.codegraph/`.
- `core.autocrlf=false` để byte file khớp hash nguồn.
- `git diff main` không có thay đổi nào trong `src/`, `ui/integrations/`, `SOURCES.json`, `SOURCE_CATALOG.json`, `thesis_output/`, `docs/`, các file worker, `runAlgorithm.m` và `WorkerProcess.m`.

## Đã làm

| Mục | Nội dung | File |
|---|---|---|
| B1 | Cửa sổ Nguồn & tác giả: một cửa sổ được dùng lại, Visible theo app, đóng cùng app. | `MotifDemoApp.m`, `sourceBrowser.m` |
| B2 | Lịch sử đo trong popup chỉ nối các mốc có cặp hợp lệ, nên đường không còn đứt thành chấm. | `MotifDetailApp.m` |
| P1 | Chuỗi thời gian: xem chi tiết các ý ngay dưới bảng. | `MotifDemoApp.m`, `buildMainUI.m` |
| P2 | Chạy đơn: thẻ có ba ô A gốc, B gốc và Chồng A/B. A đỏ nét liền, B xanh đậm nét đứt; cặp màu đã kiểm tra CVD (protan ΔE 17,9; bình thường ΔE 32,7). | `MotifDemoApp.m`, `plotRaw.m`, `plotPair.m`, `palette.m` |
| P3 | Vị trí và thời gian: xem chi tiết các ý ngay dưới bảng. | `resultRows.m`, `sampleTime.m`, `MotifDemoApp.m` |
| P4 | Dataset ★ in đậm: 9 file và 48 + 7 record MIT-BIH. Chỉ đổi hiển thị; `ItemsData`, nhãn và thứ tự giữ nguyên. | `featuredDatasets.m`, `buildMainUI.m` |
| P5 | Lấp chỗ trống và nút "?": xem chi tiết các ý ngay dưới bảng. | `conceptHelp.m`, `buildMainUI.m`, `MotifDemoApp.m` |
| P6 | Popup có thời gian trên tiêu đề ô A và B khi có fs. | `MotifDetailApp.m` |

**P1 — Chuỗi thời gian**

- Dải tô A/B, kèm nhãn vị trí và thời gian.
- Mũi tên "B 2801 →" khi motif nằm ngoài khung.
- Tự canh khung theo motif khi hiện kết quả.
- Nút **Xem A+B**.
- Bản đồ toàn chuỗi; bấm vào để nhảy tới vị trí.
- Duyệt dữ liệu ngay sau khi Nạp (offline).
- Trục X ghi fs.
- Bố cục cao hơn: RowSpacing 8, tỉ lệ vùng biểu đồ 1,2x.

**P3 — Vị trí và thời gian**

- Dòng vị trí trên thẻ có t = (i − 1)/fs, tính từ đầu file.
- Bảng **Vị trí & thời gian**, chuyển qua lại với chế độ xem thẻ.
- Tóm tắt batch, ví dụ "3/3 exact · cùng cặp…".
- Dòng thông tin dữ liệu ghi fs và độ dài đoạn.
- fs chỉ lấy từ `samplingHz` trong manifest.

**P5 — Lấp chỗ trống và nút "?"**

- Đầu trang có câu nêu bài toán.
- Bảy nút "?" giải thích khái niệm: bài toán, m, dữ liệu, biểu đồ, so sánh, bảng, streaming.
- Trước khi chạy, vùng thẻ hiện kế hoạch job tuần tự.
- Thẻ đang chờ có chữ thay cho trục trống.
- Thẻ đang được theo dõi có viền đậm.
- Batch thuật toán khóa nút "?" của Bản mã chính.

Tài liệu: `ui/README.md` (mục Cách demo và mục "Nút ? để giải trình").

Kiểm thử:
- Thêm mới `ui/tests/testMainView.m` (10 ca) và đăng ký trong `run_checks.m`.
- `smoke_ui.m`: chỉ sửa assertion "slider khi xem trước" cho khớp hợp đồng mới, **không chạy** vì script ghi vào `docs/images`.

## Kiểm chứng (MATLAB R2025a)

- **Kiểm thử đơn vị:** 8 suite trong `run_checks.m` đạt **51/51** (41 ca cũ + 10 ca mới). Báo cáo nằm trong `tests_*.json` và `all_suites.log`. Lệnh chạy là `runtests` trực tiếp, không ghi đè `ui/tests/last_results.mat`.
- **Code Analyzer:** còn 3 ghi chú, đều đã có trong mã gốc (`static_analysis.txt`).
- **Worker thật** (`verify_worker_runs.m`, `worker_verification.json`):

  | Kịch bản | Kết quả |
  |---|---|
  | W1 – Chạy đơn MOMP v9, MIT-BIH record 100, m=180, n=4096 | Cặp **[660, 3280]**, d_z **0,9483537208092343**, khớp audit trước. Bảng: A 660–839 · 1,831 s, B 3280–3459 · 9,108 s. CSV giữ đúng 10 cột cũ. |
  | W2 – Batch 3 nhóm | "3/3 exact · cùng cặp A 660 · B 3280". |
  | W3 – 7 bản MOMP (Synthetic) | 7/7 exact, cùng d_z 0,1819464; ở 1180×780 vùng biểu đồ cao 109,6 px. |
  | W4 – Streaming STOMP, 48 mẫu, m=4 | Exact trên 48 mẫu; biểu đồ và bản đồ không vượt dữ liệu đã nhận. |
  | W5 – Dừng mềm / buộc dừng | Trạng thái `cancelled`/`not_completed`, exact = false; timer và process được dọn; thanh trượt mở lại. |

- **Streaming lặp lại** (`verify_stream_ordering.m`): 3 lượt, 142 lần quan sát, 0 lần biểu đồ hay bản đồ vượt số mẫu đã nhận.
  - Hai lần W4 thất bại ("overview ahead") đều do race trong kịch bản kiểm tra, không phải do UI.
  - Lần thứ hai ghi được số liệu cụ thể: số mẫu đọc được là 5, nhưng khi đọc `UserData` thì đường vẽ có 6 chỉ số, và `ReceivedCount` lúc báo lỗi cũng đã là 6.
  - Tức là một callback đã nhận thêm mẫu trong khoảng giữa hai lần đọc, vì kịch bản đọc số mẫu trước rồi mới đọc giá trị đồ thị.
  - Theo mã, chỉ số được vẽ luôn ≤ số mẫu tại thời điểm vẽ, và số mẫu chỉ tăng.
  - Kịch bản đã đổi sang chụp giá trị đồ thị trước rồi mới đọc số mẫu. Chạy lại W1–W5 đều đạt (W4: 44 lần quan sát).
- **Smoke script có sẵn** (`run_smokes.m`, `smoke_results.json`, `smokes.log`): đạt 6/6.
  - `smoke_ui`: có assertion slider đã sửa.
  - `smoke_async`: chạy đơn, 3 nhóm, 4 bản STAMP và hủy.
  - `smoke_force_stop`.
  - `smoke_realtime`: oracle prefix 97/97; cách ly dữ liệu tương lai.
  - `smoke_smoothing`: line được tái sử dụng; median khung overview 0,045 s.
  - `smoke_imports`: ảnh ghi vào `smoke_images/`.
  - `smoke_ui` ghi đè 3 ảnh trong `docs/images`; cả 3 đã được khôi phục bằng `git restore docs/images`, `git status` sạch.
  - Batch phiên bản STOMP một hàng ở 1180×780: nhãn "Chạy tuần tự" không bị cắt (`screens/14-stomp-one-row-batch-1180.png`).
- **Chiều cao vùng vẽ chính** (`layout_measurements.json`, ảnh trong `screens/`):

  | Kích thước · chế độ | Trước | Sau |
  |---|---:|---:|
  | 1180×780 · Batch phiên bản | 87,6 px | **109,6 px** |
  | 1460×900 · Batch phiên bản | 144,8 px | **172,2 px** |
  | 1460×900 · Chạy đơn | 186,8 px | **215,9 px** |

  Bản đồ toàn chuỗi cao 26 px. Ở 1180×780, vùng thẻ Batch thuật toán còn khoảng 183 px; biểu đồ trong thẻ nhỏ nhưng vẫn cuộn và đọc được.

## Giới hạn, chưa làm

- Khi trình bày ở 1180×780 với batch, biểu đồ trong mỗi thẻ chỉ cao khoảng 35 px. Nên phóng to cửa sổ (≥ 1460×900); muốn xem A/B lớn thì dùng Chi tiết hoặc bảng.
- Chưa kiểm tra DPI khác hoặc kích thước ngoài 1460×900 và 1180×780.
- Ảnh chụp bằng `exportapp` của cửa sổ ẩn, đã đợi bố cục ổn định. `uialert` không chụp được.
- Thời gian chỉ hiện với bộ có `samplingHz`. Các bộ MOMP benchmark, kể cả "EOG one hour 50 Hz" và "Challenge2009 Respiration 500 Hz", chỉ hiện chỉ số. Bổ sung fs cho các bộ này cần xác minh nguồn và sửa `SOURCES.json`, nên để đợt riêng.
- `MotifDemoApp.m` tăng từ 1062 lên khoảng 1507 dòng; phần bảng, thời gian, giải thích và vẽ đoạn thô đã tách ra helper. Có thể tách tiếp phần minimap nếu cần.
- Runtime trên thẻ và bảng là số đo của từng lượt trên máy này, không phải benchmark.

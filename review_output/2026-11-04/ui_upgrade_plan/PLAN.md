# MOMP Lab — Audit UI và phương án nâng cấp (chờ duyệt)

Ngày: 04/11/2026. Đối chiếu `review_output/2026-11-04/ui_handoff/UI_HANDOFF_FOR_CLAUDE_CODE.md` với mã hiện tại trong `ui/`.
Lần này **chưa sửa file nào của ứng dụng**. Chỉ chạy một probe MATLAB R2025a ở chế độ ẩn. Probe không ghi vào dự án; bằng chứng được chép vào `evidence/` cạnh tài liệu này.

## 1. Kết luận nhanh

- Tài liệu handoff khớp với mã hiện tại: bố cục, catalog 3 nhóm/12 lựa chọn, ba chế độ chạy, streaming, dừng, CSV.
- Ba lỗi của đợt audit trước **đã được sửa trong mã hiện tại**, không báo lại:
  - UI-01: nhãn 4 helper MOMP trong `SOURCE_CATALOG.json` nay ghi "Có bản tích hợp…".
  - UI-02: `smoke_imports.m` nay so với số dòng catalog.
  - UI-03: `clearResults` nay đặt trạng thái "Chưa chạy…".
- **2 bug mới có bằng chứng**: B1 (vòng đời cửa sổ Nguồn & tác giả) và B2 (đường lịch sử trong popup bị đứt).
- Phần lớn yêu cầu của giảng viên đã có nền. Chỗ thiếu chính là cách **chỉ rõ motif ở đâu** và **cho biết vị trí, thời gian**. Mục 3 liệt kê các khoảng trống này.

## 2. Bug có bằng chứng

### B1 — Cửa sổ "Nguồn & tác giả" không được quản lý vòng đời

- **Tái hiện** (probe, `evidence/probe.json`):
  1. Mở app ẩn bằng `run_motif_demo(Visible="off")`.
  2. Gọi `showSource()` hai lần.
  3. Gọi `app.close()`.
- **Thực tế:**
  - Hai lần bấm mở 2 cửa sổ riêng (`sourceWindowsOpened = 2`).
  - Đóng app xong, cả 2 vẫn còn (`sourceWindowsAfterClose = 2`).
  - Cửa sổ vẫn hiện dù app đang ẩn (`sourceVisibleWhileAppHidden = "on"`).
- **Mong đợi:** dùng lại 1 cửa sổ, Visible theo app, đóng cùng app. Đây là cách popup trợ giúp và popup Chi tiết đang làm.
- **Nguyên nhân đã xác minh:**
  - `MotifDemoApp.showSource` (dòng 981) gọi `motifdemo.sourceBrowser` nhưng không lưu handle.
  - `close()` (dòng 1025) chỉ đóng `Details` và `HelpWindows`.
  - `sourceBrowser.m` tạo `uifigure` mà không có tham số Visible.
- **File:** `ui/MotifDemoApp.m`, `ui/+motifdemo/sourceBrowser.m`.

### B2 — Popup Chi tiết: "Lịch sử đo" chỉ còn chấm rời, không thành đường

- **Bằng chứng:**
  - Trace MOMP v9 trên Synthetic có 15 mốc. Mặt nạ mốc hợp lệ là `0 0 1 0 1 0 1 0 1 0 1 0 1 0 1`.
  - Mốc lẻ không có cặp hoặc có d = Inf, nên giá trị NaN cắt đôi mọi đoạn nối của kiểu vẽ `'-o'`.
  - Xem `evidence/detail-popup.png`. Hiện tượng giống hệt ảnh cũ `docs/images/motif-detail-live.jpg`.
- **Nguyên nhân:** `MotifDetailApp.plotHistory` (dòng 143–158) vẽ cả các mốc NaN.
- **Mức độ:** chỉ là lỗi hiển thị. Không ảnh hưởng phép tính hay số liệu.
- **File:** `ui/+motifdemo/MotifDetailApp.m`.

### Ghi chú kỹ thuật, không xếp là bug

- `exportResults` gán cột `PlaybackIntervalSeconds` theo từng dòng mà không khởi tạo trước.
- Streaming luôn chỉ có 1 job, nên chưa có đường nào gây lỗi. Không đổi schema CSV.

## 3. Đối chiếu yêu cầu giảng viên với hiện trạng

| Yêu cầu | Hiện có | Khoảng trống (có số đo) |
|---|---|---|
| Chạy từng thuật toán, chạy nhiều thuật toán | Chạy đơn, Batch thuật toán, Batch phiên bản; chạy tuần tự | Trước khi chạy, vùng thẻ là một khối trắng lớn (`evidence/versions-1180-before-run.png`). Chưa xem được danh sách job sẽ chạy theo thứ tự. |
| Xem biểu đồ dữ liệu, xem streaming | Có biểu đồ và streaming | Sau khi Nạp, thanh trượt bị khóa (`previewSliderEnable = "off"`), nên chưa duyệt được dữ liệu trước khi chạy. Ở 1180×780, Batch phiên bản, vùng vẽ chỉ cao **87,6 px** (1460×900: 144,8 px). |
| Chỉ rõ motif ở đâu trên biểu đồ dữ liệu | Tô đỏ A/B trong cửa sổ đang xem; có nút Tới A, Tới B | Sau khi chạy, khung xem nằm ở 1:1024. **A (701) hiện nhưng B (2801) nằm ngoài khung**, và không có dấu hiệu nào cho biết B ở đâu (`evidence/single-1460-after-run.png`). Chưa có bản đồ toàn chuỗi. |
| Phóng to A, B và chồng lên nhau | Thẻ có biểu đồ chồng A/B; popup có A gốc, B gốc và chồng | Chạy đơn: một thẻ rộng khoảng 1340 px chỉ vẽ 128 điểm chồng. Hai màu đỏ gần nhau nên B gần như biến mất dưới A. A gốc và B gốc chỉ xem được trong popup. |
| Cho biết vị trí, thời gian | Chỉ số A/B theo file, runtime | Chưa có thời gian (giây), khoảng cách A→B hay bảng tổng hợp vị trí khi chạy nhiều job. |
| Ghi chú và nút "?" để giải trình | "?" cho từng bản mã, cho Chạy tuần tự, và tooltip | Chưa có "?" cho khái niệm m, d_z/r, cách đọc biểu đồ, streaming. Tiêu đề phụ "FIXED-LENGTH MOTIF" chưa giải thích được bài toán. |

## 4. Đề xuất nâng cấp

Mỗi mục ghi rõ lợi ích khi thuyết trình và ảnh hưởng tới luồng hiện tại.

### P1 — Biểu đồ chuỗi thời gian: chỉ rõ motif

1. **Dải tô A/B kèm nhãn vị trí.**
   - Mỗi motif là một dải nền mờ phủ toàn chiều cao trục, kèm nhãn "A · 701–828" (và "· 1,944 s" nếu có fs).
   - Giữ đường đỏ và khung hiện có.
   - Nếu A hoặc B nằm ngoài khung, hiện mũi tên ở mép biểu đồ, ví dụ "B → 2801".
   - Lợi ích: người xem luôn biết motif còn lại nằm phía nào.
2. **Tự canh khung khi hiện kết quả**, gồm lúc kết thúc lượt chạy và lúc bấm vào thẻ hoặc bảng.
   - Nếu đoạn từ A tới B vừa Cửa sổ: canh giữa cả hai.
   - Nếu không vừa: canh giữa A và hiện mũi tên chỉ tới B.
   - Không tự đổi giá trị Cửa sổ.
3. **Nút "Xem A+B".** Nút đặt Cửa sổ vừa đủ chứa cả A và B (thêm lề) rồi canh giữa. Đây chỉ là đổi cách hiển thị; n dùng để tính không đổi.
4. **Bản đồ toàn chuỗi (minimap)** đặt dưới biểu đồ chính, cao khoảng 38 px.
   - Vẽ đường bao của toàn bộ đoạn đã chọn.
   - Tô ô xám cho vùng đang xem và hai vạch A/B cho motif.
   - Bấm vào minimap thì nhảy tới vị trí đó, khi đang được phép duyệt.
   - Khi streaming, minimap chỉ vẽ phần dữ liệu đã nhận và cập nhật tối đa khoảng 1 lần/giây.
5. **Duyệt dữ liệu trước khi chạy.**
   - Ở chế độ offline, sau khi Nạp thì mở thanh trượt và minimap.
   - Khi Streaming đang bật, vẫn khóa như hiện nay.
6. **Chiều cao biểu đồ.**
   - RowSpacing của khung chính giảm từ 12 xuống 8.
   - Dòng chữ "Đang xem …" chuyển lên cùng hàng với thanh trượt.
   - Vùng biểu đồ được chia 1,3 phần so với 1 phần của vùng thẻ.
   - Mục tiêu ở 1180×780, Batch phiên bản: vùng vẽ chính cao **≥ 100 px**, hiện là 87,6.
   - Ở 1460×900 không thấp hơn mức hiện tại.
   - Đánh đổi: vùng thẻ ở 1180×780 thấp hơn khoảng 15 px. Vùng này vẫn cuộn như hiện nay.

### P2 — Phóng to cặp A/B

1. **Chạy đơn:** thẻ duy nhất được chia làm 3 ô.
   - **A gốc** và **B gốc**: trục X là chỉ số theo file, hai ô dùng cùng thang biên độ.
   - **Chồng A/B**: căn theo vị trí 1:m, có z-normalize theo ô chọn hiện có.
   - Lợi ích: dùng phần thẻ đang trống để đưa nội dung của popup ra màn hình chính.
   - Ô chồng vẫn là `CardAxesA`, nên các kiểm thử hiện có không bị ảnh hưởng.
2. **Batch:** thẻ giữ nguyên dạng chồng hoặc tách như hiện nay. Bấm vào thẻ vẫn mở popup Chi tiết.
3. **Màu B:** đổi sang xanh đậm nét đứt; A giữ đỏ nét liền. Áp dụng trên thẻ, popup và overview.
   - Lợi ích: khi hai đường gần trùng nhau vẫn thấy được cả hai.
   - Chỉ đổi trong UI, không đụng hình trong báo cáo. Đây là quyết định D3.

### P3 — Vị trí và thời gian

1. **Dòng thông tin trên thẻ** (cỡ chữ 10 → 11), ví dụ: `A 701–828 · B 2801–2928 · cách 2100 mẫu · t_A 1,944 s · t_B 7,778 s`.
2. **Bảng vị trí & thời gian.** Hàng tiêu đề vùng thẻ có nút chuyển giữa "Thẻ" và "Bảng", không tốn thêm chiều cao.
   - Cột: #, Thuật toán · bản, Trạng thái, A đầu:cuối, B đầu:cuối, Cách nhau, t_A, t_B, d_z, r, Runtime.
   - Chọn một hàng thì overview chuyển tới kết quả đó.
   - Hàng chưa hoàn tất ghi rõ "Tạm thời" hoặc "Lỗi", không có số exact.
3. **Thông tin dữ liệu** cạnh nút Nạp, ví dụ: `1:4096 / 650000 mẫu · MLII (mV) · 360 Hz · đoạn dài 11,38 s`.
4. **Tóm tắt batch** trên hàng tiêu đề vùng thẻ, ví dụ: "3/3 exact · cùng cặp A 660 / B 3280". Nếu các job ra cặp khác nhau: "2 cặp khác nhau · d_z nhỏ nhất …", và ghi chú rằng có thể là đồng hạng.
5. **Quy tắc thời gian:** `t = (chỉ số theo file − 1) / fs`, tính từ đầu file.
   - fs **chỉ lấy từ `samplingHz` trong manifest** (MIT-BIH, Long-Term ECG, PAMAP2, Electricity, Household).
   - Bộ không có fs chỉ hiện chỉ số, kèm ghi chú "fs chưa có trong manifest". Ví dụ là "EOG one hour 50 Hz" và "Challenge2009 Respiration 500 Hz".
   - **Không suy fs từ tên file.**
   - Thời gian dài thì đổi đơn vị cho dễ đọc. Ví dụ Electricity lấy mẫu 15 phút/mẫu nên hiển thị theo ngày/giờ.

### P4 — Đánh dấu ★ và in đậm bộ dữ liệu

- Danh sách ★ nằm ở tầng UI trong file mới `ui/+motifdemo/featuredDatasets.m`. **Không sửa `SOURCES.json`.**
- Chỉ áp dụng lúc hiển thị: thêm tiền tố "★ " vào Items và in đậm bằng `addStyle`. Probe đã xác nhận R2025a hỗ trợ (`dropdownItemStyle = "supported"`).
- `ItemsData` (đường dẫn), nhãn trong catalog và thứ tự sắp xếp giữ nguyên, nên `testImportedDatasets` vẫn đúng.
- Nhãn ô Dataset ghi: "Dataset · ★ = ưu tiên trình bày".

| Bạn ghi | Mục trong danh sách | Đường dẫn |
|---|---|---|
| MIT-BIH Arrhythmia | 48 record (100 … 234) | `dataset/MIT_BIH_Arrhythmia/matlab/record_*.mat` |
| EOG eog_sample.mat | EOG · eye movement | `dataset/EOG/eog_sample.mat` |
| Penguin — MP_first_test_penguin_sample.mat | Penguin · diving | `dataset/Penguin/MP_first_test_penguin_sample.mat` |
| CinC Challenge | MOMP benchmark · Cin C Challenge | `dataset/MOMP/CinC_Challenge/CinC_Challenge.mat` |
| EOG one hour 50 Hz | MOMP benchmark · EOG one hour 50 Hz | `dataset/MOMP/EOG_one_hour_50_Hz/EOG_one_hour_50_Hz.mat` |
| WindTurbine | MOMP benchmark · Wind Turbine | `dataset/MOMP/WindTurbine/WindTurbine.mat` |
| Stator Winding | MOMP benchmark · stator winding | `dataset/MOMP/stator_winding/stator_winding.mat` |
| Insect EPG | Insect EPG · voltage | `dataset/InsectEPG/insectVolts.mat` |
| Challenge2009 Respiration 500 Hz | MOMP benchmark · Challenge2009Respiration500HZ | `dataset/MOMP/Challenge2009Respiration500HZ/Challenge2009Respiration500HZ.mat` |
| Electricity Load Diagrams | Electricity Load Diagrams 2011-2014 | `dataset/Electricity_Load_Diagrams/matlab/electricity_load.mat` |
| MIT-BIH Long-Term ECG | 7 record (14046 … 15814) | `dataset/MIT_BIH_Long_Term_ECG/matlab/record_*.mat` |

Có 9 file đơn và 2 bộ sưu tập (48 + 7 record). Phạm vi ★ của hai bộ sưu tập là quyết định D1.

### P5 — Lấp chỗ trống và thêm "?" để giải trình

1. **Đầu trang:** thay "FIXED-LENGTH MOTIF" bằng một câu nêu bài toán: "Tìm cặp đoạn con dài m giống nhau nhất trong một chuỗi (self-join · khoảng cách Euclid sau z-normalize)", kèm nút **?**.
2. **Nút "?" theo khái niệm**, nội dung tiếng Việt dễ hiểu, cửa sổ dùng lại và đóng cùng app:

   | Đặt cạnh | Nội dung giải thích |
   |---|---|
   | Bài toán | self-join, exclusion floor(m/2), d_z, r, d_z² = 2m(1 − r) |
   | Độ dài m | ý nghĩa của m và điều kiện m ≤ n/2 |
   | Biến / Cột / Từ / n | chỉ số theo file, fs và thời gian |
   | Chuỗi thời gian | dải A/B, minimap, Cửa sổ chỉ là hiển thị, Tới A/B, A+B |
   | So sánh motif | A/B gốc, chồng 1:m, z-normalize chỉ để hiển thị |
   | Bảng | cách tính thời gian; runtime không gồm startup, không phải benchmark |
   | Streaming | phát lại dữ liệu có sẵn, tính trên prefix, chờ 2m mẫu, thời gian phát khác thời gian đo |

   Nội dung giải thích tập trung trong file mới `ui/+motifdemo/conceptHelp.m`.
3. **Vùng thẻ trước khi chạy:** thay khối trắng bằng danh sách job sẽ chạy, theo thứ tự tuần tự.
   - Mỗi ô ghi "1/7 · MOMP v2 · Chờ chạy", ghi chú ngắn của bản mã và nút ?.
   - Đây là nhãn thường, không tạo trục, nên `JobIds` và kết quả không đổi.
4. **Thẻ đang chờ trong lúc chạy:** ẩn trục trống 0–1, thay bằng chữ "Chờ chạy · job k/N".
5. **Thẻ đang được theo dõi** trên overview có viền đậm, để người xem nối được thẻ với biểu đồ.
6. **Batch thuật toán:** khóa nút "?" của Bản mã chính, vì dropdown đó đang khóa và giá trị cũ dễ gây hiểu nhầm. Các nút "?" trong kế hoạch batch vẫn hoạt động.

### P6 — Popup Chi tiết

1. Sửa B2: chỉ nối các mốc hợp lệ, giữ chấm đánh dấu và vạch mốc đang chọn.
2. Thêm thời gian vào tiêu đề ô A và B khi có fs, ví dụ "A · 701:828 · 1,944 s".

## 5. Ràng buộc giữ nguyên

- Không đổi bài toán, thuật toán, catalog 12 lựa chọn, worker, `runAlgorithm`, adapter, quy tắc z-normalize, exclusion hay kiểm tra cặp.
- **Streaming không lộ mẫu tương lai.** Minimap, dải A/B và thẻ chỉ vẽ từ `overviewData()`, tức RunData hoặc prefix đã nhận, không bao giờ từ `RunSource`.
- Chỉ số theo file luôn là `local + first − 1`, đúng cả khi Từ > 1.
- Không thêm timer mới. Tái sử dụng line/patch và tôn trọng cơ chế `Updating` và các cờ `Pending*`.
- Không đổi schema CSV trong đợt này.
- Giữ các Tag và thuộc tính mà kiểm thử dùng:
  - Tag: `version-help`, `variant-help-*`, `family-help-*`, `card-help-*`, `batch-execution-*`.
  - Thuộc tính: `OverviewName`, `ViewSlider`, `CardTitles`, `CardMetrics`, `CardAxesA/B`, `Status`.
- Giữ các tiền tố trạng thái "Chưa chạy", "Sẵn sàng", "Hoàn tất", "Đã dừng", "Lỗi worker".
- Không tinh gọn dataset. Không sửa `thesis_output/`, `docs/images/`, `src/`, `ui/integrations/`, `SOURCES.json`, `SOURCE_CATALOG.json`. Không khởi tạo Git.

## 6. Phạm vi file

**Sửa:**
- `ui/MotifDemoApp.m`: overview, focus, A+B, minimap, thẻ, bảng, ★, B1, cửa sổ "?".
- `ui/+motifdemo/buildMainUI.m`: bố cục.
- `ui/+motifdemo/MotifDetailApp.m`: B2 và thời gian.
- `ui/+motifdemo/sourceBrowser.m`: B1.
- `ui/+motifdemo/plotPair.m`: màu B.
- `ui/tests/testUIState.m`, `ui/tests/run_checks.m`: thêm suite mới.
- `ui/tests/smoke_ui.m`: chỉ sửa assertion "slider tắt khi xem trước" cho khớp hợp đồng mới; không chạy file này vì nó ghi vào `docs/images`.
- `ui/README.md`: mô tả phần mới.

**Thêm:**
- `ui/+motifdemo/featuredDatasets.m`
- `ui/+motifdemo/conceptHelp.m`
- `ui/+motifdemo/sampleTime.m`: đổi chỉ số sang thời gian.
- 1–2 helper vẽ minimap và bảng, để `MotifDemoApp.m` (1062 dòng) không phình thêm.
- `ui/tests/testMainView.m`

**Không đụng:** `src/`, `ui/integrations/`, `batchWorker.m`, `realtimeWorker.m`, `runAlgorithm.m`, `WorkerProcess.m`, các file JSON catalog, `dataset/`, `thesis_output/`, `docs/images/`.

## 7. Cách kiểm chứng sau khi sửa

1. Trước khi sửa, sao lưu các file sẽ đổi vào `review_output/2026-11-04/ui_upgrade/backup/` và ghi SHA-256 các file được bảo vệ. So lại SHA-256 khi xong.
2. Dùng MATLAB **R2025a** theo đường dẫn tuyệt đối. R2026a đứng đầu PATH và từng lỗi license.
3. Chạy 7 suite hiện có cùng `testMainView`. Gọi `runtests` trực tiếp và lưu báo cáo vào `review_output/…/ui_upgrade/`, không ghi đè `ui/tests/last_results.mat`. Các ca mới:
   - B1: mở 2 lần vẫn chỉ 1 cửa sổ; đóng app thì còn 0 cửa sổ.
   - B2: đường lịch sử không chứa NaN.
   - Bộ ★: đánh dấu đúng 9 file đơn và các record của hai bộ sưu tập; ItemsData giữ nguyên.
   - Sau khi chạy: B nằm trong khung xem, hoặc có mũi tên chỉ tới B; nút A+B hiện được cả hai.
   - Thời gian: khi Từ > 1, tính từ đầu file; bộ không có fs thì không hiện thời gian.
   - Streaming: minimap không vượt quá số mẫu đã nhận.
4. Chạy worker thật:
   - Chạy đơn MOMP v9 trên MIT-BIH record 100, m = 180, n = 4096. Đối chiếu với audit trước: cặp **[660, 3280]**, d_z **0,94835372**.
   - Batch ba nhóm.
   - Batch MOMP 7 bản trên Synthetic.
   - Streaming STOMP: Synthetic 48 mẫu, m = 4.
   - Dừng và buộc dừng.
5. Chụp ảnh màn hình sau khi bố cục ổn định, lưu vào `review_output/…/ui_upgrade/`:
   - Chạy đơn, Batch thuật toán và Batch phiên bản, mỗi chế độ ở 1460×900 và 1180×780.
   - Popup Chi tiết và cửa sổ "?".
   - Đo `InnerPosition` của biểu đồ chính để so với mục tiêu ở P1.6.
6. Đi lại checklist nghiệm thu 1–18 ở mục 20 của handoff.

## 8. Quyết định cần duyệt (mặc định đề xuất in đậm)

| # | Câu hỏi | Mặc định đề xuất | Lựa chọn khác |
|---|---|---|---|
| D1 | Phạm vi ★ của MIT-BIH Arrhythmia và Long-Term ECG | **★ toàn bộ 55 record**, khớp với tên nhóm bạn ghi; các record đứng liền nhau trong danh sách | Chỉ ★ bản đại diện: record 100 và 14046 |
| D2 | Thứ tự danh sách Dataset | **Giữ nguyên** thứ tự hiện tại; record 100 đã đứng thứ 2 | Đưa nhóm ★ lên đầu (phải sửa kiểm thử thứ tự) |
| D3 | Màu B | **Xanh đậm nét đứt** trong UI | Giữ đỏ đậm nét đứt như hình trong báo cáo |
| D4 | Duyệt dữ liệu trước khi chạy | **Mở ở chế độ offline** | Giữ như cũ, chỉ cho duyệt sau khi chạy |
| D5 | CSV | **Không đổi schema** | Thêm cột thời gian (đổi hợp đồng xuất, phải đồng bộ kiểm thử) |

## 9. Không làm trong đợt này

- Biểu đồ runtime trên màn hình chính, vì dễ bị đọc như benchmark.
- Bộ lọc hoặc tìm kiếm dataset.
- Nạp file ngoài catalog.
- Lưu cấu hình batch qua các lần đổi chế độ.
- Đánh dấu kết quả cũ khi sửa Seed/Lặp.
- Bổ sung fs cho các bộ MOMP benchmark: cần xác minh nguồn và sửa `SOURCES.json`; có thể làm ở đợt riêng.
- Tách lớn `MotifDemoApp.m`.

## 10. Thứ tự triển khai sau khi duyệt

Làm từng bước, chạy kiểm thử liên quan sau mỗi bước:

1. Sao lưu, sửa B1 và B2.
2. P1: overview, minimap, focus, A+B, bố cục.
3. P2 và P3: thẻ 3 ô, bảng, thời gian.
4. P4: bộ ★.
5. P5 và P6.
6. Chạy toàn bộ kiểm thử, worker thật và chụp ảnh. Viết `COMPLETION.md`.

# Kiểm chứng UI MOMP / STAMP / STOMP · 11/10/2026

## Trạng thái

Đã triển khai mã theo phương án người dùng duyệt: ba nhóm, STOMP từ kho
tác giả, cửa sổ chuỗi/slider, thẻ A/B riêng từng job và popup
giải thích cùng checkpoint đo thực. Mã gốc/dataset được giữ; adapter ở ui.

**Đã xác nhận runtime và xem bố cục thực của bản UI này bằng MATLAB
R2025a 25.1.0.2943329**, cài tại `C:\Program Files\MATLAB\R2025a`, cùng
Signal Processing Toolbox 25.1. Bộ test có **19 Passed, 0 Failed,
0 Incomplete**; toàn bộ smoke dưới đây hoàn tất, tiến trình kiểm tra trả
exit code 0. Không cần sửa mã ứng dụng để chạy các kiểm tra này.

Lần thử đầu bằng R2026a báo `MathWorks Licensing Error 10`,
`Your license for MATLAB has expired`. Log lịch sử vẫn ở
`results/stomp_initial_check.log`; trạng thái đó đã được thay bằng kết quả
runtime R2025a dưới đây, không bị xóa hoặc coi là test thành công.

Ngày 13/10/2026: streaming đổi thành **Chạy đơn**, mỗi nhịp đúng một phần
tử dataset, mặc định **0,5 s/mẫu** và chỉnh được trước khi chạy. Biểu đồ
trôi đều sang trái trong cửa sổ cố định. Xem cấu trúc và log hiện tại ở
[REALTIME_IMPLEMENTATION.md](REALTIME_IMPLEMENTATION.md). Các số kiểm tra
ngày 11/10 bên dưới là bằng chứng lịch sử cho chế độ cấp nhóm mẫu.

Ngày 11/10/2026, sau khi người dùng làm rõ streaming, đã thay playback bằng **Realtime ·
1 s**: cấp mẫu từ dataset và tìm lại motif trên toàn bộ dữ liệu đã nhận.
Kiểm tra cuối có 12 kết quả qua bốn prefix khớp oracle, mẫu tương lai không
lọt vào kết quả, dừng sớm giữ prefix hoàn tất và batch bốn bản STAMP đạt.
Bộ hồi quy 19 tests cùng smoke hiện có cũng đạt. Log mới:
[realtime_verification.log](../results/realtime_verification.log),
[realtime_regression.log](../results/realtime_regression.log). Phạm vi và
ảnh mới: [báo cáo realtime](REALTIME_IMPLEMENTATION.md). Các ảnh live JPEG
và log cài đặt trong phần dưới là bằng chứng trước lần chỉnh realtime này.

## Những kiểm tra đã chạy

- Tải mstamp.m, mstamp_par.m và README từ URL raw GitHub ghim commit
  `b40961528493d369bf03d8b0fbc4be48201b2594`. Kiểm tra header STOMP-based,
  lưu nguyên byte, SHA-256/credit/URL trong SOURCES.json.
- Chạy MISS_HIT 0.9.44 kiểm tra cú pháp MATLAB của ui/ và entry point.
  Lần chạy ban đầu phân tích 42 file, không lỗi parse; 11 nhận xét mức thấp
  về cách viết name=value vốn được MATLAB hiện đại hỗ trợ. Báo cáo JSON tại
  `results/stomp_ui_lint.json`. Đây không phải MATLAB Code Analyzer/runtime.
- `python tools/check_stomp_math.py`: 22 trường hợp đối chiếu **công thức**
  FFT/truy hồi một chiều bằng NumPy với oracle tính trực tiếp toàn profile.
  m=4/8/9/15/32/40, nhiều seed, windows hằng, motif biên, periodic ties và
  offset 1e10. Sai khác lớn nhất 1.88e-7, dưới tolerance mỗi trường hợp.
  Báo cáo tại `results/stomp_equation_checks.json`. Script này không thực
  thi adapter MATLAB, không kiểm tra UI hay so runtime các thuật toán.
- Refresh source catalog: 38 mục, active families MOMP/STAMP/STOMP, hai
  nhóm SCRIMP chỉ lưu trữ. Manifest có 986 file; không ghi đè nguồn cũ.
- Kiểm tra hash nguồn và integration: đạt. Đối chiếu nội dung 81 file trong
  src/ và 11 file adapter; cả 983 giá trị hash cũ trong manifest vẫn giữ.
  Không đọc lại hash của toàn bộ 8 GB dataset trong lần này (không sửa dữ
  liệu). Báo cáo `results/stomp_source_integrity.json`.
- Rà callback/property của main app và popup bằng kiểm tra tham chiếu tĩnh:
  không có tham chiếu app.member thiếu khai báo. Không coi đây là kiểm tra
  các property native MATLAB hoặc event/timer runtime.

## Test MATLAB đã chạy thành công

- `testAlgorithms`: oracle độc lập cho mọi bản đang bật; STOMP full profile,
  exclusion m lẻ, constants, offsets, cancellation và trace tối đa 400 mốc.
- `testDataAndPublicRuns`, `testImportedDatasets`: giữ kiểm tra dữ liệu và
  đổi bài so sánh thành MOMP/STAMP/STOMP trên EOG, Penguin, MIT-BIH.
- `smoke_ui`: ba thẻ, overlay/tách A/B, z-normalize/raw, popup trích đúng
  m mẫu và chỉ số theo file, mốc đo/cặp cuối, slider biên/khóa lúc tính,
  resize, dọn popup và final-event regression.
- `smoke_async`: worker thực cho 1/3/4 job, hai lần lặp, median/runtime/trace
  lần cuối và hủy tính không ghi exact.
- `smoke_imports`: dataset selection/loader, batch ECG ba nhóm, source
  browser 38 mục và chụp ảnh thật. `smoke_force_stop`: targeted process tree.

Đã thực thi trong MATLAB R2025a:

```matlab
run('ui/tests/run_checks.m')
run('ui/tests/smoke_ui.m')
addpath('ui/tests')
smoke_async
smoke_imports
smoke_force_stop
```

Log đầy đủ: [matlab_r2025a_verification.log](../results/matlab_r2025a_verification.log).

| Kiểm tra | Kết quả ghi trong log |
| --- | --- |
| Unit tests | 19 Passed, 0 Failed, 0 Incomplete; 27.9807 giây |
| Đọc các đoạn mặc định của dữ liệu nhập | PREPARED_DEFAULT_SEGMENTS_PASS=71 |
| UI và event kết thúc | UI_SMOKE_PASS=1; UI_FINAL_EVENT_PASS=1 |
| Worker chạy đơn | ASYNC_MODE_PASS=single; JOBS=1 |
| Batch ba nhóm | ASYNC_MODE_PASS=families; JOBS=3 |
| Batch phiên bản STAMP | ASYNC_MODE_PASS=versions; JOBS=4 |
| Hủy tại checkpoint | ASYNC_CANCELLATION_PASS=1 |
| Dataset/source browser | IMPORT_UI_SMOKE_PASS=1 |
| Buộc dừng đúng process tree | FORCE_STOP_PROCESS_TREE_PASS=1 |
| Hoàn tất cả bộ kiểm tra | MOTIF_DEMO_VERIFICATION_PASS=1 |

Trên các **đoạn dữ liệu được chọn trong tests**, MOMP v9, STAMP self-join
và STOMP đều trả cùng cặp và khoảng cách. Index dưới đây là vị trí trong T
đưa vào phép tính; không suy ra đã benchmark toàn bộ dataset.

| Dữ liệu | m | Cặp bắt đầu trong T | Khoảng cách z-normalized |
| --- | --- | --- | --- |
| EOG | 400 | 1617, 2562 | 9.707335142 |
| Penguin | 800 | 2199, 3226 | 22.09071556 |
| MIT-BIH ECG, record 100, kênh 1, mẫu 1:4096 | 180 | 660, 3280 | 0.948353720809 |

Smoke UI đã tạo ảnh `momp-streaming-ui.png`, `momp-streaming-compact.png`
và `motif-detail.png`. Đã xem ảnh thường và popup. Ảnh compact PNG được
export ngay sau resize có layout bị cắt; kiểm tra tiếp cửa sổ native thực
ở 1180×780 thấy đủ ba thẻ, nút Chi tiết, legend và runtime. Chưa có bằng
chứng lỗi bố cục ứng dụng từ ảnh export đó. Hai JPEG chụp cửa sổ thực được
lưu làm bằng chứng bố cục:

- [Giao diện 1180×780](images/momp-streaming-compact-live.jpg).
- [Popup MOMP: A, B, overlay, các bước và checkpoint](images/motif-detail-live.jpg).

Một batch demo native cũng đã hoàn tất với Synthetic, n=4096, m=128:
ba nhóm đều tìm A=701:828, B=2801:2928, d_z≈0.181946. Runtime trên ảnh là
kết quả lần demo đó, không phải kết luận tốc độ bài báo.

MATLAB MCP được chuyển sang R2025a và kiểm tra bằng client stdio riêng:
initialize, tools/list, evaluate_matlab_code và dct thành công; server
shutdown sau đóng stdin trả mã 0. Xem
[matlab_mcp_r2025a.json](../results/matlab_mcp_r2025a.json) và
[hướng dẫn MCP](MATLAB_MCP_SETUP.md). Kết nối MCP hiện đã nạp trong Codex
cần khởi động lại để nhận đường dẫn mới; bộ test ứng dụng trên chạy trực
tiếp bằng MATLAB, không chạy qua MCP.

Kiểm tra nguồn sau cài đặt cũng đạt: 81 file src và 11 adapter khớp hash,
983 hash cũ trong manifest giữ nguyên. Trường `matlab_runtime_verified`
trong `stomp_source_integrity.json` vẫn là false vì đây là báo cáo kiểm tra
nguồn độc lập; bằng chứng runtime nằm trong log MATLAB nêu trên.

## Giới hạn diễn giải

Streaming tìm lại motif trên prefix đã nhận từ dataset được cấp từng phần
tử mỗi nhịp cấu hình (mặc định 0,5 s). Đây là điều phối các lõi offline;
khi chậm sẽ lấy prefix mới nhất cho
lượt sau. Exact chỉ áp dụng cho số mẫu ghi trong kết quả. Các bước khái
niệm được tách khỏi mốc đo. Trace lấy mẫu/thưa có giới hạn, không
ghi toàn bộ phép tính; trace repeat cuối không đại diện cho median. Mốc
cuối sau xác minh dữ liệu gốc có elapsed hơi lớn hơn runtime tính. STOMP
là bản tích hợp mSTAMP một chiều từ nguồn tác giả, đã kiểm chứng MATLAB
trong phạm vi tests/demo trên. Chưa có benchmark nghiên cứu đầy đủ để
khẳng định tốc độ so MOMP/STAMP.

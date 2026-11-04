# Kiểm tra MOMP Lab

> Báo cáo lịch sử của UI trước ngày 11/10/2026. Các ảnh/test bốn nhóm, ô
> phóng to và runtime bar dưới đây không xác nhận bản UI mới MOMP/STAMP/STOMP.
> Trạng thái bản mới ở [UI_STOMP_VERIFICATION.md](UI_STOMP_VERIFICATION.md).


Ngày kiểm tra: **10/09/2026**. MATLAB **R2026a Update 5** trên Windows.

## Thuật toán và dữ liệu

Lần chạy sau bổ sung dataset: `ui/tests/run_checks.m` có **17 test function
passed, 0 failed, 0 incomplete**, **75,4829 giây** trong lần ghi nhận.
Bao gồm 10 test trước và 7 test nhập dataset mới.
Các test function chứa nhiều trường hợp theo seed, m và bản mã.

- Oracle trực tiếp độc lập so 8 bản tích hợp trên 3 seed × 3 độ dài.
- Motif ở hai biên chuỗi; có đoạn hằng ở giữa.
- Exclusion tại biên, nhiều nghiệm, m lẻ/nhỏ.
- Dữ liệu offset lớn, PAA hằng, đầu vào hằng/NaN/m không hợp lệ.
- Yêu cầu hủy tại checkpoint.
- Một fixture có pruning thật; MOMP v9/v9_score giữ khoảng cách tối ưu.
- Chọn đoạn EOG và envelope giữ spike để vẽ.
- Đối chiếu bốn nhóm trên hai đoạn dataset public dưới đây.

| Dataset | Đoạn đã dùng | m | Cặp theo file | Khoảng cách |
| --- | --- | ---: | --- | ---: |
| EOG | 1:4096 | 400 | [1617, 2562] | 9,707335142 |
| Penguin | 1:4096 | 800 | [2199, 3226] | 22,09071556 |
| MIT-BIH Arrhythmia 100, MLII | 1:4096 | 180 | [660, 3280] | 0,948353720809 |

MOMP, STAMP, SCRIMP và SCRIMP++ cùng kết quả trên mỗi đoạn này.
Đây là đối chiếu trên đoạn thử, không phải benchmark toàn file.
Không suy ra tính đúng cho mọi đầu vào chỉ từ các test trên.

`testImportedDatasets.m` còn kiểm tra:

- 71 bản MAT đọc được 4096 mẫu tại kênh/điểm bắt đầu gợi ý; đúng tên kênh,
  kiểu double đầu ra, đủ mẫu hữu hạn và có biến thiên.
- Catalog không trùng đường dẫn, sắp ưu tiên rồi tên; không đưa raw,
  `HumanY.txt`, timestamp hoặc activity label thành lựa chọn tín hiệu.
- Giải mã độc lập byte WFDB format 212 của record 100 và 114 rồi đối chiếu
  các lát cắt MAT ở cả hai kênh; MLII của record 114 ở cột 2.
- Đối chiếu decimal comma của Electricity với text gốc; MT_182 mặc định,
  đoạn zero của MT_001 giữ nguyên.
- NaN từ `?` của Household còn đúng vị trí hàng; PAMAP2 khớp số liệu/NaN
  raw ở kênh nhịp tim và gia tốc. Runner từ chối đầu vào chứa NaN.
- Chọn sai biến, sai cột, vượt biên; `n=0` và clipping cuối record.

Log: `%TEMP%/motif-import-checks.log`; báo cáo test ở
`ui/tests/last_results.mat`. Thời gian trên là thời gian test cả bộ, không
phải runtime benchmark của một thuật toán.

## UI và worker

- `smoke_ui.m`: tạo cửa sổ native MATLAB, kiểm tra ba chế độ và 4 nhóm;
  kiểm tra từng ô A/B chứa đúng m mẫu gốc, đúng chỉ số file, cùng giới hạn
  với khung trích trên toàn chuỗi. Kiểm tra bật/tắt so sánh và z-normalize
  không thay dữ liệu ở hai ô phóng to.
- Fixture vẽ ở hai biên đoạn dữ liệu và offset file 5001 xác nhận không lệch
  chỉ số. Resize 1460×900 → 1200×780, zoom toàn chuỗi ra ngoài khung A,
  rồi xóa kết quả: đường nối ẩn/hiện và dữ liệu được xóa đúng.
- Regression `PollExitFixture` tái hiện việc worker xuất bản sự kiện cuối
  đúng lúc UI quan sát worker đã thoát. Kết quả cuối vẫn được nhận completed.
- `smoke_async`: chạy worker thật qua ba chế độ; số job lần lượt 1, 4, 4.
  Mỗi job lặp hai lần, median khớp runtime lưu, khoảng cách nhất quán;
  kiểm tra file kết quả tồn tại. Đã chạy lại sau sửa phóng to; cả hai ô
  phóng to nhận đúng m=16 từ kết quả worker trong cả ba chế độ.
- Cũng trong smoke async: hủy một job STAMP sau khi tính đã bắt đầu;
  kết quả không bị ghi exact.
- Runner Windows cuối dùng .NET Process; đã chạy lại cả ba chế độ và hủy.
  Test `smoke_force_stop` xác nhận buộc dừng qua `taskkill /PID /T /F`
  theo PID của đúng worker, không dùng tên ảnh tiến trình để dừng hàng loạt.
- `capture_demo`: batch thực tế đủ bốn nhóm trên Synthetic 4096 mẫu,
  m=128; cùng cặp [701,2801], khoảng cách 0,18194644816987937.
  Ảnh `docs/images/momp-lab.png` được xuất từ cửa sổ MATLAB.
- Luồng kiểm tra CSV đọc lại file đã xuất, đối chiếu bốn hàng, chỉ số
  và khoảng cách với kết quả batch. Xem log của phiên mở app.

Lần sửa phóng to đã chạy thành công `smoke_ui`, `smoke_async` và
`smoke_force_stop` trên mã cuối. Các marker trong
`%TEMP%/codex-motif-zoom-verified.log`: `UI_FINAL_EVENT_PASS=1`,
`UI_SMOKE_PASS=1`, `ASYNC_MODE_PASS=single/families/versions`,
`ASYNC_CANCELLATION_PASS=1`, `FORCE_STOP_PROCESS_TREE_PASS=1`.

Trong lần kiểm tra trước sửa, batch phiên bản có đủ `job_004.mat` và
sự kiện result/finished trong log nhưng UI đánh dấu job cuối chưa hoàn tất.
Nguyên nhân là kiểm tra exit sau khi đọc một snapshot sự kiện cũ và vẽ.
`poll` hiện quan sát exit trước khi đọc log, nên nhận đủ các bản ghi cuối.
Việc cập nhật mũi tên cũng không ép render/dispatch callback giữa lúc vẽ.

Input và kết quả batch chụp ảnh:
`results/tp3b13819b_ca5c_42a1_968f_a96724e62da1/`.
Runtime là một lần demo tại thời điểm đó; không dùng để kết luận xếp hạng
thuật toán tổng quát. UI cho phép chạy lại/lặp trên cùng dữ liệu.

Ảnh sau sửa phóng to được xuất lại từ chính kết quả batch đã lưu trên,
không phải một lần đo runtime mới. Đã xem ảnh thực tế ở 1460×900, 1200×780
và khi tắt biểu đồ chồng: `docs/images/momp-lab.png`,
`momp-zoom-compact.png`, `momp-zoom-no-overlay.png`.

## UI sau bổ sung nguồn và dataset

Đã chạy thành công `smoke_imports` và chạy lại `smoke_ui` trên mã sau sửa
loader/catalog. Log `%TEMP%/motif-import-ui-final.log` có:
`IMPORT_UI_SMOKE_PASS=1`, `UI_FINAL_EVENT_PASS=1`, `UI_SMOKE_PASS=1`.
Sau khi làm rõ nhãn file cùng tên và bổ sung credit đầy đủ, kiểm tra riêng
cửa sổ nguồn có `SOURCE_BROWSER_FINAL_PASS=1` trong
`%TEMP%/motif-source-browser-final.log`; 36 nhãn nhóm/bản mã đều phân biệt được.

- Chọn Electricity: cột mặc định MT_182, chỉ biến T; m=180 được giữ.
- Chọn PAMAP2 Optional subject101: cột 20, điểm đầu gợi ý lớn hơn 1,
  đọc được đoạn hữu hạn; các biến timestamp/activity không vào dropdown.
- Batch đủ bốn nhóm chạy qua worker MATLAB thật trên MIT-BIH record 100,
  đoạn 1:4096, m=180. Cả bốn job completed/exact và cùng khoảng cách;
  hai ô phóng to đều chứa đúng 180 mẫu.
- Cửa sổ nguồn tạo được ba tab, 36 mục mã và năm bộ dataset; chọn hàng
  xem URL/credit và nút mở file được bật. Đã xem ảnh thực tế xuất bằng
  `exportapp`: `docs/images/source-browser.png`, `dataset-credits.png`
  và `momp-ecg-demo.png`.

Input, run metadata và bốn file kết quả được lưu trong
`results/tp077ba8e9_2e77_48bf_b177_4ef36cb2c4f9/`. Ảnh ECG là một lần demo
thực tế; không dùng các thời gian hiển thị để kết luận xếp hạng tổng quát.

Các lỗi bắt được và sửa trong kiểm tra UI:

- `matfile` yêu cầu tên biến dạng char; chuyển string ở điểm đọc động.
- `whos` với PAMAP2 trả struct 4×1; mask kiểu dữ liệu là 1×4, mask kích
  thước là 4×1, phép AND đã mở rộng thành 4×4 và gây lỗi chọn biến. Chuẩn
  hóa danh sách biến thành hàng trước khi tạo mask.
- `uitable` không nhận string scalar bên trong cell array của Data;
  chuyển các ô tác giả/DOI sang char. Không thay dữ liệu hoặc thuật toán.

## Tính toàn vẹn

Đọc lại và đối chiếu SHA-256 của **127 file gốc**, tổng **3.846.953.711 byte**:
**0 mismatch**. Đã kiểm tra hash 10 file integration và nguồn liên quan.
Chi tiết: `ui/tests/source_integrity.json` và `ui/integrations/manifest.json`.
Riêng lần sửa UI: đối chiếu SHA-256 trước/sau của 83 file trong `src/` và
`ui/integrations/`, **0 mismatch**. Không sửa code thuật toán hoặc dataset.

Sau nhập research, đối chiếu **983 file**, tổng **8.357.598.226 byte**,
**0 mismatch**. Đối chiếu lại 127 file cũ giữ nguyên, 10 file integration
và nguồn được tham chiếu khớp manifest. Xem `ui/tests/import_integrity.json`.
Năm archive mới đã kiểm tra CRC; 741 publisher checksum PhysioNet đạt.
Sidecar, `prepared.json` và catalog gốc thống nhất, gồm gợi ý MT_182.
Các README do dự án viết đã được cập nhật; không sửa nội dung `.m` upstream.

## Giới hạn còn lại

- Chưa benchmark toàn bộ các file lớn, bao gồm human hàng chục triệu mẫu.
- MOMP lịch sử v2–v6, STAMP Parfor, AB-join, global_bsf chưa được tích hợp
  vào hợp đồng UI hiện tại.
- Lõi MOMP có sửa thuật toán/tích hợp được ghi rõ trong
  [INTEGRATIONS.md](../ui/INTEGRATIONS.md); không coi là byte-identical v9.
- Runner hiện dành cho Windows, dùng MATLAB installed; chưa đóng gói
  standalone với MATLAB Runtime.
- Runtime chứa callback/ghi sự kiện có giới hạn, tách khỏi vẽ và khởi động;
  chưa đo peak RAM hoặc số phép tính để làm bảng kết quả bài báo.

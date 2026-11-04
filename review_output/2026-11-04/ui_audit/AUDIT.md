# Rà soát đồng bộ UI — 04/11/2026

UI đã đồng bộ danh sách lựa chọn, trợ giúp `?` và các luồng chạy được kiểm tra. Có ba vấn đề được xác nhận: nhãn trạng thái của bốn helper MOMP chưa phản ánh bản tích hợp; một smoke test giữ số lượng nguồn cũ; thông báo hoàn tất không được xóa khi đổi chế độ và kết quả đã bị xóa. Chưa tái hiện lỗi chặn demo trong các ca thực chạy bên dưới.

Đây là báo cáo kiểm tra. Chưa áp dụng các đề xuất sửa ứng dụng, kiểm thử hoặc catalog. Phạm vi này không bao gồm rà soát lại toàn bộ luận văn trong `thesis_output` hoặc quyết định rút gọn bộ dữ liệu.

## Những phần đã đồng bộ

| Nhóm | Lựa chọn đang chạy được trong UI | Số lựa chọn |
|---|---|---:|
| MOMP | v2, v3, v4, v5, v6, v9, v9_score | 7 |
| STAMP/MASS | STAMP self-join, MASS V2, MASS V3, MASS V4 | 4 |
| STOMP | mSTAMP 1D dùng cập nhật STOMP, bản tích hợp một chiều | 1 |

Tổng cộng có 12 lựa chọn chạy thuộc ba nhóm; đây không phải 12 thuật toán độc lập. MASS vẫn nằm trong nhóm STAMP. SCRIMP/SCRIMP++, AB-join và các lựa chọn parallel không xuất hiện trong danh sách chạy được. Parallel còn được giữ làm nguồn tham khảo.

- Cả 12 lựa chọn đều mở được trợ giúp bốn tab; đã kiểm tra các nút `?` ở bộ chọn phiên bản, danh sách batch và thẻ kết quả. Trợ giúp của batch theo nhóm bám theo phiên bản đang chọn.
- Batch MOMP có bảy lựa chọn trên hai hàng; vùng thẻ kết quả cuộn được. Đã kiểm tra ảnh sau khi bố cục ổn định ở kích thước 1180 × 780.
- Cửa sổ nguồn hiện có 30 dòng; mọi đường dẫn file được kiểm tra đều tồn tại và nút mở file được kích hoạt. Tab ghi công dữ liệu có năm dòng bộ sưu tập nhập vào; con số này không phải số file dữ liệu hay quyết định chỉ giữ năm dataset.
- Đã kiểm tra chuyển dữ liệu thô/chuẩn hóa, chồng/tách A/B, điều hướng và biên thanh trượt, cửa sổ chi tiết, xuất CSV, khóa/mở lại điều khiển khi chạy, streaming, dừng và buộc dừng.

## Ba vấn đề đã xác nhận

### UI-01 — Nhãn bốn hàm hỗ trợ MOMP chưa khớp bản tích hợp

**Bằng chứng:** `SOURCE_CATALOG.json` hiển thị `Source only · chưa tích hợp/kiểm thử trong UI` cho các nguồn sau, trong khi dự án có bản sao tích hợp và adapter gọi chúng:

| Nguồn trong catalog | Vị trí đường dẫn trong catalog | Bản tích hợp đang được tham chiếu |
|---|---:|---|
| `src/MOMP/ktip_v1.m` | 355 | `ui/integrations/MOMP/ktip_v1.m` |
| `src/MOMP/github_699300b/ktip_v2.m` | 407 | `ui/integrations/MOMP/ktip_v2.m` |
| `src/MOMP/mpx_v2.m` | 485 | `ui/integrations/MOMP/mpx_v2.m` |
| `src/MOMP/paa.m` | 539 | `ui/integrations/MOMP/paa.m` |

`momp_v9_ui.m` gọi `ktip_v1` tại dòng 20, `mpx_v2` tại dòng 27/43 và `paa` tại dòng 37. `momp_historical_ui.m` gọi `ktip_v2` ở nhánh v6 tại dòng 40; các lời gọi còn lại ở dòng 42, 50, 60, 64.

**Nguyên nhân:** `tools/refresh_public_catalogs.py:78` gán trạng thái mặc định cho helper nhưng chưa phân biệt đúng bốn nguồn có bản tích hợp này. Sửa riêng JSON sẽ bị mất khi sinh lại catalog.

**Ảnh hưởng:** thông tin trong cửa sổ “Nguồn & tác giả” có thể làm người xem hiểu sai về mức tích hợp của MOMP. Đây là lỗi metadata; việc kiểm tra này không phát hiện sai số tính toán do nhãn đó. Các helper không phải lựa chọn thuật toán độc lập.

**Đề xuất chưa áp dụng:** đánh dấu đúng bốn nguồn là “Có bản tích hợp dùng trong MOMP · hàm hỗ trợ, không chạy độc lập”; đồng bộ generator và catalog, giữ riêng nguồn gốc và bản tích hợp. Không gán trạng thái tích hợp cho toàn bộ helper khác.

Bằng chứng chi tiết: [helper_status_mismatch.json](helper_status_mismatch.json).

### UI-02 — Smoke test còn đòi 38 dòng mã nguồn

**Bằng chứng:** `ui/tests/smoke_imports.m:38` còn câu lệnh:

```matlab
assert(size(sources.Data,1)==38 && size(datasets.Data,1)==5);
```

Cửa sổ nguồn thực tế có 30 dòng sau đợt loại bỏ tám file được duyệt trước đó; tab ghi công dữ liệu vẫn có năm dòng. Đã chạy đúng câu assert này trên đối tượng cửa sổ thật: nó thất bại với `Assertion failed.`

**Nguyên nhân:** kiểm thử hard-code số lượng nguồn trước khi dọn dự án và chưa được đồng bộ theo catalog mới.

**Ảnh hưởng:** smoke test báo lỗi dù số dòng UI khớp catalog hiện tại. Đây không phải bằng chứng UI bị thiếu tám file cần khôi phục.

**Đề xuất chưa áp dụng:** đối chiếu số dòng với catalog hiện hành, kết hợp kiểm tra rõ các biến thể đã loại bỏ không quay lại và các lựa chọn cần giữ vẫn còn. Tránh chỉ đổi một con số rồi tiếp tục để kiểm thử phụ thuộc số lượng cố định.

Không chạy nguyên script gốc trong lần audit này vì script ghi đè ảnh lịch sử ở `docs/images`. Luồng worker, dữ liệu công khai và cửa sổ nguồn được kiểm tra riêng. Bằng chứng câu assert: [followups.json](followups.json), trường `staleSmokeAssertion`.

### UI-03 — Đổi chế độ xóa kết quả nhưng còn dòng “Hoàn tất”

**Tái hiện:** nạp lại kết quả worker thật đã lưu, phát sự kiện hoàn tất theo luồng UI, rồi gọi callback đổi từ batch thuật toán sang “Chạy đơn”. Kết quả và `CurrentResult` đã xóa, nút xuất CSV đã tắt, vùng kết quả hiển thị “Chưa chạy”; dòng trạng thái cuối cửa sổ vẫn là:

> Hoàn tất · runtime là phần tính thuật toán · kết quả đã lưu

**Nguyên nhân:** `ui/MotifDemoApp.m:296` (`clearResults`) xóa kết quả tại dòng 303 và đổi nhãn tổng quan tại dòng 305, nhưng không đặt lại `app.Status.Text`. Callback đổi chế độ đi qua luồng này. Trạng thái “Đã xuất …” cũng được giữ lại nếu đó là thao tác trước khi đổi lựa chọn, theo `batch.json`.

**Ảnh hưởng:** người dùng có thể hiểu nhầm lựa chọn mới đã tính xong. Trong ca kiểm tra, kết quả cũ đã thực sự bị xóa và không thể xuất CSV sau khi xóa; chưa thấy dữ liệu cũ bị gán nhầm cho lựa chọn mới.

**Đề xuất chưa áp dụng:** đặt lại trạng thái phù hợp cho lựa chọn mới ở luồng reset, có kiểm tra các chỗ gọi khi nạp dữ liệu, đổi chế độ, đổi phiên bản và streaming để giữ đúng thông báo nạp/lỗi/dừng.

Bằng chứng: [followups.json](followups.json), [ảnh sau khi đổi chế độ](completion-status-after-new-mode.png).

## Kiểm chứng thực chạy trong lần audit này

Các pha `audit_ui_native("catalog")`, `audit_ui_native("batch")`, `audit_ui_native("stream")`, `audit_ui_native("stop")` đều hoàn thành. Có kiểm tra tiếp bằng `audit_ui_followups` để tái hiện hai vấn đề trạng thái/kiểm thử.

**Batch dữ liệu công khai:** UI → worker MATLAB thật → file MAT → đồ thị/chi tiết → CSV. Dữ liệu MIT-BIH Arrhythmia record 100, kênh MLII, 4096 mẫu đầu, `m = 180`; chạy hai lần cho mỗi lựa chọn:

| Lựa chọn | Cặp vị trí bắt đầu, chỉ số MATLAB từ 1 | Khoảng cách Euclid sau z-normalize |
|---|---|---:|
| MOMP v9 | [660, 3280] | 0.9483537208092343 |
| STAMP self-join | [660, 3280] | 0.9483537208092343 |
| STOMP / mSTAMP 1D | [660, 3280] | 0.9483537208092343 |

Đã đối chiếu runtime trung vị với hai lượt, trace của lượt cuối, source hash, adapter 2.2.0, ba dòng CSV, dữ liệu A/B và các cửa sổ chi tiết. Đây là kiểm tra tích hợp trên một đoạn dữ liệu; không dùng hai lượt này để kết luận thuật toán nào nhanh nhất nói chung.

Worker: `results/tp9ca1ae17_f46c_4cab_998b_f463e9744052`.

**Streaming:** STOMP, chuỗi synthetic 48 mẫu, `m = 4`, nhịp 0.15 giây. So sánh 40 kết quả trên các tiền tố đã hoàn tất với phép vét cạn độc lập; tất cả khớp. Có 150 lần quan sát đầu vào/hiển thị để kiểm tra chỉ dùng phần dữ liệu đã nhận. Kết quả cuối `[21, 44]`, khoảng cách `0.21370654662349192`. CSV và cửa sổ snapshot đúng; timer được dọn.

Worker: `results/tp34faf0d3_511f_44f6_a20e_3cd0a152039a`.

**Dừng và buộc dừng:** chạy STAMP thật rồi yêu cầu dừng; trạng thái trả `cancelled`, `exact = false`. Lượt thứ hai bấm dừng hai lần; chỉ worker thuộc lượt kiểm tra bị kết thúc, trạng thái `not_completed`, `exact = false`. Điều khiển được mở lại; timer được dọn.

Workers: `results/tp90cda981_31d8_419a_9f8e_608f3dd2471c` và `results/tpffec83be_213f_4cb2_99c7_25ea230343cd`.

## Giới hạn và bảo toàn

- Audit hiện tại kiểm tra catalog/help cho cả 12 lựa chọn; thực chạy batch ba đại diện và streaming STOMP. Chưa thực chạy mọi tổ hợp của 12 lựa chọn × mọi dataset × mọi tham số.
- Không chạy lại toàn bộ bộ kiểm thử trong lần audit này. Các kết quả 34/34 sau dọn STAMP và 14/14 sau đồng bộ trợ giúp STOMP thuộc đợt trước, không phải kết quả mới của audit UI.
- MATLAB dùng bố cục native dựa trên web và cập nhật bất đồng bộ. Một số ảnh xuất đầu tiên khi cửa sổ ẩn/đổi kích thước chưa ổn định; đã kiểm tra lại ảnh sau khi render. Không phân loại hiện tượng ảnh đầu này là bug sản phẩm. Chẩn đoán observer của script kiểm tra được ghi tại `layout_diagnosis.json`; chỉ script audit được điều chỉnh.
- Đối chiếu SHA-256 của toàn bộ 63 file trong `protected_files.json`: không file nào thay đổi. Audit chỉ thêm bằng chứng trong thư mục này và các thư mục worker mới trong `results`.
- Luận văn, dataset, nguồn thuật toán, cấu hình UI và kiểm thử hiện có chưa được sửa trong lần audit này.

Ảnh nên dùng khi xem lại: [batch ba nhóm](layout-replay-1180-settled.png), [bảy lựa chọn MOMP](momp-seven-choices-1180.png), [kho mã 30 dòng](source-catalog-30.png), [streaming hoàn tất](stream-completed.png), [trạng thái cũ còn sau đổi chế độ](completion-status-after-new-mode.png).

## Phạm vi sửa đề xuất để người dùng duyệt

1. Sửa nhãn bốn helper trong generator/catalog và đồng bộ mô tả liên quan nếu có.
2. Sửa assertion cũ và kiểm tra hồi quy sự hiện diện/vắng mặt của các nguồn đã quyết định giữ/bỏ.
3. Sửa luồng đặt lại trạng thái UI và kiểm tra đổi chế độ/phiên bản sau khi hoàn tất hoặc xuất CSV; bảo đảm nạp dữ liệu, dừng và báo lỗi vẫn hiển thị đúng.

Các thành phần dự kiến: `tools/refresh_public_catalogs.py`, `SOURCE_CATALOG.json`, `ui/tests/smoke_imports.m`, `ui/MotifDemoApp.m` và kiểm thử trạng thái liên quan. Sau khi được duyệt sẽ xác định chính xác mọi reference và đồng bộ tài liệu hiện hành nếu nội dung chịu ảnh hưởng. Không cần thay đổi lõi thuật toán để xử lý ba vấn đề đã xác nhận.

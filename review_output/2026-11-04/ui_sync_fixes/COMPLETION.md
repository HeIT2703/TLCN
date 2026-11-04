# Hoàn tất ba bản sửa đồng bộ UI — 04/11/2026

Đã sửa đúng ba vấn đề người dùng duyệt sau báo cáo UI: nhãn bốn helper MOMP, assertion số lượng nguồn cũ và thông báo hoàn tất/xuất còn sót khi kết quả bị xóa. Bảy suite MATLAB đạt **41 Passed, 0 Failed, 0 Incomplete**. Smoke UI với worker thật, streaming, dừng và buộc dừng đều đạt trong các ca kiểm tra.

## Hành vi sau sửa

1. **Nhãn helper MOMP:** bốn nguồn `ktip_v1` (Drive), `ktip_v2` (GitHub), `mpx_v2`, `paa` có nhãn “Có bản tích hợp dùng trong MOMP · hàm hỗ trợ, không chạy độc lập”. Generator dùng đúng bốn đường dẫn provenance để không đánh dấu nhầm các bản helper lịch sử khác. Catalog vẫn có 30 dòng, giữ nguyên thứ tự và mọi trường khác.
2. **Smoke test:** số dòng nguồn và bộ sưu tập dữ liệu được đối chiếu với catalog/manifest hiện hành, thay cho số 38 và 5 cố định. Có kiểm tra mọi nguồn của lựa chọn chạy được vẫn còn và tám nguồn trong chính sách loại bỏ không quay lại. `smoke_imports(out)` nhận thư mục ảnh tùy chọn; lời gọi không đối số giữ cách dùng cũ.
3. **Trạng thái UI:** `clearResults` đặt lại dòng trạng thái thành “Chưa chạy · lựa chọn hiện tại chưa có kết quả”. Khi đổi chế độ, bản mã, m hoặc lựa chọn batch, kết quả bị xóa và nút CSV bị khóa cùng thông báo cũ. Guard khi đang chạy được giữ nguyên. Thông báo của luồng nạp dữ liệu, hủy và lỗi vẫn hiển thị đúng trong kiểm thử.

Số lựa chọn chạy giữ nguyên: MOMP 7, STAMP/MASS 4, STOMP 1. Không bật thêm SCRIMP, AB-join hoặc parallel, không thay công thức hay version bản tích hợp 2.2.0.

## Thành phần đã thay đổi

| File | Thay đổi |
|---|---|
| `tools/refresh_public_catalogs.py` | Phân biệt chính xác bốn helper MOMP có bản tích hợp |
| `SOURCE_CATALOG.json` | Chỉ cập nhật bốn trường trạng thái tương ứng |
| `ui/MotifDemoApp.m` | Đặt lại thông báo cùng việc xóa kết quả |
| `ui/tests/smoke_imports.m` | Assertion theo catalog, kiểm tra nguồn giữ/bỏ, thư mục ảnh tùy chọn |
| `ui/tests/testAlgorithmHelp.m` | Kiểm tra đúng tập helper được ghi nhãn tích hợp |
| `ui/tests/testUIState.m` | Suite mới kiểm tra các callback và trạng thái sau hoàn tất/xuất |
| `ui/tests/run_checks.m` | Đăng ký suite trạng thái mới vào lệnh kiểm tra hiện hành |
| `ui/README.md` | Đồng bộ mô tả reset, nhãn helper và cách lưu ảnh kiểm tra riêng |

## Bằng chứng trước sửa và kiểm thử hồi quy

Các kiểm thử trước sửa đã tái hiện nhãn helper sai và việc giữ trạng thái sau khi đổi chế độ/nhóm/bản/m/batch/streaming. Ca kiểm tra sau xuất CSV ban đầu dùng kết quả trực tiếp từ `runAlgorithm`, thiếu `globalPair` do worker bổ sung. Đã đối chiếu `batchWorker.m:27`, sửa fixture theo đúng hợp đồng worker rồi chạy lại riêng ca này: thất bại đúng ở trạng thái cũ, không còn lỗi fixture. Không sửa sản phẩm để xử lý sai sót fixture.

Bằng chứng: [red_tests.json](red_tests.json), [red_export_test.json](red_export_test.json), [chẩn đoán fixture](red_fixture_diagnosis.json).

Sau sửa đã chạy `runtests` trên cùng bảy file được đăng ký trong `run_checks.m`, lưu bằng chứng vào thư mục này thay vì ghi đè `ui/tests/last_results.mat`:

| Suite | Passed |
|---|---:|
| testAlgorithms | 9 |
| testMompVersions | 6 |
| testAlgorithmHelp | 6 |
| testUIState | 6 |
| testMassCandidateMask | 4 |
| testDataAndPublicRuns | 3 |
| testImportedDatasets | 7 |
| **Tổng** | **41** |

Tổng thời gian các test: **212.0553 giây**. Có kiểm tra oracle, profile STOMP, MOMP các bản, MASS trên Stator, dữ liệu công khai và 71 đoạn mặc định của dữ liệu nhập. Suite mới kiểm tra trạng thái sau đổi chế độ và xuất CSV, các callback liên quan, guard khi đang chạy, nạp dữ liệu, hủy và lỗi.

[Kết quả máy đọc](regression_tests.json), [log kiểm thử](regression.log).

## UI và worker thật

**Smoke nhập dữ liệu:** chạy nguyên `smoke_imports` đã sửa với thư mục ảnh riêng. Chọn Electricity (kênh 182), PAMAP2 (kênh mặc định 20) rồi MIT-BIH record 100; luồng UI → worker thật → MAT → thẻ đồ thị và cửa sổ nguồn đạt. Với MLII, 4096 mẫu đầu, m=180, cả MOMP v9, STAMP và STOMP trả **[660, 3280]**, d_z **0.9483537208092343**. Có kiểm tra trạng thái completed/exact, adapter 2.2.0 và trường source hash.

Worker: `results/tp82efaa2f_ab57_43ab_91b5_8c8ff0f411e4`. [Bằng chứng](batch.json), [log smoke](smoke_imports.log).

**Trạng thái và nhãn trên cửa sổ thật:** nạp lại kết quả worker mới để phát sự kiện hoàn tất và gọi callback đổi chế độ. Xác nhận kết quả và CurrentResult rỗng, CSV bị khóa, trạng thái trở về “Chưa chạy”. Kiểm tra bốn nhãn helper trực tiếp trong dữ liệu bảng UI; cửa sổ nguồn có 30 dòng và tab bộ sưu tập có năm dòng. Đã xem ảnh batch, trạng thái reset và helper sau khi bố cục render ổn định ở 1180 × 780.

[Bằng chứng](followups.json), [ảnh batch](batch-layout.png), [ảnh trạng thái đã sửa](status-reset.png), [ảnh helper](helper-status.png).

**Streaming:** STOMP, synthetic 48 mẫu, m=4, nhịp 0.15 giây. **25** kết quả trên các tiền tố đã hoàn tất đều khớp phép vét cạn độc lập; **35** lần quan sát đầu vào/hiển thị không dùng mẫu tương lai. Kết quả cuối **[21, 44]**, d_z **0.21370654662349192**. CSV và snapshot popup đúng 48 mẫu; timer được dọn. Số lượt hoàn tất tùy tốc độ tính/vẽ; lượt sau dùng tiền tố mới nhất theo hợp đồng streaming hiện tại.

Worker: `results/tpef423ec0_95c8_4634_be52_172a6879b6cd`. [Bằng chứng](stream.json), [CSV](stream-summary.csv), [ảnh đã xem](stream-completed.png).

**Dừng/buộc dừng:** yêu cầu hủy khi STAMP đang tính trả `cancelled`, exact=false. Lượt tiếp theo bấm dừng hai lần kết thúc worker thuộc lượt đó và trả `not_completed`, exact=false. Điều khiển được mở lại, timer được dọn.

Workers: `results/tpbcc2cb5f_919b_4006_bab8_8c6e0dbf6d49` và `results/tp61083abc_276c_4658_b0fa_aba2ee19bc17`. [Bằng chứng](stop.json).

## Kiểm tra mã, catalog và bảo toàn

- Chạy generator thật trong fixture metadata cô lập, chỉ đưa catalog về dự án sau khi xác nhận đúng bốn trường status thay đổi. Tập đường dẫn, thứ tự, credit và URL không đổi. `SOURCES.json` thật không bị ghi lại. [Bằng chứng](catalog_generation.json), [script](generate_catalog_fixture.py).
- Code Analyzer trên năm file MATLAB: không có lỗi cú pháp. Bốn thông báo trong hai file cũ khớp baseline (ALIGN/PROP/MSNU). Suite trạng thái mới không có thông báo sau khi bỏ bảy annotation NASGU thừa; bước cuối này chỉ xóa comment, không đổi biểu thức hay hành vi. Không chạy lại toàn bộ 41 test chỉ vì thay annotation; đã kiểm tra lại Code Analyzer của file mới. [Kết quả](static_analysis.json).
- Python AST của generator hợp lệ. Không còn assertion `==38` cũ trong UI/tools hiện hành.
- Đã xem toàn bộ patch có ý nghĩa so với backup, kể cả file test mới. Giữ kiểu xuống dòng của file hiện có; không sửa logic ngoài ba mục duyệt. [Diff](reviewed_changes.diff).
- **125 file nguồn, tích hợp, manifest và điều khiển được bảo vệ khớp SHA-256**; tập file trong `src` và `ui/integrations` không thêm/bớt. Bảy file backup đều khớp hash. [Bằng chứng](integrity_verification.json), [manifest backup](backup/manifest.json).
- **18 file báo cáo và ảnh lịch sử khớp SHA-256** sau kiểm chứng. Word/PDF trong thesis_output và ảnh cũ trong docs/images không bị ghi đè. [Bằng chứng](user_artifact_integrity.json).

Tiếp tục phương án backup thủ công đã được duyệt vì thư mục này không có Git; không khởi tạo Git hoặc tạo commit.

## Giới hạn

Kết quả xác nhận các trường hợp đã chạy, không bao phủ mọi tổ hợp dataset/m/seed hoặc xếp hạng hiệu năng thuật toán. Không băm lại toàn bộ dữ liệu nhiều GB; không có thao tác ghi dataset. Trong smoke lần này, khởi động MATLAB con có lúc vượt 90 giây; UI ghi rõ phần đó tách khỏi runtime thuật toán. Cơ chế khởi động worker không thay đổi trong phạm vi ba bản sửa.

Đợt này không rà soát lại nội dung học thuật của Word/PDF. Kết quả và ảnh trong ui_audit trước đó được giữ làm bằng chứng trước sửa; trạng thái sau sửa được ghi trong thư mục ui_sync_fixes này.

# Mã MATLAB public và dữ liệu motif discovery

Ngày tải đầu: **10/09/2026**. Bổ sung STOMP và sửa UI: **11/10/2026**.

Bộ nguồn được tải theo danh sách MOMP, STAMP, MASS và SCRIMP++.
Mỗi thuật toán nằm trong một thư mục riêng bên dưới `src/`;
dữ liệu nằm trong `dataset/`, chia thư mục theo bộ dữ liệu.
Nội dung các file từ nguồn public được giữ nguyên từng byte. Các bản MAT
chuyển định dạng được đánh dấu riêng, kèm hash và đường dẫn dữ liệu gốc.

## Chạy giao diện MATLAB

Tại thư mục này trong MATLAB:

```matlab
app = run_motif_demo;
```

Giao diện hiện có ba nhóm **MOMP, STAMP, STOMP**, mặc định MOMP v9. MASS
V2/V3/V4 nằm trong STAMP dưới dạng baseline exhaustive. SCRIMP/SCRIMP++
đã bỏ khỏi lựa chọn chạy; nguồn/kết quả cũ vẫn được lưu.

**Cập nhật 03/11/2026:** MOMP có v2, v3, v4, v5, v6 và v9; giữ v9_score
làm lựa chọn bổ sung. Nút **?** ở ô chọn bản, từng mục batch và thẻ kết quả
giải thích các bước, khác biệt, tham số, giới hạn và nguồn. Xem
[chi tiết tích hợp MOMP](ui/MOMP_VERSIONS.md) và
[bằng chứng kiểm chứng 28 tests, dữ liệu công khai, worker và UI](review_output/2026-11-03/momp_versions/COMPLETION.md).

Chọn dataset/m và chạy đơn hoặc batch. **Streaming chỉ bật khi Chạy đơn**:
phát lần lượt đúng **1 phần tử dataset mỗi nhịp**, mặc định **0,5 giây/mẫu**.
Ô **Nhịp (s)** chỉnh trước khi chạy. Tín hiệu mới ở mép phải, phần cũ trôi
đều sang trái trong cửa sổ cố định như màn hình điện tim. Thuật toán tìm
lại motif trên **toàn bộ dữ liệu đã nhận**. Khi tính chậm hơn
nhịp dữ liệu, lượt sau lấy prefix mới nhất; thẻ ghi rõ số mẫu đã xử lý và
độ trễ. Mỗi bản mã có thẻ A/B, runtime và popup các bước/checkpoint riêng.
**Dừng stream** giữ kết quả prefix hoàn tất gần nhất. Thanh kéo xem lại
sau khi phiên kết thúc hoặc dừng. Mặc định n=4096; n=0 dùng phần còn lại.
Xem [luồng realtime và phạm vi kiểm chứng](docs/REALTIME_IMPLEMENTATION.md).

**Trạng thái kiểm chứng 11/10/2026:** Đã chạy bản UI này bằng MATLAB
R2025a 25.1.0.2943329 cùng Signal Processing Toolbox 25.1: **19 tests đạt,
0 lỗi**; smoke UI, worker chạy đơn/batch, nhập dataset và hủy/buộc dừng đều
đạt. Đã xem giao diện thực và popup motif. MATLAB MCP cũng đã gọi được
R2025a qua client kiểm tra riêng; kết nối Codex đang mở cần nạp lại cấu hình.
Log và phạm vi kiểm tra nằm trong [báo cáo kiểm chứng](docs/UI_STOMP_VERIFICATION.md).

[Hướng dẫn UI](ui/README.md) · [Nguồn và sửa đổi tích hợp](ui/INTEGRATIONS.md) · [Kiểm chứng bản mới](docs/UI_STOMP_VERIFICATION.md) · [Kết quả lịch sử](docs/UI_VERIFICATION.md)

Đợt bổ sung theo hai báo cáo research đã thêm **20 file MATLAB gốc và 5 bộ
dataset đầy đủ**. UI đọc 71 bản MAT theo record/session, chọn kênh và đoạn
trực tiếp; nút **Nguồn & tác giả** có danh mục bản mã và DOI dataset.
Xem [chi tiết thêm mới, bỏ trùng và thứ tự ưu tiên](docs/RESEARCH_IMPORT.md).

**Cập nhật 04/11/2026:** đã loại 8 bản ngoài phạm vi khỏi src và danh mục;
nguồn & tác giả còn 30 mục. STAMP giữ self-join tuần tự làm mặc định cùng
MASS V2/V3/V4 exhaustive; Parfor chỉ tham khảo. Lỗi kiểm tra số học MASS ở
cặp bị loại đã được sửa; nội dung ? giải thích riêng bốn lựa chọn.
Xem [STAMP/MASS](ui/STAMP_MASS_VERSIONS.md).

## Cấu trúc

```text
src/
  MOMP/                  8 file Drive + 13 file GitHub trong github_699300b/
  STAMP/                 2 file: self-join tuần tự và self-join Parfor
  MASS/                  V2/V3/V4 · giữ trong nhóm STAMP trên UI
  STOMP/                 mstamp.m, mstamp_par.m, README tác giả · một bản UI 1D
  SCRIMP_plus_plus/       Nguồn UCR lưu trữ · không chạy trên UI hiện tại
  UCR_HundredQuestions/  39 file MATLAB ví dụ, chia theo bài thực hành gốc
dataset/
  MOMP/                  49 file, chia thành 27 thư mục bộ dữ liệu
  EOG/                   eog_sample.mat
  Penguin/               MP_first_test_penguin_sample.mat
  NYC_Taxi/              taxi_3_months.txt
  InsectEPG/              insectVolts.mat
  UCR_HundredQuestions/  15 file dữ liệu còn lại, chia theo bài thực hành gốc
  MIT_BIH_Arrhythmia/    raw/ + matlab/ (48 record)
  MIT_BIH_Long_Term_ECG/ raw/ + matlab/ (7 record)
  Electricity_Load_Diagrams/ raw/ + matlab/ (370 kênh)
  Household_Power/       raw/ + matlab/ (7 kênh)
  PAMAP2/                raw/ + matlab/ (14 session độc lập)
docs/
  UCR_HundredQuestions/  Tài liệu PDF và PowerPoint gốc
SOURCES.json             Nguồn, kích thước và SHA-256 của từng file
SOURCE_CATALOG.json      Tác giả, phiên bản, ưu tiên và trạng thái tích hợp
tools/                   Công cụ nhập, chuyển định dạng và kiểm tra nguồn
```

Đợt đầu có **127 file gốc**: 54 file `.m`, 68 file dữ liệu và 5 file tài liệu.
Phạm vi sau tinh gọn 04/11/2026: manifest còn **978 file**,
tổng **8,357,546,009 byte** và **68 file .m trong src/**. Các mục dữ liệu
được giữ nguyên; 8 file thuật toán đã bỏ được lưu riêng cùng hash phục hồi.
Số liệu không bao gồm archive cache, metadata của dự án hoặc kết quả chạy UI.

## Nguồn và phiên bản

| Thành phần | Nguồn |
| --- | --- |
| MOMP | [Trang dự án](https://sites.google.com/view/momp2024), [mã Drive](https://drive.google.com/drive/folders/13IGBrsxQXES8EXav6KGWo3NIunVvno3K), [GitHub của Maryam Shahcheraghi](https://github.com/maryam-shchgh/momp/tree/699300b25b6a13ce543c0fd88106f9c02a2ddc3a), [benchmark](https://drive.google.com/drive/folders/1aKjBtu88tuLpv4xaiYEfFm3ZUtfEYmh5) |
| STAMP | [Matrix Profile I](https://sites.google.com/site/icdmstamp); giữ 2 bản self-join, header credit Chin-Chia Michael Yeh |
| MASS | [Trang Abdullah Mueen / UNM](https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html); máy chủ trực tiếp không kết nối được, nên dùng bản lưu của chính các URL gốc tại Internet Archive |
| STOMP | [Kho mSTAMP của Chin-Chia Michael Yeh](https://github.com/mcyeh/mstamp/tree/b40961528493d369bf03d8b0fbc4be48201b2594); STOMP-based, tích hợp một chiều, credit và hash nguyên bản |
| SCRIMP++ lưu trữ và dữ liệu UCR | [Trang Matrix Profile / UCR](https://www.cs.ucr.edu/~eamonn/MatrixProfile.html) |
| Dataset bổ sung | [PhysioNet](https://physionet.org/) và [UCI](https://archive.ics.uci.edu/); tác giả, DOI và license từng bộ trong [dataset/README.md](dataset/README.md) |

[README của MASS](src/MASS/README.md) ghi rõ URL bản lưu và thời điểm lưu cho
từng phiên bản. [SOURCES.json](SOURCES.json) lưu nguồn của toàn bộ file,
kể cả đường dẫn gốc bên trong `HundredQuestions.zip`.

Toàn bộ **62 file** trong `HundredQuestions.zip` đã được giải nén và phân bổ vào
`src/`, `dataset/` và `docs/`. Thư mục `human` của benchmark MOMP có đủ
`1.mat` đến `22.mat` và `HumanY.txt`. File `.DS_Store` của macOS được bỏ qua
vì chỉ là metadata của Finder.

## Lưu ý khi sử dụng mã nghiên cứu gốc

- **MASS_V4 còn thiếu phụ thuộc `zNorm`**: file gốc gọi `zNorm(Q)` nhưng
  bộ nguồn thu thập được không chứa định nghĩa hàm này. Chi tiết nằm trong
  [README của MASS](src/MASS/README.md).
- STAMP gốc đặt exclusion zone là `round(m/4)`; SCRIMP++ gốc đặt
  `round(m)`. Cần thống nhất quy tắc này trước khi so sánh kết quả motif.
- SCRIMP++ là bản có GUI. Tác giả ghi rõ thời gian của công cụ này bao gồm
  overhead giao diện, nên không tương đương thời gian thuật toán trong bài báo.
- Các bài thực hành UCR có file trùng tên với mã chính, đặc biệt `MASS_V4.m`.
  Bản `MASS_V4.m` trong gói bài thực hành sử dụng FFT và có hai tham số;
  bản DCT trong `src/MASS/` có ba tham số. Chỉ thêm thư mục của thuật toán
  hoặc bài thực hành đang dùng vào MATLAB path để tránh gọi nhầm phiên bản.
- Dữ liệu của bài thực hành đã được chuyển sang `dataset/` theo yêu cầu.
  Các script gốc dùng đường dẫn tương đối cần được cấu hình đường dẫn dữ liệu
  phù hợp khi tích hợp. Các file thuật toán hiện giữ nguyên nội dung gốc.

## Kiểm tra đã thực hiện

- Đối chiếu kích thước và SHA-256 của cả 127 file sau khi đặt vào workspace.
- Sau bổ sung: đối chiếu đủ 983 file; 0 sai hash. Cả 127 file cũ và 10 file
  thuật toán tích hợp vẫn khớp hash trước khi nhập. Xem [import_integrity.json](ui/tests/import_integrity.json).
- Kiểm tra CRC của năm archive dataset mới; đối chiếu thêm 741 checksum do
  PhysioNet công bố. MATLAB đọc thử đủ 71 bản MAT; test đối chiếu byte ECG,
  dấu phẩy thập phân, NaN và 4 thuật toán trên record 100.
- Đối chiếu kích thước của toàn bộ file MOMP với metadata public trên Drive.
- Kiểm tra CRC thành công cho toàn bộ archive UCR.
- Kiểm tra header MATLAB của 57 file `.mat`; không có trang HTML bị lưu nhầm
  thành mã hoặc dữ liệu và không có file tải dở `.part`.
- Kiểm tra mã `.m` nằm trong `src/` và dữ liệu nằm trong `dataset/`.

Các kiểm tra tải ở trên xác nhận tính toàn vẹn của file. Sau đó đã chạy
diagnostic giới hạn bằng MATLAB R2026a qua MATLAB MCP: MOMP v9 và STAMP
self-join tìm cùng cặp trên một chuỗi tổng hợp nhỏ; MASS V2/V3 chạy được
một query. MOMP với một số m nhỏ và MASS V4 còn gặp lỗi tích hợp.
Chi tiết đầu vào, kết quả và giới hạn nằm trong
[đề xuất UI](docs/UI_PROPOSAL.md#diagnostic-thuật-toán-đã-chạy).
Các lỗi nguồn được xử lý trong bản tích hợp bên ngoài `src/`. Bộ kiểm tra
ứng dụng nằm trong `ui/tests/`, gồm oracle trực tiếp, dữ liệu public, UI và
worker thực tế. Không suy ra mọi phiên bản nguồn trong danh mục đều được
tích hợp hoặc runtime demo là runtime bài báo.

## Công cụ và giao diện demo

- [MATLAB MCP đã cài và các bước kiểm tra](docs/MATLAB_MCP_SETUP.md).
- [Thiết kế UI MATLAB, phạm vi tích hợp và kế hoạch kiểm chứng](docs/UI_PROPOSAL.md).

Ứng dụng nằm trong `ui/`, entry point `run_motif_demo.m`. Nguồn nghiên cứu
vẫn trong `src/`; kết quả và input snapshot được lưu theo lần chạy trong
`results/`. MATLAB MCP là công cụ phát triển bổ sung; app chạy trực tiếp
trong MATLAB.

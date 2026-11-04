# Lịch sử bổ sung từ hai báo cáo research

**Phạm vi hiện hành 04/11/2026:** 8 bản đã được loại theo yêu cầu; các bảng
bên dưới ghi lại lần nhập 10/09/2026, không phải danh mục file còn giữ.
Nguồn hiện hành ở SOURCE_CATALOG.json (30 mục); xem
[STAMP/MASS](../ui/STAMP_MASS_VERSIONS.md) và [MOMP](../ui/MOMP_VERSIONS.md).

Ngày đối chiếu và nhập: **10/09/2026**. Phạm vi: mã MATLAB của MOMP, STAMP
(bao gồm MASS), SCRIMP/SCRIMP++ và năm dataset được hai báo cáo đề xuất.
Các báo cáo AI được dùng làm đầu mối; nguồn tác giả, header, DOI, nội dung
file và checksum được kiểm tra trước khi ghi vào danh mục.

## Mã đã thêm

| Nhóm | Bổ sung | Nguồn và credit | Trạng thái |
| --- | --- | --- | --- |
| MOMP | **15 file .m** + README upstream trong `src/MOMP/github_699300b/` | [Kho Maryam Shahcheraghi](https://github.com/maryam-shchgh/momp/tree/699300b25b6a13ce543c0fd88106f9c02a2ddc3a), nhóm tác giả bài MOMP | Đã tải; các bản lịch sử/AB/helper mới chưa tích hợp thực thi |
| STAMP | **3 file .m**: general join, general join Parfor, anytime GUI | [Matrix Profile I](https://sites.google.com/site/icdmstamp); code credit **Chin-Chia Michael Yeh**, 26/01/2016 | Đã tải trong `ab_join/`, `anytime_gui/`; self-join cũ vẫn mặc định |
| MASS, thuộc nhóm STAMP trong UI | **2 file .m**: weighted, absolute | Trang UNM của **Abdullah Mueen**, qua bản lưu URL chính chủ; đầy đủ credit trong [README MASS](../src/MASS/README.md) | Đã tải trong `extensions/`; khoảng cách khác hợp đồng hiện tại nên chưa bật benchmark |
| SCRIMP / SCRIMP++ | Bản UCR đã có | Code gốc **Yeh/Keogh**, sửa SCRIMP++ bởi **Yan Zhu**; [UCR](https://www.cs.ucr.edu/~eamonn/interactiveMatrixProfileVer3_website.m) | Dùng chung nguồn; hai mode 2/3 đã có tích hợp UI |

MOMP mới gồm `momp.m`, `momp_v2.m`–`momp_v6.m`, `momp_v4_AB.m`,
`momp_v5_AB.m`, `ktip_v1.m`, `ktip_v2.m`, `mpx.m`, `mpx_v2_AB.m`,
`compile.m`, `findMotifs.m`, `genData.m`. Commit ghim:
`699300b25b6a13ce543c0fd88106f9c02a2ddc3a`.

README tác giả hướng dẫn `momp_v9`, nên **MOMP v9 vẫn là mặc định**. Giữ đúng
tên thật `momp.m` cho bản đầu, không tự đặt v1/v7/v8. `Ver3` trong tên GUI
UCR là phiên bản công cụ, không tạo thêm thuật toán độc lập “SCRIMP++ v3”.

Tác giả bài MOMP: Maryam Shahcheraghi, Chin-Chia Michael Yeh, Yan Zheng,
Junpeng Wang, Zhongfang Zhuang, Liang Wang, Mahashweta Das, Eamonn Keogh.
Metadata tách danh sách này khỏi người duy trì kho và người viết từng file.
`mpx_v2.m` có credit code/công thức **Kaveh Kamgar** trong header; các file
không nêu người viết riêng được ghi rõ tình trạng đó.

## Các mục trùng đã bỏ qua

- GitHub có **6 file trùng SHA-256** với bộ MOMP Drive đang có:
  `MASS_s2.m`, `cat_timeseris.m`, `momp_v9.m`, `momp_v9_global.m`,
  `mpx_v2.m`, `paa.m`. Giữ một file và thêm URL nguồn tương đương vào manifest.
- `findNN.m` đã có trong UCR HundredQuestions. Khối source của trang UNM
  `findNN.html` khớp sau khi khôi phục thay thế dấu `--` của MATLAB publish
  và chuẩn hóa khoảng trắng. Ghi là **trùng nội dung source đã chuẩn hóa**,
  không gắn nhãn byte-identical.
- `ktip_v1.m` và `compile.m` ở GitHub **khác byte** với file Drive cùng tên:
  giữ riêng theo nguồn/commit, không ghi đè.
  Tên hiển thị thêm hậu tố `Drive` hoặc `GitHub 699300b` để phân biệt ngay
  trong danh mục; tên hàm upstream không đổi.
- STAMP self-join/Parfor, MASS V2/V3/V4, SCRIMP++ UCR và các dataset cũ đã
  có nên không tải thêm bản sao chỉ vì được nhắc lại trong báo cáo.

Chi tiết 21 file mới (20 MATLAB + 1 README) và 7 quyết định bỏ trùng:
[SOURCE_IMPORT.json](SOURCE_IMPORT.json). Các bản MASS weighted/absolute
được lấy từ Internet Archive ngày 18/04/2024 vì live host UNM không kết nối
được; lưu cả URL UNM và URL snapshot, không coi là file mới nhất của máy chủ.

## Dataset đã thêm

| Bộ | Tác giả dataset | Bản MAT để chọn trong UI |
| --- | --- | ---: |
| MIT-BIH Arrhythmia | George Moody, Roger Mark | 48 record |
| MIT-BIH Long-Term ECG | George Moody | 7 record |
| Electricity Load Diagrams 2011–2014 | Artur Trindade | 1 file, 370 kênh khách hàng |
| Household Electric Power | Georges Hebrail, Alice Berard | 1 file, 7 kênh |
| PAMAP2 | Attila Reiss; bài giới thiệu cùng Didier Stricker | 14 session, mỗi session 52 kênh cảm biến |

Đã tải đầy đủ năm archive. Có **764 file raw**, gồm cả annotation, header
và tài liệu đi kèm; không hiểu số này là số record tín hiệu. Có **71 bản MAT
v7.3** chuyển định dạng, kèm sidecar JSON ghi hash nguồn, kênh, đơn vị và
phiên bản công cụ chuyển. [dataset/README.md](../dataset/README.md) chứa DOI,
license, cấu trúc thư mục và chính sách giữ dữ liệu của từng bộ.

Không nối record/session hoặc cột khách hàng. ECG giữ số đếm ADC; dữ liệu
text giữ thứ tự hàng, NaN, timestamp/label và giá trị zero của publisher.
UI đọc đúng kênh và đoạn bằng `matfile`; không tải cả file vào RAM khi chỉ
chọn 4096 mẫu. Việc chọn đoạn phục vụ demo được ghi rõ `Đầu`, `n`, `Cột`.

## Tên và thứ tự

- Bốn nhóm UI: **MOMP → STAMP → SCRIMP → SCRIMP++**. MASS nằm trong STAMP,
  còn đường dẫn `src/MASS/` được giữ để tránh đổi tham chiếu đang dùng.
- Kho nguồn ưu tiên bản mặc định/tích hợp, rồi bản lịch sử, rồi helper;
  thứ tự phiên bản theo nhãn tác giả. Có 36 mục `.m` có đường dẫn duy nhất.
- Dataset: Synthetic đứng đầu để mở demo ổn định; **MIT-BIH record 100 là
  public đầu tiên**, tiếp theo các mẫu UCR dễ demo, benchmark MOMP, các
  record ECG còn lại, điện năng và PAMAP2. Cùng ưu tiên thì sắp theo tên.
  Đây là thứ tự phục vụ dự án, không phải số đo độ phổ biến toàn cầu.
- Tên hiển thị nêu bộ/record/session; sửa lỗi chính tả tên hiển thị như
  `Spainish` → `Spanish`. Giữ nguyên tên hàm/file upstream để không phá
  MATLAB path hoặc lời gọi hàm. Thư mục mới có tên bộ dữ liệu rõ ràng.
- Tác giả gốc của từng chuỗi thuộc benchmark MOMP/UCR cũ chưa được xác minh
  riêng. UI nói rõ điều này và ghi nhóm tuyển chọn/phân phối; không gán
  các chuỗi đó cho tác giả thuật toán.

Nút **Nguồn & tác giả** cho xem nguồn kết quả hiện tại, danh mục file đã tải,
URL download/commit/credit và DOI của năm bộ mới. Trạng thái nguồn đã tải
và trạng thái thực thi UI là hai thông tin riêng. Tám bản tích hợp đang
chạy được vẫn là v9/v9_score, STAMP, MASS V2/V3/V4 exhaustive, SCRIMP và
SCRIMP++; đợt nhập này không thay lõi thuật toán.

## Kiểm chứng

- **983 file** trong manifest khớp kích thước và SHA-256; **0 mismatch**.
  Tổng **8.357.598.226 byte** (8,36 GB / 7,78 GiB), chưa tính cache archive,
  metadata dự án và kết quả chạy. Có 74 file `.m` trong `src/`.
- **127 file cũ** giữ nguyên hash. Mười file thuật toán tích hợp và nguồn
  được tham chiếu trong `ui/integrations/manifest.json` cũng khớp hash.
- CRC của năm archive đạt; hai bộ PhysioNet còn được đối chiếu **741**
  checksum do publisher công bố (704 + 37). UCI không có publisher checksum
  riêng trong metadata đã tải; checksum local và CRC được ghi rõ.
- `ui/tests/run_checks.m`: **17 passed, 0 failed, 0 incomplete**, MATLAB
  R2026a Update 5. Đọc thử đủ 71 đoạn MAT mặc định, giải mã độc lập WFDB 212
  để so byte ECG, đối chiếu decimal comma, NaN và hàng dữ liệu raw,
  kiểm tra chọn biến/kênh/biên, cùng bộ regression thuật toán trước đây.
- MIT-BIH record 100, kênh MLII, đoạn 1:4096, m=180: cả bốn nhóm tìm cặp
  **[660, 3280]**, d_z ≈ **0,948353720809**. Đây là kiểm tra trên một đoạn;
  chưa benchmark toàn bộ các record lớn hoặc đo xếp hạng tốc độ tổng quát.

Chi tiết số liệu: [import_integrity.json](../ui/tests/import_integrity.json).
Kiểm tra UI và hình từ MATLAB: [UI_VERIFICATION.md](UI_VERIFICATION.md).

## Công cụ nhập và tái tạo MAT

`tools/import_public_datasets.py` tải archive, kiểm tra CRC/hash rồi giữ raw.
`tools/prepare_public_datasets.py` chuyển từng record/session; yêu cầu môi
trường Python riêng với [dataset-requirements.txt](../tools/dataset-requirements.txt).
Môi trường đã dùng trên máy này: `%LOCALAPPDATA%/MompLab/dataset-tools/`.
App chạy từ dữ liệu đã chuẩn bị nên không cần Python lúc demo.

`tools/refresh_public_catalogs.py` đồng bộ metadata/danh mục. Nếu chỉ sửa
gợi ý cột hoặc vị trí bắt đầu, công cụ chuẩn bị cập nhật sidecar, giữ nguyên
byte MAT. `tools/verify_public_import.py --baseline <manifest-cu.json>`
kiểm tra hash và tính nhất quán; không chạy thuật toán nghiên cứu.
`tools/import_public_code.py` nhận staging đã kiểm chứng có `code_stage.json`;
commit và URL từng file đã được lưu trong manifest để truy nguyên.

Các nguồn ngoài phạm vi hai báo cáo vẫn nằm trong
[PUBLIC_MATLAB_VARIANTS.md](PUBLIC_MATLAB_VARIANTS.md), có trạng thái riêng;
không coi một link nghiên cứu là mã đã tải hay phiên bản đã benchmark.

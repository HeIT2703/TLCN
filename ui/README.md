# MOMP Lab · MATLAB

Tại thư mục gốc dự án, chạy:

```matlab
app = run_motif_demo;
```

UI có **MOMP, STAMP, STOMP**, mặc định MOMP v9. Brute Force là chuẩn
đối chiếu trong Batch. STAMP có bản self-join dùng MASS V1 và các bản
thay distance profile bằng MASS V2/V3/V4. Mã SCRIMP++ được lưu để tham khảo.

## Cách demo

1. Chọn dataset, biến MAT, cột/kênh, vị trí **Từ** và độ dài **n**. Mặc
   định dùng **Synthetic**, n=4096. n=0 đọc từ **Từ** tới hết file.
   Với dữ liệu công khai, tải tệp cần dùng theo
   [hướng dẫn Git LFS](../README.md#tải-mã-nguồn-và-dữ-liệu-git-lfs) trước khi nhấn **Nạp**.
   Các bộ **★ in đậm** là bộ ưu tiên khi trình bày (danh sách trong
   `+motifdemo/featuredDatasets.m`); dấu ★ chỉ là hiển thị, không đổi
   `SOURCES.json`, thứ tự hay dữ liệu. Sau khi **Nạp**, dòng thông tin ghi
   đoạn đã chọn, kênh/đơn vị và, nếu manifest có `samplingHz`, tần số lấy
   mẫu và độ dài đoạn. Có thể kéo thanh trượt hoặc bấm bản đồ toàn chuỗi để
   xem dữ liệu ngay khi chưa chạy (chế độ offline).
2. Nhập **m** rồi chọn **Chạy đơn**, **Batch thuật toán** hoặc **Batch phiên
   bản**. Batch thuật toán chọn một bản mỗi nhóm. Batch phiên bản chọn
   nhiều bản trong cùng nhóm. Cả hai chạy Brute Force trước để đối chiếu
   kết quả và tính hệ số tăng tốc, sau đó hoàn tất số lần lặp của từng mục
   theo thứ tự hiển thị. Bấm **?** cạnh bản mã hoặc nhãn **Chạy tuần tự**
   để xem cách tính. Runtime trung vị chỉ tính thời gian chạy thuật toán.
   Các bước khởi động MATLAB, nạp dữ liệu và vẽ UI nằm ngoài thời gian đó.
3. **Streaming** chỉ bật trong **Chạy đơn**. Mỗi nhịp nhận một mẫu dữ liệu,
   mặc định **0,5 giây/mẫu**. **Nhịp (s)** điều khiển phát lại và giữ nguyên
   tần số lấy mẫu gốc. Tín hiệu mới xuất hiện ở mép phải, phần cũ trôi sang
   trái. Cửa sổ hiển thị mặc định 64 mẫu. Thẻ motif chờ đến khi có hai đoạn
   hợp lệ theo vùng loại trừ.

   - **Gia tăng chính xác** là chế độ mặc định. Bộ máy cập nhật cặp motif
     khi có mẫu mới. Có thể đặt **Giới hạn mẫu** để tìm trong cửa sổ trượt
     gồm các mẫu mới nhất. **Cửa sổ** bên cạnh chỉ chỉnh phạm vi đồ thị.
   - **Tính lại bằng worker** dùng thuật toán và phiên bản đang chọn, tính
     lại trên toàn bộ phần dữ liệu đã nhận. Nếu lượt tính vượt quá một nhịp,
     lượt sau lấy phần dữ liệu mới nhất đã nhận.
4. Trước khi chạy, vùng thẻ liệt kê các job sẽ chạy theo thứ tự tuần tự,
   kèm ghi chú bản mã và nút **?**. Nhấn Chạy. Mỗi job có thẻ A/B riêng và
   trạng thái Chờ/Đang tính/Exact. Dòng đầu thẻ ghi vị trí A/B theo file,
   khoảng cách B − A và thời gian t = (chỉ số − 1)/fs tính từ đầu file khi
   manifest có fs (không đoán fs từ tên file). **Chạy đơn**: thẻ có ba ô
   *A gốc*, *B gốc* (cùng thang biên độ, trục chỉ số theo file) và *Chồng
   A/B* căn 1:m. Thẻ đang được biểu đồ theo dõi có viền đậm. Dòng tóm tắt
   cho biết số job exact và các job có cùng cặp A/B hay không. Ô **Xem: Bảng
   vị trí & thời gian** đổi sang bảng: thuật toán, trạng thái, A, B, khoảng
   cách, t_A, t_B, d_z, r, runtime; chọn một hàng để biểu đồ chuyển tới cặp
   đó.
   Cặp hiện trong lúc tính là tạm thời. Khi xong, thẻ ghi vị trí A/B,
   d_z, tương quan r và runtime (median nếu lặp). Runtime worker startup,
   nạp dữ liệu và vẽ UI được tách khỏi runtime tính. Realtime ghi rõ
   số mẫu đã xử lý, nhịp và độ trễ. Với chế độ gia tăng có giới hạn mẫu,
   kết quả chính xác áp dụng cho cửa sổ tính tại thời điểm đó. Trong Batch,
   bảng còn có cột **Khớp Brute Force** và **× Brute Force**.
5. A là đường **đỏ nét liền**, B là đường **xanh đậm nét đứt** (màu và kiểu
   nét cùng phân biệt; cặp màu đã kiểm tra cho người mù màu).
   Bật/tắt **Chồng A/B** và **Z-normalize** để đổi cách vẽ trên tất cả thẻ.
   Khi tắt chồng, thẻ vẫn có A và B tách riêng, cùng thang biên độ. Phép tìm
   motif luôn dùng z-normalize, không thay theo checkbox hiển thị.
6. Khi có kết quả, biểu đồ chuỗi thời gian tự canh khung: thấy cả A và B
   nếu vừa Cửa sổ, nếu không thì canh giữa A. Vùng motif được tô nền (A
   đỏ, B xanh) kèm nhãn vị trí và thời gian; motif nằm ngoài khung có mũi
   tên ở mép (ví dụ **B 2801 →**). Dải **bản đồ toàn chuỗi** dưới biểu đồ
   vẽ toàn bộ đoạn đã chọn, ô xám là phần đang xem, hai vạch là A và B;
   bấm vào dải để nhảy tới vị trí đó. Kéo thanh ngang để xem theo từng cửa
   sổ (sau khi Nạp ở chế độ offline, hoặc khi phiên tính kết thúc/đã dừng).
   **Cửa sổ** là số mẫu nhìn thấy, không đổi input. **Tới A / Tới B** đưa
   khung xem tới từng motif; **Xem A+B** chỉnh Cửa sổ vừa đủ thấy cả hai.
   Streaming chỉ vẽ phần dữ liệu đã nhận, kể cả trên bản đồ toàn chuỗi.
7. Bấm biểu đồ hoặc **Chi tiết** của thẻ: popup riêng của bản mã đó hiện A,
   B trên chỉ số theo file, overlay căn 1:m, các bước thuật toán và lịch sử
   checkpoint đo thực. Chọn bước để đọc giải thích; kéo mốc để xem cặp tạm
   thời và best-so-far. Không coi các bước khái niệm là log từng phép tính.
   Với realtime, popup giữ đúng input của nhịp đã chọn; bấm Chi tiết lần
   nữa mở nhịp mới nhất. Các bước cũng ghi số mẫu đã nhận của lượt đó.

**Dừng stream** dừng nhận thêm mẫu và yêu cầu hủy tính tại checkpoint;
chế độ batch dùng nút **Dừng tính**. Lần hai (**Buộc dừng**) chấm dứt đúng
process tree của phiên. Lượt chưa xong không được ghi exact. Realtime giữ
kết quả prefix hoàn tất gần nhất, ghi rõ N mẫu; lỗi/hủy lượt mới không xóa
kết quả đó. Nhận hết dataset sẽ tính lượt cuối rồi tự kết thúc. Đổi
dataset/m/bản mã hoặc chạy mới dọn popup cũ. Đổi chế độ, bản mã, m
hoặc lựa chọn batch cũng xóa kết quả, khóa Xuất CSV và đặt trạng thái
về **Chưa chạy**; thông báo hoàn tất/xuất của lượt cũ không còn hiển thị.

Màn hình chính không có biểu đồ runtime (dễ bị đọc như benchmark); mỗi thẻ
và bảng có runtime của lượt chạy. Popup Chi tiết vẫn chứa A gốc, B gốc,
chồng A/B, các bước và đường lịch sử checkpoint (chỉ nối các mốc có cặp
hợp lệ).

### Nút ? để giải trình

Ngoài **?** của từng bản mã, mỗi vùng có một nút **?** mở cửa sổ giải thích
bằng tiếng Việt (`+motifdemo/conceptHelp.m`): bài toán (self-join,
z-normalize, exclusion floor(m/2), d_z, r, d_z² = 2m(1 − r)), độ dài m, chọn
dữ liệu/thời gian, cách đọc biểu đồ, so sánh A/B, bảng vị trí & thời gian và
streaming. Cửa sổ được dùng lại theo chủ đề và đóng cùng ứng dụng; cửa sổ
**Nguồn & tác giả** cũng chỉ mở một lần và đóng cùng ứng dụng.

## Mã gốc và nguồn

Từ 10/12/2026 MOMP Lab chỉ chạy **mã gốc của tác giả**, qua lớp bọc
`integrations/ORIGINAL/run_original.m`. Thực nghiệm Chương 5 dùng chính lớp
bọc này. Lớp bọc chỉ làm các việc sau:

- kiểm tra dữ liệu (không biến đổi chuỗi);
- đặt đường dẫn tới đúng file gốc;
- chặn phần in và vẽ của tác giả;
- đo đúng lệnh gọi hàm gốc;
- đọc kết quả.

Mọi thuật toán dùng cùng vùng loại trừ |i − j| > floor(m/2). Các chỗ sửa tối
thiểu trong mã gốc (vùng loại trừ chung; ba lỗi của MOMP v9) được ghi ở
[integrations/ORIGINAL/README.md](integrations/ORIGINAL/README.md) và
`integrations/ORIGINAL/patches/`. Các file trong `src/` giữ nguyên từng byte.

| Nhóm | Bản chạy trên UI | Nguồn |
| --- | --- | --- |
| MOMP | v9 · mã gốc (`momp_v9.m`; cần m ≥ 128, chia hết cho 64) | Maryam Shahcheraghi và nhóm MOMP |
| STAMP | MASS V1 (`Time_series_Self_Join_Fast.m`), MASS V2/V3/V4 (cùng vòng lặp STAMP gốc, chỉ thay MASS) | Chin-Chia Michael Yeh; Abdullah Mueen và cộng sự; Sheng Zhong |
| STOMP | mSTAMP 1D · mã gốc (`mstamp.m`) | Chin-Chia Michael Yeh, kho mcyeh/mstamp |
| MPX | `mpx_v2.m` (không sửa) | Kaveh Kamgar, đi kèm kho MOMP |
| Brute Force | Hai vòng lặp theo định nghĩa (`bf_pure_2loop.m`), chạy đầu trong Batch | Mã của nhóm |

Mã gốc không có điểm dừng giữa chừng. Vì vậy giao diện chỉ báo đang chạy hoặc
đã xong, và nút **Dừng** tắt tiến trình tính toán. Streaming (gia tăng chính
xác) là bộ máy riêng của nhóm và giữ nguyên.

Các bản tích hợp trước đây (MOMP v2–v6, v9 GPU, v9_score và các adapter trong
`integrations/MOMP`, `STAMP`, `STOMP`, `MASS`, `GPU`) không còn trên giao diện.
Các file này vẫn để trong repo để tham khảo. Nút **?** cạnh ô chọn bản, từng mục
batch và thẻ kết quả mở giải thích bằng tiếng Việt: các bước, chỗ sửa, tham số,
giới hạn và nguồn.

Nút **Nguồn & tác giả** hiển thị nguồn, trạng thái tích hợp và danh mục
dữ liệu. Các hàm `ktip_v1`, `ktip_v2`, `mpx_v2` và `paa` dùng trong MOMP
được ghi nhãn là hàm hỗ trợ.
Xuất CSV giữ số liệu; result MAT
có source hash, input metadata, runtime từng lần và trace. Trace của batch
lặp là lần cuối, có số lần và runtime riêng, không phải trace của median.

STAMP dùng cùng vòng lặp self-join cho bốn lựa chọn. Bốn bản khác nhau ở
hàm tính distance profile. Nút **?** giải thích công thức, thứ tự query,
tham số k, Seed và nguồn. Bản self-join Parfor được lưu để tham khảo.
Xem [các phiên bản STAMP/MASS](STAMP_MASS_VERSIONS.md).

## Dữ liệu và quy tắc tính

Synthetic đứng đầu để demo nhanh; MIT-BIH record 100 đứng đầu dataset
public. Các mục cùng ưu tiên xếp theo tên. UI đọc 71 bản MAT mới theo đoạn
bằng matfile. Timestamp/nhãn lưu riêng, không bị chọn làm tín hiệu mặc định.
ECG dùng ADC counts. Không âm thầm nội suy/bỏ NaN hay ghép record. Runner từ
chối đoạn chứa NaN/Inf; mã gốc không nhận đoạn có subsequence hằng (độ lệch chuẩn 0) nên
lớp bọc báo lỗi thay vì sửa dữ liệu. Chi tiết tác giả/DOI/đơn vị
ở [dataset/README.md](../dataset/README.md).

Các thuật toán dùng cùng T, m, population z-normalization, exclusion
abs(i-j)>floor(m/2) và seed. Có ties thì cặp index có thể khác mà cùng d_z
tối ưu. Không kết luận tốc độ bài báo từ một lần demo có instrumentation.

## Môi trường và kiểm tra

Ứng dụng được kiểm tra trên MATLAB R2025a cho Windows. Các lượt chạy qua
worker cần quyền khởi động tiến trình MATLAB con và ghi vào `results/`.
MASS V4 cần `dct` từ Signal Processing Toolbox. Mọi thuật toán chạy trên CPU
trong MATLAB.

### Kiểm chứng tự động

Bộ kiểm thử tại `ui/tests/` xác minh đồng bộ chuẩn đối chiếu Brute Force, các biến thể MOMP/STAMP/MASS/STOMP, chế độ GPU fallback và bộ máy streaming gia tăng (`testBruteForce.m`, `testIncrementalMotif.m`, `testAlgorithms.m`, `testMassCandidateMask.m`).

### Chạy lại các kiểm tra

Tải toàn bộ dữ liệu bằng `git lfs pull` và chạy các lệnh sau tại thư mục gốc của repo.

```matlab
addpath(pwd)
run('ui/tests/run_checks.m')
run('ui/tests/smoke_ui.m')
addpath('ui/tests')
smoke_async
smoke_imports
smoke_force_stop
smoke_realtime
smoke_smoothing
```

Các kiểm thử bao gồm oracle độc lập, profile STOMP, dataset công khai,
trạng thái UI, popup, worker, hủy và dọn timer. Hai bộ
[`testBruteForce.m`](tests/testBruteForce.m) và
[`testIncrementalMotif.m`](tests/testIncrementalMotif.m) kiểm tra riêng
chuẩn đối chiếu trong Batch và streaming gia tăng.
Các bài smoke test ghi ảnh vào `results/smoke-images/`. Dùng `smoke_imports(out)`
để chỉ định thư mục ảnh riêng. Xem [tích hợp](INTEGRATIONS.md#đo-thời-gian-và-khả-năng-tái-lập)
để biết cách worker ghi thời gian và kết quả trên phần dữ liệu đã nhận.

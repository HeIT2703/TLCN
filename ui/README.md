# MOMP Lab · MATLAB

Tại thư mục gốc dự án, chạy:

```matlab
app = run_motif_demo;
```

UI hiện có **MOMP, STAMP, STOMP**, ưu tiên MOMP v9. MASS V2/V3/V4 là baseline
exhaustive thuộc nhóm STAMP. SCRIMP/SCRIMP++ đã bỏ khỏi lựa chọn thực thi;
nguồn và kết quả lịch sử vẫn được giữ.

## Cách demo

1. Chọn dataset, biến MAT và cột/kênh; chọn Từ và n. Mặc định n=4096 là
   đoạn demo có ghi rõ. n=0 đọc từ Từ tới hết file, không tự lấy mẫu ít hơn.
   Các bộ **★ in đậm** là bộ ưu tiên khi trình bày (danh sách trong
   `+motifdemo/featuredDatasets.m`); dấu ★ chỉ là hiển thị, không đổi
   `SOURCES.json`, thứ tự hay dữ liệu. Sau khi **Nạp**, dòng thông tin ghi
   đoạn đã chọn, kênh/đơn vị và, nếu manifest có `samplingHz`, tần số lấy
   mẫu và độ dài đoạn. Có thể kéo thanh trượt hoặc bấm bản đồ toàn chuỗi để
   xem dữ liệu ngay khi chưa chạy (chế độ offline).
2. Nhập m, chọn Chạy đơn / Batch thuật toán / Batch phiên bản. Batch thuật
   toán chọn một bản mỗi nhóm; mặc định MOMP, STAMP, STOMP. Batch phiên bản
   có MOMP v2/v3/v4/v5/v6/v9 và v9_score bổ sung, hoặc STAMP
   self-join/MASS V2/V3/V4 exhaustive. Bấm **?** cạnh từng bản để đọc giải thích.
   Cả hai chế độ batch đều ghi **Chạy tuần tự**: hoàn tất một mục (đủ số lần
   lặp) rồi mới sang mục kế tiếp theo thứ tự hiển thị. Nút **?** cạnh nhãn
   này giải thích thứ tự chạy, runtime/trung vị và việc tách thời gian
   khởi động/nạp dữ liệu/vẽ UI. Tuần tự giữa các thuật toán không đồng
   nghĩa ép MATLAB một luồng CPU; ứng dụng chưa áp dụng giới hạn đó.
3. **Streaming chỉ dùng trong Chạy đơn**, với một thuật toán và một bản mã.
   Chọn batch sẽ tự tắt và khóa streaming. Mỗi nhịp nhận đúng **1 phần tử**
   dataset; **Nhịp (s)** mặc định **0,5**, có thể chỉnh trước khi chạy
   (ví dụ 0,1 để nhanh hơn, 1 để chậm hơn). Đây là thời gian phát demo,
   không tự đổi timestamp hoặc sampling rate gốc. Khi bật streaming,
   cửa sổ mặc định 64 mẫu; có thể chỉnh số mẫu nhìn thấy trước khi Chạy.
   Tín hiệu mới xuất hiện ở mép phải, phần cũ trôi đều sang trái trên lưới
   đứng yên như màn hình điện tim. Trước khi đủ 2*m mẫu hoặc có hai đoạn
   hợp lệ, biểu đồ vẫn chạy nhưng motif chờ. Với nhịp 0,5 s, thu đủ 2*m
   mất m giây (m=128: khoảng 128 s, chưa tính thời gian tính).
   Nét nối được vẽ dần sau khi hai mẫu đã đến, nên đầu nét trễ tối đa một
   nhịp so với số mẫu đã nhận; không đọc mẫu tương lai. Dữ liệu tìm motif
   luôn giữ nguyên giá trị. Nét vẽ được tái sử dụng để hạn chế giật.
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
   **Exact trên N mẫu**, nhịp và độ trễ; exact áp dụng cho prefix đó.
   Streaming chỉ có một job. Nếu thời gian tính dài hơn nhịp phát, lượt
   sau dùng prefix mới nhất đã đến, không tích lũy hàng đợi các mốc cũ.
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

## Bản tích hợp và nguồn

| Nhóm | Bản chạy trên UI | Nguồn |
| --- | --- | --- |
| MOMP | v2, v3, v4, v5, v6, v9 (mặc định); v9_score bổ sung | Maryam Shahcheraghi và nhóm MOMP |
| STAMP | Self-join; MASS V2/V3/V4 exhaustive | Chin-Chia Michael Yeh; nhóm Abdullah Mueen / Sheng Zhong |
| STOMP | mSTAMP 1D · tích hợp | Chin-Chia Michael Yeh, kho mcyeh/mstamp |

Mỗi phiên bản MOMP có adapter theo nguồn, dùng chung hợp đồng self-join;
giữ lịch downsampling, khởi tạo, refinement, nối vùng và KTIP tương ứng.
Xem [chi tiết phiên bản](MOMP_VERSIONS.md). Nút **?** cạnh ô chọn bản,
từng mục batch và thẻ kết quả mở giải thích bằng tiếng Việt, gồm các bước,
khác biệt, tham số, giới hạn và nguồn. Batch chia nhiều hàng và cuộn dọc
kết quả khi chạy nhiều bản.

STOMP dùng mã tác giả `mstamp.m` trong một chiều, giữ FFT khởi tạo và
truy hồi tích vô hướng. Tên UI không ngụ ý một release MATLAB STOMP riêng
của Matrix Profile II. `mstamp_par.m` đã tải nhưng chưa tích hợp quản lý
pool. Không tạo số v1/v2 cho các sửa đổi UI. Bản gốc ở src/STOMP nguyên byte;
adapter ở ui/integrations/STOMP. URL, commit, tác giả và SHA-256 trong
SOURCES.json; các thay đổi được ghi ở [INTEGRATIONS.md](INTEGRATIONS.md).
Nút **?** của STOMP giải thích sáu bước, công thức truy hồi, vai trò Seed,
nguồn mSTAMP, các điều chỉnh và giới hạn. Phần các bước sau khi chạy dùng
cùng nội dung, kèm số hàng FFT/truy hồi của lượt chạy. Xem
[STOMP trong phạm vi chuyên ngành](STOMP.md).

Nút **Nguồn & tác giả** có danh mục 30 mục code và nguồn dataset. Bản lưu
trữ/chưa tích hợp có trạng thái riêng. Ngoài sáu bản MOMP chính và v9_score
đã liệt kê, các bản MOMP còn lại, AB-join và helper không tự được coi là
lựa chọn chạy. Bốn nguồn helper `ktip_v1`, `ktip_v2`, `mpx_v2` và `paa`
có bản tích hợp dùng trong MOMP được ghi nhãn riêng là hàm hỗ trợ, không
chạy độc lập; các bản helper lịch sử khác giữ trạng thái nguồn tham khảo.
Xuất CSV giữ số liệu; result MAT
có source hash, input metadata, runtime từng lần và trace. Trace của batch
lặp là lần cuối, có số lần và runtime riêng, không phải trace của median.

STAMP giữ bốn lựa chọn hiện tại: self-join, MASS V2/V3/V4 exhaustive.
Nội dung ? giải thích riêng cách tính profile, lịch query, k, Seed, giới hạn
và nguồn; xem [STAMP_MASS_VERSIONS.md](STAMP_MASS_VERSIONS.md). Tám bản ngoài
phạm vi đã bỏ khỏi src và danh mục; self-join Parfor tiếp tục chỉ tham khảo.

## Dữ liệu và quy tắc tính

Synthetic đứng đầu để demo nhanh; MIT-BIH record 100 đứng đầu dataset
public. Các mục cùng ưu tiên xếp theo tên. UI đọc 71 bản MAT mới theo đoạn
bằng matfile. Timestamp/nhãn lưu riêng, không bị chọn làm tín hiệu mặc định.
ECG dùng ADC counts. Không âm thầm nội suy/bỏ NaN hay ghép record. Runner từ
chối đoạn chứa NaN/Inf và loại subsequence hằng. Chi tiết tác giả/DOI/đơn vị
ở [dataset/README.md](../dataset/README.md).

Các thuật toán dùng cùng T, m, population z-normalization, exclusion
abs(i-j)>floor(m/2) và seed. Có ties thì cặp index có thể khác mà cùng d_z
tối ưu. Không kết luận tốc độ bài báo từ một lần demo có instrumentation.

## Môi trường và kiểm tra

Đã kiểm chứng bằng MATLAB R2025a 25.1.0.2943329 cùng Signal Processing
Toolbox 25.1 tại `C:\Program Files\MATLAB\R2025a`, với
uifigure/uigridlayout/uiaxes. Worker riêng qua .NET trên Windows giữ UI
responsive; cần quyền khởi chạy phiên MATLAB con và ghi results. MASS V4
cần dct (Signal Processing Toolbox). App không cần Python, trình duyệt
hoặc MCP để mở.

**Ngày 11/10/2026:** 19 tests đạt, 0 Failed, 0 Incomplete; smoke UI,
worker đơn/3 nhóm/4 bản STAMP, nhập dataset và hủy/buộc dừng đều đạt.
Đã xem cửa sổ thật ở kích thước 1180×780 và popup motif. Lỗi giấy phép
R2026a ở lần thử trước được giữ trong log lịch sử. Xem
[trạng thái kiểm chứng](../docs/UI_STOMP_VERIFICATION.md).

**Ngày 03/11/2026:** sau khi thêm MOMP v2-v6 và trợ giúp từng bản,
**28/28 tests đạt**, không Failed/Incomplete. Sáu bản MOMP trả cùng cặp và
khoảng cách trên ba đoạn EOG, Penguin và MIT-BIH (n=4096). Batch qua worker
chạy đủ sáu bản, hai lần mỗi bản; đã xem ảnh UI ở 1460×900, 1180×780 và
bốn tab trợ giúp. Bằng chứng và giới hạn kiểm chứng ở
[bản ghi tích hợp MOMP](../review_output/2026-11-03/momp_versions/COMPLETION.md).

**Ngày 04/11/2026:** sau khi tinh gọn 8 bản nguồn và sửa kiểm tra ứng viên
MASS, **34/34 tests đạt**, không Failed/Incomplete. MASS V2 chạy self-join
trên 32768 mẫu Stator với m=512, khớp STOMP. Worker chạy đủ bốn lựa chọn
STAMP/MASS, hai lần mỗi lựa chọn trên MIT-BIH record 100 (4096 mẫu, m=180),
cùng cặp [660, 3280] và khoảng cách 0.948353720809. Đã xem UI ở hai kích
thước và trợ giúp riêng từng bản. Kiểm tra hash của 86 file nguồn/bản tích
hợp còn giữ và kiểm tra nhập nguồn cô lập đều đạt. Xem
[bản ghi tinh gọn STAMP/MASS](../review_output/2026-11-04/stamp_cleanup/COMPLETION.md).

**Trợ giúp STOMP, ngày 04/11/2026:** đã mở rộng bốn tab và đồng bộ sáu
bước với cửa sổ kết quả. Hai suite liên quan đạt **14/14 tests**; nút ?
ở bốn vị trí mở đúng nội dung. Chạy MIT-BIH record 100, kênh 1, 4096 mẫu,
m=180 trả [660, 3280], d_z=0.948353720809; profile và cặp không đổi với
Seed 21/777. Đã xem năm ảnh native và kiểm tra 92 hash được bảo vệ.
Không thay công thức, mã nguồn, catalog hoặc version bản tích hợp.
Xem [bản ghi trợ giúp STOMP](../review_output/2026-11-04/stomp_help/COMPLETION.md).

**Nâng cấp trình bày, ngày 04/11/2026:** dải tô và mũi tên chỉ vị trí A/B,
bản đồ toàn chuỗi, Xem A+B, thẻ Chạy đơn ba ô (A gốc, B gốc, chồng), bảng vị
trí & thời gian, dataset ★, các nút ? giải thích khái niệm; sửa vòng đời cửa
sổ Nguồn & tác giả và đường lịch sử đo trong popup. 8 suite đạt **51/51**
(thêm `testMainView`); worker thật cho MIT-BIH record 100, m=180 vẫn trả
[660, 3280], d_z=0.948353720809; streaming, dừng và buộc dừng đạt. Không
đổi thuật toán, worker, catalog hay schema CSV. Xem
[bản ghi nâng cấp UI](../review_output/2026-11-04/ui_upgrade/COMPLETION.md).

Để chạy lại các kiểm tra:

```matlab
run('ui/tests/run_checks.m')
run('ui/tests/smoke_ui.m')
addpath('ui/tests')
smoke_async
smoke_imports
smoke_force_stop
smoke_realtime
smoke_smoothing
```

Tests gồm oracle độc lập, full profile STOMP, hủy, trace giới hạn, dataset
public, thẻ so sánh, popup đúng m/index file, slider/stream/timer cleanup,
worker đơn/3 nhóm/4 bản STAMP và regression chống mất event cuối. Log hồi
quy hiện tại ở [realtime_regression.log](../results/realtime_regression.log).
Smoke UI mặc định xuất ảnh trong docs/images. Riêng `smoke_imports(out)`
nhận thư mục ảnh tùy chọn để kiểm tra mà không ghi đè ảnh báo cáo cũ.
Ảnh cửa sổ native 1180×780 của bản
streaming từng mẫu ngày 13/10/2026 là
[momp-ecg-streaming-complete.png](../docs/images/momp-ecg-streaming-complete.png),
demo MIT-BIH record 100, m=8, nhịp 0,5 s/mẫu. Ảnh bản cấp nhóm mẫu cũ ở
[momp-realtime-complete-live.jpg](../docs/images/momp-realtime-complete-live.jpg).
Log [matlab_r2025a_verification.log](../results/matlab_r2025a_verification.log)
và các ảnh live mang tên momp-streaming/motif-detail thuộc lần kiểm tra
cài đặt trước khi thay playback bằng realtime.

Streaming được kiểm tra riêng bằng oracle trên từng prefix, mỗi thuật
toán chạy đơn; dữ liệu đến từng mẫu với nhịp tùy chọn, cửa sổ cố định và
trôi đều, popup/CSV đúng prefix, chờ dữ liệu và dừng sớm. Các kiểm tra
batch vẫn chạy offline. Bằng chứng cũ của chế độ cấp nhóm mẫu/batch ở
[realtime_verification.log](../results/realtime_verification.log) thuộc
ngày 11/10/2026, trước thay đổi ngày 13/10/2026. Xem
[thiết kế và kết quả realtime](../docs/REALTIME_IMPLEMENTATION.md).

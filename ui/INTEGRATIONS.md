# Nguồn và những thay đổi trong bản tích hợp

Ứng dụng có **MOMP, STAMP, STOMP**. MASS V2/V3/V4 là các primitive
dùng trong lựa chọn exhaustive thuộc STAMP. Đây là phân nhóm của UI được
người dùng chốt; không đổi tên MASS thành bản phát hành STAMP của tác giả.

`src/` chứa các file nguồn gốc còn trong phạm vi, giữ nguyên nội dung.
Ngày 04/11/2026 đã loại 8 bản theo yêu cầu; có bản sao và hash phục hồi
trong review_output. Danh mục hiện hành không liệt kê các file đã loại. `ui/integrations/` chứa các bản
tích hợp. Manifest và result hiện mang version dự án **2.2.0**. Các tên `v2`–`v6`, `v9`,
`v9_score`, `V2/V3/V4` chỉ rõ nguồn xuất phát; không có bản release mới
của tác giả được ngụ ý. `integrations/manifest.json` lưu hash nguồn và hash
bản tích hợp. `integrations/patches/` lưu diff để kiểm tra thay đổi.

## Hợp đồng chung

- Một chuỗi số thực hữu hạn, m nguyên trong [4, floor(n/2)].
- Dùng population z-normalization: độ lệch chuẩn chia cho m (`std(x,1)`).
- Cặp hợp lệ khi `abs(i-j) > floor(m/2)`. Chỉ số bắt đầu từ 1.
- Subsequence hằng bị loại; NaN/Inf bị từ chối, không âm thầm thay bằng 0.
- Trước khi tính, toàn chuỗi được trừ một hằng số rồi chia chung một hệ số
  để giảm cancellation. Phép biến đổi affine chung này bảo toàn mọi
  subsequence sau z-normalize. Không làm mượt, nội suy hay resample.
- Khoảng cách cặp trả về được tính lại trên hai đoạn gốc, sai khác lớn sẽ
  thành lỗi; không đưa một cặp không hợp lệ vào bảng benchmark.
- Tie có thể trả các cặp khác nhau cùng khoảng cách tối ưu.

## MOMP

UI có v2, v3, v4, v5, v6, v9 (mặc định) và v9_score bổ sung. Năm bản
v2-v6 giữ các nhánh thực thi theo nguồn tương ứng, dùng chung hợp đồng dữ
liệu và bảo vệ chỉ số. Xem [chi tiết phiên bản và các điều chỉnh](MOMP_VERSIONS.md).
Phần v9/v9_score dưới đây tiếp tục mô tả adapter hiện có.

**Tác giả:** Maryam Shahcheraghi, Chin-Chia Michael Yeh, Yan Zheng, Junpeng Wang,
Zhongfang Zhuang, Liang Wang, Mahashweta Das, Eamonn Keogh.
*Matrix Profile XXXI: Motif Discovery Made Faster*, ICKG 2024,
<https://doi.org/10.1109/ICKG63256.2024.00049>.
Nguồn: `src/MOMP/momp_v9.m`, `momp_v9_score.m`,
<https://github.com/maryam-shchgh/momp>.

`momp_v9_ui.m` tích hợp hai nguồn bằng chung một luồng:
KTIP → MP gần đúng trên PAA → refinement → lower bound → pruning → giảm
downsampling. Bản score khởi tạo best-so-far hữu hạn và mức downsampling tối
đa 512; v9 khởi tạo vô cùng và mức tối đa 64. Hai bản đều lưu lịch sử thực
`[downsampling, remainingSamples, bestDistance, seconds]`.

Các sửa đổi có ảnh hưởng tới kết quả/tốc độ so với mã gốc:

1. Chọn downsampling là lũy thừa của 2, chia hết m, không quá m/2 và không
   vượt mức tối đa của nguồn. m nhỏ/không chia hết 64 hoặc 512 vẫn chạy.
   Với m lẻ, downsampling khởi đầu là 1, không có bước pruning PAA.
2. Loại GUI, video, terminal profiling và phép benchmark full MP bổ sung.
3. Dùng complete PAA blocks; phần đệm lặp lại điểm cuối. Coarse MP dùng
   khoảng cách index gốc, nới exclusion tối đa dd-1 mẫu để bao phủ sai lệch
   alignment của hai start. Không áp exclusion theo chỉ số nén. Projection
   hằng/không có láng giềng cho lower bound không thông tin (0).
   Điều kiện coarse này có thể lỏng hơn nguồn và giảm hiệu quả pruning.
4. Refinement tính khoảng cách trực tiếp trong hai vùng lân cận của ứng
   viên trên **chuỗi gốc**, chặn đúng biên, chỉ xét các cặp hợp lệ. Không
   dùng các subsequence nhân tạo đi qua ranh giới nối hai vùng.
5. Pruning giữ ánh xạ index gốc và gộp các vùng trùng nhau. Biên nối được
   đánh dấu không hợp lệ ở MP cuối. Công thức KTIP và lower bound
   `max_j(sqrt(dd)*AMP(j) - KTIP(j) - KTIP(i))` lấy từ mã nguồn.
6. MPX cuối kiểm tra khoảng cách index gốc, loại windows hằng/qua ranh nối,
   và trả duy nhất cặp tốt nhất, không tính thêm top-k motifs/discords.
   Hệ số tương quan khởi tạo `-Inf` để không bỏ trường hợp tương quan -1.
7. Callback kiểm tra hủy và báo công việc thật tại các stage/diagonal.

**Credit helper:** covariance update trong `mpx_v2.m` của **Kaveh Kamgar**;
nguồn có credit Michael Yeh, Abdullah Mueen và các tài liệu số học.
`ktip_v1.m`, `paa.m` giữ nguyên nội dung nguồn (ngoại trừ encoding/newline).

Vì có các thay đổi ở trên, runtime UI là runtime **bản tích hợp**. Không
gọi kết quả đo này là runtime nguyên bản trong bài báo MOMP.

## STAMP và MASS

**STAMP gốc:** Chin-Chia Michael Yeh, 26/01/2016; nhóm tác giả Matrix Profile I,
<https://doi.org/10.1109/ICDM.2016.0179>.
Nguồn: `src/STAMP/Time_series_Self_Join_Fast.m`.

Lõi self-join và FFT giữ theo nguồn. Exclusion đổi từ round(m/4) sang
floor(m/2). Loại các query/target hằng. Khởi tạo profile vô cùng, dùng đường
update thống nhất kể cả khi query đầu tiên bị bỏ qua. Chặn squared distance
âm do roundoff trước căn, thêm callback.

**MASS V2/V3:** Abdullah Mueen, Yan Zhu, Michael Yeh, Kaveh Kamgar,
Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh.
**MASS V4 DCT:** Sheng Zhong và Abdullah Mueen.
Nguồn: <https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html>;
các file gốc đang có được tải từ bản lưu trang tác giả như `src/MASS/README.md`.

MASS_V2/V3/V4 giữ nguyên mã. Thêm helper `zNorm` cho V4, với population
standard deviation khớp `movstd(...,1)` trong file. `massSearch.m` là lớp
exhaustive của dự án: chạy distance profile cho mỗi query không hằng, tìm
cặp toàn cục cùng exclusion, kiểm tra độ dài/khoảng cách số học.
Đây **không phải** thuật toán STAMP gốc được đổi tên V2/V3/V4.

Từ 04/11/2026, massSearch dựng tập ứng viên j>i+floor(m/2) và không hằng
trước khi kiểm tra hữu hạn/sai số âm. Giá trị ở self-match, vùng exclusion
hoặc cặp đã xét không còn làm hỏng lượt tính. Sai số âm nghiêm trọng hoặc
không hữu hạn tại một ứng viên hợp lệ vẫn gây motifdemo:Numerical; không
bỏ kiểm tra hoặc thay bằng kết quả giả. Query không còn ứng viên được bỏ qua.
Chi tiết k, lịch query và nội dung ? ở [STAMP_MASS_VERSIONS.md](STAMP_MASS_VERSIONS.md).

Bản STAMP Parfor gốc có trong catalog nguồn nhưng `enabled=false`: chưa
tích hợp quản lý pool để đo công bằng trong luồng worker hiện tại.

## STOMP · mSTAMP 1D

**Tác giả STOMP / Matrix Profile II:** Yan Zhu, Zachary Zimmerman, Nader
Shakibay Senobari, Chin-Chia Michael Yeh, Gareth Funning, Abdullah Mueen,
Philip Brisk, Eamonn Keogh (ICDM 2016).

**Mã đã tải:** `src/STOMP/mstamp.m`, `mstamp_par.m`, `README.txt`, nguyên
byte từ https://github.com/mcyeh/mstamp tại commit
`b40961528493d369bf03d8b0fbc4be48201b2594`. Trang nghiên cứu
https://sites.google.com/view/mstamp/ trỏ đến kho tác giả. Header credit
**Chin-Chia Michael Yeh** và “STOMP Based mSTAMP”; bài kèm kho là Matrix
Profile VI của Yeh, Nickolas Kavantzas, Eamonn Keogh (2017).

`stomp_mstamp_ui.m` rút triển khai về một cột: sắp xếp và cộng chiều trong
mSTAMP trở thành identity. Giữ FFT khởi tạo, thống kê population và công
thức truy hồi dot product của nguồn. Đây là bản tích hợp một chiều dựa trên
mSTAMP của tác giả, không gọi là release MATLAB STOMP riêng của MP II.

Thay đổi: exclusion `round(m/2)` → `floor(m/2)`, bỏ xử lý nhiều chiều/đầu
vào NaN/Inf/printing, dùng mask cửa sổ hằng của hợp đồng chung, phục hồi sigma
bằng std trực tiếp nếu tích lũy làm mất phương sai của cửa sổ hợp lệ, kiểm
tra số hữu hạn, thêm checkpoint/hủy và lưu profile cùng index. Runtime có
instrumentation của bản tích hợp. Bản parallel được lưu nhưng chưa bật UI.
Trợ giúp STOMP và phần các bước sau khi chạy dùng chung metadata, giữ số
hàng FFT/truy hồi thật trong kết quả. Phạm vi một lựa chọn chạy, nguồn
mSTAMP, Seed, quy tắc số học và giới hạn được giải thích ở [STOMP.md](STOMP.md).
Kho không có license toàn kho được khai báo; giữ credit và ghi rõ trong
manifest, không suy ra quyền sử dụng thương mại từ việc public.

## SCRIMP / SCRIMP++ · lưu trữ

Hai nhóm này đã bỏ khỏi catalog thực thi và dispatcher kể từ bản UI 2.0.
Mã gốc, adapter và kết quả cũ vẫn giữ để tra cứu. Mô tả dưới đây là lịch sử
tích hợp; không phải các lựa chọn hiện hành trên UI.

**Tác giả thuật toán:** Yan Zhu, Chin-Chia Michael Yeh, Zachary Zimmerman,
Kaveh Kamgar, Eamonn Keogh, ICDM 2018,
<https://doi.org/10.1109/ICDM.2018.00099>.
**Credit công cụ:** Chin-Chia Michael Yeh/Eamonn Keogh 2016,
Yan Zhu cập nhật 02/2018.

`scrimp_core.m` trích trực tiếp các nhánh tính số và ba helper từ
`src/SCRIMP_plus_plus/interactiveMatrixProfileVer3_website.m`.
Không dùng bản sửa của Tanmoy Mondal trong executable này.

- Bỏ GUI, top-k, discords và vòng vẽ; nhận anytimeMode qua tham số.
- Mode 2 là SCRIMP; mode 3 là SCRIMP++ gồm PreSCRIMP rồi toàn bộ diagonals.
- Exclusion thống nhất floor(m/2). Diagonal bắt đầu ở exclusion+2 vì
  chỉ số diagonal gốc lệch một đơn vị so với khoảng cách giữa hai start.
- Subsequence hằng có sigma NaN và distances không hữu hạn thành Inf trước
  clamp roundoff; không biến NaN thành distance 0.
- Không bỏ cả diagonal chỉ vì cặp ở đầu diagonal có window hằng.
- Xóa bộ đệm refinement mỗi query và bỏ refinement khi không có láng giềng.
- Bổ sung `end` cho các local functions và callback tiến trình/hủy.

Chỉ một lượt tính xong toàn bộ **input snapshot của lượt đó** mới được ghi
`exact=true`. Với batch, snapshot là T đã chọn. Với realtime, snapshot là
prefix đã nhận, có n/streamTick riêng; không ngụ ý exact trên toàn source.
Lượt dừng giữa chừng không exact; kết quả prefix đã hoàn tất trước đó vẫn
được giữ và có thể xuất CSV với số mẫu/nhịp cụ thể.

## Checkpoint và popup

`checkpoint.m` kiểm tra hủy ở mỗi lần gọi, lấy mẫu tiến trình khoảng 0.25 s
và tại chuyển phase/hoàn tất. `result.trace` giữ tối đa 400 mốc đo; khi vượt
giới hạn, bỏ xen kẽ các mốc cũ và giữ đầu/cuối. Không lưu ma trận O(n²).
`traceCompactions` ghi số lần lấy thưa. Trace được thu ngay cả khi không có
sink; UI đọc từ result MAT. Mốc MPX không có cặp sẽ hiện “mốc này không lưu cặp hợp
lệ”, không ghép chỉ số coarse với dữ liệu gốc. Mốc cuối xác minh cặp gốc
được ghi sau phần timer thuật toán, nên elapsed checkpoint có thể lớn hơn
runtime một chút.

`algorithmSteps.m` là phần giải thích khái niệm đúng bản triển khai; không
được coi là log từng phép tính của run. `MotifDetailApp` giữ input snapshot,
hiện A/B nguyên biên độ cùng thang và overlay căn 1:m. Chọn mốc đo để xem
cặp tạm thời; mốc không có cặp sẽ không vẽ motif. Nếu chạy lặp, trace thuộc
lần cuối (`traceRepeat`, `traceRuntime`); runtime thẻ là median của các lần.

Streaming chỉ hỗ trợ Chạy đơn, một bản mã; UI và worker đều kiểm tra ràng
buộc này. Dataset cấp đúng một phần tử mỗi nhịp, mặc định 0,5 s, cấu hình
`streamInterval` trong run.json. Một worker sống xuyên suốt phiên, gọi lại
lõi trên toàn bộ prefix đã nhận. Nếu tính chậm, lượt sau lấy prefix mới nhất.
Đây là điều phối của dự án, không phải một release incremental của tác giả.
UI dùng một event pump để cập nhật prefix và đọc kết quả; callback Dừng,
đổi cách vẽ và mở popup được tuần tự hóa với render để không xóa nét vẽ
đang tạo. Cửa sổ/slider chỉ đổi cách vẽ. Thanh kéo và tới A/B bị khóa trong
phiên; có thể xem lại sau kết thúc/dừng. Popup giữ snapshot của đúng nhịp.

## Đo thời gian và khả năng tái lập

Runtime bắt đầu sau validation, điều kiện số học chung, path setup và seed,
bao gồm tính thuật toán và callback/ghi tiến trình có giới hạn 4 lần/giây.
Không bao gồm nạp file, khởi động MATLAB, chuyển/snapshot dữ liệu, vẽ UI
hoặc kiểm tra lại hai đoạn kết quả. Runtime lặp báo median và giữ từng số
đo. Batch chạy tuần tự. Một lần demo không thay thế thực nghiệm bài báo.

Mỗi thư mục `results/` giữ `input.mat` (đoạn T đã dùng, metadata), `run.json`,
`job_*.mat`, `progress.jsonl`, `matlab.log`. Metadata dataset giữ hash từ
manifest tải ban đầu; snapshot input lưu dữ liệu thực của lần chạy.
SHA256 source lưu từ manifest, không phải kiểm chứng tính đúng thuật toán.
Realtime giữ thêm `frame_<tick>_job_<job>.mat` cho các prefix thực sự được
tính; `job_*.mat` giữ kết quả hoàn tất gần nhất. Một lượt lỗi/hủy có file
`*_failed.mat` riêng, không ghi đè kết quả exact trước đó. CSV có thêm
ReceivedSamples, StreamTick, LatencySeconds, PlaybackIntervalSeconds.
`streamSamplesPerTick=1`, `streamTick=n` và snapshotAt=epoch+n*streamInterval.
Nét vẽ trôi đều, dùng đoạn nối giữa mẫu đã nhận; đầu nét trễ tối đa một
nhịp. Giá trị input và runtime thuật toán không gồm hiệu ứng này.
Xem docs/REALTIME_IMPLEMENTATION.md.

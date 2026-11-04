# Streaming motif discovery · cập nhật 13/10/2026

## Hành vi hiện tại · 13/10/2026

Streaming chỉ bật ở Chạy đơn, với một thuật toán và một bản mã. Chuyển
sang Batch thuật toán hoặc Batch phiên bản tự tắt streaming và khóa
checkbox/nhịp. UI và realtimeWorker đều kiểm tra ràng buộc một job.

Mỗi phần tử dataset là một mốc phát: đúng một mẫu được nhận mỗi nhịp,
mặc định 0,5 s/mẫu, chỉnh bằng Nhịp (s) trước khi chạy (từ 0,01 s). Cửa
sổ mặc định 64 mẫu khi bật streaming; người dùng có thể chỉnh độ rộng.
Nhịp demo không thay đổi dữ liệu, timestamp hoặc sampling rate của nguồn.
UI và worker cùng epoch; count=tick=min(n,floor(elapsed/interval)). Nếu
callback trễ, tất cả mẫu đã đến được nhận đủ theo thứ tự, không bỏ mẫu.

Biểu đồ dùng lưới/thang thời gian đứng yên, tín hiệu mới ở mép phải và
phần cũ trôi đều sang trái. Cửa sổ giữ độ rộng ngay từ mẫu đầu; vùng chưa
có dữ liệu để trống. Đầu nét là chấm xanh. Chuyển động theo đồng hồ phát,
không easing theo từng khối. Mỗi đoạn nối được vẽ dần sau khi hai đầu
đã nhận, nên đầu nét trễ tối đa một nhịp. Giá trị mẫu thực và mọi dữ liệu
tìm motif giữ nguyên; tọa độ hiển thị không truy cập suffix chưa đến.

Thuật toán tìm trên toàn bộ prefix nhận được, độc lập với độ rộng vùng
nhìn. Cần ít nhất 2*m mẫu; mặc định 0,5 s thì thu đủ mất m giây. Khi tính
chậm hơn nhịp phát, lượt tiếp theo lấy prefix mới nhất, không xếp hàng
vô hạn. Exact chỉ cho prefix ghi trên thẻ. Các lõi offline được gọi lại,
không gọi đây là bản incremental do tác giả công bố.

Run config dùng streamInterval; result có streamInterval,
streamSamplesPerTick=1, streamTick=n, streamSnapshotAt=epoch+n*interval.
CSV bổ sung PlaybackIntervalSeconds. Popup giữ đúng snapshot của kết quả.
Dừng stream đóng băng việc nhận và giữ kết quả exact hoàn tất gần nhất;
nút lần hai buộc dừng đúng process tree. Nhận xong vẫn vẽ hết đoạn cuối
rồi kết thúc. Khi xem lại, trục X là thời gian phát từ lúc bắt đầu phiên,
nhãn/thẻ A/B vẫn có chỉ số theo file để đối chiếu dataset.

Phạm vi thay đổi: UI/controller, streamPosition, streamViewport,
realtimeWorker, giải thích bước và kiểm tra/docs. Nguồn src và adapter
thuật toán không sửa. Bằng chứng hiện tại: results/ecg_streaming_targeted.log,
results/ecg_smoothing_measurements.json; bộ batch chạy riêng.

Đã kiểm chứng ngày 13/10/2026 bằng MATLAB R2025a:

- Streaming bị tắt/khóa ở cả hai mode batch; worker từ chối nhiều job.
- 79 kết quả exact trên các prefix: MOMP 24, STAMP 27, STOMP 28. Mỗi
  prefix khớp oracle trực tiếp; n=streamTick, snapshotAt đúng nhịp cấu hình.
- Cửa sổ có nhiều vị trí trung gian trong một nhịp 0,5 s, giữ độ rộng,
  đầu nét ở mép phải; mẫu vẽ nguyên giá trị và không lộ suffix tương lai.
- Popup/CSV đúng prefix và nhịp; dừng trước khi đủ dữ liệu và sau khi có
  exact đều giữ dữ liệu đã nhận và dọn timer đúng cách.
- 19/19 tests thuật toán/dataset, smoke UI/final event, batch đơn/ba nhóm/
  bốn bản, nhập dataset, hủy và force-stop process tree đều đạt.
- Analyzer 8 file: helper/worker/builder/test không có nhận xét; main app
  còn ba nhận xét có sẵn về alignment, tên biến T và suppression thừa.
- Hash nguồn: 81 file src, 11 adapter, 983 hash gốc vẫn khớp.

Log: [targeted](../results/ecg_streaming_targeted.log),
[regression](../results/ecg_streaming_regression.log),
[analyzer](../results/ecg_streaming_analyzer.json). Đã xem demo native
MIT-BIH record 100 với n=160, m=8, 0,5 s/mẫu, cửa sổ 32 mẫu. Ảnh sau khi
hoàn tất: [momp-ecg-streaming-complete.png](images/momp-ecg-streaming-complete.png).
Timer vẽ mục tiêu 50 ms; độ trễ thực còn phụ thuộc tải máy và tính thuật
toán. Thời gian phát không bị coi là runtime tính thuật toán.

## Lịch sử · bản ngày 11/10/2026

Phần dưới mô tả chế độ cấp nhóm mẫu mỗi 1 s và kiểm tra tại thời điểm đó;
được giữ làm bằng chứng lịch sử, đã thay bằng quy tắc từng mẫu ở trên.

Người dùng đã chốt: dataset có sẵn được cấp thêm mẫu mỗi 1 giây; tìm cặp
motif dài m trên toàn bộ dữ liệu đã nhận từ lúc bắt đầu. Nguồn trong src
được giữ nguyên. Phần cửa sổ biểu đồ chỉ điều khiển hiển thị.

Lỗi của chế độ cũ: startRun đưa toàn bộ T vào batchWorker ngay từ đầu;
streamTick chỉ đổi ViewStart. Cách này không tìm lại motif khi dữ liệu đến.

Luồng mới dùng một worker MATLAB xuyên suốt phiên. UI và worker chung
epoch UTC và quy tắc cấp mẫu tại các mốc nguyên giây. Mỗi vòng tính nhận
T(1:nReceived), cùng m/seed và cùng prefix cho mọi job. Nếu vòng tính quá
1 giây, vòng sau lấy prefix mới nhất đã đến; không xếp hàng vô hạn các mốc
cũ. Đây là gọi lại các thuật toán offline trên prefix tăng dần, không phải
một bản thuật toán incremental mới do tác giả công bố.

## Cửa sổ trượt mượt hơn · 11/10/2026

Trước tối ưu, mỗi nhóm mẫu làm ViewStart nhảy một lần; drawOverview và
plotPair xóa rồi dựng lại nét vẽ, legend và nhãn. Phép đo cùng fixture ba
thẻ ghi ở results/smoothing_baseline.json: trung vị overview khoảng
0,065 s, ba thẻ khoảng 0,497 s. Đây là chi phí UI, không phải runtime lõi.

UI hiện giữ lại line/rectangle/text; plotPair giữ cả line và legend. Thẻ
chỉ cập nhật đồ thị khi cặp/m hoặc chế độ hiển thị thay đổi; số liệu,
trạng thái, runtime và prefix vẫn cập nhật khi có kết quả mới. Khi stream,
thang Y chỉ mở rộng theo cực trị của dữ liệu đã nhận, tránh co giãn liên
tục khi đỉnh rời cửa sổ. Kết thúc phiên có thể tự scale lại theo vùng nhìn.

Một timer duy nhất yêu cầu khung hình mỗi 50 ms, BusyMode=drop; event worker
và trạng thái process được đọc mỗi 250 ms. ViewStart và mép phải được
chuyển qua các vị trí trung gian trong 0,65 s sau mỗi nhóm mẫu. Hàm
streamViewport chỉ nội suy giới hạn trục; X/Y của nét vẽ luôn là các mẫu
thật trong prefix đã nhận. Nhịp nhận, input, seed và kết quả thuật toán
không thay đổi. Nút dừng kết thúc chuyển động và giữ toàn bộ prefix đã
nhận; sau khi hoàn tất, đổi kích thước cửa sổ giữ vị trí đang xem.

Kiểm chứng mới ở results/smoothing_verification.log và
results/smoothing_measurement.log: graphics được tái sử dụng, đổi
overlay/chuẩn hóa vẫn đúng, cửa sổ có nhiều vị trí trung gian, không lộ
mẫu tương lai, dữ liệu vẽ giữ nguyên từng mẫu. Smoke realtime (oracle các
prefix, batch phiên bản, chờ và dừng) và smoke async (đơn, ba nhóm, bốn
bản, hủy) đều được chạy lại. Số đo chi tiết ở
results/smoothing_measurements.json; không coi nhịp timer là cam kết FPS
hoặc hard realtime trên mọi máy.

Realtime · 1 s bật chế độ này. Mẫu/s là số mẫu dataset cấp mỗi giây demo,
mặc định 256; không tự suy ra sampling rate vật lý. Trước khi nhận đủ 2*m
mẫu hoặc có hai đoạn hợp lệ, UI chờ. Dừng stream hủy tính tại checkpoint,
giữ kết quả prefix hoàn tất gần nhất; lần hai buộc dừng process tree.

Mỗi kết quả có n, streamTick, streamSnapshotAt, streamComputedAt,
streamLatency và metadata của đúng prefix. Exact chỉ áp dụng cho prefix
ghi trên thẻ. Popup giữ riêng dữ liệu prefix đó, kể cả khi dòng dữ liệu
tiếp tục; bấm Chi tiết lần nữa mở snapshot mới nhất. CSV bổ sung số mẫu,
nhịp và độ trễ. Các frame MAT và trace được giữ trong thư mục lần chạy.

Phạm vi sửa: MotifDemoApp, buildMainUI, dispatch batchWorker, popup; thêm
realtimeWorker, streamPosition, utcSeconds và smoke_realtime. Lõi thuật
toán và integration source không sửa. Các test batch/UI cũ vẫn chạy riêng.

UI dùng một event pump: nhận phần dữ liệu đã đến và tiêu thụ event worker
trong cùng transaction, rồi gộp vẽ lại một lần. Callback Dừng/Chi tiết/đổi
cách vẽ được hoãn tới khi render xong. Cách này tránh hai callback cùng
xóa nét vẽ, đồng thời giảm số lần vẽ khi nhiều checkpoint đến cùng lúc.

## Kết quả kiểm chứng MATLAB R2025a

Đã chạy `smoke_realtime` trên MATLAB R2025a 25.1.0.2943329, Signal
Processing Toolbox 25.1; tiến trình kết thúc với exit code 0, không lỗi
hoặc cảnh báo trong log cuối:
[realtime_verification.log](../results/realtime_verification.log).

- REALTIME_PREFIX_ORACLE_PASS=12 FRAMES=4: ba nhóm MOMP/STAMP/STOMP ở
  các prefix 24/48/72/96 mẫu đều khớp oracle tính trực tiếp độc lập.
- REALTIME_FUTURE_DATA_ISOLATION_PASS=1: mọi cặp nằm trong prefix;
  mẫu tương lai không được dùng. Cặp tốt hơn xuất hiện về sau đổi đáp án.
- REALTIME_WAITING_STOP_PASS=1 RECEIVED=40: chờ trước khi đủ 2*m, dừng
  sớm giữ số mẫu đã nhận và kết quả prefix hoàn tất trước đó; timer dọn sạch.
- REALTIME_VERSIONS_PASS=4: batch bốn bản STAMP chạy hai lần mỗi prefix,
  giữ runtime median và đều khớp oracle.
- Popup giữ dữ liệu/metadata của prefix cũ khi RunData lớn lên; bấm Chi
  tiết lại mở prefix mới nhất. CSV có số mẫu/nhịp/độ trễ đúng kết quả.
- REALTIME_SMOKE_PASS=1.

Bộ hồi quy hiện có cũng đạt **19 Passed, 0 Failed, 0 Incomplete**, cùng
smoke UI, final event, worker đơn/ba nhóm/bốn bản, nhập dữ liệu, hủy tại
checkpoint và force stop đúng process tree. Log:
[realtime_regression.log](../results/realtime_regression.log). MATLAB Code
Analyzer đã kiểm tra các file sửa/thêm; chỉ có bốn nhận xét ở main app
về căn END, biến trùng tên property và một suppression thừa. Không có
nhận xét ở worker realtime và các helper mới. Báo cáo:
[realtime_matlab_analyzer.json](../results/realtime_matlab_analyzer.json).

Đã xem cửa sổ native 1180×780 của bản mới. Một phiên Synthetic n=4096,
m=128, 256 mẫu/s hoàn tất, ba nhóm tìm A=701:828 và B=2801:2928. Thẻ
ghi Exact trên 4096 mẫu, nhịp 16 và độ trễ riêng. Ảnh thật:
[momp-realtime-complete-live.jpg](images/momp-realtime-complete-live.jpg).
Các số runtime trên ảnh thuộc lần demo đó, không phải benchmark bài báo.

Kiểm tra hash cuối đạt: 81 file src, 11 adapter; 983 hash cũ trong manifest
giữ nguyên. Nguồn nghiên cứu và adapter thuật toán không bị sửa. CSV cũng
được sửa lỗi ghép tên/đuôi khi caller truyền đường dẫn kiểu string.

Nhịp nhận dữ liệu là 1 s. Các lõi hiện có được tính lại trên prefix; thời
gian tính tăng theo dữ liệu. Nếu mất hơn 1 s, kết quả exact cập nhật khi
lượt đó hoàn tất và vòng sau lấy prefix mới nhất; không cam kết hard
realtime hoặc tự coi kết quả prefix cũ là đáp án cho các mẫu mới chưa tính.

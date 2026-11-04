# Thiết kế UI MATLAB đã chốt

> Thiết kế lịch sử. Phương án mới đã được người dùng duyệt ngày 11/10/2026
> tại [UI_REDESIGN_PROPOSAL.md](UI_REDESIGN_PROPOSAL.md).


Cập nhật 10/09/2026 sau khi người dùng chốt triển khai và thay đổi cách phân
nhóm: **MOMP, STAMP, SCRIMP, SCRIMP++**. MASS thuộc các lựa chọn exhaustive
trong STAMP. Ứng dụng đã có tại `run_motif_demo.m` và `ui/MotifDemoApp.m`.

## Hợp đồng sản phẩm

Người dùng nhập m đã biết; tìm hai đoạn dài đúng m có khoảng cách Euclid
sau population z-normalize nhỏ nhất, với `abs(i-j) > floor(m/2)`.
MOMP là mặc định và được nhấn bằng màu đỏ trong biểu đồ runtime. Chỉ số
trong UI/CSV theo toàn file, bắt đầu từ 1. Không tìm độ dài motif.

Ba chế độ: một bản mã; batch nhiều thuật toán (mỗi nhóm một bản); batch
các bản trong một nhóm. Các job chạy tuần tự, dùng cùng input snapshot,
m, seed và số lần lặp. MASS V2/V3/V4 có tên rõ là exhaustive của dự án.

## Màn hình

- Nền trắng, phần lớn diện tích cho biểu đồ.
- Thanh chọn dataset, m, chế độ, thuật toán và bản mã; nút Chạy/Dừng.
- Biến MAT, cột, điểm bắt đầu, n, seed và số lần lặp đều hiện rõ.
- Toàn chuỗi xám, hai đoạn motif đỏ được khoanh khung A/B. Mũi tên nối
  từ mỗi vùng khoanh tới ô phóng to ngay bên dưới, theo mẫu trích xuất chi tiết.
- Hai ô phóng to luôn hiện đúng m mẫu gốc và chỉ số theo file, cùng thang
  biên độ. Chuyển kết quả hoặc tiến trình best-so-far cập nhật cả khung và ô.
- Biểu đồ So sánh riêng bên phải: bật/tắt Chồng A/B, chọn biên độ gốc hoặc
  z-normalize. Việc chuẩn hóa ở đây không làm thay đổi hai ô phóng to.
- Axes hỗ trợ zoom/pan/data tips. Đường nối cập nhật theo kích thước cửa sổ
  và vùng xem toàn chuỗi; đường nối của vùng nằm ngoài màn hình được ẩn.
- Runtime thanh ngang và bảng kết quả; chọn hàng/thanh để đổi motif đang xem.
- Nguồn/tác giả mở theo yêu cầu; CSV xuất số liệu ngắn, MAT lưu chi tiết.

n=4096 là đoạn demo mặc định, không phải downsampling tính toán. n=0 chọn
hết phần còn lại của file. Min/max envelope chỉ dùng để vẽ chuỗi lớn;
tính toán dùng mọi điểm đã chọn. Dataset có nhiều biến/kênh được chọn rõ.
Không âm thầm làm mượt, nội suy hay thay NaN/Inf.

## Thành phần triển khai

```text
run_motif_demo.m             entry point
ui/MotifDemoApp.m            cửa sổ, tương tác, đồ thị, đọc sự kiện
ui/+motifdemo/catalog.m      bốn nhóm và các bản mã có provenance
ui/+motifdemo/datasets.m     catalog từ SOURCES.json
ui/+motifdemo/loadDataset.m  chọn biến/cột/đoạn rõ ràng
ui/+motifdemo/runAlgorithm.m hợp đồng chung và runtime
ui/+motifdemo/batchWorker.m  batch tuần tự, kết quả và sự kiện
ui/+motifdemo/checkpoint.m   tiến trình thật và hủy
ui/integrations/             bản tích hợp theo nguồn, hash và diff
ui/tests/                   oracle, dữ liệu public, UI, worker
results/                    snapshot, cấu hình, kết quả và log mỗi lần
src/                        file nghiên cứu gốc giữ nguyên
```

Worker là một phiên MATLAB `-batch` riêng do .NET Process khởi động trên Windows.
UI dùng timer để đọc các sự kiện JSON hoàn chỉnh. Lựa chọn này đã được
kiểm tra qua chạy đơn, hai loại batch và hủy; không phụ thuộc một process
pool MATLAB và không chạy parfor lồng nhau. Phiên UI không phải chờ thuật
toán trả về để phản hồi thao tác. Thời gian mở worker được hiển thị riêng.
UI kiểm tra worker đã thoát trước khi chụp log sự kiện; nếu worker kết thúc
trong lúc vẽ, lần đọc tiếp theo nhận nốt các sự kiện cuối trước khi đóng batch.

## Nguồn và tính đúng

Các bản đang tích hợp: MOMP v9/v9_score; STAMP self-join và exhaustive qua
MASS V2/V3/V4; UCR numeric core mode 2/3 cho SCRIMP/SCRIMP++.
Các bản MOMP lịch sử v2–v6 và STAMP Parfor chưa bật. AB-join và global_bsf
không thuộc hợp đồng này.

Nguồn cũ có GUI, exclusion khác nhau, giả định downsampling và helper thiếu.
Mọi thay đổi để tích hợp nằm ngoài src, được mô tả trong
[INTEGRATIONS.md](../ui/INTEGRATIONS.md). Runtime là của bản tích hợp,
không tự gán cho bản gốc bài báo. Các tác giả/helper giữ credit riêng.

Một bộ oracle trực tiếp độc lập kiểm tra khoảng cách và cặp hợp lệ, gồm
biên chuỗi, dữ liệu hằng, m lẻ/nhỏ, exclusion, nhiều nghiệm và offsets.
Cặp hòa không buộc có cùng i,j. Kết quả source được tính lại trên hai đoạn
gốc trước khi nhận. Run dừng sớm không ghi exact hoặc so với job hoàn tất.

## Runtime và artifact

Đồng hồ thuật toán bao gồm lõi tính và callback/ghi tiến trình đã giới hạn
4 lần/giây; không gồm khởi động MATLAB, I/O input, plotting hoặc kiểm tra
kết quả sau hàm. Lặp báo median, lưu cả từng runtime. Không bịa phần trăm
hoàn thành: status dùng số stage/diagonal/query thực đã xử lý.

Mỗi run giữ input.mat (T và metadata), run.json, job_*.mat, progress.jsonl,
matlab.log. Metadata ghi dataset/biến/cột/đoạn, hash nguồn từ manifest,
m, seed, exclusion, tác giả, version tích hợp, MATLAB version. Nút Xuất CSV
lưu chỉ số toàn file, distance và runtime.

## Tài liệu sử dụng

- [Cách chạy và giới hạn](../ui/README.md).
- [Credit, khác biệt nguồn và patch](../ui/INTEGRATIONS.md).
- [Cài MATLAB MCP](MATLAB_MCP_SETUP.md).
- [Danh mục nghiên cứu public rộng hơn](PUBLIC_MATLAB_VARIANTS.md).

# Mã gốc của tác giả và lớp bọc `run_original`

Thư mục này chứa lớp bọc mỏng `run_original.m`, dùng chung cho MOMP Lab và các
thực nghiệm của Chương 5. Nó gọi mã MATLAB gốc của tác giả, kèm các chỗ sửa lỗi (FIX)
và các chỗ tối ưu theo môi trường (OPT) được liệt kê dưới đây. Nguyên tắc: **đúng thuật
toán gốc** – mã được phép sửa cho phù hợp với bài toán và môi trường chạy, nhưng giữ
nguyên logic (thứ tự duyệt, tham số k, độ dài FFT/khối, cắt tỉa, độ phức tạp) và cho
kết quả giống hệt. Các file gốc trong `src/` giữ nguyên từng byte. Bản đã sửa nằm ở
đây, và `patches/` ghi lại đúng phần khác so với `src/`.

## Lớp bọc làm gì

1. **Kiểm tra dữ liệu, không biến đổi T.**
   - T phải là số thực hữu hạn, 4 ≤ m ≤ n/2, và không có đoạn con hằng.
   - Riêng MOMP: m ≥ 128 và m chia hết cho 64. Đây là giả định của mã gốc
     (hệ số giảm mẫu ban đầu cố định 64; xem chú thích `m = k2*dd` trong file).
2. **Đặt đường dẫn.**
   - Đưa thư mục gốc cần dùng lên đầu, rồi kiểm `which` để chắc chắn mỗi hàm trỏ
     đúng file. Cần vì trong dự án có các file trùng tên ở `ui/integrations/*`.
   - Đường dẫn được khôi phục sau khi gọi, kể cả khi mã gốc báo lỗi.
3. **Chặn phần in và vẽ của tác giả** bằng các hàm rỗng trong lúc gọi:
   - `stubs/`: `figure`, `subplot`, `plot`, `title`, `box`, `hold`, `zscore`.
   - `stubs_print/`: `fprintf`.
   Riêng tùy chọn `Log` (chỉ MOMP) gọi với verbose = 1, không chặn in và thu nhật ký từng vòng
   bằng `evalc` để lấy tỷ lệ cắt tỉa. Lần chạy này không dùng để đo thời gian.
4. **Đặt `rng(seed)` và đo thời gian.** tic/toc chỉ bao đúng lệnh gọi hàm gốc.
5. **Đọc kết quả.**
   - Lấy cặp motif. Với STAMP, STOMP, MPX: cặp có MP nhỏ nhất và chỉ số láng
     giềng của nó.
   - Tính lại khoảng cách thật từ T (chuẩn hóa Z với độ lệch chuẩn quần thể),
     ghi kèm khoảng cách do mã gốc trả về.
   - Ghi SHA-256 của từng file đã chạy.

## Thuật toán và tham số gọi

| id | File chạy | Tham số |
|---|---|---|
| `bf` | `BRUTEFORCE/bf_pure_2loop.m` (mã của nhóm, hai vòng lặp lồng nhau, đúng định nghĩa) | |
| `stamp` | `STAMP/Time_series_Self_Join_Fast.m` (STAMP, MASS V1 = `fastfindNN`) | |
| `stamp_mass_v2` | `STAMP/stamp_mass.m` (mã của `src/MASS/MASS_V2.m`, OPT 2) | |
| `stamp_mass_v3` | `STAMP/stamp_mass.m` (mã của `src/MASS/MASS_V3.m`, OPT 2) | k = min(4096, n): giá trị tác giả ghi trong `MASS_V3.m` (`%k = 4096; %assume k > m`) |
| `stamp_mass_v4` | `STAMP/stamp_mass.m` (mã của `src/MASS/MASS_V4.m`, OPT 2) + `helpers/zNorm.m` | k = 2^⌈log₂ n⌉; tác giả chỉ yêu cầu k ≥ ⌊(3m+1)/2⌋ |
| `stomp` | `STOMP/mstamp.m` (STOMP-based mSTAMP, một chiều) | must_dim = [], exc_dim = [] |
| `mpx` | `src/MOMP/mpx_v2.m` (không sửa) | minlag = ⌊m/2⌋+1 (minlag của `mpx_v2` là "ít nhất") |
| `momp` | `MOMP/momp_v9.m` + `src/MOMP/{mpx_v2, ktip_v1, paa}.m` | verbose = 0, run_mp = 0, plotting = 0 |

`helpers/zNorm.m` bù hàm `zNorm` mà `MASS_V4.m` gọi nhưng bản lưu của tác giả không
kèm theo. Hàm này chuẩn hóa Z với độ lệch chuẩn quần thể, khớp với `movstd(..., 1)`
mà V4 dùng.

## Các chỗ sửa trong mã gốc

Mọi thuật toán dùng **cùng một vùng loại trừ**: hai đoạn con i, j chỉ được ghép cặp
khi |i − j| > ⌊m/2⌋, giống Brute Force.

| Mã | File | Sửa | Lý do |
|---|---|---|---|
| FIX 1 | `STAMP/Time_series_Self_Join_Fast.m` | `exclusionZone = round(m/4)` → `floor(m/2)` | vùng loại trừ chung |
| FIX 1 | `STOMP/mstamp.m` | `exc_zone = round(m/2)` → `floor(m/2)` | vùng loại trừ chung (khác nhau khi m lẻ) |
| FIX 1 | `MOMP/momp_v9.m`, hàm `refine` | `mpx_v2(T_temp, floor(m/2), m)` → `floor(m/2) + 1` | mã gốc cho phép \|i − j\| = ⌊m/2⌋ |
| FIX 2 | `MOMP/momp_v9.m`, hàm `refine` | Hai lân cận chồng hoặc kề nhau thì lấy một đoạn liền; tách rời thì chèn NaN ở giữa. Chặn `end1` ≤ n | mã gốc ghép hai lân cận nên lặp lại mẫu `end1` và tạo các đoạn con giả vắt qua chỗ nối. Hậu quả: cặp lệch một chỉ số, khoảng cách báo ra khác khoảng cách thật của cặp |
| FIX 3 | `MOMP/momp_v9.m`, hàm `prune` và vòng lặp chính | Khi không còn vị trí nào sau cắt tỉa thì kết thúc với bsf hiện có. `refine` bỏ qua khi không có cặp ứng viên | mã gốc dừng với lỗi "Index exceeds array bounds" trong `idxFilter` |
| FIX 4 | `MOMP/momp_v9.m`, mức phân giải gốc (dd = 1) | Dùng mẫu gốc `T_orig(indices)` thay cho chuỗi đã dịch mức bằng `cat_T`. MP tính trên các đoạn còn lại, ngăn cách bằng NaN (`exact_mp_on_runs`) | ở mức cuối, mã gốc tính MP trên chuỗi ghép có đoạn con giả vắt qua chỗ nối, và vùng loại trừ tính theo vị trí ghép thay vì chỉ số gốc |
| FIX 5 | `MOMP/momp_v9.m`, đầu hàm | Vòng chọn ngẫu nhiên hai vị trí cách nhau hơn m (biến `vals`, không được dùng vì ngay sau đó `bsf = inf`) chỉ chạy khi n > 2m. Khi n > 2m mã chạy như cũ, rút đúng các số ngẫu nhiên như cũ | khi n ≤ 2m không có hai vị trí nào trong 1..n−m+1 cách nhau hơn m, nên vòng lặp của mã gốc không bao giờ dừng (ví dụ n = 4096, m = 2048) |
| FIX 6 | `MOMP/momp_v9.m`, hình vẽ motif cuối (`plot_final_motif`) | Đoạn vẽ lấy mẫu tới `min(loc + m, n)` thay vì `loc + m`. Khi loc + m ≤ n mã chạy như cũ | mã gốc lấy m + 1 mẫu ở mỗi vị trí, nên khi motif là đoạn con cuối cùng (loc = n − m + 1) thì dừng với lỗi "Index exceeds the number of array elements", dù motif đã tìm xong |

Phần còn lại giữ nguyên: lịch giảm mẫu, KTIP, cận dưới lbMP, lề cắt tỉa ⌊m/4⌋ và
`cat_T` ở các mức thô. Nhánh `run_mp` (chỉ để so sánh, không chạy) vẫn để nguyên
`floor(m/2)`.

`STAMP/stamp_mass.m` là vòng lặp STAMP của `STAMP/Time_series_Self_Join_Fast.m` (đã có
FIX 1), trong đó distance profile của mỗi truy vấn được tính bằng mã của `MASS_V2` /
`MASS_V3` / `MASS_V4` gốc (chép từng dòng, xem OPT 2). Xem
`patches/stamp_mass_vs_Time_series_Self_Join_Fast.patch`.

## Các chỗ tối ưu theo môi trường (OPT, 11/12/2026)

Đo trên Windows cho thấy một mảng lớn hơn khoảng 1.044.400 byte được cấp phát thẳng từ
hệ điều hành mỗi lần tạo (256 lỗi trang cho mỗi MB): một vòng lặp tạo lại mảng như vậy ở
mỗi truy vấn chậm đi vài lần mà thuật toán không đổi
(`bao-cao/output/results_v4/small/orig_alloc.csv`). Để thời gian đo phản ánh thuật toán,
các vòng lặp của STAMP được viết lại như sau, áp dụng như nhau cho V1–V4. Mỗi phần tử
vẫn qua đúng các phép tính, đúng thứ tự như mã gốc, nên kết quả giống hệt từng phần tử
(`ui/tests/testOriginalAdapters.m`, `testOptimizedStampEqualsOriginal`;
`bao-cao/output/experiments/orig_opt_check.m`).

| Mã | File | Tối ưu |
|---|---|---|
| OPT 1 | `STAMP/Time_series_Self_Join_Fast.m`, `STAMP/stamp_mass.m` | Vector dài n − m + 1 (distance profile, cập nhật Matrix Profile) và chuỗi truy vấn đã đệm 0 được ghi vào vùng nhớ cấp một lần, theo khối tối đa 32.768 phần tử; V3, V4 ghi kết quả từng khối vào đúng chỗ thay vì nối dồn (`dist = [dist; d]`) |
| OPT 2 | `STAMP/Time_series_Self_Join_Fast.m` | Số hạng đầu của khoảng cách, chỉ phụ thuộc T và m, tính một lần thay vì mỗi truy vấn |
| OPT 2 | `STAMP/stamp_mass.m` | Phần của MASS chỉ phụ thuộc T, m, k (trung bình và độ lệch chuẩn trượt; FFT của T – V2; FFT từng khối của T – V3; DCT từng khối của T – V4) tính một lần trước vòng lặp truy vấn, như STAMP gốc đã làm cho V1 (`fastfindNNPre`) |
| OPT 2 | `STAMP/stamp_mass.m` (V3) | FFT của truy vấn đã đệm 0 (`Y = fft(y)`) giống nhau ở mọi khối của cùng một truy vấn nên tính một lần cho mỗi truy vấn thay vì một lần cho mỗi khối; khối cuối (độ dài khác) vẫn tính riêng như mã gốc |
| OPT 2 | `STAMP/stamp_mass.m` (V4) | Cùng quy tắc với V3: `y_pad` chỉ phụ thuộc truy vấn, N và p2, nên các khối cùng hình dạng (cùng N, cùng p2) dùng chung `dct(y_pad, 'Type', 2)` trong một truy vấn; khối khác hình dạng tính riêng như mã gốc |
| OPT 1 | `STAMP/Time_series_Self_Join_Fast.m` | `sum(yPad.^2)` tạo một mảng 2n mới ở mỗi truy vấn; bình phương của m phần tử đầu được ghi vào vùng nhớ `yPad2` cấp một lần nên `sum(yPad2)` cộng đúng 2n giá trị như cũ |

Không thay đổi: thứ tự truy vấn (`randperm`), k, độ dài FFT/DCT, cách chia khối của V3/V4.
Kết quả của `fft`/`ifft`/`dct` luôn là mảng mới trong MATLAB; ở n = 2^16 các mảng này của V1
(độ dài 2n) và V2 (độ dài n) vượt ngưỡng trên nên vẫn cấp phát từ hệ điều hành mỗi truy
vấn. Phần này không tránh được khi giữ nguyên thuật toán và được đo riêng trong
`orig_opt_check.m`. STOMP, MPX, MOMP và Brute Force không cần tối ưu: với n ≤ 2^16, mảng
lớn nhất chúng tạo trong vòng lặp nhỏ hơn ngưỡng.

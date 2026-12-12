# Dataset Brute Force (`dataset/BF/`)

Thư mục chứa **5 bộ dữ liệu tổng hợp chuẩn kích thước nhỏ** (tổng dung lượng ~**0,29 MiB**), được sinh cố định với `seed = 1`. Các bộ này phục vụ kiểm chứng thuật toán **Brute Force thuần 2 vòng lặp** ($O(L^2 m)$, bộ nhớ $O(L)$) và chạy thử nhanh trên máy mới.

## Danh sách dữ liệu

| File | Loại chuỗi | Tham số sinh | Mục đích chính |
| --- | --- | --- | --- |
| `rw_n4096_s1.mat` | Random walk (`RW`) | `n = 4.096, seed = 1` | Đối chiếu BF thuần vs STAMP/STOMP/MOMP và chạy demo nhanh |
| `rw_n8192_s1.mat` | Random walk (`RW`) | `n = 8.192, seed = 1` | Kiểm chứng độ chính xác & thứ bậc thời gian ở quy mô vừa |
| `plant_n8192_m256_s1.mat` | Random walk cấy motif (`PLANT`) | `n = 8.192, m = 256, seed = 1` | Kiểm chứng tìm đúng cặp motif cấy lệch mức và gấp 3 biên độ |
| `sine_n8192_p300_s1.mat` | Sóng sin có nhiễu (`SINE`) | `n = 8.192, P = 300, seed = 1` | Kiểm chứng trường hợp đồng hạng / tuần hoàn ("mọi thứ đều là motif") |
| `noise_n8192_s1.mat` | Nhiễu trắng (`NOISE`) | `n = 8.192, seed = 1` | Kiểm chứng trường hợp xấu không có motif nổi bật ("không gì là motif") |

## Lưu ý sử dụng

- Mọi file đều lưu biến vector cột `T` định dạng MATLAB `-v7`.
- Trong các thực nghiệm đối chứng quy mô lớn ($n = 2^{14}\text{–}2^{19}$), Brute Force bản nhân ma trận theo khối (`brute_force_ui.m`) đóng vai trò chuẩn đối chứng (oracle) chạy trực tiếp trên các bộ dữ liệu trong `MOMP/`, `STAMP/`, `STOM/`, `other/` và chuỗi `make_dataset.m`.

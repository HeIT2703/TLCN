# MOMP — mã gốc

Nguồn: [trang MOMP](https://sites.google.com/view/momp2024) và
[thư mục mã chính thức](https://drive.google.com/drive/folders/13IGBrsxQXES8EXav6KGWo3NIunVvno3K).
Nguồn bổ sung: [GitHub của Maryam Shahcheraghi](https://github.com/maryam-shchgh/momp/tree/699300b25b6a13ce543c0fd88106f9c02a2ddc3a).
Ngày tải: 10/09/2026. Có **24 file `.m` gốc**: 9 file Drive ở đây và 15 file
mới trong `github_699300b/`. Nội dung từng file public giữ nguyên.

Tác giả bài báo MOMP: **Maryam Shahcheraghi, Chin-Chia Michael Yeh, Yan Zheng,
Junpeng Wang, Zhongfang Zhuang, Liang Wang, Mahashweta Das, Eamonn Keogh**.
Kho GitHub do Maryam Shahcheraghi duy trì; không suy ra bà là người viết từng
helper. Header `mpx_v2.m` ghi credit code/công thức cho **Kaveh Kamgar**.
Xem [citation đầy đủ](../../docs/REFERENCES.bib).

- `momp_v9.m`: hàm chính, khai báo
  `[momp_out, momp_loc] = momp_v9(T, m, verbose, run_mp, plotting)`.
- `momp_v9_global.m`, `momp_v9_score.m`: các biến thể đi kèm nguồn tác giả.
- `ktip_v1.m`, `MASS_s2.m`, `mpx_v2.m`, `paa.m`, `cat_timeseris.m`: mã hỗ trợ
  được phát hành trong cùng thư mục.
- `compile.m`: script minh họa tạo dữ liệu và gọi `momp_v9`; tên file được
  giữ nguyên như nguồn tác giả.

Benchmark chính thức nằm tại [dataset/MOMP](../../dataset/MOMP), được chia
thư mục theo bộ dữ liệu. Dữ liệu không được nhân bản vào thư mục mã nguồn.
Kích thước và SHA-256 từng file có trong [SOURCES.json](../../SOURCES.json).

## Phiên bản GitHub đã bổ sung

`github_699300b/` chứa `momp.m`, `momp_v2.m` đến `momp_v6.m`,
`momp_v4_AB.m`, `momp_v5_AB.m`, `ktip_v1.m`, `ktip_v2.m`, `mpx.m`,
`mpx_v2_AB.m`, `compile.m`, `findMotifs.m`, `genData.m` và README upstream.
Nhãn `github_699300b` chỉ nguồn/commit; không phải phiên bản thuật toán mới.

Sáu file GitHub trùng SHA-256 với bộ Drive được dùng chung tại thư mục này:
`MASS_s2.m`, `cat_timeseris.m`, `momp_v9.m`, `momp_v9_global.m`, `mpx_v2.m`,
`paa.m`. `ktip_v1.m` và `compile.m` cùng tên nhưng khác byte nên giữ riêng.
README upstream vẫn hướng dẫn **momp_v9**, là mặc định của demo.

Để nghiên cứu bản GitHub, thêm có chọn lọc thư mục này cho helper dùng chung,
rồi `github_699300b` lên trước MATLAB path; dùng `which <function> -all` để
kiểm tra file được gọi. Tránh `addpath(genpath('src'))` vì nguồn UCR/Drive/
GitHub có nhiều tên hàm trùng. Các script minh họa gốc có đường dẫn dữ liệu
riêng và có thể cần cấu hình ngoài src.

Các bản lịch sử/AB/helper mới **đã tải nhưng chưa tích hợp và kiểm thử chạy**.
UI dùng bản tích hợp v9/v9_score ngoài `src/`, có chỉnh sửa được ghi trong
[ui/INTEGRATIONS.md](../../ui/INTEGRATIONS.md). Không tự đặt v7/v8 hoặc coi
AB-join là bản thay thế trực tiếp cho self-join một chuỗi.

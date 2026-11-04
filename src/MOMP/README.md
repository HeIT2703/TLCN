# MOMP — mã nguồn đang giữ trong dự án

Phạm vi ngày **04/11/2026**: **21 file .m gốc**, gồm 8 file từ Drive và
13 file bổ sung từ GitHub trong github_699300b. Nội dung các file còn lại
được giữ nguyên từng byte; các bản người dùng loại đã có bản sao phục hồi
ngoài src và không còn trong danh mục nguồn hiện hành.

Nguồn: [trang MOMP](https://sites.google.com/view/momp2024),
[mã chính thức](https://drive.google.com/drive/folders/13IGBrsxQXES8EXav6KGWo3NIunVvno3K)
và [GitHub Maryam Shahcheraghi](https://github.com/maryam-shchgh/momp/tree/699300b25b6a13ce543c0fd88106f9c02a2ddc3a).

Tác giả bài báo: Maryam Shahcheraghi, Chin-Chia Michael Yeh, Yan Zheng,
Junpeng Wang, Zhongfang Zhuang, Liang Wang, Mahashweta Das, Eamonn Keogh.
Kho do Maryam Shahcheraghi duy trì; header mpx_v2 ghi credit Kaveh Kamgar.

- momp_v9.m: bản chính theo README tác giả; v9_score giữ làm bản bổ sung.
- github_699300b/: momp.m, momp_v2.m đến momp_v6.m; các helper KTIP/MPX,
  findMotifs, genData và script minh họa compile theo nguồn/commit ghim.
- ktip_v1, MASS_s2, mpx_v2, paa, cat_timeseris và compile của bộ Drive
  được giữ ở thư mục này. Các helper khác byte giữa Drive/GitHub giữ riêng.
- mpx_v2_AB còn là helper tham khảo của nguồn; không được thêm làm lựa chọn
  chạy hoặc thuật toán benchmark trong đợt tinh gọn này.

UI có sáu bản chính v2/v3/v4/v5/v6/v9 và v9_score bổ sung, dùng adapter
ngoài src. Xem [MOMP_VERSIONS.md](../../ui/MOMP_VERSIONS.md) và
[INTEGRATIONS.md](../../ui/INTEGRATIONS.md). Bản momp.m đời đầu chỉ tham khảo.

Hash/URL/credit từng file nằm trong [SOURCES.json](../../SOURCES.json).
Benchmark gốc ở [dataset/MOMP](../../dataset/MOMP). Tránh addpath(genpath('src'))
vì các gói nguồn chứa nhiều hàm trùng tên; chỉ nạp thư mục cần dùng và kiểm
tra which <function> -all. Script minh họa nguồn có thể cần cấu hình đường
dẫn dữ liệu trước khi chạy.

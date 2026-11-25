# Ghi chú cho Huy (không đưa vào báo cáo)

Cập nhật: 04/11/2026. Mọi số liệu dưới đây đến từ các lần chạy thật trong
`bao-cao/output/results/` (MATLAB R2025a, máy i5-12500H).

## 1. Kết quả khảo sát mã nguồn (Giai đoạn 0)

Mã thuật toán là mã công khai của tác giả gốc; phần nhóm làm là lớp tích hợp
`ui/integrations/*` và giao diện MOMP Lab (`ui/`). Báo cáo ghi rõ nguồn gốc này.

| Bảng giả mã (Chương 3) | Hàm MATLAB đang chạy | File |
|---|---|---|
| Bảng 2 – MOMP | `momp_v9_ui` (vòng lặp chính) | `ui/integrations/MOMP/momp_v9_ui.m` |
| Bảng 3 – KTIP | `ktip_v1` (giữ nguyên mã gốc) | `ui/integrations/MOMP/ktip_v1.m` |
| Bảng 4 – lbMP | các dòng 35–62 của `momp_v9_ui` (PAA → `mpx_v2` thô → công thức compLB) | như trên |
| Bảng 5 – tinh chỉnh bsf | `refineOriginal` (hàm cục bộ) | như trên |
| Bảng 6 – cắt tỉa | `pruneOriginal` (hàm cục bộ) | như trên |
| Dòng 12–13 Bảng 2 – MP chính xác | `mpx_v2` (MPX của Kaveh Kamgar) | `ui/integrations/MOMP/mpx_v2.m` |

**(a) STAMP gọi MASS nào?** STAMP (`ui/integrations/STAMP/Time_series_Self_Join_Fast.m`)
gọi hai hàm con nằm ngay trong file là `fastfindNNPre`/`fastfindNN` – MASS của
Mueen ở dạng gốc: đệm cả T và truy vấn tới 2n rồi nhân FFT, thống kê trượt bằng
cumsum. Theo cách phân loại ở mục 3.1 thì đây là dạng **MASS V1** (tích chập đầy
đủ). STAMP **không** gọi các file MASS_V2/V3/V4; ba file đó chỉ dùng trong lựa
chọn "MASS exhaustive" của giao diện (`ui/+motifdemo/massSearch.m`).

**(b) Bước MP chính xác cuối cùng của MOMP** gọi `mpx_v2` (MPX – cập nhật hiệp
phương sai theo đường chéo, cùng họ STOMP/SCAMP, viết bằng vòng lặp vô hướng).
`mpx_v2` cũng được dùng để tính MP trên chuỗi giảm mẫu (AMP) ở mọi mức. Vì vậy
mốc chính để tính speedup và đối chiếu mô hình chi phí là **MPX chạy trên toàn
chuỗi** (`experiments/run_mpx_full.m`), không phải SCAMP như bài báo.

**(c) Cắt tỉa và ghép nối** (`pruneOriginal`):
1. Vị trí mục tiêu = các vị trí có lbMP ≤ bsf (cộng sai số tương đối 1e-10).
2. Gom các vị trí liên tiếp thành từng vùng; mỗi vùng mở rộng lề trái
   floor(m/4) và lề phải m−1+floor(m/4) để mọi đoạn con bắt đầu ở vị trí mục
   tiêu còn đủ m điểm.
3. Các vùng chồng lấn được hợp nhất bằng mặt nạ logic (không lặp dữ liệu).
4. Mảng `map` giữ chỉ số gốc của từng điểm; dữ liệu được lấy lại từ chuỗi gốc
   rồi tịnh tiến từng vùng cho liền mức với vùng trước (như `cat_T` của mã gốc).
5. Ở bước MP chính xác, mọi cửa sổ đi qua chỗ nối (chỉ số gốc không liên tục)
   bị loại; vùng loại trừ được tính theo chỉ số gốc. Ở các mức thô, cửa sổ qua
   chỗ nối vẫn được dùng (chỉ làm cận dưới lỏng hơn) và vùng loại trừ được nới
   dsr−1 mẫu để không bỏ sót cặp nào do lệch lưới.

**(d) Ghi log anytime:** MOMP lưu `detail.history` mỗi vòng
`[dsr, số mẫu còn lại, bsf, giây]`. STAMP và STOMP ghi qua `motifdemo.checkpoint`
(thời điểm, tiến độ, bsf hiện tại), tối thiểu cách nhau 0,25 s, quá 400 điểm thì
nén đôi. STAMP chưa ghi theo mỗi 1% truy vấn như đề xuất; nhóm dùng nhịp thời
gian sẵn có và nêu rõ trong bài.

**(e) Hình 31–42 (mục 3.4.3)** không do mã trong dự án tạo ra: không tìm thấy
mã sinh hình trong `KLCN_V2/`, `thesis_experiments/`, `review_output/`; phong cách
hình (font, bố cục) khác MATLAB; Hình 41 bắt đầu ở dsr = 32 với m = 1024 (quy tắc
m/32 của bài báo) trong khi mã v9 luôn bắt đầu ở 64. Chương 4 vẽ hình mới từ mã
của nhóm và chỉ dẫn lại Hình 37, 41 để so sánh.

## 2. Những điểm mã khác Chương 3 / bài báo (đưa vào mục 4.4.7)

- **Lịch dsr:** mã gốc `src/MOMP/momp_v9.m` dòng 48 tính dsr theo m nhưng dòng 49
  ghi đè `dd = 64`. Bản tích hợp lấy `min(64, 2^floor(log2(m/2)))`. Với mọi
  m ≥ 128, MOMP chạy 6 mức thô (64, 32, …, 2) rồi bước chính xác — **không phải
  log₂(m/32) vòng** như mục 3.4.3/3.4.4. Chỉ khi m = 2048 thì hai quy tắc trùng nhau.
  Nhóm KHÔNG sửa dd cho khớp bài báo.
- **AMP nhân √dsr**, không phải dsr (mục 2.3.3 và 3.4.3 đang ghi "nhân với dsr").
- **Công thức lbMP** trong mã: lbMP(i) = √dsr·AMP(i) − KTIP(i) − min_{j≠i} KTIP(j)
  (kiểm thử U8). Đúng với "max" ở dòng 5 Bảng 4. Thực nghiệm cho 0% vị trí vi
  phạm lbMP ≤ MP (xem mục 4 của ghi chú này).
- **Thuật toán MP ở bước cuối** là MPX, không phải SCAMP.

## 3. Lỗi đã phát hiện / đã sửa

- Chưa phải sửa mã thuật toán nào: 23/23 kiểm thử đơn vị đạt
  (`results/test_units.csv`), 188/188 lần chạy khớp brute force
  (`results/test_correctness.csv`).

## 4. Mâu thuẫn phát hiện ở Lời mở đầu và Chương 1–3 (nhóm không tự sửa)

1. "Hình 23" được dùng hai lần (Hình 23 ở 3.2.1 và "Hình 23. Minh họa cho Matrix Profile").
2. Mục "2.1.3" xuất hiện hai lần (Ma trận khoảng cách… và Hạn chế của MP…).
3. Mục 3.4.4 còn câu ghi chú nội bộ: "(mình lưu ý: có lẽ là dòng 7 theo đánh số gốc)".
4. Mục 2.3.3 và 3.4.3 ghi AMP "nhân với dsr"; công thức trong mã là √dsr.
5. Mục 3.4.3/3.4.4: dsr khởi đầu m/32 và số vòng log₂(m/32) – mã v9 dùng 64 cố định.
6. Mục 3.4.3 nói bước cuối dùng SCAMP – mã của nhóm dùng MPX.
7. Mô hình chi phí 3.4.6: "p = 90% ≈ 41 lần", "p = 99% ≈ 1.250 lần", "hòa vốn ≈ 40%"
   không khớp công thức ½·1/(1−p)² (cho 50 lần, 5.000 lần, hòa vốn ≈ 29%).
   (Phân tích ở mục 6 của ghi chú này; báo cáo không nêu độ lệch này.)
   Chương 5 (mục 5.6) dùng giá trị theo đúng công thức (hòa vốn 29,3%, 50×–5.000×
   ở p = 90–99%); người sửa mục 3.4.6 cần chỉnh 40% / 41× / 1.250× cho khớp.
8. Mục 3.4.6b nói "Hình 43 minh họa … từ 81% … xuống 62%" – nội dung này thuộc Hình 45.
9. Các mục con của 2.2 và 2.3 dùng style Heading 4, các chương khác dùng Heading 3.
10. Mục 3.4.9 (iMOMP) còn trống.
11. Tài liệu tham khảo: [9] và [18] là cùng một bài; [12] và [13] trùng nhau;
    [11] chưa đủ thông tin (tác giả, năm, nơi công bố).
12. Lời mở đầu (Phương pháp c) cam kết "sử dụng chung một số hàm nền tảng (tính
    khoảng cách Euclid chuẩn hóa Z, PAA...)". Thực tế mỗi mã gốc tự tính trung
    bình/độ lệch chuẩn theo cách riêng (STAMP: cumsum; STOMP: cumsum; MPX: trung
    bình trượt có bù sai số; KTIP: movstd). Cái thật sự dùng chung là hợp đồng dữ
    liệu (validateInput, phép biến đổi affine, mặt nạ đoạn hằng, vùng loại trừ
    |i−j| > floor(m/2), tính lại khoảng cách bằng `motifdemo.normalize`). Mục 4.2
    của báo cáo trình bày đúng như vậy (không sửa câu ở Lời mở đầu).
13. MỤC LỤC trong file gốc đang trống (không có trường TOC). Các tiêu đề Chương
    4–5 dùng đúng style Heading 1/2/3 nên khi chèn mục lục tự động trong Word
    (References → Table of Contents) sẽ tự hiện đủ.
14. Lời mở đầu (Nhiệm vụ 3, Phương pháp c, e) có nhắc SCRIMP++ và STEM; Chương
    4–5 không cài đặt/nhắc tới hai thuật toán này (theo quyết định của Huy).
    Người sửa Phần 1–3 sau này nên chỉnh cho khớp.
15. Hình 37 (AMP vượt MP ở 44,7% vị trí) – con số 44,7% không có trong bài báo
    (docs/tai-lieu/MOMP_DeskTop.pdf); nguồn của hình chưa rõ.
16. Bảng 3 (KTIP, ảnh chụp từ bài báo) dòng 8 và 10 viết `if dist < temp`. Đọc theo
    nghĩa đen trên khoảng cách thì ra khoảng cách **nhỏ nhất**, trái với định nghĩa
    KTIP (bán kính = khoảng cách **lớn nhất**). Mã gốc `ktip_v1` so sánh trên tương
    quan (giữ tương quan nhỏ nhất = khoảng cách lớn nhất) nên đúng. Mục 4.4.2 đã nêu
    trung tính; người sửa Chương 3 có thể thêm một chú thích dưới Bảng 3.

## 5. Tóm tắt kết quả (đều trích từ `results/*.csv`)

| Nội dung | Kết quả | File |
|---|---|---|
| Tính đúng | 23/23 kiểm thử đơn vị; 188/188 lần chạy khớp brute force; 278/278 lần đo ở TN2–TN7 cùng khoảng cách, cùng cặp với thuật toán tham chiếu | `test_units.csv`, `test_correctness.csv`, `exp1_correctness.csv` |
| lbMP ≤ MP | 0 vị trí vi phạm trên random walk (3 seed, m = 256/1024) và 11 bộ ★ | `test_lbmp.csv`, `test_lbmp_star.csv` |
| Theo n (RW, m = 1024) | p = 27,6–57,3% (không đơn điệu); speedup so với MPX 0,96–2,13× (cao nhất ở 2¹⁹; 1,93×(*) ở 2²⁰); so với STOMP 7,40×(*), STAMP 49,7×(*) ở 2²⁰ | `summary_exp2_n.csv` |
| Theo m (n = 2¹⁶) | m = 128, 256 chậm hơn MPX (0,67×, 0,75×); dsr khởi đầu 64 hay m/32 cho cùng p | `summary_exp3_m.csv`, `exp3_dsr_ablation.csv` |
| Nhiễu / trường hợp xấu | σ: 0 → 2 làm speedup so với MPX giảm 1,14× → 0,66×; NOISE 0,67×, SINE 0,68× (p = 0) | `summary_exp4_noise.csv` |
| Anytime | ở n = 2¹⁶ MOMP có motif cuối sau 0,083 s (1% thời gian chạy); STAMP 34%, STOMP 39% | `summary_exp6_anytime.csv` |
| Chi phí ghi log | MOMP +11,1%; MPX −2,9%; STOMP +1,9%; STAMP +1,3% | `summary_exp6_overhead.csv` |
| 11 bộ ★ (2¹⁶ mẫu đầu, m = 512) | trung bình nhân 1,50× so với MPX, 5,41× so với STOMP, 35,7× so với STAMP; nhanh hơn MPX ở 6/11 bộ, tốt nhất CINC 6,32×; 5 bộ p ≈ 0 | `summary_exp7_geomean.csv`, `summary_exp7_real.csv` |
| Giải thích p trên bộ ★ | Spearman giữa p và tỷ số tương phản median(MP)/bsf là 0,50; giữa p và TLB 2-to-1 là 0,83 | `exp7_mp_stats.csv` |

Câu chuyện trung thực: MOMP luôn chính xác và luôn nhanh hơn STOMP/STAMP trong
MATLAB, nhưng phần lợi riêng của cơ chế cắt tỉa (so với MPX – thuật toán MP mà
chính MOMP gọi) chỉ 0,66×–6,32× tùy dữ liệu; phần lớn chênh lệch so với STOMP
đến từ MPX nhanh hơn STOMP trong MATLAB (3,20–4,74× trên random walk, TN2).

## 6. Mô hình chi phí: bài báo tự mâu thuẫn (chỉ để Huy biết, không đưa vào bài)

- Công thức trong bài báo (đã đọc lại PDF): speedup = ½ · 1/(1−p)². Thay số:
  hòa vốn khi p = 1 − 1/√2 ≈ 29,3%; p = 90% → 50×; p = 99% → 5.000×.
- Văn bản bài báo (và mục 3.4.6 của tiểu luận) lại ghi hòa vốn ≈ 40%, p = 90% ≈ 41×,
  p = 99% ≈ 1.250×. Không có hệ số nào làm cả ba số khớp cùng lúc với công thức.
- Số đo của nhóm (`exp5_cost_model.csv`, 30 cấu hình): 19 điểm nằm trên hoặc trùng
  đường ½·1/(1−p)²; tỷ số speedup đo / 1/(1−p)² có trung vị 0,53 (0,09–0,69), tức
  hệ số ½ khớp khá tốt với chi phí phụ thực tế. p lớn nhất đo được là 78,9% (STATOR)
  nên dải 90–99% của bài báo không kiểm chứng được.
- Lệch lớn nhất là STATOR/CINC: cùng p ≈ 78–79% nhưng speedup 2,03× so với 6,32×,
  vì STATOR cắt muộn (99,6% dữ liệu vẫn vào mức 2-to-1) – mô hình chỉ dùng p cuối
  nên không phân biệt cắt sớm hay muộn. Mục 5.6 trình bày phần này.

## 7. Quyết định của Huy (04/11/2026)

- Lưới thực nghiệm phương án B; warm-up mỗi thuật toán một lần mỗi phiên.
- Dữ liệu ★: 2¹⁶ mẫu đầu, m = 512; đại diện MIT-BIH là bản ghi 100 và LTDB 14046.
- Không sửa Lời mở đầu, Chương 1–3; không nhắc SCRIMP/SCRIMP++ ở Chương 4–5 và
  Kết luận (kể cả không giải thích vì sao).
- Mục lục Chương 4–5 được thêm mục 4.7 (MOMP Lab).

## 8. Những điểm chưa kiểm chứng được / cần lưu ý khi bảo vệ

- n = 2²⁰: không có thuật toán tham chiếu chạy thật (MPX ở mức này ≈ 58 phút ngoại
  suy); kết quả MOMP ở 2²⁰ chỉ dựa vào tính chính xác ở mọi n nhỏ hơn và lbMP.
- Số ngoại suy (*): sai số tương đối lớn nhất của mô hình khớp là 22% (STOMP),
  13% (STAMP), 2% (MPX) – chỉ nên đọc như bậc độ lớn (`fit_exp2.csv`).
- Thời gian MOMP có ghi log lớn hơn khoảng 11%, nên speedup của MOMP trong Chương 5
  là ước lượng thận trọng.
- Bộ ★ chỉ dùng đoạn đầu 2¹⁶ mẫu; motif nổi bật trên toàn chuỗi có thể không nằm
  trong đoạn đầu.
- Thời gian ở mục 4.7 (ảnh MOMP Lab) là một lần chạy duy nhất, chỉ để minh họa.

## 9. Thay đổi ở vòng hoàn thiện cuối

- **Giao diện (`ui/+motifdemo/buildMainUI.m`):** các ô số nguyên (m, Cột, Từ, n,
  Seed, Lặp, Cửa sổ) hiển thị số nguyên (`ValueDisplayFormat '%d'`), trước đây hiện
  `1.638e+04`. Chưa commit; nằm trên nhánh `ui-upgrade`. Bằng chứng kiểm thử:
  `review_output/2026-11-04/ui_numeric_format/`.
- **Script chụp `capture_ui.m`:** đóng băng giao diện trước khi chụp ảnh streaming,
  để ảnh và dòng `stream` trong `ui_capture.csv` cùng một trạng thái (trước đây ảnh
  chụp chậm hơn CSV khoảng 1 giây). Đặt Cửa sổ 512 sau khi nạp dữ liệu (mặc định
  của giao diện khi bật streaming là 64 < m, theo thiết kế ghi trong `ui/README.md`).
- **Bộ dựng báo cáo:** đếm dòng mã theo LF (vài file gốc kết thúc dòng bằng CR CR LF,
  trước đây sinh dòng trống giả trong Đoạn mã 4 và 8); khối mã và bảng ngắn không bị
  ngắt ngang trang; thêm `\prod`, `\overline` cho công thức trung bình nhân; sửa một
  f-string chưa tính ở mục 5.9.3; `check_report.py` kiểm thêm biểu thức chưa tính và
  chỉ đếm số hình/bảng ở đoạn chú thích.
- **Hình MATLAB:** dấu phẩy thập phân, dấu chấm hàng nghìn trong chữ trên hình; sửa
  chữ bị cắt (sơ đồ luồng, nhãn B), chú giải đè đường, trục log cho hình theo m.

## 10. Cách chạy lại (MATLAB R2025a, đường dẫn tuyệt đối)

```
"C:\Program Files\MATLAB\R2025a\bin\matlab.exe" -batch "cd('D:/Learning/KLCN/Code/bao-cao/output/experiments'); run_all"
```

Thứ tự tương ứng trong `experiments/`:
1. `run_all` – kiểm thử + mọi thực nghiệm + `summarize_results` (vài giờ; ghi `results/`).
2. `run_check` – kiểm tra nhanh (vài phút; ghi `results_check/`, báo `RUN_CHECK_PASS=1`).
3. `exp7_mp_stats` – đặc trưng MP của bộ ★ (Bảng 30).
4. `capture_ui` – chụp 4 ảnh MOMP Lab và ghi `results/ui_capture.csv`
   (không chạy song song với phép đo khác).
5. `make_figures(fullfile(fileparts(pwd),'results'), fullfile(fileparts(pwd),'figures'))`.

Dựng báo cáo (Python 3, chỉ thư viện chuẩn), tại `report/build/`:
```
python -I build_report.py
python -I check_report.py
```
PDF xuất bằng Word (mở chỉ đọc, Lưu dưới dạng PDF). Nếu chèn Mục lục tự động trong
Word, nhớ cập nhật trường (F9) trước khi xuất PDF.

## 11. Đợt nâng cấp theo góp ý giảng viên (23/11/2026)

Huy duyệt kế hoạch ("Duyệt theo đề xuất"). Những gì đã đổi:

**Số liệu và chuẩn đối chiếu**
- Ví dụ xuyên suốt cho cả Chương 4–5: EOG one hour 50 Hz (EOG50), m = 512. Tần số
  50 Hz ghi "theo tên tệp và mục V của bài báo"; `SOURCES.json` không có
  `sampling_hz` cho bộ này và nhóm KHÔNG sửa file đó, nên MOMP Lab để trống cột
  t_A, t_B khi chạy EOG50 (giao diện không tự suy tần số). Báo cáo tự đổi sang giây.
- Đáp án vét cạn (`bf_reference.m`, nhân ma trận khối) cho mọi cấu hình n ≤ 2^17;
  TN1 giờ đối chiếu với vét cạn chứ không còn lấy STOMP làm đáp án. n > 2^17 (chỉ
  có ở TN2) vẫn dùng STOMP/MPX.
- MASS làm lại (exp0): lưới 3 bộ × 3 n × 3 m × 2 cách chuẩn bị dữ liệu, 20 truy
  vấn, có khởi động, xáo thứ tự, đo riêng phần tiền xử lý của fastfindNN; báo
  e_max, MAE, RMSE, e_rel và thời gian vét cạn. Tiêu chí chọn bản MASS chính được
  viết trước khi xem số liệu (mục 4.3.1).
- Mới: exp8 (các phiên bản MOMP v2–v6, v9, v9_score), exp9 (STAMP gốc so với
  "STAMP–MASS vét cạn"), exp_eog50 (EOG50 theo n và m), ex_canonical (số liệu
  công thức trên EOG50), exp10 (streaming trước/sau), test_incremental.
- Chú thích mọi bảng/hình có số liệu giờ ghi "số liệu: <file>, tạo bởi <script>"
  (bảng tra trong `report/build/provenance.py`, mục 5.10.4 có bảng tổng hợp).

**Streaming (nhánh git `streaming-incremental`, chưa commit)**
- Ý giảng viên "chỉ giữ motif quá khứ": ĐÚNG nếu giữ kèm dữ liệu thô (cặp cũ không
  đổi khoảng cách ⇒ bsf mới = min(bsf cũ, min_j d(j, đoạn mới))); SAI nếu bỏ dữ liệu
  thô (phản ví dụ: đoạn cũ X không thuộc motif, đoạn mới C giống X hơn motif cũ).
  Mục 4.7.4 trình bày cả hai ý; nên nói đúng như vậy khi bảo vệ.
- Bộ máy `ui/+motifdemo/IncrementalMotif.m`: O(N) mỗi mẫu, công thức đường chéo
  df/dg của MPX/SCAMP [19] (cùng công thức `ktip_v1` dùng), tính lại chính xác mỗi
  1024 đoạn và ghi độ trôi lớn nhất; tùy chọn duy trì cả MP kiểu STAMPI [15].
- MOMP Lab: ô "cơ chế" khi bật streaming – "Gia tăng chính xác" (mặc định, tính
  ngay trong giao diện, không tạo tiến trình phụ/thư mục tạm) hoặc "Tính lại bằng
  worker" (cách cũ, giữ để kiểm chứng chéo). Smoke test cũ đặt rõ chế độ worker.

**Sửa nội dung**
- iMOMP: bài báo định nghĩa iMOMP là MOMP xen kẽ (interleaved) trên một TẬP chuỗi
  (bài toán MISTS), không phải thuật toán dòng dữ liệu. Bản trước của 4.7.3 và
  Hướng phát triển hiểu sai, đã sửa. Lưu ý mục 3.4.9 (Chương 3, đang trống) – người
  viết mục đó cần theo đúng định nghĩa này.
- Ký hiệu: truy hồi STOMP viết QT_{i+1,j+1} = QT_{i,j} − t_i t_j + t_{i+m} t_{j+m};
  KTIP luôn kèm chỉ số dsr; speedup ký hiệu S_A, trung bình nhân GM. KTIP trong mã
  là HAI PHÍA (|l| < dsr), trong khi mục 2.3.3 viết một phía – 4.4.2 đã ghi chú.
- README của MOMP chỉ có một dòng lệnh mẫu gọi momp_v9; câu trong báo cáo đổi thành
  "README hướng dẫn chạy MOMP bằng momp_v9" (không còn "bản mặc định").
- Hình minh họa cắt tỉa (Hình 54 cũ) ghi rõ là minh họa với các nhóm vị trí chọn sẵn.

**Tài liệu tham khảo**
- Thêm [28] Mueen & Keogh, KDD 2010 (motif trên cửa sổ trượt), DOI đã kiểm.
- Không trích STOMPI: chưa xác định được mục cụ thể trong bài nguồn, nên báo cáo
  chỉ trích STAMPI (Matrix Profile I [15]).
- Tên bài MOMP lệch nhau: PDF/README ghi "Matrix Profile XXXI: Motif-Only Matrix
  Profile: Orders of Magnitude Faster", còn Crossref (`docs/REFERENCES.bib`) ghi
  "Matrix Profile XXXI: Motif Discovery Made Faster" (DOI 10.1109/ICKG63256.2024.00049).
  [9] và [18] là cùng một bài – người sửa phần tài liệu nên gộp và chọn một tên.

## 12. Số liệu của đợt nâng cấp (chạy 23/11/2026, MATLAB R2025a, 4 luồng)

Mọi số dưới đây đọc từ `bao-cao/output/results/*.csv`; báo cáo tự lấy lại từ các file
đó khi dựng, nên nếu chạy lại thực nghiệm thì số trong docx đổi theo.

**Đáp án vét cạn (`bf_reference.csv`)** – 34 cấu hình, mọi cấu hình n ≤ 2^17.
- EOG50, m = 512: 2^16 → cặp (946, 62969), d = 4,441710; 2^17 → (62962, 83627), d = 4,372424.
- Đối chiếu (`exp1_correctness.csv`): 163 cấu hình có đáp án vét cạn, mọi lần chạy
  cho cùng khoảng cách VÀ cùng cặp; sai lệch bằng 0 ở 12 chữ số thập phân.
- LƯU Ý khi bảo vệ: khoảng cách ghi trong file kết quả là khoảng cách TÍNH LẠI từ hai
  đoạn của cặp trả về (runAlgorithm), khoảng cách nội bộ của thuật toán chỉ được kiểm
  tra khớp trong 10⁻⁵·√m. Vì vậy "sai lệch 0" nghĩa là "trả về đúng cặp tối ưu", không
  phải "sai số số học bằng 0". Sai số số học được đo riêng: MASS (exp0) và bộ máy gia
  tăng (exp10, test_incremental). Mục 5.2 đã ghi rõ điều này; hình "bản đồ sai lệch"
  trong kế hoạch bị bỏ vì toàn bộ điểm bằng 0.

**MASS (exp0, `summary_exp0_mass.csv`)** – 4 bản đều đúng: e_max < 10⁻⁶ ở cả 54 cấu hình
và đúng láng giềng gần nhất 540/540 truy vấn. Theo tiêu chí đặt trước, MASS_V2 thắng
(nhanh nhất theo trung bình nhân; V3 chậm hơn ≈ 4 %, fastfindNN ≈ 26–28 %, V4 ≈ 22 lần).

**STAMP gốc so với MASS vét cạn (exp9)** – MASS_V2 chậm hơn 4 % ở n = 2^14 nhưng
nhanh hơn 28 % ở n = 2^15; MASS_V4 chậm 23 lần (chỉ đo ở 2^14). STAMP gốc vẫn là
mốc thời gian chính.

**Các phiên bản MOMP (exp8, n = 2^16, m = 512, 4 bộ)** – cả 7 bản đúng trên cả 4 bộ.
v9 KHÔNG phải bản nhanh nhất: v5, v6 nhanh hơn chủ yếu nhờ CinC (v5 0,63 lần thời gian
v9); v9 đi qua 7 vòng, v5/v6 chỉ 3 vòng. Báo cáo vẫn chọn v9 vì README hướng dẫn bản này
và các bản cũ không có mô tả thay đổi – nếu bị hỏi, nói đúng như vậy.

**EOG50 theo n (m = 512) và theo m (n = 2^16)**
- MOMP 0,48 / 1,24 / 4,12 / 17,46 s ở n = 2^14..2^17; speedup so với MPX 1,43 / 2,27 /
  2,72 / 2,60.
- ĐIỂM BẤT THƯỜNG: STOMP ở 2^17 mất 363,7 s, gấp 11,8 lần ở 2^16 (MPX và MOMP chỉ gấp
  ≈ 4 lần); ba lần đo sát nhau nên không phải nhiễu. Nhóm chưa tìm nguyên nhân. Báo
  cáo KHÔNG dùng speedup 20,8× so với STOMP ở 2^17 để kết luận; dùng MPX làm mốc.
- Theo m: MOMP nhanh hơn MPX ở mọi m, speedup lớn nhất ở m = 512 (2,70×), nhỏ nhất ở
  m = 128 (1,15×); speedup đi cùng tỷ lệ cắt tỉa (m = 128: 35 %, 256: 81 %, 512: 71 %).

**Streaming (exp10, m = 512, đoạn đầu 2^16 mẫu)**
- Bộ máy gia tăng, n = 65 536 (trung vị / p95 mỗi mẫu): EOG50 0,473 / 0,672 ms (1/fs = 20 ms);
  MIT-BIH 100 0,505 / 0,769 ms (1/fs ≈ 2,78 ms). Có duy trì cả MP: 0,577 và 0,601 ms.
  Mọi mốc đều khớp vét cạn (sai lệch ≤ 4·10⁻¹³, cùng cặp); MP gia tăng lệch MP của MPX
  tối đa 1,2·10⁻¹¹.
- Tính lại cả tiền tố ở n = 65 536 (trung vị): EOG50 MOMP 4,9 s / MPX 12,3 s / STOMP 37,1 s;
  MIT-BIH 100 MOMP 17,5 s / MPX 11,8 s / STOMP 38,1 s (ở MIT-BIH, MPX nhanh hơn MOMP vì
  MOMP gần như không cắt tỉa được). So với cách tính lại nhanh nhất, chi phí mỗi mẫu của bộ
  máy gia tăng nhỏ hơn khoảng 10 000 – 23 000 lần.
- Chạy thật giao diện (EOG50, 600 mẫu, m = 64, 0,05 s/mẫu): gia tăng có kết quả đầu sau
  5,54 s (dữ liệu đủ ở 4,85 s), công bố 399 tiền tố, trễ trung vị 0,023 s; worker (STOMP)
  có kết quả đầu sau 14,69 s (dữ liệu đủ ở 6,40 s), 226 tiền tố, trễ trung vị 0,12 s. Kết
  quả cuối của cả hai khớp vét cạn.
- LƯU Ý: số đo exp10 (MOMP 4,9 s ở EOG50 2^16) cao hơn exp_eog50 (4,1 s) dù cùng cấu
  hình – hai lần đo ở hai thời điểm khác nhau trong ngày; mỗi mục của báo cáo dùng đúng
  file của thực nghiệm đó, không trộn.

**Kiểm thử (23/11/2026)** – test_incremental 7/7; 9 bộ test giao diện 58/58; smoke_realtime,
smoke_smoothing đạt. Bằng chứng: `review_output/2026-11-23/streaming_incremental/`.
Hai test streaming ban đầu sai do cách kiểm tra (không phải lỗi bộ máy) và đã sửa:
(1) cặp có d = 0 đúng – căn bậc hai khuếch đại sai số làm tròn, nên so cặp và d²;
(2) chuỗi thử quá ngắn so với thời gian vẽ khung đầu của giao diện ẩn.

**Hình** – đã sửa lỗi trong hàm `commaTicks` (cả `make_figures.m` lẫn `make_figures_v2.m`):
hàm đổi nhãn vạch chia sang dấu phẩy nhưng không cố định vị trí vạch, nên khi xuất ảnh
ở kích thước khác, nhãn có thể lệch khỏi giá trị thật (đã thấy ở hình mức PAA: trục ghi
−3…0 trong khi dữ liệu là −2,3…2,8). Mọi hình đã được vẽ lại sau khi sửa.

**Rà PDF trang 103–211 (23/11/2026) – đã sửa**
- Tóm tắt đầu Chương 5 ghi 513/513 lần chạy (43 cấu hình) trong khi Bảng đối chiếu ghi
  523/523 (45 cấu hình): hai con số khác phạm vi (chỉ cấu hình có vét cạn, so với cả cấu
  hình đối chiếu với MPX). Câu tóm tắt giờ nói rõ phạm vi.
- Chú thích bảng/hình bị tách sang trang sau (Bảng 20, Hình 67): chú thích nay giữ trọn
  trên một trang; hình từng vòng MOMP thu nhỏ còn 13 cm để hình và chú thích cùng trang.
- "p trên 50 % ở n ≥ 2^17" sai với số đo (2^18 là 47,4 %): câu nay tính từ dữ liệu
  ("28 % – 33 % ở n ≤ 2^16 và 47 % – 57 % ở n ≥ 2^17").
- Cùng cấu hình EOG50 (2^16, m = 512) có số khác nhau giữa các mục vì đo ở 4 thực nghiệm
  (04/11 và 23/11): đã thêm đoạn nêu rõ khoảng dao động (MOMP 4,12–5,12 s; STOMP
  29,6–49,6 s; t_MPX/t_MOMP 2,51–2,72) và nguyên tắc chỉ so trong cùng thực nghiệm.
- Mục 4.4.1: bỏ câu trùng; chỉ gọi là "nhanh hơn v9" khi chênh trên 5 %.
- Mục 5.9: thêm giá trị lớn nhất mỗi mẫu (đã hứa trong phần phương pháp).
- Số cấu hình "nhanh hơn STOMP" nay gồm cả ví dụ EOG50 (37 cấu hình).
- Ký hiệu chỉ số dưới viết dạng t_n, μ_A… đổi thành chỉ số dưới thật; hai phương trình
  dài tách dòng; ô bảng bị ngắt chữ ("EOG5|0", "…Join_Fa|st"); "23.6 GB" → "23,6 GB";
  chữ chú thích nhỏ trong Hình 57–59 phóng to; nhãn "chỗ nối" ở Hình 64(b) không còn
  chạm tiêu đề.

**Còn lại, không sửa (chấp nhận được)**
- Một số khoảng trống cuối trang do hình/bảng lớn bị đẩy sang trang sau (Word tự xếp).
- Vài dòng mã dài trong Đoạn mã bị Word xuống dòng (giữ Consolas 10 pt theo quy định).
- Chữ trong ảnh chụp giao diện (Hình 68–71) nhỏ do chụp nguyên màn hình.
- Sáu bảng cũ của Chương 5 rộng hơn khối chữ một chút (vẫn trong lề trang).
- "SCRIMP++" chỉ còn trong tài liệu [16] của danh mục gốc [1]–[18] (phải giữ nguyên
  từng byte), không được trích ở Chương 4–5.


## 13. Đợt nâng cấp streaming – GPU – Batch và đợt đo results_v3 (23–24/11/2026)

Làm theo bản nhận xét "Nâng cấp hệ thống (streaming, GPU, UI), chạy thực nghiệm mở rộng
(tối đa 15 tiếng) và hoàn thiện Chương 4 & 5". Quyết định của Huy: GPU viết bằng Python
CuPy; speedup báo so với cả Baseline và MPX; chạy lại toàn bộ vào thư mục mới (giữ
`results/` cũ); bỏ cả MAE và RMSE ở mục 4.3.1.

**Đã làm (giai đoạn 1 – hệ thống)**
- Baseline vét cạn MASS v1 (`ui/integrations/BASELINE/baseline_mass_v1.m`, bản CPU và GPU):
  thứ tự truy vấn cố định, kiểm chứng lại bằng khoảng cách trực tiếp, danh sách cặp đồng
  hạng (tối đa 10.000 cặp). Là đáp án cho mọi so sánh (MATCH / TIE / MISMATCH).
- GPU (`ui/integrations/GPU/motif_gpu.py`, chạy qua `.venv-gpu`): MPX GPU, MOMP v9 GPU
  (chỉ bước MPX lên GPU), Baseline GPU, vét cạn GPU theo đường chéo; float64, tắt FMA;
  tự quay về CPU khi lỗi (thực nghiệm đặt `MOMP_GPU_STRICT=1` để không quay về).
- Cửa sổ trượt trong `IncrementalMotif` (100.000 / 1.000.000 / tự nhập), O(W) mỗi mẫu,
  bộ đệm 2W cố định; Batch của MOMP Lab luôn chạy Baseline đầu và có cột "Khớp Baseline",
  "× Baseline"; nhãn "→ CPU (dự phòng)" khi bản GPU phải chạy CPU.
- Bằng chứng cổng kiểm tra: `review_output/2026-11-23/gpu_baseline_window/`
  (`GATE_NOTES.md`, 69/69 kiểm thử giao diện).

**Đợt đo (giai đoạn 2)** – bộ điều phối `experiments/run_v3.py`, kết quả ở
`output/results_v3/`, hình ở `output/figures_v3/`. Bắt đầu 23/11 20:02, dừng đúng 15,00 giờ
(24/11 11:02). Nhật ký: `results_v3/orchestrator.log`, `steps_done.csv`.
- 18/19 bước OK. `exp13_window`: STEP_TIMEOUT ở cấu hình W = 1.000.000 (giới hạn 6 giờ
  của bước; riêng giai đoạn lấp đầy cửa sổ đã O(W²)). W = 10.000 và 100.000 đo xong.
- `exp2_n`: BUDGET – lần đo MOMP CPU ở n = 2^20 đang chạy thì hết 15 giờ. Trước khi
  bước này bắt đầu, nhóm đổi thứ tự trong `exp2_n.m` thành "lượt GPU mọi n trước, lượt CPU
  sau" (chỉ đổi thứ tự, không đổi cách đo) để không mất số liệu GPU; nhờ vậy mọi thứ khác
  tới 2^19 và các bản GPU ở 2^20 đều có. Bản trước khi đổi thứ tự:
  `review_output/2026-11-24/report_before_v3/exp2_n_before_reorder.m`.
- Không có lần đo nào TIMEOUT / OOM / lỗi GPU (`run_status.csv` không có dòng nào).

**Kết quả chính (để trả lời khi bảo vệ)**
- 1.016/1.016 lần chạy MATCH (0 TIE, 0 MISMATCH); trừ 66 lần là chính đáp án tự so với
  mình thì báo cáo ghi 950/950 lần chạy của 46 cấu hình (Bảng 42). Baseline khớp vét cạn
  theo định nghĩa ở mọi cấu hình n ≤ 2^17 (Bảng 41).
- MOMP GPU nhanh hơn MOMP CPU 3,83× ở n = 2^19 và nhanh hơn Baseline GPU 13,0× (trung bình
  nhân, 11 bộ ★). NHƯNG MOMP GPU chậm hơn MPX GPU ở mọi cấu hình (0,29× – 0,98× theo n;
  0,33× – 0,85× trên 11 bộ): KTIP, lbMP, cắt tỉa vẫn chạy CPU và chiếm 54–82 % thời gian
  của MOMP GPU (Bảng 45). Báo cáo nói thẳng điều này và đưa "đưa các bước đó lên GPU" vào
  hướng phát triển.
- Cùng cấu hình RW 2^16, m = 1.024 đo ở TN2 và TN3: bản CPU lệch ≤ 3 %, nhưng MOMP GPU
  3,78 s so với 2,15 s, MPX GPU 1,13 s so với 0,90 s (Baseline GPU ổn định). Phần dao động
  nằm ở trao đổi MATLAB ↔ Python của bản GPU; chưa tìm ra nguyên nhân gốc. Báo cáo chỉ so
  GPU trong cùng thực nghiệm.
- Cửa sổ trượt: W = 10.000 theo kịp 360 Hz dư 7,4 lần; W = 100.000 có trung vị 2,83 ms,
  vượt nhẹ 2,78 ms của 360 Hz (giới hạn ước tính W ≈ 98.000 (*)). W = 1.000.000 ngoại suy
  khoảng 28 ms/mẫu (*), chỉ hợp tín hiệu chậm. MOMP Lab vẫn cho chọn 1.000.000 (chạy đúng,
  chỉ không theo kịp 360 Hz).
- MOMP CPU chậm hơn MPX CPU trên 5 bộ ★ (EOG, INSECT, ELEC, MITDB100, LTDB14046), giống
  đợt đo cũ – không phải lỗi mới.
- Vét cạn GPU theo đường chéo (diag_gpu) nhanh hơn MOMP GPU ở mọi n (0,70 s so với 3,78 s ở
  2^16; 76 s so với 198 s ở 2^20): nó chỉ giữ một max mỗi đường chéo, không atomicMax theo cột,
  không lượt chuỗi đảo. Báo cáo nói thẳng: trên GPU, với cài đặt này, quét đường chéo cho Top-1
  nhanh hơn MOMP GPU. Giảng viên dễ hỏi điểm này.
- Phiên TN8 lần đầu (exp10, 07:34–07:57 ngày 24/11) chạy chậm khoảng 2,2–2,4 lần so với cùng
  cấu hình ở TN7 (cả bộ máy gia tăng lẫn các lượt tính lại); đầu lượt GPU của exp2_n (08:07–khoảng
  08:30) cũng chậm ở phần ngoài GPU. Theo yêu cầu của Huy, TN8 đã được CHẠY LẠI RIÊNG lúc 12:03–12:13
  ngày 24/11 (ngoài ngân sách 15 giờ, cùng máy, cùng script): MPX tính lại 11,32 / 11,27 s (TN7:
  11,18 / 11,22 s), bộ máy gia tăng 0,447 / 0,421 ms/mẫu (lần đầu 1,065 / 1,132; đợt results/ cũ
  0,473 / 0,505), 16/16 điểm kiểm tra đúng cặp. Báo cáo dùng số của lần chạy lại và ghi rõ việc chạy
  lại ở mục 5.1.5 và 5.9. Số của lần đầu, bộ đếm CPU và script chạy lại:
  `review_output/2026-11-24/exp10_rerun/` (`before_run1/`, `cpu_counters_*.csv`, `rerun_exp10.py`,
  `rerun_20261124_120344.txt`). `run_details.csv` vẫn giữ các dòng của lần đầu (sổ ghi chỉ nối thêm);
  `summarize_v3.py` không gán chúng cho thực nghiệm nào nên không ảnh hưởng bảng. Nguyên nhân phiên
  chậm vẫn chưa rõ (máy/điện/nhiệt?) – các bản GPU của exp2_n ở n nhỏ (đo 08:07–08:30) có thể cũng bị
  ảnh hưởng ở phần ngoài GPU; báo cáo đã chỉ so GPU trong cùng thực nghiệm.
- Cột VRAM của Bảng 45 là dung lượng vùng nhớ đệm CuPy đang giữ (cận trên), không phải bộ nhớ
  riêng của từng lời gọi – vì vậy MOMP GPU, MPX GPU, vét cạn GPU cùng n trùng số.
- Cận dưới cho W = 10^6: bước exp13 còn khoảng 5,4 giờ cho cấu hình này mà không xong, nên chi
  phí thật ít nhất khoảng 32 ms/mẫu (ngoại suy tuyến tính 28,1 ms là lạc quan).
- "Bảng 40" giảng viên nhắc (bản 23/11) là bảng đối chiếu motif của mọi lần đo với đáp án; ở
  bản mới nó là Bảng 42 (có câu dẫn và đoạn phân tích). Bảng 40 mới là chi phí ghi log anytime.
- TN8 giao diện: số "trạng thái ghi nhận" của chế độ gia tăng (42) phụ thuộc tốc độ vẽ của
  giao diện trong phiên `-batch`, không phải số kết quả bộ máy tính được (504 tiền tố);
  báo cáo đã viết lại câu này cho đúng.

**Báo cáo (giai đoạn 3)**
- Đã bỏ câu kể lịch sử phiên bản; mọi bảng có câu dẫn và đoạn phân tích (build tự cảnh
  báo nếu thiếu); 4.3.1 bỏ MAE/RMSE; thêm 4.3.4 (Baseline), 4.4.8 (GPU), 4.7.5 (cửa sổ
  trượt), 4.7.6 (Batch); Chương 5 thêm Bảng 41–42, 44–45, 53, 55 và Hình 77, 86, 88.
- `check_report.py`: ĐẠT. PDF xuất bằng Word: 231 trang.
- Bản docx ngay trước đợt này (dựng 23/11 10:42 từ `results/`):
  `review_output/2026-11-24/report_before_v3/TIEU_LUAN_CHUYEN_NGANH_CH4_CH5_2026-11-23.docx`.

**Cách chạy lại**
```
cd D:\Learning\KLCN\Code\bao-cao\output\experiments
python run_v3.py --resdir results_v3          # ~15 giờ, tự dừng khi hết ngân sách
python -I summarize_v3.py ..\results_v3
"C:\Program Files\MATLAB\R2025a\bin\matlab.exe" -batch "cd('D:/Learning/KLCN/Code/bao-cao/output/experiments'); momp_paths(); r='D:/Learning/KLCN/Code/bao-cao/output/results_v3'; f='D:/Learning/KLCN/Code/bao-cao/output/figures_v3'; summarize_results(r); make_figures(r,f); make_figures_v2(r,f); make_figures_v3(r,f);"
cd ..\report\build
python -I build_report.py
python -I check_report.py
```

**Quy tắc kết luận (Huy, 24/11/2026)**
- "Chỉ kết luận trên CPU, GPU để tham khảo; dữ liệu nhỏ thì tương đối." Bài báo MOMP đo MOMP và
  SCAMP bản MATLAB trên CPU Intel i7-7700, 64 GB (mục VI của bài báo), và cũng nói khi n nhỏ không còn
  nhiều chỗ để tăng tốc. Báo cáo đã thêm đoạn "Phạm vi kết luận" ở mục 5.1.4; mọi bảng/hình/câu có số
  GPU ghi "tham khảo" (Bảng 44, 45, 53; Hình 77, 86; Q2, Q7; tiểu kết; Kết luận; 4.4.8); câu trả lời
  Q2 dựa trên n lớn, số ở 2^14–2^15 ghi là tương đối.
- Sửa sai: mục 5.10.2 (4) và bảng khác biệt 4.4.7 trước ghi bài báo dùng "SCAMP (C++, có GPU)";
  thực tế bài báo dùng SCAMP bản MATLAB trên CPU.

**Còn lại / cần Huy quyết**
- Chưa commit gì (đợi Huy bảo).
- `output/results_v3_dry/` và `output/dryrun_console.log` là của lần chạy thử bộ điều phối
  (giả lập quá hạn); có thể xóa hoặc chuyển vào `review_output/`.
- `output/report/New Text Document.txt` là file của Huy, nhóm không động vào.

## 14. Viết lại Chương 4–5 với Brute Force làm chuẩn duy nhất (24–25/11/2026)

Theo kế hoạch Huy duyệt ("Duyệt theo khuyến nghị"): Brute Force là chuẩn đối chiếu duy nhất (giao diện
và báo cáo); thuật toán so sánh gồm Brute Force, MOMP v9, STAMP (MASS V1–V4) và STOMP; MPX chỉ là bước
bên trong MOMP và là mốc kiểm soát; GPU, streaming, MOMP v2–v6 viết ngắn.

**Số liệu mới** (cùng thư mục `results_v3/`; bằng chứng ở `review_output/2026-11-24/brute_force/` và
`review_output/2026-11-25/brute_force_batch/`)
- `bf_ref_v4.csv`: đáp án Brute Force cho 40 cấu hình (n từ 2^14 tới 2^19), một lần đo mỗi cấu hình.
  Ở 2^20 cần khoảng 8,5 GiB RAM nên không chạy; 7 lần chạy GPU ở 2^20 "không xếp loại".
- `exp14_grid.csv` (lưới chung): RW và EOG50, n ∈ {2^15, 2^16}, m ∈ {128, 512, 1024}; Brute Force, MOMP,
  MPX, STOMP, STAMP · MASS V1–V4 cùng một phiên. STAMP · V4 chỉ 1 lần đo (ở 2^16 chỉ m = 512) vì một
  lần mất hơn 1 giờ. `exp0_mass_grid.csv`: bốn bản MASS so với distance profile theo định nghĩa.
- Kết quả chính xác: 1.162/1.162 lần chạy MATCH (0 TIE, 0 MISMATCH) trên 40 cấu hình (Bảng 43).
- Lưới chung: MOMP nhanh hơn Brute Force 1,02× – 12,5× và nhanh nhất (không tính MPX) ở 12/12 cấu
  hình; mọi bản STAMP chậm hơn Brute Force (0,00× – 0,50×); STOMP 0,52× ở m = 128 tới 2,12× ở m = 1024.
- MOMP chậm hơn MPX ở 4/12 cấu hình lưới (EOG50 2^15 m128: 0,93×; RW 2^15 m128: 0,65×; RW 2^15 m512:
  0,77×; RW 2^16 m128: 0,68×). Khoảng "MOMP so với MPX" ở 5.10–5.11 vẫn là 0,68× – 6,42× vì chỉ tính
  n ≥ 2^16 (quy tắc kết luận ở n lớn); điểm 0,65× ở n = 2^15 được ghi riêng là tương đối.

**Điểm phải nói đúng khi bảo vệ**
- Vì sao Brute Force nhanh hơn STAMP? Brute Force viết dưới dạng nhân ma trận theo khối (d² = 2m − 2⟨z_i,
  z_j⟩), MATLAB giao cho BLAS (lệnh vector, nhiều luồng, ước tính 60–137 GFLOP/s), còn STAMP gọi MASS
  từng truy vấn một (FFT, vòng lặp MATLAB). Về số phép tính, Brute Force vẫn nhiều nhất; thứ hạng thời
  gian này là của cài đặt MATLAB, không suy ra cho ngôn ngữ khác (đã ghi ở Hạn chế).
- Thời gian Brute Force tăng theo m (O(n²·m)), STOMP/STAMP thì không, nên STOMP chậm hơn Brute Force ở
  m = 128 nhưng nhanh hơn ở m = 1024.
- Speedup so với Brute Force có hai loại: trên lưới chung là so sánh có kiểm soát (cùng phiên, 3/5 lần);
  ở các mục khác lấy từ `bf_ref_v4` (1 lần, phiên riêng) nên chỉ để tham khảo.
- Brute Force RW m = 1024 ở n = 2^18: lần đo đầu 2.143,0 s (tăng 8,5 lần so với 2^17, lệch bậc n²). Đo
  lại 25/11 (`bf_recheck_n18.m`, phiên riêng): 1.135,9 s, cùng cặp (lần đầu không đại diện, chưa rõ nguyên
  nhân); tăng 4,50 lần ở cả hai bước 2^17 →
  2^18 → 2^19. `bf_ref_v4.csv` giữ nguyên số đầu. Theo yêu cầu của Huy, báo cáo KHÔNG kể lần đo lỗi: Bảng 20,
  Bảng 47, Hình 77 dùng số đo lại (`summarize_v4.py` thay thời gian, kiểm tra cùng cặp). Tương tự, câu kể phiên
  TN8 đầu chậm ở mục 5.1.5 và 5.9 đã bỏ (chỉ ghi TN8 đo trong phiên riêng, khớp TN7). Nếu bị hỏi, số lần đầu
  nằm ở `bf_ref_v4.csv` và `review_output/2026-11-24/exp10_rerun/`.
- Cửa sổ trượt: 4/4 mốc kiểm tra khớp Brute Force chạy trên đúng các mẫu của cửa sổ
  (`exp13_window_bfcheck.m`, `exp13_window_check_bf.csv`).

**Hệ thống**
- Batch của MOMP Lab từng lỗi khi chạy Brute Force (file `brute_force_ui.m` không có trong
  `SOURCES.json`). Sửa bằng hàm `ui/+motifdemo/sourceSHA256.m` (tự tính SHA-256 khi file không có trong
  manifest); `SOURCES.json` không đổi. Có kiểm thử riêng; bộ kiểm thử 70/70, smoke 2/2.
- Giao diện hiện "Brute Force" thay cho "BRUTEFORCE"; nhãn Batch ngắn lại; cột tên thuật toán rộng hơn.

**Báo cáo**
- `check_report.py` có thêm cổng chặn chữ cũ (baseline, massSearch, v3_accuracy, …). KẾT QUẢ: ĐẠT.
- Hình 53–88, Bảng 7–60, Đoạn mã 1–21; PDF xuất bằng Word: 239 trang.
- Bảng tổng hợp so sánh: Bảng 44 (khớp Top-1 + thời gian trên lưới 2 bộ dữ liệu × 2 n × 3 m, trang 195) và
  Bảng 45 (speedup so với Brute Force, trang 196), mục 5.2.2. Bảng 59 (trang 226) là tổng hợp câu trả lời Q1–Q8.

**Còn lại**
- Chưa commit (đợi Huy bảo; commit thẳng lên `main`).

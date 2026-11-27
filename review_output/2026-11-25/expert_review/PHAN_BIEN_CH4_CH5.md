# Phản biện Chương 4–5 và Kết luận (25/11/2026)

Đọc với vai người phản biện chuyên môn, trên bản docx dựng ngày 25/11 (sau commit 5f20808). Hai lượt đọc độc
lập (Chương 4; Chương 5 + Kết luận), mọi phát hiện về số liệu đã được đối chiếu lại với CSV trong `results_v3/`
và mã nguồn. **Không có con số nào trong bảng lệch CSV**; các vấn đề nằm ở diễn giải, mâu thuẫn giữa các câu và
chỗ thiếu chứng cứ.

Ký hiệu mức độ: **[Sai]** sai về sự kiện · **[Mâu thuẫn]** hai chỗ trong bài nói ngược nhau ·
**[Thiếu chứng cứ]** khẳng định chưa có số đo · **[Dễ bị hỏi]** lỗ hổng giảng viên dễ hỏi · **[Diễn đạt]**.

---

## 0. Trả lời hai câu hỏi của Huy

### Bảng 43 – tổng thời gian chạy
Có dữ liệu: mỗi lần chạy đều ghi `time_s`. Đã thêm cột **"Tổng thời gian (phút)"** (tổng 806 phút ≈ 13,4 giờ cho
1.162 lần chạy; STAMP · MASS V4 riêng 319 phút cho 8 lần). Câu dẫn ghi rõ cột này cho biết khối lượng tính
toán, **không** dùng để so tốc độ vì mỗi thuật toán chạy trên một tập cấu hình khác nhau.

### Bảng 44 – có đúng lý thuyết không?
Đúng, với ba điểm cần nói rõ:

| Quan sát trong Bảng 44 | Lý thuyết | Khớp? |
|---|---|---|
| STOMP, MPX, STAMP gần như không đổi theo m (8,41 → 8,13 s; 2,85 → 2,72 s; 48,4 → 47,5 s ở 2^15) | STOMP/MPX O(n²), STAMP O(n² log n), không phụ thuộc m; giảm nhẹ vì L = n − m + 1 giảm | Khớp |
| Brute Force tăng theo m (4,51 → 9,38 → 15,49 s) | O(L²·m) | Khớp về chiều, **nhưng tăng chậm hơn tuyến tính**: m ×8 chỉ làm thời gian ×3,4 vì hiệu suất BLAS tăng từ ~60 lên ~133 GFLOP/s khi m lớn |
| STOMP chậm hơn BF ở m = 128, nhanh hơn từ m = 512 | BF ∝ m, STOMP không ⇒ có điểm giao | Khớp |
| STAMP (V1–V3) chậm hơn BF ở mọi cấu hình, khoảng cách thu hẹp khi m tăng (V2: 0,12× → 0,45×) | BF ∝ m, STAMP không ⇒ STAMP sẽ vượt BF ở m đủ lớn | Khớp xu hướng, **chưa tới điểm giao**: ngoại suy tuyến tính từ m = 512, 1.024 cho STAMP · V2 bằng BF ở m ≈ 2.300 – 2.800 (*), STAMP · V1 ở m ≈ 3.700 – 4.500 (*) – ngoài lưới (m ≤ 1.024) |
| STAMP · V4 rất chậm và **nhanh lên khi m tăng** (3.688 → 1.035 → 622 s) | Bậc O(n log k) mỗi truy vấn như V3; khác ở hằng số: k gắn với m nên m nhỏ ⇒ nhiều khối nhỏ, mỗi khối một lời gọi DCT | Khớp, nhưng là hiệu ứng cài đặt (phụ thuộc k đã chọn), không phải bậc độ phức tạp |
| MOMP nhanh hơn MPX khi p lớn, chậm hơn khi p ≈ 0 | Mô hình ½·1/(1−p)², hòa vốn p ≈ 29,3% | Khớp: 4 cấu hình chậm hơn MPX đều có p ≤ 26% (0–26%); RW 2^15 m 1.024 p = 28% ≈ hòa vốn (1,03×) |

Câu "STAMP sẽ nhanh hơn BF khi m tăng" vì vậy đúng về xu hướng nhưng **chưa xảy ra** trong phạm vi đo; nếu đưa vào
bài thì phải ghi là ngoại suy (*).

Một chỗ trong bài cần sửa liên quan đến câu hỏi này (xem mục 1, các ý C4-5, C4-6): câu "theo số phép tính thì
ngược lại" chỉ đúng từ m ≈ 512; ở m = 128 số phép tính của BF (2,7·10¹¹) và STAMP (≈ 3,4·10¹¹, tính cả hằng số
FFT) cùng cỡ. Khác biệt thật nằm ở hiệu suất: BF đạt 60–137 GFLOP/s, STAMP chỉ 6–7 GFLOP/s.

---

## 1. Chương 4 – lỗi cần sửa (không cần đo thêm)

**C4-1 [Mâu thuẫn] Bảng 26 (MOMP, lbMP): "Biểu thức đóng … thay cho vòng lặp O(n²)".** Mã thật
(`ui/integrations/MOMP/momp_v9_ui.m` dòng 58–61) vẫn là vòng `for i=1:numel(k)` – chính kiểm thử U8 cũng nói kiểm
"vòng lặp max_{j≠i} trong mã". Sửa: mã giữ vòng lặp O((n/dsr)²) của tác giả; biểu thức đóng chỉ là dạng tương
đương (U8 xác nhận), chưa dùng.

**C4-2 [Mâu thuẫn] Mục 4.4 (cắt tỉa): "Mọi vị trí còn lại chắc chắn không thể là điểm bắt đầu của một cặp tốt
hơn bsf … admissible".** Cùng chương nói lbMP "chưa được chứng minh chặt chẽ là cận dưới" và kiểm thử là "bằng
chứng thực nghiệm, không phải chứng minh". Sửa: viết có điều kiện ("nếu lbMP ≤ MP – đã kiểm chứng thực nghiệm ở
4.5.2 – thì…").

**C4-3 [Mâu thuẫn] Bảng 7 định nghĩa p là "tỷ lệ vị trí bị cắt tỉa"**, nhưng mục 4.4 và 5.1.4 tính p theo **số
mẫu dữ liệu** (1 − mẫu vào bước chính xác / n). Hai đại lượng khác xa: EOG50 mức 2-to-1 cắt 97% vị trí nhưng p
= 70,8% mẫu (mỗi nhóm sống sót giữ thêm lề m − 1 + 2⌊m/4⌋). Sửa Bảng 7; ở 5.5 và Bảng 55 (cột "lbMP > bsf"
86,9%, 97,1% là tỷ lệ **vị trí**) thêm một câu phân biệt hai đại lượng.

**C4-4 [Mâu thuẫn] Mục 4.4.8 (GPU): "Phần tốn thời gian nhất của MOMP là bước tính MP chính xác bằng MPX trên
các đoạn sống sót".** Bảng 36 của chính chương (EOG50): các mức thô mất 3,50 s / 4,53 s (77%), bước chính xác
chỉ 1,03 s (23%). Sửa: phần tính toán lớn là **các lời gọi MPX** (cả ở mức thô lẫn bước chính xác); bản GPU
chuyển các lời gọi đó.

**C4-5 [Sai] Mục 4.3.2: "Lợi thế này giảm dần khi m tăng vì thời gian Brute Force tỷ lệ với m".** Số phép tính
tỷ lệ với m, nhưng thời gian đo thì không: m ×8 ⇒ thời gian ×3,43 (n = 2^15) và ×3,80 (n = 2^16), vì hiệu suất
BLAS tăng theo m (60 → 137 GFLOP/s, chính chương đã ước tính). Sửa câu.

**C4-6 [Dễ bị hỏi] Mục 4.3.2: "Theo số phép tính thì ngược lại – BF cần L²·m, STAMP chỉ L·n·log n".** So theo
bậc mà bỏ hằng số FFT: ở m = 128 hai bên cùng cỡ (BF 2,7·10¹¹, STAMP ≈ 3,4·10¹¹ phép tính); "ngược lại" chỉ đúng
từ m ≈ 512 (ở m = 1.024 BF gấp ~6 lần). "Giới hạn bởi băng thông bộ nhớ" chưa có số đo. Sửa: đưa ước lượng có
hằng số và tốc độ đạt được (BF 60–137, STAMP 6–7 GFLOP/s); có thể thêm điểm giao ngoại suy m ≈ 2.300 – 4.500 (*).

**C4-7 [Mâu thuẫn] Biến đổi affine của runAlgorithm (mục 4.2) "làm giảm hiện tượng triệt tiêu số học".** Số đo
của chính nhóm (`exp0_mass_grid.csv`) ngược lại: sai số khi đã biến đổi **lớn hơn** dữ liệu gốc ở 9–10/12 cấu
hình cho cả bốn bản MASS; câu "MASS V1 *vẫn* lớn hơn V2 khoảng 197 lần" đảo nghĩa (affine ~326×, gốc ~197×).
Mọi sai số vẫn ≪ 10⁻⁶ nên motif không đổi. Sửa: bỏ khẳng định lợi ích, chỉ giữ "không đổi đoạn con sau chuẩn hóa
Z"; nói thật là trên dữ liệu đã đo, phép biến đổi không làm giảm sai số.

**C4-8 [Mâu thuẫn] Tiêu chí "đúng" không thống nhất.** Mục 4.3.1 nói tiêu chí là khớp cặp {i, j}; mục 4.5 ghi
"Tiêu chí đạt: |d − d_BF| < 10⁻⁶" và "so khoảng cách chứ không bắt buộc trùng cặp"; chú thích Bảng 23 "(×): lệch
quá 10⁻⁶"; 4.3.1 lại nói ngưỡng 10⁻⁶ là "ngưỡng cùng khoảng cách của TN1" – trong khi TN1 dùng MATCH/TIE với dung
sai 10⁻⁹·max(1, d*). Số liệu cho phép thống nhất (mọi dòng đều trùng cặp). Sửa: tiêu chí chính = khớp cặp/đồng
hạng với Brute Force; |d − d_BF| chỉ là kiểm tra phụ.

**C4-9 [Mâu thuẫn] Bản MOMP GPU "chỉ thay hai lời gọi mpx_v2 bằng mpx_gpu … cùng ngữ nghĩa".** Tỷ lệ cắt tỉa
(tất định) khác bản CPU: EOG50 70,8% / 65,8%; CINC 77,9% / 70,5%; RESP 67,6% / 58,4%; RW 2^19 57,3% / 51,8%.
`mpx_gpu.m` chỉ trả MPI ở cặp tốt nhất nên cặp ứng viên ở mức thô có thể khác. Sửa: "cùng MP, cặp ứng viên ở mức
thô có thể khác nên bsf và p có thể khác; kết quả cuối vẫn trùng Brute Force". (Phần GPU là tham khảo.)

**C4-10 [Mâu thuẫn nhẹ] Mục 4.3.3: "đây là lý do MOMP dùng MPX cho bước tính chính xác".** 4.4.1 và 4.4.6 nêu lý
do khác (mã gốc dùng MPX, vùng loại trừ theo chỉ số gốc, bộ nhớ O(n)). Sửa: "kết quả này cũng ủng hộ lựa chọn MPX
của tác giả".

**C4-11 [Diễn đạt] Mục 4.6: "các mức này (64, 32, 16) … kéo bsf từ 13,73 xuống 4,44".** Sau mức 16-to-1 bsf mới là
5,06; 4,44 đạt ở mức 8-to-1. Sửa: "các mức 64 → 8".

**C4-12 [Diễn đạt] Bảng 28: "nối trùng dữ liệu … khoảng cách bằng 0 – một motif giả".** Bản sao có cùng chỉ số gốc
nên MPX đã loại cặp đó (|orig(r) − orig(c)| = 0 < minlag); motif giả không thể xuất hiện. Lợi ích thật của hợp
nhất: không tính lặp, không làm AMP = 0 ở mức thô.

**C4-13 [Diễn đạt] Bảng 35: cột |d − d_BF| bằng 0 tuyệt đối** (runAlgorithm tính lại khoảng cách từ cặp) nhưng
lời văn nói "ở mức làm tròn số". Bỏ cột hoặc thay bằng sai số nội bộ như Bảng 34.

**C4-14 [Diễn đạt] Lỗi nhỏ:** "Mục 2.3.3 viết định nghĩa KTIP" – KTIP ở mục 2.3.4; câu dẫn Bảng 30 nói "(1–3) …
(4–8)" nhưng bảng có 10 điểm; mục 4.7 "cửa sổ chỉnh thành 512 mẫu" – đó là **khung nhìn**, dễ nhầm với cửa sổ
trượt W; mô tả `randn` trong `momp_v9.m` gốc phóng đại trường hợp hiếm (thường gặp là mất n mod dsr mẫu cuối).

## 2. Chương 4 – dễ bị hỏi (nên thêm giải thích)

**C4-15** lbMP: ngoài chuyện "trừ min KTIP", còn một khe hở thứ hai – mpx_v2 chuẩn hóa Z lại trên chuỗi PAA nên
AMP tại anchor có thể lớn hơn khoảng cách thật (phản ví dụ m = 8, dsr = 4). Nên nói rõ tính đúng của lbMP dựa trên
hai giả định chưa chứng minh, nên "MOMP chính xác" là kết luận thực nghiệm (đã được 0 MISMATCH ủng hộ).

**C4-16** Kiểm chứng lbMP ≤ MP (mục 4.5.2) chỉ bao phủ vòng đầu (chuỗi chưa cắt); từ vòng hai lbMP tính trên chuỗi
đã ghép. Nên viết lập luận quy nạp (lề ⌊m/4⌋ ≥ dsr_mới − 1) hoặc kiểm từ log ghi vết: lbMP tại i*, j* ≤ d* ở mọi
vòng (chỉ cần tính lại từ log, không đo thêm).

**C4-17** Kích thước khối k của MASS V3/V4 (512–4.096) chọn không qua khảo sát, mà thứ hạng V2/V3/V4 và hệ số
STAMP·V4 phụ thuộc k. Ghi "với k đã chọn" hoặc khảo sát k.

**C4-18** MPX nhanh hơn STOMP 2,69–2,99 lần, trong khi "tính nửa ma trận" chỉ giải thích tối đa 2 lần và MPX lại
chạy một luồng. Cần giải thích phần còn lại (STOMP đọc–ghi nhiều mảng độ dài L mỗi hàng, gọi checkpoint mỗi hàng).

**C4-19** "4 luồng để so sánh công bằng": cùng số luồng nhưng không trung tính – BLAS/FFT/vector (BF, STOMP,
STAMP) dùng được 4 luồng, MPX/KTIP/MOMP là vòng lặp một luồng. Nói rõ thiết lập này bất lợi cho MOMP (so sánh
thận trọng) và lý do chọn 4.

**C4-20** brute_force_motif (dùng đối chiếu 34/34) cùng phương pháp với brute_force_ui (ma trận Gram theo khối),
nên là "cài đặt lại", không độc lập. Bằng chứng độc lập thật là STOMP/MPX/STAMP (FFT, truy hồi) trùng cặp với BF.
Mục 4.5 dùng brute_force_motif làm đáp án – trái chữ "chuẩn duy nhất".

**C4-21** "Có thể làm cắt tỉa kém hơn mã gốc một chút" – chưa có phép đo so với `momp_v9.m` gốc. Ghi "chưa đo"
hoặc đo vài cấu hình.

**C4-22** Bảng 17: STAMP · MASS V4 thiếu n = 2^16, m ∈ {128; 1.024} mà chương không nêu lý do.

## 3. Chương 5 + Kết luận – lỗi cần sửa (không cần đo thêm)

**C5-1 [Mâu thuẫn – nặng] Câu trả lời Q5 (mục 5.6): "mô hình chi phí mô tả tốt số đo … khoảng cách với bài báo
không nằm ở chi phí phụ".** "19/30 điểm nằm trên đường ½·1/(1−p)²" là nhờ các điểm p ≈ 0 (9/19 điểm có p < 1%, mô
hình cho 0,5 nên 0,68× đương nhiên "trên"). Ở vùng có tăng tốc thì ngược lại: **trong 10 điểm p ≥ 40% chỉ 1 điểm
nằm trên** (RW m = 2.048, 1,50 so với 1,47); tỷ số đo/mô hình giảm khi p tăng (RESP 0,83 → STATOR 0,18). Bảng
từng vòng cho thấy các mức thô chiếm 69–91% thời gian MOMP – tức chi phí phụ chính là giới hạn. Câu ngay trước
(STATOR cắt muộn là "nguồn sai lệch chính") cũng mâu thuẫn với kết luận. Sửa Q5: mô hình khớp ở p thấp (≈ ≤ 35%);
ở p cao chi phí các mức 4-to-1, 2-to-1 trên gần trọn chuỗi giới hạn speedup; khoảng cách với bài báo đến từ cả p
lẫn chi phí phụ.

**C5-2 [Sai] "Tỷ lệ cắt tỉa lớn nhất đo được là 78,9% (STATOR)"** (5.6, 5.10.1 (4), 5.10.2, Q5). Chương có đo p =
81,2% (EOG50, m = 256, `summary_exp3e_m.csv`). Sửa thành 81,2% hoặc ghi rõ "trong 30 điểm của TN5". Cũng ở 5.3:
"speedup đi cùng tỷ lệ cắt tỉa" – m = 256 có p cao nhất mà speedup (2,10×) thấp hơn m = 512 (2,76×).

**C5-3 [Sai] Bảng 56: "theo đúng thứ tự tỷ lệ cắt tỉa ở Bảng 54".** STATOR p cao nhất mà speedup so với BF chỉ
đứng thứ 5; RESP p thứ 5 mà speedup thứ 2. Câu "các bộ có tỷ số gần 1 nhất … cũng là các bộ cắt tỉa tốt" bỏ sót
STATOR (0,47×). Sửa: "nhìn chung tăng theo p, ngoại lệ STATOR do cắt muộn (mục 5.6)".

**C5-4 [Sai về lý thuyết] 5.3 và kết luận (2): "khoảng cách MOMP – Brute Force tăng theo n vì Brute Force tính
mọi cặp (O(n²·m))".** Với m cố định, BF O(n²·m) và MPX O(n²) **cùng bậc theo n**: t_BF/t_MPX gần như không đổi
(5,56; 5,47; 5,71; 5,58; 6,13; 6,43 từ 2^14 tới 2^19). BF/MOMP tăng từ 5,30× lên 15,1× hoàn toàn vì t_MPX/t_MOMP
tăng (0,95 → 2,35) do p tăng theo n. Sửa: quy cho p tăng theo n; lợi thế của họ MP so với BF tăng theo **m**, không
theo n.

**C5-5 [Mâu thuẫn] Lý do chọn EOG50 (5.1.2, tiêu chí 4): "độ khó trung bình … không thiên lệch về phía có
lợi".** Thứ 3/11 theo tỷ số tương phản (từ thấp) là nhóm khó, không phải giữa (giữa là 6/11); còn theo kết quả
thì EOG50 thuận lợi: p cao thứ 3/11, t_MPX/t_MOMP thứ 4/11. Sửa: ghi thật EOG50 là trường hợp thuận lợi; con số
đại diện là GM 1,50× trên 11 bộ.

**C5-6 [Mâu thuẫn] 5.8 và tóm tắt đầu chương: "mức lợi ích phụ thuộc mạnh vào độ nổi bật của motif"; "cần đồng
thời hai điều kiện".** Tỷ số tương phản là đặc trưng liên hệ yếu nhất (ρ = 0,50 – với 11 bộ, ngưỡng có ý nghĩa
5% là |ρ| ≈ 0,62); câu ngay trước lại dùng "hoặc … hoặc". EOG50 có tỷ số tương phản 2,70 thấp hơn INSECT, LTDB
(p = 0) mà vẫn cắt 70,8%. Sửa: "phụ thuộc mạnh vào độ chặt của lbMP"; thay "đồng thời" bằng quan hệ bù trừ (tích
TLB × tỷ số tương phản tách đúng hai nhóm: ≥ 1,46 với 6 bộ cắt được, ≤ 0,45 với 5 bộ không cắt được); nêu giới hạn
n = 11.

**C5-7 [Mâu thuẫn] Kết luận: "chương trình con MASS của STAMP được quyết định bằng số đo".** Chương 4 giữ MASS V1
vì "đúng bản được công bố", trong khi số đo cho V2 nhanh hơn ở mọi cấu hình. Mọi "so với STAMP" (43,6×, 34,0×) là
so với V1; với V2 sẽ nhỏ hơn ~1,5 lần (GM dữ liệu thực ~22×). Sửa câu Kết luận; ở 5.3, 5.8 ghi rõ STAMP là bản V1.

**C5-8 [Mâu thuẫn] Tần số EOG50:** Bảng 40 ghi "không ghi" (và RESP cũng vậy) trong khi tên bộ là "EOG one hour
50 Hz", tiêu chí (2) và TN8 dùng 50 Hz. Sửa: ghi 50 Hz (và 500 Hz cho RESP) "theo tên bộ dữ liệu của nguồn".

**C5-9 [Mâu thuẫn] Kết luận (5) và 5.10.3: "m đủ lớn (từ 512 trở lên)".** Không cần: EOG50 m = 128 đạt 1,17×,
m = 256 đạt 2,10×; không đủ: RW 2^15 m = 512 chỉ 0,77×, 5 bộ thực tế m = 512 chỉ 0,68–0,70×. Sửa: "m nhỏ là yếu
tố bất lợi trên random walk, không phải ngưỡng cứng".

**C5-10 [Dễ bị hỏi] MPX ở n = 2^19 chỉ đo 1 lần nhưng Bảng 46 không gắn "¹"**, trong khi 2,35× là căn cứ của
tiêu đề. Gắn "¹" (hoặc đo thêm – xem mục 5).

**C5-11 [Dễ bị hỏi] "Nhanh nhất ở 12/12 cấu hình", "nhanh hơn BF ở mọi cấu hình":** ở RW m = 128 (2^15 và 2^16)
MOMP và BF chênh nhau nhỏ hơn dao động đo (khoảng min–max chồng nhau). Sửa: "nhanh hơn rõ ở 10/12, ngang trong dao
động đo ở 2/12".

**C5-12 [Dễ bị hỏi] Đếm cấu hình trùng:** RWN σ = 0 chính là RW 2^16 m = 1.024 (cùng dữ liệu, cùng cặp, cùng d) –
"40 cấu hình" thực ra 39 khác nhau; exp5_cost_model chứa cấu hình đó 3 lần; "32 cấu hình GPU" là 32 phép đo trên
29 cấu hình. Nên nêu số cấu hình khác nhau và nói rõ bằng chứng chính xác tính theo cấu hình (thuật toán tất
định), không theo lần chạy.

**C5-13 [Sai nhỏ] Lý do chọn SINE P = 300 "không chia hết m để các đoạn con không trùng khít tuyệt đối".** P
nguyên ⇒ T(t + P) = T(t), hai đoạn lệch kP luôn trùng khít với mọi m (vùng loại trừ 512 vẫn cho phép lệch 600);
chỉ nhiễu 0,01·ε ngăn trùng khít (bsf = 0,58 chính là mức nhiễu). Sửa lý do.

**C5-14 [Dễ bị hỏi] Tiêu chí "theo kịp thời gian thực" (5.9):** theo kịp cần chi phí **trung bình** mỗi mẫu (kể
cả các lần tính lại định kỳ) < 1/fs; phân vị 95 chỉ nói về độ trễ. Số trung bình có sẵn (`cumulative_s`: 14,95 s
cho 65.536 mẫu ⇒ 0,23 ms/mẫu). Sửa: tính mốc theo kịp bằng chi phí trung bình, bỏ cách nói "95% số mẫu"; Kết luận
ghi cảnh báo cho W = 10⁵ (2,83 ms > 2,78 ms) và W = 10⁶.

**C5-15 [Diễn đạt]** "phần lớn speedup so với STOMP không đến từ cắt tỉa": ở 2^19 hai phần ngang nhau (2,36 và
2,35). "TN2 và TN3 chênh nhau không quá 3%": STOMP 29,76 / 30,81 = 3,5%. "xuất hiện trong 4 thực nghiệm": còn có
lưới chung (STOMP 31,15 s ngoài khoảng 30,06–30,98). Điểm hòa vốn 29,3% nên đối chiếu với "khoảng 40%" mà mục 3.4.6
trích từ bài báo. Hạn chế "ở 2^20 cần 8,5 GiB RAM": máy có 23,6 GB, lý do thật là thời gian (~6,4 giờ). "loại bỏ
được độ trễ khởi động": vẫn trễ 0,76 s – dùng "giảm".

**C5-16 [Dễ bị hỏi]** Điểm STOMP EOG50 2^17 lệch ~3 lần mà "chưa xác định nguyên nhân" – STOMP không phụ thuộc
dữ liệu nên người đọc sẽ nghi môi trường đo.

## 4. Cần đo thêm (đề xuất – cần Huy quyết, máy phải rảnh khi đo)

| # | Việc | Để làm gì | Thời gian ước tính |
|---|---|---|---|
| D1 | MPX RW 2^19 thêm 2 lần | Tiêu đề 2,35× có 3 lần đo (C5-10) | ~27 phút |
| D2 | STOMP RW 2^18 và 2^19 (1 lần), STAMP V1 RW 2^17 (1 lần) | Thay số ngoại suy (*) ở tiêu đề "5,54× (*), 43,6× (*)" bằng số đo; ngoại suy hiện nhạy ±20% tùy cách khớp | ~55 phút |
| D3 | MOMP + MPX trên RW 5 seed, n = 2^15 – 2^17 | TN2 chỉ dùng một random walk (seed 1, các n là tiền tố lồng nhau) | ~20 phút |
| D4 | Thời điểm đạt motif cuối từ log TN7 (11 bộ) | Tính anytime hiện chỉ dựa trên 1 lần chạy RW | chỉ tính lại từ log |
| D5 | lbMP tại i*, j* ở mọi vòng, từ log ghi vết | Lấp khe hở C4-16 | chỉ tính lại từ log |
| D6 | Đo lại STOMP EOG50 và RW 2^17 m = 512 cùng phiên | Giải thích điểm lệch C5-16 | ~20 phút |

Không đề xuất (tốn nhiều, lợi ít): khảo sát k của MASS V3/V4, đối chứng 1 luồng, chạy `momp_v9.m` gốc – chỉ cần
ghi giới hạn bằng chữ (C4-17, C4-19, C4-21).

## 5. Phần vững, không cần động vào

- Mọi số trong bảng khớp CSV; các số đếm 1.162/1.162, 116/116, 96/96, 270/270, 34/34 đúng.
- Đối chiếu từng lần chạy với Brute Force theo MATCH/TIE/MISMATCH, có danh sách đồng hạng và khoảng cách tới cặp
  kế tiếp (nhỏ nhất 2,0·10⁻⁵ ≫ sai số số học).
- Lưới chung đo mọi thuật toán, kể cả Brute Force, trong cùng phiên; Bảng 44–45 tái tạo đúng từ CSV.
- Dùng MPX làm mốc kiểm soát để tách lợi ích của cắt tỉa; báo cáo trung thực các trường hợp MOMP chậm hơn MPX.
- Ví dụ tính tay 4.5.1, ví dụ EOG50, thiết kế Brute Force (đẳng thức 2m − 2⟨z, z⟩, dải kiểm chứng), công thức bộ
  nhớ đều đúng.
- Streaming 4.7.4–4.7.5 khớp mã; 16/16 điểm kiểm tra, độ trôi 1,5·10⁻¹³; cửa sổ trượt 4/4 khớp Brute Force.
- Các khác biệt với bài báo và mã gốc (dsr = 64, MPX thay SCAMP, KTIP hai phía, min KTIP, √dsr) đều đúng với mã.
- Chi phí ghi log anytime được đo riêng; ngoại suy có đánh dấu (*); 5.10.2 không phóng đại.

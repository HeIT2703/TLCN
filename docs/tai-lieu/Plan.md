Để một người **chưa biết time series và Matrix Profile** hiểu bài này cực kỳ sâu, không nên đọc từ trang 1 đến trang 18 rồi cố ghi nhớ. Bài báo giả định người đọc đã biết hàng loạt khái niệm như subsequence, z-normalization, Euclidean distance, motif, Distance Profile, Matrix Profile, PAA, lower bound, pruning và anytime algorithm.

Mục tiêu thực tế nên là **8 tuần, khoảng 65–85 giờ học**. Nếu muốn tự triển khai lại thuật toán, cộng thêm khoảng **15–25 giờ thực hành lập trình**.

Bài báo chính giới thiệu một cận dưới cho Matrix Profile, rồi dùng cận dưới đó trong thuật toán đa độ phân giải MOMP để loại bỏ phần lớn dữ liệu mà vẫn tìm được motif chính xác. Phần trung tâm nhất là trực giác hình học, định nghĩa lbMP, thuật toán trong các Bảng 2–6, mô hình chi phí và thực nghiệm so sánh với SCAMP.  

# 1. “Hiểu sâu” nghĩa là gì?

Sau lộ trình này, bạn phải làm được cả sáu việc:

1. Nhìn một chuỗi số và giải thích được đâu là time series, subsequence và motif.
2. Tự tính bằng tay z-normalization, Euclidean distance và Matrix Profile trên dữ liệu nhỏ.
3. Giải thích được tại sao Matrix Profile tìm motif được.
4. Tự suy luận cận dưới của MOMP từ bất đẳng thức tam giác.
5. Đọc từng dòng giả mã trong Bảng 2–6 và biết dữ liệu thay đổi thế nào.
6. Phân tích được khi nào MOMP cực nhanh, khi nào không có lợi và tại sao kết quả vẫn chính xác.

Chỉ đọc hiểu câu chữ chưa được xem là hoàn thành. Bạn cần đạt bốn tầng:

| Tầng        | Khả năng cần đạt                                    |
| ----------- | --------------------------------------------------- |
| Trực giác   | Giải thích bằng hình ảnh và ví dụ đời thường        |
| Toán học    | Hiểu từng ký hiệu, công thức và điều kiện           |
| Thuật toán  | Theo dõi được từng bước trên dữ liệu nhỏ            |
| Thực nghiệm | Đánh giá được tuyên bố, giới hạn và kết quả của bài |

# 2. Kiến thức cần và không cần

## Cần học

* Dãy số, vector, chỉ số mảng.
* Trung bình, phương sai, độ lệch chuẩn.
* Căn bậc hai và tổng bình phương.
* Độ phức tạp (O(n)), (O(n^2)).
* Bất đẳng thức tam giác.
* Khái niệm cận dưới.
* Pseudocode và vòng lặp.
* Một ít Python hoặc MATLAB nếu muốn thực hành.

## Chưa cần

* Giải tích nâng cao.
* Đại số tuyến tính chuyên sâu.
* Machine learning neural network.
* Xác suất nâng cao.
* Fourier hoặc wavelet chuyên sâu.
* Toàn bộ lịch sử 31 bài Matrix Profile.

# 3. Không đọc file theo thứ tự tuyến tính

Ba trang đầu chủ yếu là lời tựa, lịch sử Matrix Profile, các vấn đề mở và lời cảm ơn. Chính tác giả cũng hướng người chỉ muốn đọc MOMP bỏ qua phần này. 

Thứ tự đọc phù hợp cho người mới:

1. **Trang 4:** Abstract và Introduction.
2. **Trang 5:** Geometric Intuitions và Definitions.
3. Tạm dừng bài báo để học nền tảng Matrix Profile.
4. **Trang 5–7:** Lower Bounding the Matrix Profile.
5. **Trang 7–9:** Thuật toán MOMP, mô hình chi phí, tính chất và giới hạn.
6. **Từ trang 10 trở đi:** Thực nghiệm, genome, join, anytime và iMOMP.
7. **Phụ lục cuối file:** chuyển DNA thành time series và dự đoán thời gian SCAMP.
8. Cuối cùng mới quay lại **trang 1–3** để đọc tầm nhìn và các bài toán mở.

# 4. Cấu trúc một buổi học

Mỗi buổi khoảng **100–120 phút**:

* 10 phút: nhớ lại bài cũ mà không mở tài liệu.
* 25 phút: học một khái niệm mới.
* 25 phút: tính một ví dụ bằng tay.
* 25 phút: đọc phần tương ứng trong bài báo.
* 15 phút: viết lại bằng lời của mình.
* 10 phút: tự kiểm tra bằng 3–5 câu hỏi.

Không học công thức theo kiểu chép lại. Với mỗi công thức, luôn trả lời năm câu:

1. Đầu vào là gì?
2. Đầu ra là gì?
3. Mỗi ký hiệu nghĩa là gì?
4. Công thức giải quyết vấn đề nào?
5. Điều gì xảy ra khi một biến tăng hoặc giảm?

---

# 5. Lộ trình 8 tuần

## Tuần 0 — Lập bản đồ bài báo

**Thời lượng:** 2–3 giờ.

### Việc cần làm

Chỉ đọc:

* Tiêu đề.
* Abstract.
* Hình 1.
* Đoạn cuối Introduction mô tả cấu trúc bài.
* Tên các mục lớn.
* Kết luận nếu có.

Không cố hiểu công thức.

### Bạn cần trả lời được

* Dữ liệu đầu vào là gì?
* Motif là gì ở mức trực giác?
* Thuật toán cũ gặp vấn đề gì?
* MOMP định làm nhanh hơn bằng cách nào?
* “Exact motif search” khác “approximate search” thế nào?

### Sản phẩm cuối tuần

Viết một bản tóm tắt 10 câu, chẳng hạn:

> Một time series là một chuỗi giá trị theo thứ tự. Bên trong nó có thể xuất hiện những đoạn gần giống nhau gọi là motif. Việc so sánh mọi cặp đoạn rất tốn thời gian. Matrix Profile giải quyết việc này hiệu quả hơn nhưng vẫn có chi phí bậc hai theo độ dài dữ liệu. MOMP dùng dữ liệu ở độ phân giải thấp để xây dựng cận dưới, loại bỏ vùng không thể chứa motif tốt nhất, rồi chỉ tính chính xác trên phần còn lại.

Không sao nếu bản tóm tắt lúc này còn đơn giản.

---

## Tuần 1 — Nền tảng time series

**Thời lượng:** 8–10 giờ.

### Ngày 1: Time series là gì?

Học:

* Một time series là dãy giá trị có thứ tự:
  [
  T=[t_1,t_2,\ldots,t_n]
  ]
* Ý nghĩa của trục thời gian.
* Sampling rate.
* Độ dài (n).
* Univariate và multivariate time series.

Ví dụ:

* Nhiệt độ mỗi giờ.
* Nhịp tim mỗi giây.
* Điện năng tiêu thụ.
* Tín hiệu chuyển động mắt EOG trong Hình 1.

Bài tập:

* Viết ba ví dụ time series.
* Xác định một điểm dữ liệu biểu thị điều gì.
* Phân biệt time series với một bảng dữ liệu không có thứ tự thời gian.

### Ngày 2: Subsequence và sliding window

Với:

[
T=[2,4,5,3,1,2]
]

Nếu độ dài cửa sổ (m=3), các subsequence là:

[
[2,4,5], [4,5,3], [5,3,1], [3,1,2]
]

Số subsequence:

[
n-m+1
]

Bạn cần hiểu thật rõ:

* (n): độ dài toàn chuỗi.
* (m): độ dài subsequence.
* (i): vị trí bắt đầu.
* Vì sao các cửa sổ chồng lấn nhau.

### Ngày 3: Trung bình, phương sai, độ lệch chuẩn

Tự tính cho:

[
X=[1,2,3]
]

* Mean.
* Sai lệch so với mean.
* Bình phương sai lệch.
* Variance.
* Standard deviation.

Không chỉ tính được; phải giải thích:

* Mean mô tả mức trung tâm.
* Standard deviation mô tả mức dao động.
* Hai chuỗi có thể cùng hình dạng nhưng khác độ cao và biên độ.

### Ngày 4: Z-normalization

Công thức:

[
z_i=\frac{x_i-\mu_X}{\sigma_X}
]

So sánh:

[
A=[1,2,3,4]
]

[
B=[10,20,30,40]
]

Hai chuỗi khác giá trị tuyệt đối nhưng sau z-normalization có cùng hình dạng.

Phải hiểu:

* Trừ mean loại bỏ vertical offset.
* Chia standard deviation loại bỏ khác biệt biên độ.
* Matrix Profile thường quan tâm hình dạng, không chỉ giá trị tuyệt đối.

### Ngày 5: Euclidean distance

[
ED(A,B)=\sqrt{\sum_{i=1}^{m}(a_i-b_i)^2}
]

Tự tính khoảng cách giữa nhiều cặp vector ngắn.

Giải thích:

* Khoảng cách bằng 0 nghĩa là giống hệt.
* Khoảng cách nhỏ nghĩa là gần giống.
* Khoảng cách lớn nghĩa là khác nhau.
* Tại sao cần so sánh sau z-normalization.

### Ngày 6: Tổng ôn

Tự làm hoàn toàn bằng tay:

1. Tạo hai subsequence.
2. Tính mean.
3. Tính standard deviation.
4. Z-normalize.
5. Tính Euclidean distance.
6. Diễn giải kết quả bằng lời.

### Điều kiện qua tuần 1

Bạn phải giải thích được câu sau mà không học thuộc:

> Hai đoạn tín hiệu có thể khác độ cao và biên độ nhưng vẫn có cùng hình dạng; z-normalization giúp Matrix Profile so sánh hình dạng đó.

---

## Tuần 2 — Từ subsequence đến motif

**Thời lượng:** 8–10 giờ.

### Ngày 1: Motif

Motif là một cặp hoặc nhóm subsequence gần giống nhau.

Phân biệt:

* Exact repeat: lặp giống hệt.
* Approximate repeat: gần giống nhưng có nhiễu.
* Top-1 motif: cặp có khoảng cách nhỏ nhất.
* Top-(k) motifs: nhiều motif tốt nhất.

Tự vẽ một time series có hai “đỉnh” tương tự nhau và khoanh vùng motif.

### Ngày 2: Trivial match

Hai cửa sổ nằm sát nhau thường chồng lấn mạnh:

[
T^{(i,m)},T^{(i+1,m)}
]

Chúng gần giống nhau đơn giản vì dùng gần như cùng các điểm dữ liệu. Đây thường không phải motif có ý nghĩa.

Học khái niệm **exclusion zone**, trong bài sử dụng vùng loại trừ khoảng (m/2) quanh vị trí đang xét.

### Ngày 3: Ma trận khoảng cách toàn cặp

Với (k=n-m+1) subsequence, hãy tạo một bảng (k\times k):

[
D_{ij}=ED(T^{(i,m)},T^{(j,m)})
]

Bạn cần nhận ra:

* Đường chéo chính có khoảng cách 0.
* Ma trận self-join đối xứng.
* Các ô trong exclusion zone bị bỏ qua.
* Ô hợp lệ nhỏ nhất đại diện cho motif tốt nhất.

### Ngày 4: Nearest neighbor của một subsequence

Với mỗi subsequence (i), tìm:

[
\min_j D_{ij}
]

và vị trí:

[
\arg\min_j D_{ij}
]

Phân biệt:

* Giá trị khoảng cách gần nhất.
* Chỉ số của hàng xóm gần nhất.

### Ngày 5: Distance Profile

Distance Profile của một subsequence là vector khoảng cách từ subsequence đó tới tất cả subsequence khác.

Ví dụ:

[
DP_i=[D_{i1},D_{i2},\ldots,D_{ik}]
]

Hiểu rằng một hàng của ma trận khoảng cách chính là một Distance Profile.

### Ngày 6: Tự xây dựng brute-force motif discovery

Viết pseudocode:

```text
best_distance = infinity

for mỗi subsequence i:
    for mỗi subsequence j:
        nếu i và j không nằm trong exclusion zone:
            distance = khoảng cách giữa i và j
            nếu distance < best_distance:
                cập nhật motif tốt nhất
```

### Điều kiện qua tuần 2

Bạn phải có khả năng tự tìm Top-1 motif cho một time series chỉ dài khoảng 8–12 điểm.

---

## Tuần 3 — Matrix Profile

**Thời lượng:** 9–11 giờ.

### Ngày 1: Định nghĩa Matrix Profile

Với mỗi subsequence, Matrix Profile lưu khoảng cách tới nearest neighbor của nó:

[
MP[i]=\min_{j\notin EZ(i)} ED(T^{(i,m)},T^{(j,m)})
]

Matrix Profile Index lưu vị trí nearest neighbor:

[
MPI[i]=\arg\min_{j\notin EZ(i)} ED(T^{(i,m)},T^{(j,m)})
]

Đây là khái niệm trung tâm của toàn bộ bài.

### Ngày 2: Đọc Matrix Profile

* Điểm thấp trong MP: subsequence có một bản sao rất giống.
* Giá trị thấp nhất: Top-1 motif.
* Điểm cao: subsequence không giống phần còn lại, có thể là discord hoặc anomaly.
* MP không phải ma trận dù tên là Matrix Profile; nó thường là một vector.

### Ngày 3: Self-join và AB-join

**Self-join:** so sánh các subsequence trong cùng một time series.

**AB-join:** so sánh subsequence của time series A với time series B.

Phần sau bài báo dùng dạng join để so sánh chromosome người và tinh tinh.

### Ngày 4: Độ phức tạp

Nếu có khoảng (n) subsequence, số cặp có bậc:

[
O(n^2)
]

Brute force ngây thơ còn tốn chi phí theo (m) cho mỗi phép so sánh. Các thuật toán Matrix Profile tối ưu việc cập nhật khoảng cách để chi phí thực tế không tăng tuyến tính theo (m) theo cách ngây thơ.

Bạn cần phân biệt:

* Complexity theo (n).
* Complexity theo (m).
* Constant factor.
* Memory complexity.

### Ngày 5: STAMP, STOMP, SCAMP và SCRIMP

Chỉ cần nắm vai trò:

* **STAMP:** cách tính Matrix Profile dựa trên Distance Profile.
* **STOMP:** tận dụng quan hệ giữa các Distance Profile liên tiếp.
* **SCAMP:** triển khai hiệu năng cao, có thể song song hóa.
* **SCRIMP/SCRIMP++:** có tính anytime tốt.

Không cần học chi tiết toàn bộ mã nguồn lúc này.

### Ngày 6: Best-so-far và anytime algorithm

**Best-so-far — bsf:** motif tốt nhất đã tìm được cho đến thời điểm hiện tại.

Giá trị bsf chỉ có thể:

* Bắt đầu ở vô cực.
* Giảm dần.
* Cuối cùng đạt khoảng cách motif chính xác.

**Anytime algorithm:** có thể dừng sớm và vẫn trả về kết quả tạm thời; thời gian chạy càng lâu thì kết quả càng tốt.

MOMP không chỉ chính xác khi chạy xong mà còn hội tụ nhanh đến motif tốt trong quá trình chạy. Bài báo nhấn mạnh tính anytime trong các ứng dụng thực tế. 

### Bài kiểm tra cuối tuần

Cho một ma trận khoảng cách đã có sẵn, bạn phải:

1. Tạo MP.
2. Tạo MPI.
3. Tìm motif.
4. Chỉ ra discord.
5. Giải thích exclusion zone.
6. Giải thích bsf thay đổi thế nào.

---

## Tuần 4 — PAA, cận dưới và bất đẳng thức tam giác

**Thời lượng:** 9–11 giờ.

Đây là tuần quan trọng nhất để hiểu đóng góp toán học của bài.

### Ngày 1: Piecewise Aggregate Approximation — PAA

PAA giảm độ phân giải bằng cách lấy trung bình từng nhóm điểm.

Ví dụ:

[
T=[1,3,5,7,2,4,6,8]
]

PAA 2-to-1:

[
T'=[2,6,3,7]
]

Học các thuật ngữ:

* Downsampling rate (dsr).
* Dữ liệu coarse và fine.
* Tại sao giảm độ dài (dsr) lần có thể làm phép tính bậc hai nhanh khoảng (dsr^2) lần.

### Ngày 2: Cận dưới là gì?

Nếu:

[
LB(A,B)\le ED(A,B)
]

thì (LB) là cận dưới của khoảng cách thật.

Ví dụ:

* Khoảng cách thật chưa biết là 10.
* Ta chứng minh chắc chắn nó ít nhất là 8.
* Nếu motif tốt nhất hiện tại có khoảng cách 6, ta không cần tính chính xác cặp này.
* Vì dù tính ra thế nào, nó cũng không thể nhỏ hơn 6.

Đây chính là nền tảng của pruning.

### Ngày 3: Bất đẳng thức tam giác

[
d(A,C)\le d(A,B)+d(B,C)
]

Dạng dùng để tạo cận dưới:

[
d(A,C)\ge d(A,B)-d(B,C)
]

Hãy vẽ ba điểm trên giấy và tự kiểm chứng bằng nhiều ví dụ số.

### Ngày 4: Hai lần bất đẳng thức tam giác

Bài báo sử dụng trực giác:

[
LB(B_2,R_2)
===========

## LB(B_1,R_1)

## d(B_1,B_2)

d(R_1,R_2)
]

Ý nghĩa:

* (B_1,R_1) là anchor points.
* (B_2,R_2) nằm gần các anchor tương ứng.
* Khoảng cách giữa hai điểm mới không thể nhỏ tùy ý.
* Mức bất định được bù bằng hai khoảng cách tới anchor.

Hãy tái tạo toàn bộ ví dụ Hình 2 bằng tay, bao gồm các số 9.0, 1.5, 1.0, 8.1, 6.5 và 5.6.

### Ngày 5: Anchor point và cohort point

Sau downsampling:

* Một số subsequence được căn đúng theo lưới PAA: anchor.
* Các vị trí nằm giữa hai anchor: cohort.
* Thông tin trên anchor không tự động đảm bảo đúng cho mọi cohort.

### Ngày 6: AMP chưa phải cận dưới thật

Bài báo tạo Approximate Matrix Profile bằng cách:

1. Downsample time series.
2. Tính Matrix Profile trên dữ liệu giảm mẫu.
3. Upsample kết quả.
4. Nhân hệ số phù hợp.

Nhìn đồ thị, AMP có vẻ nằm dưới MP, nhưng không được bảo đảm ở mọi vị trí. Đây là điểm rất dễ hiểu sai.

Bạn phải trả lời được:

> Tại sao AMP có thể là cận dưới trên các anchor nhưng chưa chắc là cận dưới cho các cohort?

### Điều kiện qua tuần 4

Không nhìn tài liệu, giải thích được quy tắc pruning:

> Nếu cận dưới của một vùng lớn hơn bsf hiện tại, vùng đó không thể chứa motif tốt hơn và có thể loại bỏ an toàn.

---

## Tuần 5 — KTIP và Lower Bound Matrix Profile

**Thời lượng:** 9–11 giờ.

### Ngày 1: K-Triangular Inequality Profile — KTIP

KTIP biểu thị mức biến thiên lớn nhất giữa anchor và các cohort của nó.

Trực giác:

* Nếu cohort rất gần anchor, cận dưới được giữ khá chặt.
* Nếu cohort khác anchor nhiều, ta phải trừ đi mức bất định lớn hơn.
* Cận dưới khi đó yếu hơn.

### Ngày 2: Xây dựng lbMP

Cấu trúc quan trọng:

[
lbMP
====

## AMP

## \text{uncertainty bên thứ nhất}

\text{uncertainty bên thứ hai}
]

và chặn kết quả không nhỏ hơn 0.

Không chỉ học công thức. Hãy diễn giải:

* AMP cung cấp khoảng cách thô giữa anchor.
* KTIP thứ nhất bù sai lệch bên subsequence hiện tại.
* KTIP thứ hai bù sai lệch bên nearest-neighbor tiềm năng.
* Kết quả trở thành cận dưới hợp lệ cho dữ liệu đầy đủ.

### Ngày 3: Trường hợp đặc biệt

Khi:

[
dsr=1
]

không còn downsampling và:

[
lbMP_{1\text{-to-}1}=MP
]

Đây là chiếc cầu nối quan trọng giữa cận dưới thô và kết quả chính xác.

### Ngày 4: Tightness of Lower Bound — TLB

TLB đo cận dưới chặt đến mức nào.

* TLB gần 0: gần như vô dụng.
* TLB gần 1: gần MP thật, pruning mạnh.
* Cận dưới càng chặt thường càng tốn thời gian tính.

### Ngày 5: Pareto frontier

Có hai mục tiêu xung đột:

* Tính cận dưới nhanh.
* Có cận dưới đủ chặt.

Một cận dưới tốt phải tạo ra cải thiện hợp lý giữa:

* Thời gian tính.
* Độ chặt.
* Số dữ liệu có thể prune.

### Ngày 6: Phân tích Hình 7 và Hình 8

Tự giải thích hai trường hợp:

* Cận dưới thô đã prune gần hết: không cần cận dưới chi tiết hơn.
* Cận dưới thô prune gần như không được gì: chi phí tính cận dưới có thể bị lãng phí.

Đây là lý do MOMP không chọn cố định một (dsr), mà đi qua nhiều độ phân giải.

---

## Tuần 6 — Thuật toán MOMP, từng dòng một

**Thời lượng:** 12–14 giờ.

Đây là phần khó và quan trọng nhất.

Ý tưởng tổng thể:

```text
Bắt đầu với dữ liệu rất thô
→ tính cận dưới rẻ
→ tìm một bsf tốt
→ prune vùng không thể thắng bsf
→ tăng độ phân giải
→ lặp lại
→ cuối cùng tính Matrix Profile chính xác trên phần còn lại
```

### Ngày 1: Bảng 2 — Luồng chính

Phân tích từng biến:

* `T0`: dữ liệu nguyên bản.
* `T`: dữ liệu hiện đang còn sống sau pruning.
* `m`: motif length.
* `dsr`: downsampling rate hiện tại.
* `bsf`: khoảng cách motif tốt nhất đã biết.
* `full_ktip`: thông tin bất định cho các mức phân giải.
* `lbMP`: cận dưới Matrix Profile.
* `prnT`: dữ liệu còn lại sau pruning.

Thuật toán bắt đầu ở mức thô, giảm `dsr` một nửa qua mỗi vòng, rồi chạy SCAMP ở độ phân giải đầy đủ trên phần chưa bị loại. 

### Ngày 2: Bảng 3 — `computeKTIP`

Bạn phải trả lời:

* Tại sao chỉ cần xét các độ lệch đến `dsr0`?
* `temp` đang lưu giá trị gì?
* Vì sao chỉ lưu một cột khi `diag` là lũy thừa của 2?
* Một cột KTIP tương ứng mức phân giải nào?

Tạo một time series chỉ 8–12 điểm và mô phỏng vòng lặp bằng tay.

### Ngày 3: Bảng 4 — `computeLBMP`

Luồng xử lý:

1. PAA dữ liệu.
2. Tính MP trên dữ liệu đã downsample.
3. Trừ các KTIP compensation.
4. Upsample lbMP.
5. Trả về cận dưới và local bsf.

Phân biệt rõ:

* MP trên dữ liệu thô.
* AMP.
* lbMP.
* MP thật ở độ phân giải gốc.

### Ngày 4: Bảng 5 — `refineBSFloc`

Local bsf ban đầu chỉ dựa trên anchor.

Có thể motif thật nằm ở một cohort cạnh anchor. Vì vậy thuật toán:

* Lấy hai vùng nhỏ quanh vị trí motif thô.
* Tính Matrix Profile chính xác trên các vùng đó.
* Cập nhật bsf tốt hơn.

Hiểu rằng bsf càng thấp thì pruning càng mạnh.

### Ngày 5: Bảng 6 — `prune`

Quy tắc:

[
lbMP[i]\le bsf
]

thì vị trí đó còn khả năng chứa motif tốt hơn.

Nếu:

[
lbMP[i]>bsf
]

thì vị trí đó bị loại.

Điểm quan trọng:

* Pruning phải **admissible**.
* Không được loại bỏ motif thật.
* Các vùng chồng lấn và chỉ số gốc phải được bảo toàn.

### Ngày 6: Trace hoàn chỉnh

Tạo ví dụ giả định:

* (m=64).
* `dsr`: 2 hoặc 4 để dễ tính.
* `bsf` ban đầu: vô cực.
* Sau lbMP thô: tìm được bsf = 4.5.
* Prune 60%.
* Sang mức phân giải kế tiếp: bsf = 3.2.
* Prune thêm.
* Cuối cùng chạy MP chính xác.

Vẽ bảng:

| Vòng | dsr | Số điểm còn lại | bsf | Tỷ lệ prune |
| ---- | --: | --------------: | --: | ----------: |
| 1    |   4 |               … |   … |           … |
| 2    |   2 |               … |   … |           … |
| 3    |   1 |               … |   … |           … |

### Bài kiểm tra quan trọng

Giải thích tại sao MOMP vẫn chính xác:

1. Nó chỉ prune khi cận dưới lớn hơn bsf.
2. Khoảng cách thật luôn lớn hơn hoặc bằng cận dưới.
3. Vì vậy vùng bị prune không thể chứa cặp tốt hơn bsf.
4. Motif tối ưu không bị loại.
5. Bước cuối chạy thuật toán MP chính xác trên toàn bộ các ứng viên còn hợp lệ.

---

## Tuần 7 — Chi phí, tính chất và giới hạn

**Thời lượng:** 7–9 giờ.

### Ngày 1: Mô hình chi phí

Chi phí bước cuối phụ thuộc mạnh vào phần dữ liệu còn lại.

Nếu giữ lại tỷ lệ (1-p), phép tính bậc hai còn xấp xỉ:

[
(1-p)^2
]

Nếu prune 90%, chỉ giữ 10%:

[
0.1^2=0.01
]

Tức phần tính bậc hai chính chỉ còn khoảng 1%.

### Ngày 2: Overhead và break-even

MOMP còn có chi phí:

* PAA.
* KTIP.
* Tính nhiều MP ở độ phân giải thấp.
* Refine bsf.
* Pruning và ánh xạ chỉ số.

Theo mô hình trong bài, MOMP bắt đầu có lợi đáng kể khi prune được khoảng 40% trở lên. Với tỷ lệ prune rất cao, speedup tăng cực nhanh.

### Ngày 3: Exact và approximate

MOMP là **exact**:

* Không báo precision, recall hay F1.
* Khi hoàn thành, motif giống kết quả Matrix Profile chuẩn.
* Chỉ khác lượng công việc phải làm.

Phân biệt với thuật toán chỉ cam kết tìm đúng với một xác suất nhất định.

### Ngày 4: Anytime property

Đọc phần EEG calibration signal:

* Kết quả tạm thời xuất hiện rất sớm.
* Người dùng có thể phát hiện motif vô nghĩa hoặc lỗi cảm biến.
* Không nhất thiết chờ toàn bộ thuật toán hoàn thành.

### Ngày 5: Hai trường hợp xấu

#### Nothing is a motif

Dữ liệu giống nhiễu ngẫu nhiên:

* Các cặp gần nhất không nổi bật.
* bsf không đủ thấp.
* lbMP khó vượt bsf.
* Pruning yếu.

#### Everything is a motif

Dữ liệu gần như sóng sin lặp đi lặp lại:

* Rất nhiều subsequence đều giống nhau.
* Cận dưới gần 0 ở nhiều vị trí.
* Không thể loại bỏ nhiều ứng viên.

Bài báo cũng lưu ý MOMP ít có lợi khi (n) nhỏ hoặc (m) quá nhỏ. 

### Ngày 6: Bảng đánh giá

Tạo bảng:

| Thuộc tính        | Matrix Profile chuẩn          | MOMP                             |
| ----------------- | ----------------------------- | -------------------------------- |
| Kết quả           | Chính xác                     | Chính xác                        |
| Worst-case time   | Ổn định theo dữ liệu          | Có overhead nhưng vẫn kiểm soát  |
| Best case         | Không tận dụng motif nổi bật  | Có thể prune cực mạnh            |
| Anytime           | Tùy base algorithm            | Rất mạnh                         |
| Phụ thuộc dữ liệu | Runtime ít phụ thuộc cấu trúc | Speedup phụ thuộc khả năng prune |
| Dữ liệu nhỏ       | Đã đủ nhanh                   | Có thể không đáng dùng           |

---

## Tuần 8 — Thực nghiệm, ứng dụng và tổng hợp

**Thời lượng:** 9–12 giờ.

### Ngày 1: Cách đọc một thực nghiệm

Với mỗi thí nghiệm, lập bảng:

* Research question.
* Dataset.
* (n).
* Motif length (m).
* Baseline.
* Hardware.
* Metric.
* Kết quả.
* Giải thích.
* Giới hạn.

### Ngày 2: Thí nghiệm thêm nhiễu

SCAMP gần như có thời gian không phụ thuộc mức nhiễu, nhưng MOMP chậm dần khi nhiễu tăng vì pruning trở nên kém hiệu quả.

Phải giải thích được đây không phải lỗi ngẫu nhiên mà đúng theo dự đoán lý thuyết.

### Ngày 3: Table 7

Không học thuộc mọi con số.

Hãy nhóm dataset:

* Medical: EEG, EOG, respiration.
* Industrial: turbine, power, sensor.
* Behavioral: chicken, bird, wearables.
* Biological/genomic: chromosome.

Tìm mối liên hệ giữa:

* Cấu trúc motif.
* Prune rate.
* Speedup.

### Ngày 4: Genome và AB-join

Bài báo thử nghiệm trên các chromosome cực dài. Trong một ví dụ, MOMP xử lý một tìm kiếm mà SCAMP được dự đoán cần nhiều năm, trong khi MOMP hoàn thành trong khoảng hơn một giờ; tác giả dùng thí nghiệm này để chứng minh khả năng mở rộng. 

Bạn cần hiểu:

* DNA được chuyển thành time series thế nào.
* Vì sao đây chỉ là cách biểu diễn.
* Self-join khác AB-join.
* Chuỗi đảo ngược có thể giúp phát hiện chromosome inversion.

### Ngày 5: iMOMP

iMOMP dùng MOMP theo kiểu interleaved trên một tập nhiều time series:

* Chạy một bước độ phân giải trên từng chuỗi.
* Cập nhật global best motif.
* Prune mỗi chuỗi.
* Loại cả chuỗi nếu bị prune hoàn toàn.
* Sắp xếp để chuỗi hứa hẹn được xét sớm hơn.

Trong thử nghiệm plant mitochondrial DNA, bài báo báo cáo iMOMP hội tụ nhanh hơn rõ rệt so với chạy SCAMP hoặc MOMP tuần tự. 

### Ngày 6: Phụ lục và đánh giá tuyên bố

Phụ lục A mô tả cách chuyển DNA thành time series.

Phụ lục B giải thích dự đoán thời gian SCAMP bằng:

[
Time(n)=\frac{n^2}{C}
]

với (C) được hiệu chỉnh bằng một lần chạy trên máy cụ thể. 

Hãy tự hỏi:

* Thời gian SCAMP nào được đo thật?
* Thời gian nào được ngoại suy?
* Mô hình có được kiểm chứng không?
* Kết luận có phụ thuộc phần cứng không?
* Speedup có thể tổng quát tới base MP algorithm khác không?
* Dataset có thiên lệch theo hướng có lợi cho MOMP không?

---

# 6. Lộ trình thực hành lập trình tùy chọn

Để hiểu “cực kỳ sâu”, phần này rất nên làm.

## Bài 1: Time series utilities

Tự viết:

* Sliding-window extraction.
* Mean.
* Standard deviation.
* Z-normalization.
* Euclidean distance.

Không dùng hàm thư viện làm sẵn trong lần đầu.

## Bài 2: Brute-force motif discovery

Tạo mọi subsequence và so sánh mọi cặp.

Đầu ra:

* Motif locations.
* Motif distance.
* Distance matrix.

## Bài 3: Matrix Profile ngây thơ

Với mỗi subsequence:

* Tìm nearest neighbor.
* Lưu giá trị vào MP.
* Lưu vị trí vào MPI.

Vẽ:

* Time series.
* Matrix Profile.
* Hai motif được highlight.

## Bài 4: PAA

Viết hàm:

```python
def paa(x, dsr):
    ...
```

Thử các mức:

* 2-to-1.
* 4-to-1.
* 8-to-1.

Quan sát mất mát hình dạng.

## Bài 5: Pruning toy version

Chưa cần triển khai MOMP hoàn chỉnh. Tạo một cận dưới đơn giản và kiểm tra:

```text
nếu lower_bound > bsf:
    prune
```

Xác nhận bằng brute force rằng không prune nhầm motif thật.

## Bài 6: Mô phỏng đa độ phân giải

Chạy:

```text
dsr = 8
dsr = 4
dsr = 2
dsr = 1
```

Ở mỗi bước, ghi:

* bsf.
* Số ứng viên.
* Tỷ lệ prune.
* Thời gian.
* Motif hiện tại.

## Bài 7: Thử hai trường hợp xấu

Dataset A: random noise.

Dataset B: sine wave có ít nhiễu.

So sánh với dataset C có một motif rất nổi bật.

Mục tiêu là tự nhìn thấy:

* Random noise: “nothing is a motif”.
* Sine wave: “everything is a motif”.
* Motif nổi bật: MOMP có điều kiện lý tưởng để prune.

# 7. Bộ tài liệu cá nhân cần tạo

Trong quá trình học, duy trì năm tài liệu:

### 1. Glossary

Ít nhất gồm:

* Time series.
* Sampling rate.
* Subsequence.
* Motif.
* Discord.
* Z-normalization.
* Euclidean distance.
* Nearest neighbor.
* Exclusion zone.
* Distance Profile.
* Matrix Profile.
* Matrix Profile Index.
* Self-join.
* AB-join.
* PAA.
* Downsampling rate.
* Anchor.
* Cohort.
* Lower bound.
* KTIP.
* lbMP.
* TLB.
* Best-so-far.
* Pruning.
* Exact algorithm.
* Approximate algorithm.
* Anytime algorithm.
* Convergence.
* Pareto frontier.

### 2. Formula sheet

Mỗi công thức phải có:

* Công thức.
* Ý nghĩa.
* Đầu vào.
* Đầu ra.
* Ví dụ số.
* Trường hợp đặc biệt.

### 3. Concept map

```text
Time series
└── subsequences
    ├── z-normalized distance
    ├── nearest neighbors
    └── motifs
        └── Matrix Profile
            ├── exact computation
            ├── PAA approximation
            ├── KTIP
            ├── lbMP
            └── MOMP
                ├── refine bsf
                ├── prune
                ├── upsample
                └── final exact MP
```

### 4. Nhật ký hiểu sai

Mỗi khi hiểu sai, ghi:

* Tôi từng nghĩ gì?
* Vì sao sai?
* Cách hiểu đúng là gì?
* Ví dụ nào chứng minh?

Các hiểu sai thường gặp:

* Matrix Profile là một ma trận.
* AMP tự động là cận dưới.
* MOMP là thuật toán xấp xỉ.
* Downsampling đồng nghĩa với mất tính chính xác cuối cùng.
* Motif luôn có ý nghĩa.
* Anytime nghĩa là thuật toán chạy vô hạn.
* Prune nghĩa là xóa dữ liệu tùy ý.

### 5. Bản giải thích cuối khóa

Viết báo cáo 5–10 trang bằng tiếng Việt gồm:

1. Bài toán.
2. Kiến thức nền.
3. Matrix Profile.
4. Hạn chế về khả năng mở rộng.
5. Cận dưới lbMP.
6. Thuật toán MOMP.
7. Chứng minh trực giác về tính chính xác.
8. Mô hình chi phí.
9. Thực nghiệm.
10. Giới hạn và hướng phát triển.

# 8. Phương pháp kiểm tra kiến thức

Sau mỗi tuần, tự trả lời mà không mở tài liệu.

## Cấp 1 — Nhận biết

* Motif là gì?
* (n), (m), (i), (j) là gì?
* MP lưu gì?

## Cấp 2 — Tính toán

* Tự z-normalize một vector.
* Tự tính Euclidean distance.
* Tự tạo Matrix Profile từ distance matrix.

## Cấp 3 — Suy luận

* Vì sao exclusion zone cần thiết?
* Vì sao cận dưới lớn hơn bsf cho phép prune?
* Vì sao bsf càng nhỏ thì pruning càng mạnh?

## Cấp 4 — Thuật toán

* Theo dõi một vòng MOMP.
* Giải thích từng dòng Bảng 2.
* Phân biệt `local_bsf` với `bsf`.

## Cấp 5 — Phản biện

* Khi nào MOMP không nhanh?
* Tại sao speedup phụ thuộc dữ liệu dù kết quả không phụ thuộc?
* Những thời gian nào trong thực nghiệm được ngoại suy?
* Có thể xây dựng lower bound tốt hơn không?
* Tại sao benchmark motif discovery khó thiết kế?

# 9. Bài thi tốt nghiệp

Bạn chỉ được xem là đã hiểu sâu khi hoàn thành bốn phần sau.

## Phần A: Giải thích 15 phút

Không dùng slide, giải thích:

> Matrix Profile là gì và MOMP làm nó nhanh hơn như thế nào?

Người chưa biết chủ đề phải hiểu được ít nhất ý tưởng chính.

## Phần B: Tính bằng tay

Cho time series 8–10 điểm:

* Tạo subsequence.
* Z-normalize.
* Tính distance matrix.
* Tạo MP.
* Tìm motif.

## Phần C: Trace thuật toán

Cho trước:

* `dsr`.
* `lbMP`.
* `bsf`.

Xác định:

* Vị trí nào bị prune.
* Vị trí nào sống sót.
* Bước kế tiếp tính gì.

## Phần D: Phản biện bài báo

Viết một trang trả lời:

* Đóng góp mới thực sự là gì?
* Bằng chứng nào thuyết phục nhất?
* Điều kiện nào khiến kết quả không áp dụng tốt?
* Tuyên bố nào dựa trên đo thực tế và tuyên bố nào dựa trên mô hình?
* Hướng nghiên cứu tiếp theo hợp lý nhất là gì?

# 10. Mốc thời gian thực tế

| Mức độ đạt được               | Tổng thời gian |
| ----------------------------- | -------------: |
| Hiểu bài nói gì               |        5–8 giờ |
| Đọc được phần lớn công thức   |      20–30 giờ |
| Giải thích toàn bộ thuật toán |      40–55 giờ |
| Tự tính và trace bằng tay     |      55–70 giờ |
| Tự triển khai và phản biện    |     80–110 giờ |

Với mục tiêu của bạn, nên đặt đích ở **80 giờ**, không phải cố hoàn thành trong vài ngày. Mỗi tuần học 5–6 buổi, mỗi buổi khoảng 2 giờ là hợp lý. Việc quan trọng nhất là **không bước sang MOMP trước khi tự tính được một Matrix Profile nhỏ bằng tay**.

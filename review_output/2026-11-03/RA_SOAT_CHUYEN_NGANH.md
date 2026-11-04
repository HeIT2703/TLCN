# Rà soát tiểu luận chuyên ngành trước buổi báo cáo

Ngày rà soát: 03/11/2026. Buổi báo cáo theo lịch người dùng nêu: thứ Năm, 05/11/2026.

## 1. Kết luận và phạm vi đã hiểu

**Dự án đi đúng hướng bài toán tìm cặp motif Top-1 trên dữ liệu đã có, nhưng bản báo cáo hiện tại cần chỉnh trước khi dùng làm bản báo cáo chính thức.** Mã đang hoạt động có nền tảng kiểm chứng tốt; vấn đề lớn nhất là báo cáo, giao diện và kịch bản thực nghiệm đang mô tả các danh sách thuật toán khác nhau. Đã tìm được một lỗi thực thi cụ thể trong lớp bao MASS và tái hiện nguyên nhân bằng MATLAB.

Yêu cầu hiện hành được lấy từ lời nhắn của người dùng: tập trung MOMP; giữ MASS; đưa STOMP vào bộ so sánh; đóng băng SCRIMP/SCRIMP++; chỉ giữ vài bản đại diện. Ảnh đính kèm là tài liệu mô tả đề bài ban đầu, dùng để đối chiếu, không thay thế yêu cầu cập nhật này. Nội dung tìm motif với nhiều chiều dài trong ảnh thuộc hướng KLTN về sau; phạm vi chuyên ngành hiện tại là một giá trị m cho mỗi lần chạy.

Người dùng đã xác nhận dùng báo cáo trong `thesis_output`:

- [Báo cáo Word chính](D:/Learning/KLCN/Code/thesis_output/TIEU_LUAN_CHUYEN_NGANH_Chuong4_5.docx).
- [PDF xem trước hiện có, 139 trang](D:/Learning/KLCN/Code/thesis_output/TIEU_LUAN_CHUYEN_NGANH_Chuong4_5_xem_truoc.pdf).

Mọi số trang dưới đây theo PDF xem trước hiện có. Word và PDF có thời điểm sửa cuối ngày 13/10/2026 khi kiểm tra. SHA-256 của Word tại thời điểm trích xuất: `c16bfb4a6767a07145aaa2d343765a816af37a45b954b13055c8c6e6082578ed`. Word đang được ứng dụng khác giữ khi kiểm tra lại cuối đợt; đánh giá này áp dụng cho bản đã trích xuất và PDF hiện có, không bao gồm nội dung chưa lưu trong cửa sổ Word.

Đây là **kết quả rà soát và đề xuất trước triển khai**. Chưa sửa mã thuật toán, báo cáo Word, tập dữ liệu hoặc kết quả thực nghiệm hiện hữu. Các tệp mới trong thư mục này là tài liệu rà soát và bằng chứng chẩn đoán.

### Hợp đồng bài toán nên ghi thống nhất

Cho chuỗi thực một chiều T dài n, chiều dài cửa sổ m cố định, N = n − m + 1. Tìm một cặp i < j làm nhỏ nhất khoảng cách Euclid giữa hai cửa sổ sau khi chuẩn hóa Z theo từng cửa sổ, với:

- `j − i > floor(m/2)` theo hợp đồng hiện đang dùng trong mã;
- hai cửa sổ không hằng, dùng độ lệch chuẩn tổng thể `std(window,1)`;
- đầu vào hữu hạn; mã từ chối NaN/Inf;
- chỉ số trả về tính từ 1 trên dữ liệu gốc hoặc đoạn được chọn, có metadata để quy đổi;
- nếu nhiều cặp đồng hạng, chấp nhận các cặp khác chỉ số nhưng cùng khoảng cách tối ưu trong dung sai.

Vùng loại trừ này vẫn cho phép một số mức chồng lấp. Không nên mô tả nó thành yêu cầu hai cửa sổ hoàn toàn không chồng lấp. Tìm cặp gần nhất cũng không đồng nghĩa với tìm mẫu xuất hiện nhiều nhất hoặc tự động chứng minh ý nghĩa sinh học/công nghiệp của motif.

## 2. Những phần đang làm tốt

- Luồng chạy chung trong [runAlgorithm.m](D:/Learning/KLCN/Code/ui/+motifdemo/runAlgorithm.m:1) thống nhất kiểm tra đầu vào, seed, chuẩn hóa, vùng loại trừ, đo thời gian và kiểm tra khoảng cách của cặp trả về.
- MOMP tích hợp có xử lý chỉ số gốc sau cắt tỉa, tránh cửa sổ nhân tạo ở biên nối, tinh chỉnh trên dữ liệu gốc và xử lý trường hợp PAA suy biến. Các điều chỉnh được công bố trong [INTEGRATIONS.md](D:/Learning/KLCN/Code/ui/INTEGRATIONS.md).
- STOMP đã có trong mã và giao diện. Nguồn được ghi rõ là bản chuyển một chiều từ mSTAMP dùng truy hồi STOMP, có dẫn xuất xứ; không giả làm một bản phát hành STOMP MATLAB độc lập.
- Có oracle vét cạn độc lập, kiểm tra trường hợp m lẻ/chẵn, cửa sổ hằng, offset lớn, PAA suy biến, cắt tỉa, dừng chạy và profile STOMP.
- Mã gốc và mã tích hợp được tách riêng. Đối chiếu hash mới cho 81 tệp nguồn và 11 tệp tích hợp không thấy sai khác so với manifest hiện có. Điều này xác nhận tính toàn vẹn với manifest, không tự chứng minh tính đúng toán học.
- Chương 5 đã công bố các trường hợp MOMP chậm hơn MPX. Nên giữ các phản ví dụ này vì chúng giúp giải thích điều kiện có lợi của cắt tỉa.

## 3. Các vấn đề cần ưu tiên

Mức A: cần xử lý trước khi chốt bản báo cáo/demo. Mức B: cần sửa để diễn giải khoa học và thực nghiệm chặt chẽ. Mức C: chỉnh trình bày, khả năng bảo trì hoặc thu gọn phạm vi.

### A1. Danh sách thuật toán chưa đồng bộ

Giao diện và dispatcher đã bỏ SCRIMP/SCRIMP++, nhưng [run_experiments.m](D:/Learning/KLCN/Code/thesis_experiments/run_experiments.m:29) vẫn chạy `scrimpp` ở E1, E2, E6. [bench_custom.m](D:/Learning/KLCN/Code/thesis_experiments/bench_custom.m:22) còn nhánh thực thi SCRIMP++; [plot_figures.m](D:/Learning/KLCN/Code/thesis_experiments/plot_figures.m:45) còn tên, màu và thứ tự biểu đồ của nó. Chương 4–5, bảng so sánh và kết luận vẫn nói về sáu thuật toán.

Đề xuất: bộ chính gồm **MOMP, STAMP, STOMP, MASS**; đóng băng SCRIMP/SCRIMP++ ở nguồn, ghi chú lịch sử và kết quả cũ. Loại chúng khỏi kế hoạch chạy, biểu đồ và kết luận của phạm vi đang báo cáo. Việc đóng băng là quyết định phạm vi; không nên viết rằng SCRIMP không giải được bài toán motif Top-1.

Phần nhiệm vụ trong mở đầu còn ghi `STEM` và SCRIMP++; cần đồng bộ thành bộ bốn nói trên.

### A2. MASS bị dừng bởi giá trị ở phép so sánh vốn phải loại bỏ

Vị trí: [massSearch.m, dòng 16–24](D:/Learning/KLCN/Code/ui/+motifdemo/massSearch.m:16).

Mã kiểm tra tính hữu hạn và giá trị bình phương khoảng cách trên mọi cửa sổ không hằng, **trước khi áp dụng mặt nạ loại tự so sánh, vùng loại trừ và những cặp đã duyệt**. Vì vậy một giá trị âm do sai số ở phép tự so sánh có thể làm dừng toàn bộ thuật toán, dù mọi cặp cần xét vẫn hợp lệ.

Đã tái hiện bằng MATLAB R2025a với 32.768 điểm đầu của Stator, m = 512, cùng điều kiện hóa đầu vào như dispatcher:

| Đại lượng | Kết quả đo mới |
|---|---:|
| Truy vấn đầu tiên gây lỗi | 4216 |
| Vị trí gây lỗi | 4216, chính truy vấn đó |
| Bình phương khoảng cách FFT | −0,0005592793675 |
| Ngưỡng hiện hành | −0,000512 |
| Khoảng cách tính trực tiếp của cặp này | 0 |
| Tổng truy vấn quét trong chẩn đoán đầy đủ | 32.257 |
| Số giá trị vượt ngưỡng/không hữu hạn được phát hiện | 80 |
| Số giá trị lỗi thuộc cặp cần xét `j > i + floor(m/2)` | 0 |
| Cặp nhỏ nhất khi áp mặt nạ trước kiểm tra | (361, 30815) |
| Khoảng cách tính lại trực tiếp | 0,76774682834805419 |

Khoảng cách và cặp này khớp kết quả MOMP, MPX, STOMP và STAMP đã lưu. Bằng chứng: [mass_stator.json](D:/Learning/KLCN/Code/review_output/2026-11-03/evidence/mass_stator.json) và [mass_stator_full.json](D:/Learning/KLCN/Code/review_output/2026-11-03/evidence/mass_stator_full.json).

Đề xuất sửa đúng lớp bao: dựng tập ứng viên thực sự cần xét trước, chỉ kiểm tra số học trên tập đó; vẫn báo lỗi nếu một ứng viên hợp lệ có sai số nghiêm trọng. Không bỏ kiểm tra và không chặn tùy tiện mọi giá trị âm lớn. Chẩn đoán mới chưa được đưa vào mã dự án và chưa thay thế ô MASS lỗi trong bảng cũ.

### A3. MASS bị ẩn trong nhóm STAMP, batch mặc định bỏ qua MASS

[catalog.m](D:/Learning/KLCN/Code/ui/+motifdemo/catalog.m:10) gán MASS V2/V3/V4 vào family STAMP. [MotifDemoApp.m](D:/Learning/KLCN/Code/ui/MotifDemoApp.m:243) chỉ tạo ba nhóm MOMP, STAMP, STOMP; bản mặc định của nhóm STAMP là STAMP. Vì vậy chế độ so sánh thuật toán mặc định không thể hiện đủ bốn thuật toán theo đề bài cập nhật.

Đề xuất: MASS là nhóm riêng; mặc định mỗi nhóm đúng một bản đại diện. Đồng bộ nhãn giao diện, thông tin xuất kết quả, dispatcher, cấu hình chạy và tài liệu. Nhánh đường dẫn tích hợp hiện có ngoại lệ theo tiền tố `mass_`; cần rà soát đồng thời khi đổi family.

### A4. MPX đang bị đồng nhất với SCAMP và với toàn bộ MOMP tắt cắt tỉa

Chương 5, Bảng 5.1 và 5.8 ghi `MPX/SCAMP`. [bench_custom.m](D:/Learning/KLCN/Code/thesis_experiments/bench_custom.m:3) cũng gọi MPX là “họ SCAMP”. Thực thi đang gọi `mpx_v2`, không chạy bản SCAMP C++/GPU được nhắc trong bài báo.

MPX trên toàn chuỗi là mốc hữu ích để so sánh với backend chính xác của MOMP. Tuy nhiên nó không bao gồm KTIP, các vòng giảm mẫu, cận dưới và tinh chỉnh. Vì vậy tỷ số MPX/MOMP đo hiệu quả tổng thể của khung MOMP so với backend toàn chuỗi; chưa phải phép đo cô lập duy nhất chi phí/lợi ích của thao tác cắt tỉa.

Đề xuất gọi đúng **MPX, mốc backend trên toàn chuỗi**. Nếu thực sự muốn phép ablation “MOMP tắt pruning”, phải chạy cùng quy trình đa phân giải nhưng vô hiệu thao tác loại ứng viên và đo riêng; việc này chưa bắt buộc để hoàn thành phạm vi chuyên ngành.

### A5. Báo cáo còn trang và ghi chú chưa hoàn thiện

- Trang 5: chỉ có tiêu đề “MỤC LỤC”, chưa có nội dung. Không tìm thấy trường `w:instrText` trong phần thân Word đã trích xuất.
- Trang 102: mục 3.4.9 “Giới thiệu thuật toán iMOMP” trống hoàn toàn. Nên bỏ khỏi bản chính nếu không nghiên cứu/cài đặt nó.
- Trang 90: còn câu “mình lưu ý: có lẽ là dòng 7 theo đánh số gốc”. Giả mã ở ngay trên cho thấy lệnh return ở dòng 7; có thể chỉnh dứt khoát và bỏ lời ghi chú nháp.
- Có hai mục 2.1.3 và hai chú thích Hình 23.

Ảnh bằng chứng: [mục lục trang 5](D:/Learning/KLCN/Code/review_output/2026-11-03/evidence/page_005.png), [ghi chú trang 90](D:/Learning/KLCN/Code/review_output/2026-11-03/evidence/page_090.png), [iMOMP trang 102](D:/Learning/KLCN/Code/review_output/2026-11-03/evidence/page_102.png).

## 4. Những chỗ cần sửa về khoa học và diễn giải

### B1. Giải thích dsr theo m mâu thuẫn với thực nghiệm

Mục 5.6 nói m càng lớn thì dsr ban đầu càng lớn và càng có nhiều mức. Nhưng Bảng 5.5 và kết quả lưu đều dùng dsr = 64, bảy mức cho m từ 128 đến 4096.

[momp_v9_ui.m](D:/Learning/KLCN/Code/ui/integrations/MOMP/momp_v9_ui.m:9) chọn một ước lũy thừa hai của m, tối đa 64 cho bản v9, tối đa 512 cho bản score, đồng thời không lớn hơn m/2. Với m lẻ, dsr = 1 và chuyển thẳng sang bước chính xác. Lịch này khác giả mã m/32 của bài báo.

Sửa diễn giải: trong E3, m lớn làm tăng số điểm còn lại trong mỗi cửa sổ PAA ở cùng dsr; dữ liệu và motif cụ thể quyết định độ chặt và tỷ lệ cắt tỉa. Không viện dẫn tăng số mức để giải thích các hàng có số mức bằng nhau. Phân biệt giả mã bài báo với lịch giảm mẫu của bản tích hợp.

### B2. Tính lại khoảng cách của cặp trả về không kiểm chứng tối ưu toàn cục

[runAlgorithm.m](D:/Learning/KLCN/Code/ui/+motifdemo/runAlgorithm.m:41) kiểm tra chỉ số, vùng loại trừ và khoảng cách của hai cửa sổ. Điều đó phát hiện cặp không hợp lệ hoặc khoảng cách báo sai, nhưng không phát hiện trường hợp thuật toán bỏ lỡ một cặp tốt hơn.

Độ đúng toàn cục cần lập luận thuật toán/cận dưới; mức đúng của bản tích hợp được hỗ trợ bằng oracle trên dữ liệu nhỏ, ca hồi quy và đối chiếu độc lập trên các cấu hình lớn đã thử. Không gọi việc dùng lại mã tác giả hay việc tái tính một cặp là chứng minh tự động rằng bản tích hợp luôn exact. Trường `exact=true` trong kết quả là tuyên bố theo hợp đồng thuật toán khi hoàn tất, không phải chứng chỉ được tạo ra bởi bước kiểm tra cuối.

### B3. Sửa kết luận “cả sáu thuật toán cho cùng một cặp”

Trang 123 đã thừa nhận Water có các cặp đồng hạng khác chỉ số và MASS lỗi trên Stator. Trang 135 lại kết luận “cùng một cặp motif”. Nên thống nhất: **các lần chạy thành công cho cùng khoảng cách motif trong dung sai; khi đồng hạng có thể trả về những cặp khác nhau**.

### B4. “MASS chậm nhất trong thực nghiệm” trái số liệu

Bảng 5.8 ghi MASS chậm nhất, trong khi E1 cho MASS khoảng 35,1–43,2 giây và STAMP khoảng 52,1–69,9 giây. Sửa theo đúng số liệu và giới hạn vào các bản MATLAB đã đo. Độ phức tạp cùng bậc không quyết định thứ tự thời gian thực tế.

### B5. Chi phí khoảng 1,33 lần không phải cận tổng thời gian của bản cài đặt

Tổng hình học các phép MP trên mức giảm mẫu là `1/4 + 1/16 + ... = 1/3`, theo mô hình chi phí bậc hai và chưa tính KTIP, PAA, tinh chỉnh, tạo cận dưới, quản lý chỉ số và checkpoint. Bảng 5.1 đang viết “xấu nhất ≈ 1,33 lần MP” như giới hạn tổng quát, trong khi kết quả xấu đã lưu khoảng 1,39–1,52 lần MPX.

Giữ mô hình 33% như một xấp xỉ có giả thiết. Không diễn đạt thành định lý về toàn bộ runtime thực tế. Tương tự, mô hình tốc độ theo tỷ lệ cắt tỉa là xấp xỉ; vị trí và thời điểm cắt tỉa giữa các vòng cũng ảnh hưởng chi phí.

### B6. Phân biệt láng giềng tương hỗ và motif toàn cục

Mục 3.2 mô tả cặp trỏ qua lại trong MPI là “ngoại lệ duy nhất” tương ứng global motif. Điều này quá mạnh: nhiều cặp nearest neighbor tương hỗ có thể cùng tồn tại với các khoảng cách khác nhau. Ví dụ trong không gian khoảng cách Euclid, các điểm 0, 1, 10, 12 tạo hai cặp tương hỗ (0,1) và (10,12); chỉ cặp đầu gần nhất toàn cục. Để nhận motif toàn cục vẫn phải tìm giá trị nhỏ nhất hợp lệ của profile. Với đồng hạng, cách chọn con trỏ cũng cần được xét.

### B7. Sửa ngôn ngữ về độ phức tạp

- Số cặp cửa sổ tăng bậc hai, không phải “cấp số nhân”.
- Tính trực tiếp mỗi khoảng cách dài m có chi phí O(m); vét cạn trực tiếp là O(N²m), với N = n − m + 1. STOMP/MPX dùng công thức cập nhật để đạt O(N²) cùng chi phí khởi tạo.
- MASS một truy vấn là O(n log n); lặp MASS trên mọi truy vấn để tìm motif là O(N n log n), thường viết O(n² log n).
- Không khẳng định O(n²) “tối ưu cho bất kỳ thuật toán tìm motif exact nào” nếu không đưa điều kiện mô hình tính toán và bằng chứng cận dưới tương ứng.
- Không áp dụng mô tả “MP hoàn toàn không phụ thuộc m” như một khẳng định thời gian tuyệt đối cho mọi thuật toán/triển khai. Số cửa sổ, khởi tạo, quản lý bộ nhớ và hằng số vẫn thay đổi; tính chất quan trọng là truy hồi không phải tính lại m tích cho từng cặp.

### B8. KTIP, AMP và ký hiệu

- KTIP thể hiện khoảng cách xa nhất từ anchor đến thành viên cohort. Đoạn giải thích giả mã lại gọi là tính “minimum distances”. Mã có thể giữ tương quan nhỏ nhất rồi đổi sang khoảng cách lớn nhất; cần giải thích phép đổi này.
- Công thức AMP ở trang 42 đã được kiểm tra bằng ảnh: **có hệ số sqrt(dsr), đúng về điểm này**. Trích xuất văn bản làm mất dấu căn, không được dùng lỗi trích xuất để kết luận công thức Word sai.
- Đoạn văn 3.4.3 lại viết “nhân thêm dsr” và “không vượt qua, cho nên AMP không phải cận dưới”. Cần sửa thành nhân sqrt(dsr), và AMP **có thể vượt MP tại các vị trí lệch lưới**, nên chưa là cận dưới toàn bộ MP.
- Ví dụ T dài 12.000, m = 1024 đang nói “biến chuỗi T từ 1024 giá trị còn 32 giá trị”: 1024 ở đây là chiều dài cửa sổ, không phải chiều dài T. Viết rõ chiều dài chuỗi giảm mẫu và cửa sổ giảm mẫu.
- Thống nhất m cho chiều dài cửa sổ; K/k dùng cho số phần tử trong các bài toán khác khi thực sự cần. Các mô tả K-motif/range motif ngoài phạm vi nên rút gọn hoặc bổ sung định nghĩa và nguồn chính xác.
- Thống nhất vùng loại trừ tại biên: mã dùng `abs(i-j) <= floor(m/2)` để loại, không nên nơi ghi `< m/2`, nơi ghi điều kiện khác.

### B9. Tách kết quả tác giả gốc với kết quả của nhóm

Các đoạn 3.4.7–3.4.8 sử dụng thời gian, hình và ví dụ từ bài báo MOMP, nhưng có câu “chúng ta tiến hành”, “mô hình chi phí của chúng tôi”. Dễ gây hiểu nhầm nhóm đã tự chạy các dữ liệu hàng triệu điểm và SCAMP nhiều giờ/ngày.

Sửa thành “nhóm tác giả bài báo thực hiện/ghi nhận”, dẫn nguồn ngay đoạn hoặc hình. Kết quả tự chạy của dự án nằm ở Chương 4–5, ghi rõ máy, MATLAB, phiên bản tích hợp và kích thước đoạn đo. Không so sánh trực tiếp trị số thời gian MATLAB với C++/GPU của bài báo.

## 5. Độ tin cậy và khả năng chạy lại thực nghiệm

### B10. E1 đang trộn dữ liệu từ log với lần chạy mới

[run_experiments.m](D:/Learning/KLCN/Code/thesis_experiments/run_experiments.m:38) nạp `E1_from_log.json`. Đa số thuật toán ngoài MOMP được dựng lại record từ log; chỉ khoảng cách của cặp cũ được tính lại. Đây là cách phục hồi dữ liệu có ghi chú trong README, nhưng không phải mọi hàng đều được đo mới khi gọi lại E1.

Đề xuất giữ kết quả lịch sử, ghi rõ nguồn từng hàng; đợt chạy chốt sau khi sửa dùng thư mục kết quả mới và metadata đủ để tái lập. Không sửa thời gian cũ thành một trị số chẩn đoán mới. Thời gian 29,4 giây trong chẩn đoán MASS mới chỉ là thời gian của đoạn mã chẩn đoán, không phải benchmark thay thế cho E1.

### B11. Cache chỉ kiểm tra tên tệp kết quả

[run_experiments.m](D:/Learning/KLCN/Code/thesis_experiments/run_experiments.m:18) bỏ qua E*.mat nếu tệp tồn tại. Khi đổi thuật toán, sửa adapter hoặc đổi bộ dữ liệu, kết quả cũ vẫn có thể được dùng tiếp.

Đề xuất phiên bản hóa thư mục kết quả/định danh cấu hình, lưu n, m, đoạn dữ liệu, seed, hash nguồn tích hợp, phiên bản MATLAB và lần chạy; kiểm tra cấu hình trước khi tái sử dụng. Không xóa kết quả lịch sử chỉ để ép chạy lại.

### B12. Bảng, JSON/CSV và hình chưa dùng chung một lớp số liệu đã tổng hợp

[export_results.m](D:/Learning/KLCN/Code/thesis_experiments/export_results.m:8) xuất runtime của lần gốc. [plot_figures.m](D:/Learning/KLCN/Code/thesis_experiments/plot_figures.m:31) thay riêng MOMP/MPX bằng median từ REPEATS. Vì vậy người đọc JSON/CSV có thể không thấy cùng số với hình/bảng báo cáo. Ví dụ ở Stator, MPX trong summary là 4,089 giây từ log, bảng dùng khoảng 3,32 giây sau đo lặp.

Đề xuất giữ cả `rawRuntimes`, phương pháp tổng hợp và số liệu chuẩn dùng cho bảng/hình. Dùng cùng một hàm/view tổng hợp cho các đầu ra. Kiểm tra lại toàn bộ speedup, trung bình nhân và tỷ lệ cắt tỉa sau khi chọn phạm vi.

### B13. Chưa đủ bằng chứng cho lý do “thuật toán chạy lâu nên sai số tương đối nhỏ”

MOMP/MPX được warm-up và đo lặp 5 lần ở E1, 3 lần ở E3–E5. STAMP/STOMP/MASS chỉ đo một lần trong đợt gốc. Chưa có độ phân tán để kết luận độ biến động của các thuật toán đó nhỏ.

Đề xuất sau khi người dùng chọn bộ dữ liệu: warm-up hợp lý và ít nhất ba lần cho các thuật toán trên các cấu hình đại diện có chi phí cho phép, báo median và độ phân tán. Nếu cấu hình lớn chỉ đo một lần, ghi đúng giới hạn đó. Không cần chạy lại toàn bộ thư viện dữ liệu để hoàn thành một báo cáo tập trung.

### B14. Mốc hội tụ anytime đang là mốc quan sát được

[checkpoint.m](D:/Learning/KLCN/Code/ui/+motifdemo/checkpoint.m:9) lấy mẫu khoảng 0,25 giây trong cùng phase, có ngoại lệ khi đổi phase/hoàn tất và nén lịch sử khi vượt 400 điểm. [export_results.m](D:/Learning/KLCN/Code/thesis_experiments/export_results.m:26) lấy điểm được giữ lại đầu tiên đạt ngưỡng.

Vì thế mốc 0,0583 giây của MOMP trong E6 nên gọi là **thời điểm quan sát sớm nhất được lưu đã có khoảng cách cuối cùng**, không phải đo chính xác thời khắc nội bộ thuật toán phát hiện motif. MPX không có trace ở lần đo đó; chưa đủ để kết luận mọi cách cài MPX đều không thể công bố best-so-far.

STOMP và MASS tích hợp hiện cũng công bố best-so-far qua checkpoint. Khi bảng gọi chúng “không anytime”, cần phân biệt thiết kế/lịch duyệt và mức hội tụ tương tác trong tài liệu gốc với khả năng phần mềm đang hiển thị cặp tạm thời. Tránh vừa trình diễn bsf của STOMP vừa viết tuyệt đối rằng nó không thể trả kết quả trước khi hoàn tất.

### B15. Chế độ streaming là phát lại tiền tố và tính lại

[realtimeWorker.m](D:/Learning/KLCN/Code/ui/+motifdemo/realtimeWorker.m:2) đã ghi rõ tính motif lại từ đầu trên tiền tố ngày càng dài, lấy tiền tố mới nhất khi xử lý không kịp. Đây là mô phỏng dữ liệu đến dần/phát lại dữ liệu đã biết, không phải một cài đặt MOMP incremental cập nhật trạng thái và không cung cấp bảo đảm thời gian thực cứng.

Giữ như tiện ích trình diễn thứ yếu, ghi đúng bản chất. Phần đánh giá chính vẫn là bài toán offline trên dữ liệu đã có.

## 6. Tài liệu tham khảo đã đối chiếu

Đã tra metadata đăng ký của cả mười công trình ở danh sách [1]–[10], kết hợp hai lượt truy vấn vì lượt đầu gặp giới hạn tốc độ và có kết quả gần tên nhưng không đúng bài. Việc xác minh dưới đây là **tên/tác giả/nơi công bố/thời gian/DOI**, không có nghĩa đã đọc toàn văn và tái kiểm chứng mọi kết quả của cả mười bài.

| Mục | Công trình | DOI/điểm cần ghi đúng |
|---|---|---|
| [1] | Li và cộng sự, retail sales/Matrix Profile, 2021 | [10.1016/j.jretconser.2020.102431](https://doi.org/10.1016/j.jretconser.2020.102431) |
| [2] | Guidotti & D’Onofrio, classifier, 2021 | [10.3389/frai.2021.699448](https://doi.org/10.3389/frai.2021.699448) |
| [3] | Cartwright, Crane & Ruskin, SLIM, 2022 | [10.3390/forecast4010013](https://doi.org/10.3390/forecast4010013) |
| [4] | Schäfer & Leser, Motiflets | [10.14778/3574245.3574257](https://doi.org/10.14778/3574245.3574257); Crossref ghi tháng 12/2022, PVLDB 16(4). Không tự đổi thành 2023 chỉ theo cách dẫn trong một bài khác. |
| [5] | Van Onsem và cộng sự, Variable Length Motif Discovery, 2023 | [10.1109/ACCESS.2023.3295995](https://doi.org/10.1109/ACCESS.2023.3295995) |
| [6] | Van Wesenbeeck và cộng sự, LoCoMotif, 2024 | [10.1007/s10618-024-01032-z](https://doi.org/10.1007/s10618-024-01032-z) |
| [7] | Cao & Lin, multidimensional motif groups, 2024 | [10.1016/j.knosys.2024.112509](https://doi.org/10.1016/j.knosys.2024.112509) |
| [8] | Van Wesenbeeck và cộng sự, Quantitative evaluation of motif sets | [10.1007/s10618-025-01169-5](https://doi.org/10.1007/s10618-025-01169-5); bản tạp chí online 15/11/2025, số in 40(1), 01/2026. Báo cáo đang ghi 2024 thiếu venue. Nếu dẫn preprint 2024 phải chỉ rõ đúng phiên bản và mã nguồn dẫn; chưa xác minh bản preprint đó. |
| [9] | Shahcheraghi và cộng sự, MOMP, ICKG 2024 | [10.1109/ICKG63256.2024.00049](https://doi.org/10.1109/ICKG63256.2024.00049); tiêu đề hội nghị là **Matrix Profile XXXI: Motif Discovery Made Faster**. Bản PDF tác giả dùng tiêu đề **Motif-Only Matrix Profile: Orders of Magnitude Faster**. Cần ghi rõ phiên bản. |
| [10] | Guerrini và cộng sự, comprehensive evaluation, 2025 | [10.14778/3734839.3734857](https://doi.org/10.14778/3734839.3734857) |

Các lỗi dẫn nguồn khác cần chỉnh:

1. Mục 1.4.2 viết Yeh 2016 nhưng dẫn [1], trong khi [1] là Li 2021. Sửa sang mục nguồn đúng sau khi đánh lại số.
2. [9] và [18] trùng công trình MOMP; [12] và [13] trùng bài journal Matrix Profile. Hợp nhất hoặc chỉ rõ khác phiên bản khi có lý do giữ.
3. [11] chỉ là tên bài, thiếu tác giả/năm/nơi công bố. Có thể dùng bản MASS đã xác minh: Zhong & Mueen, 2024, [10.1007/s10618-024-01005-2](https://doi.org/10.1007/s10618-024-01005-2), đồng thời dẫn trang mã nguồn cho implementation.
4. [17] còn số affiliation gắn vào tên tác giả, thiếu định dạng bibliographic thống nhất.
5. [21] gắn DOI dataset MIT-BIH `10.13026/C2F305` vào bài Moody & Mark 2001. DOI bài báo là [10.1109/51.932724](https://doi.org/10.1109/51.932724); dẫn dataset và bài mô tả thành các mục riêng.
6. Mục 1.4.1 gọi phương pháp Chiu, Keogh, Lonardi 2003 là “MK”. Nguồn tham khảo trong PDF MOMP xác nhận công trình đó mang tên “Probabilistic discovery of time series motifs”. Cần sửa đúng tên phương pháp, tránh gán nhầm tên MK cho nó.
7. Hình mượn cần ghi bài nguồn và số hình gốc, phân biệt sao chép và biên tập lại. Một URL UCR chung chưa đủ để truy ra từng hình.

Metadata thô để truy lại: [crossref.json](D:/Learning/KLCN/Code/review_output/2026-11-03/evidence/crossref.json), [crossref_second.json](D:/Learning/KLCN/Code/review_output/2026-11-03/evidence/crossref_second.json). Trong các tệp này có cả truy vấn thất bại hoặc kết quả nhiễu; chỉ các record khớp công trình/DOI trong bảng trên được dùng làm xác nhận.

## 7. Chất lượng mã và trình bày

### Mã nguồn

Luồng chạy đã được lần theo: giao diện → chọn dataset/đoạn → cấu hình worker → `batchWorker` hoặc `realtimeWorker` → `runAlgorithm` → adapter → kiểm tra cặp → lưu kết quả và trace. Tách worker và kiểm tra đầu vào là điểm tốt. Lõi tích hợp có chú thích giải thích các xử lý khó; không cần viết lại toàn bộ trước buổi báo cáo.

Những điểm cần chỉnh có giới hạn:

- Các script thực nghiệm có đường dẫn `D:/Learning/KLCN/Code` cố định. Suy ra project root từ `mfilename('fullpath')`, như các phần runtime đã làm, để chuyển máy không gãy đường dẫn.
- Danh sách family bị lặp trong catalog, UI và script thực nghiệm; đây là nguyên nhân trực tiếp của lệch phạm vi. Nên có danh sách các bản đại diện dùng chung và kiểm tra đồng bộ các đầu ra.
- Nhiều dòng ghép nhiều thao tác, tên tạm ngắn trong code thí nghiệm và adapter khiến khó đọc. Ưu tiên giải thích bất biến chỉ số gốc, đơn vị dsr/m và ngưỡng số học. Không định dạng lại toàn bộ mã tác giả chỉ để làm đẹp.
- Chạy Code Analyzer trên 10 tệp runtime/adapter/thực nghiệm cho 6 thông báo, chủ yếu cấp phát tăng dần, transpose dư, căn lề và suppression cũ; không thấy lỗi phân tích cú pháp trong lượt này. Thông báo trùng tên property `T` tại chỗ `save` là cảnh báo phong cách; chưa có bằng chứng đó là bug. [Kết quả chi tiết](D:/Learning/KLCN/Code/review_output/2026-11-03/evidence/static_analysis.json).
- Manifest, ghi chú tích hợp và kiểm tra provenance phải được cập nhật nếu mã adapter thực sự thay đổi trong đợt triển khai sau.

### Báo cáo

Phông và phần lớn bảng/hình ở những trang đã phóng to đọc được. Các ảnh giả mã giữ nguyên nhãn tiếng Anh “Table 2/3/…” trong khi văn bản dùng “Bảng”; nên vẽ lại/đánh số lại thống nhất, có nguồn và chú thích rõ phiên bản thuật toán. Bảng giả mã MOMP còn nhãn đầu ra “Distance matrix” trong ảnh nguồn; đầu ra thực tế ở phạm vi này là khoảng cách và cặp chỉ số.

Nên thêm phần kết luận và hướng phát triển riêng, phân biệt kết quả hoàn thành, giới hạn và hướng KLTN. Rút gọn phần ngoài phạm vi như STAMPI, iMOMP, quá nhiều MASS version, AB-join/parallel/top-k chưa triển khai; các nội dung hữu ích có thể chuyển phụ lục. Không đặt mục tiêu số trang tùy ý trước khi chỉnh nội dung.

Bìa ghi tháng 12/2026 còn buổi gặp là tháng 11/2026; đây có thể là lịch nộp chính thức, cần giữ cho đến khi xác nhận mốc trình bày mong muốn. Hai trang bìa có thể là bìa ngoài/bìa trong theo mẫu, chưa coi đó là lỗi.

## 8. Bộ thuật toán đại diện đề xuất

| Vai trò | Bản chính đề xuất | Cách trình bày |
|---|---|---|
| Trọng tâm | MOMP v9 tích hợp | PAA → KTIP/lbMP → refinement → pruning → MPX chính xác; giải thích khác biệt tích hợp |
| Mốc distance profile | MASS V2, vét cạn mọi truy vấn | MASS là primitive một truy vấn; vòng ngoài mới giải motif Top-1. Sửa A2 trước khi chốt benchmark |
| Mốc Matrix Profile anytime | STAMP self-join | Lịch truy vấn ngẫu nhiên, dùng distance profile, giữ nguồn gốc |
| Mốc truy hồi bậc hai | STOMP, adapter mSTAMP 1D | Ghi rõ thuật toán STOMP và xuất xứ implementation mSTAMP |
| Đối chứng bổ trợ MOMP | MPX toàn chuỗi | Chỉ dùng trong phân tích backend/cắt tỉa; không đưa thành family thứ năm mặc định |

MOMP score, các MOMP lịch sử/AB/parallel và MASS V3/V4 giữ làm nguồn tham khảo/phụ lục khi cần, không choán giao diện chính. SCRIMP/SCRIMP++ đóng băng cùng kết quả lịch sử. Không xóa mã nguồn gốc.

**Bộ dữ liệu chưa chốt** theo yêu cầu người dùng. Không đề xuất xóa tệp hoặc tự chọn danh sách cuối. Khi chọn nên có dữ liệu thực có metadata, ví dụ MOMP cắt tỉa tốt, ví dụ cắt tỉa yếu, ca đồng hạng và dữ liệu sinh kiểm soát nhiễu; ghi rõ nguồn, biến/kênh, đơn vị, tần số nếu biết, đoạn `[first,last]`, n, m và ý nghĩa thời lượng m. Dữ liệu sinh dùng để kiểm soát cơ chế, không thay hết dữ liệu thực.

## 9. Các kiểm tra thực sự đã chạy và giới hạn

| Kiểm tra | Kết quả | Giới hạn |
|---|---|---|
| Bộ test hiện có `testAlgorithms`, `testDataAndPublicRuns`, `testImportedDatasets` | 19 đạt, 0 lỗi, 0 incomplete; 22,7581 giây | Chạy mới trong MATLAB R2025a; không dùng file tests.json cũ làm bằng chứng chạy mới |
| Oracle bổ sung độc lập | 210/210 lượt đạt | 7 cặp n/m, 3 seed, noise trắng/mượt, 5 bản MOMP v9/score, STAMP, STOMP, MASS V2; không thay thế chứng minh toàn miền |
| Đoạn EOG 4096 điểm, m = 400 | MOMP/STAMP/STOMP cùng cặp (1617,2562), d ≈ 9,707335142 | Chỉ đoạn 4096 điểm đã nêu |
| Đoạn Penguin 4096 điểm, m = 800 | Cùng cặp (2199,3226), d ≈ 22,09071556 | Chỉ đoạn 4096 điểm đã nêu |
| Đoạn MIT-BIH100 4096 điểm, m = 180 | Cùng cặp (660,3280), d ≈ 0,948353720809 | Chỉ đoạn 4096 điểm đã nêu |
| Dữ liệu import | 71 đoạn MAT mặc định nạp được trong suite | Không đọc/đánh giá thủ công toàn bộ từng tín hiệu |
| Integrity mã | 81 nguồn và 11 tệp tích hợp khớp manifest | Không rehash toàn bộ 8,36 GB dữ liệu |
| Đọc kết quả E1–E6 đã lưu | Các hàng thành công không có chênh khoảng cách > 1e−5 trong cùng cấu hình; E1 có MASS/Stator lỗi | Đây là kiểm tra dữ liệu lịch sử, không phải chạy mới toàn bộ E1–E6 |
| Chẩn đoán MASS/Stator đầy đủ | Tái hiện A2 và quét 32.257 truy vấn; 0 lỗi số học trong tập ứng viên thực sự cần xét | Mã chẩn đoán tạm, chưa sửa bản runtime |
| Code Analyzer | 10 tệp, 6 thông báo đã đọc | Không phải chứng minh không còn bug |
| Kiểm tra tài liệu | Toàn văn báo cáo chính, contact sheet toàn bộ 139 trang; phóng to các trang trọng yếu 5,42,87,88,90,102,123,133,134,135 | PDF có sẵn; chưa render mới Word |

Bằng chứng oracle bổ sung: [extra_results.json](D:/Learning/KLCN/Code/review_output/2026-11-03/evidence/extra_results.json). Các hàm chẩn đoán đã dùng nằm cùng thư mục evidence; đường dẫn máy hiện tại được giữ để phản ánh chính xác lần chạy, không phải script sản phẩm.

Không chạy lại toàn bộ thực nghiệm dài vì chúng ghi đè/cache kết quả, và bộ dữ liệu cuối chưa được chọn. Chưa chạy một ca GUI end-to-end mới trên bốn family sau thu gọn vì thay đổi đó chưa được thực hiện.

Renderer Word của runtime không có LibreOffice/soffice.exe khả dụng. Đã đọc DOCX trực tiếp và render PDF có sẵn bằng pypdfium2; chưa thể tuyên bố bản Word đã được xuất và kiểm tra phân trang mới. Khi chỉnh Word phải kiểm tra PDF xuất từ chính bản mới.

Thư mục dự án hiện không có Git repository. Preflight của skill Brownfield Orchestrator đã báo `not_a_git_project` và workflow được đánh dấu blocked; không tự khởi tạo Git hay giả lập CodeGraph. Rà soát đọc mã, hash, test MATLAB và tài liệu vẫn được tiếp tục trong phạm vi người dùng yêu cầu. Tệp metadata workflow được tạo dưới `.codegraph`; không có commit/PR.

## 10. Phương án triển khai để người dùng duyệt

Theo hướng dẫn AGENTS.md người dùng gửi, mục 6–7: “Then ask the user to confirm the understanding and proposed direction before making meaningful modifications.” Phần dưới là một gói thay đổi đồng bộ để duyệt một lần; chưa triển khai lên source/report.

### Phạm vi sửa đề xuất

1. Chốt bốn thuật toán đại diện ở mục 8. Tách MASS thành family riêng, ưu tiên MOMP mặc định; đưa các version còn lại ra phần tham khảo. Đóng băng SCRIMP/SCRIMP++ khỏi đường chạy chuyên ngành.
2. Sửa mặt nạ số học MASS tại lớp bao; giữ nguyên bản nguồn tác giả và giữ phát hiện lỗi trên cặp hợp lệ. Thêm kiểm tra hồi quy cho ca gây dừng sai và kiểm tra danh sách bốn family.
3. Đồng bộ script E1–E6, bộ xuất bảng/hình, metadata và cache theo phạm vi mới. Giữ MPX như đối chứng bổ trợ có tên đúng; bảo toàn kết quả lịch sử. Loại đường dẫn máy cố định ở công cụ thực nghiệm.
4. Tạo bản Word chỉnh sửa riêng trong `thesis_output`, sửa nội dung/mục lục/đánh số/citation/các kết luận nêu trên; cập nhật hình và bảng từ cùng nguồn số liệu. Giữ bản gốc để đối chiếu. Kiểm tra lại PDF xuất từ bản sửa khi có đường xuất khả dụng.
5. Chưa thu gọn hoặc xóa bộ dữ liệu. Sau khi người dùng chọn danh sách, chạy lại các cấu hình chốt có warm-up và repetitions phù hợp rồi cập nhật số liệu cuối; không dùng ngầm số liệu cũ sau khi adapter đổi.

### Thành phần dự kiến ảnh hưởng

| Nhóm | Tệp/thành phần chính |
|---|---|
| Danh sách và giao diện | `ui/+motifdemo/catalog.m`, `ui/MotifDemoApp.m`, `ui/+motifdemo/buildMainUI.m`, kiểm tra các nhãn/export theo family |
| Hợp đồng và MASS | `ui/+motifdemo/runAlgorithm.m`, `ui/+motifdemo/massSearch.m`; adapter nguồn không cần viết lại |
| Test và provenance | `ui/tests/`, `ui/INTEGRATIONS.md`, manifest/hash liên quan; `README.md`, `ui/README.md`, `docs/PUBLIC_MATLAB_VARIANTS.md` khi mô tả thay đổi |
| Thực nghiệm | `thesis_experiments/run_experiments.m`, `bench_custom.m`, `load_series.m`, `run_repeats.m`, `export_results.m`, `plot_figures.m`, README; rà script phụ có tên/đường dẫn cũ |
| Kết quả | Thư mục phiên bản mới, số liệu tổng hợp dùng chung, hình xuất lại; không sửa/xóa dữ liệu lịch sử để làm chúng giống kết quả mới |
| Báo cáo | Bản sao chỉnh sửa từ DOCX người dùng đã chọn và PDF mới tương ứng |

Blast radius chính là tên family trong UI/metadata/export, cache kết quả, biểu đồ và các phát biểu Chương 1–5. Không dự kiến đổi định nghĩa bài toán, xóa `src/`, thay dữ liệu gốc hoặc thêm dependency thuật toán.

### Cách xác nhận sau sửa

- Chạy suite hiện có và hồi quy MASS; đối chiếu oracle với cả bốn đại diện trên m lẻ/chẵn, cửa sổ hằng và biên vùng loại trừ.
- Chạy lại MASS/Stator đúng cấu hình đã lỗi; kiểm tra khoảng cách trực tiếp và đối chiếu thuật toán khác.
- Kiểm tra UI chọn/chạy/xuất đủ bốn family; không còn SCRIMP/SCRIMP++ trong kế hoạch đang dùng.
- Soát một nguồn số liệu chuẩn giữa JSON/CSV, bảng và hình; không dùng kết quả cache sai cấu hình/phiên bản.
- Kiểm tra toàn văn và PDF bản sửa: mục lục, đánh số, tham chiếu, hình/bảng, ghi nguồn, các tên thuật toán và câu kết luận đồng bộ.

Quyết định còn cần người dùng: duyệt gói sửa trên; danh sách dataset cuối sẽ được chọn sau như đã nói. Chưa cần chọn thêm variant, chuyển công cụ, khởi tạo Git hay thêm thuật toán khác.

## 11. Các ý nên nắm để trả lời giáo viên

1. **Bài toán chính:** hai cửa sổ cùng m gần nhau nhất sau Z-normalization, có vùng loại trừ; không phải motif nhiều lần xuất hiện hay độ dài biến thiên.
2. **Vì sao MOMP:** chỉ cần Top-1 nên có thể dùng cận dưới để loại vùng không thể cải thiện bsf, giảm phần dữ liệu đưa vào bước exact.
3. **Tại sao vẫn exact:** bsf lấy từ một cặp hợp lệ là cận trên; chỉ prune khi cận dưới chứng tỏ vùng đó không chứa cặp tốt hơn. Bản tích hợp có thêm kiểm thử oracle để kiểm tra các xử lý chỉ số và biên.
4. **MASS khác STAMP:** MASS là một distance profile cho một query; STAMP gọi các profile theo lịch ngẫu nhiên và duy trì MP. Baseline MASS của dự án có vòng ngoài vét cạn, phải nói rõ khi đo thời gian.
5. **STOMP khác STAMP:** cập nhật tích vô hướng giữa các truy vấn liên tiếp giúp bỏ hệ số log n trong phần tính profile lặp; bản MATLAB đang dùng được dẫn xuất từ mSTAMP 1D.
6. **Khi MOMP không nhanh:** nhiễu mạnh/tín hiệu gần tuần hoàn hoặc m khiến cận dưới lỏng; KTIP và các vòng thô trở thành overhead. Có dữ liệu đo được MOMP chậm hơn MPX, và điều đó cần báo cáo trung thực.
7. **Đóng góp của nhóm:** nghiên cứu, tích hợp có ghi rõ điều chỉnh, chương trình MATLAB và kiểm chứng/đánh giá; không nhận thuật toán MOMP hay các kết quả SCAMP của bài báo là công trình tự đề xuất/tự đo.

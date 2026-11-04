**MOMP Lab — mô tả UI và bản bàn giao cho Claude Code**

Ngày đối chiếu: **04/11/2026**. Thư mục dự án: **D:/Learning/KLCN/Code**.

Tài liệu này mô tả trạng thái hiện có sau khi thêm nhãn **Chạy tuần tự** và nút **?**. Nội dung được đối chiếu với mã UI, loader, worker, catalog, kiểm thử và các bản ghi xác minh. Lần lập tài liệu này không sửa giao diện, mã thuật toán, dữ liệu hoặc báo cáo; chỉ kiểm tra lại số lượng catalog bằng MATLAB và tạo tài liệu bàn giao. Các kết quả test được dẫn lại có ghi rõ đợt chạy, không coi là vừa chạy lại toàn bộ.

**1. Bối cảnh và mục tiêu sản phẩm**

Đây là ứng dụng MATLAB phục vụ tiểu luận chuyên ngành: trên **một chuỗi thời gian đã chọn** và độ dài **m cho trước**, tìm **cặp subsequence giống nhau nhất** theo khoảng cách Euclidean sau z-normalization từng subsequence. Trọng tâm nghiên cứu và trình bày là **MOMP**; STAMP/MASS và STOMP phục vụ đối chiếu.

Đây là bài toán self-join, một kênh tín hiệu trong mỗi lượt. UI hiện không giải AB-join, không tự chọn độ dài motif và không tìm đồng thời motif đa biến. Dataset có nhiều kênh vẫn chọn một cột trước khi chạy.

Các quyết định phạm vi đã có của người dùng:

- Giữ MOMP v2, v3, v4, v5, v6, v9; v9_score là lựa chọn bổ sung hiện có. Mặc định MOMP là v9.
- MASS nằm trong nhóm STAMP trên UI; giữ MASS V2/V3/V4 exhaustive và STAMP self-join.
- STOMP hiện có một bản tích hợp mSTAMP 1D, có ghi rõ nguồn và giới hạn.
- SCRIMP/SCRIMP++ đang đóng băng ngoài danh sách chạy. Không bật lại trong quá trình nâng cấp UI.
- Các bản đã bỏ gồm MASS weighted, MASS absolute, hai AB-join STAMP thường/Parfor, interactiveMatrixProfile, MOMP v4_AB/v5_AB/v9_global. Self-join Parfor còn làm nguồn tham khảo, chưa được chạy trên UI.
- Chưa có quyết định tinh gọn dataset. Không tự xóa dataset để làm giao diện gọn hơn.
- Bản báo cáo chính nằm trong **D:/Learning/KLCN/Code/thesis_output**. Nâng cấp UI không tự bao gồm sửa Word/PDF hoặc ghi đè hình đã dùng trong báo cáo.
- Người dùng yêu cầu đọc, báo cáo phát hiện và đề xuất trước khi thay đổi có ý nghĩa. Việc bàn giao cho Claude Code chưa phải phê duyệt một thiết kế mới.

**2. Công nghệ, khởi chạy và môi trường**

UI là ứng dụng **MATLAB native** viết bằng class `handle`, dùng `uifigure`, `uigridlayout`, `uiaxes`, các control MATLAB và `timer`. Giao diện được tạo bằng mã `.m`; không có frontend web/React trong đường chạy hiện tại.

Khởi chạy:

```matlab
cd('D:/Learning/KLCN/Code');
app = run_motif_demo;
```

Fixture kiểm tra có thể mở ẩn bằng `app = run_motif_demo(Visible="off");`. Đóng đúng vòng đời bằng `app.close()`.

Môi trường đã được dự án kiểm chứng là MATLAB **R2025a**, Windows, Signal Processing Toolbox. MASS V4 dùng `dct`. Runner hiện phụ thuộc Windows/.NET để mở MATLAB con và quản lý process tree; không nên mặc định coi việc chạy trên macOS/Linux đã được hỗ trợ. Mở ứng dụng không cần Python, browser hoặc MCP.

**3. Bố cục màn hình chính**

Tên cửa sổ: **MOMP Lab · Motif discovery**. Kích thước khởi tạo **1460 × 900**, nền trắng. Main grid có bảy hàng, với các hàng điều khiển phía trên, hai vùng biểu đồ co giãn và dòng trạng thái cuối. Hai kích thước đã có kiểm tra hình ảnh là **1460 × 900** và **1180 × 780**; chưa có xác nhận cho mọi mức DPI hoặc kích thước nhỏ hơn.

| Vùng, từ trên xuống | Nội dung hiện có | Vai trò |
| --- | --- | --- |
| Đầu trang | MOMP Lab, FIXED-LENGTH MOTIF, Nguồn & tác giả, Xuất CSV | Nhận diện, nguồn và xuất kết quả |
| Hàng cấu hình chạy | Dataset, Độ dài m, Chế độ, Thuật toán, Bản mã + ?, Chạy, Dừng | Xác định lượt chạy |
| Hàng chọn dữ liệu | Biến, Cột, Từ, n, Seed, Lặp, Nạp, thông tin đoạn | Chọn chính xác tín hiệu và đoạn đầu vào |
| Kế hoạch batch | Các nhóm/bản được chọn; Chạy tuần tự + ? | Chỉ hiện trong hai chế độ batch |
| Chuỗi thời gian | Streaming, Nhịp, Cửa sổ, tên kết quả, trạng thái xem, Tới A/B, đồ thị, thanh trượt | Xem tín hiệu và vị trí motif |
| So sánh motif | Chồng A/B, Z-normalize và thẻ kết quả | So sánh kết quả từng job |
| Cuối cửa sổ | Dòng trạng thái chung | Khởi động, tiến trình, hoàn tất, dừng, lỗi hoặc xuất |

Phong cách hiện tại: chữ đậm tối, thông tin phụ màu xám, nền trắng, biểu đồ chiếm phần lớn không gian. Trục biểu đồ dùng Segoe UI, lưới ngang nhạt; thanh Chạy có nền tối. A là đường đỏ liền, B là đỏ đậm nét đứt. Khi streaming đang phát, tín hiệu có màu xanh và đầu nét có điểm đánh dấu.

UI không có hai ô phóng to A/B riêng hoặc biểu đồ runtime ở màn hình chính. Những đồ thị chi tiết nằm trong popup; runtime nằm trên từng thẻ.

**4. Các điều khiển đầu vào và giá trị mặc định**

| Control | Mặc định lúc mở mới | Ràng buộc / ý nghĩa |
| --- | --- | --- |
| Dataset | Synthetic · motif demo | Danh sách lấy từ manifest; chưa có nút nhập file tùy ý ngoài catalog |
| Độ dài m | 128 | Số nguyên; UI cho nhập từ 4, runner yêu cầu m ≤ floor(n/2) |
| Chế độ | Chạy đơn | Giá trị nội bộ: single, families, versions |
| Thuật toán | MOMP | MOMP / STAMP / STOMP |
| Bản mã | v9 · tích hợp | Lọc theo nhóm và trạng thái enabled |
| Biến | T đối với Synthetic | MAT cho chọn mảng số phù hợp; text/Synthetic khóa điều khiển này |
| Cột | 1, hoặc mặc định theo dataset khi đổi bộ | Một kênh tín hiệu; vector chỉ có cột 1 |
| Từ | 1, hoặc suggestedFirst theo dataset | Chỉ số bắt đầu 1-based trong file |
| n (0 = tất cả) | 4096 | Số mẫu muốn nạp; 0 nghĩa là từ Từ tới cuối file |
| Seed | 21 | Số nguyên từ 0 đến 2^32−1; dùng cho phần ngẫu nhiên của thuật toán |
| Lặp | 1 | Số nguyên từ 1 đến 20; chạy đủ cho một job rồi mới chuyển job |
| Streaming | Tắt | Chỉ được bật trong Chạy đơn |
| Nhịp (s) | 0.5, khóa khi streaming tắt | Tối thiểu 0.01 s; thời gian phát demo mỗi mẫu |
| Cửa sổ | 1024 sau khi nạp Synthetic mặc định | Số mẫu nhìn thấy, không phải số mẫu dùng để tìm motif |
| Chồng A/B | Bật | Vẽ hai đoạn cùng trục; tắt thì tách hai trục |
| Z-normalize | Bật | Chỉ đổi dữ liệu hiển thị trên thẻ, không đổi phép tìm motif |

Sau khi nạp dữ liệu offline, cửa sổ hiển thị được tính theo n và m, giới hạn bởi số mẫu hiện có. Bật Streaming đặt cửa sổ mặc định 64 mẫu và nhớ kích thước xem offline để khôi phục khi tắt.

Nút **Nạp** đọc dữ liệu và vẽ xem trước, chưa chạy thuật toán. Nếu dữ liệu đã bị đánh dấu thay đổi, nút **Chạy** tự nạp trước khi tính. Thông tin cạnh Nạp hiển thị `first:last / originalN mẫu`, có tên kênh khi metadata cung cấp. Tooltip Dataset có credit/nguồn; tooltip Cột có tên và đơn vị kênh; tooltip m có thể có gợi ý nhưng không tự đổi m thành một nhãn motif có sẵn.

**5. Catalog thuật toán đang chạy được**

Có **3 nhóm trên UI, 12 lựa chọn thực thi**, không phải 12 thuật toán độc lập.

| Nhóm | Tên trên UI | ID nội bộ | Mặc định nhóm |
| --- | --- | --- | --- |
| MOMP | v2 · tích hợp | momp_v2 | |
| MOMP | v3 · tích hợp | momp_v3 | |
| MOMP | v4 · tích hợp | momp_v4 | |
| MOMP | v5 · tích hợp | momp_v5 | |
| MOMP | v6 · tích hợp | momp_v6 | |
| MOMP | v9 · tích hợp | momp_v9 | Có |
| MOMP | v9_score · tích hợp | momp_score | |
| STAMP | Self-join · tích hợp | stamp | Có |
| STAMP | MASS V2 · exhaustive | mass_v2 | |
| STAMP | MASS V3 · exhaustive | mass_v3 | |
| STAMP | MASS V4 · exhaustive | mass_v4 | |
| STOMP | mSTAMP 1D · tích hợp | stomp | Có |

Các số v2/v3/v4 của MASS không phải release STAMP V2/V3/V4. MASS primitive giải một query distance profile; lớp bao exhaustive của dự án mới duyệt các query để tìm cặp motif toàn cục. STOMP hiện dùng nguồn mSTAMP một chiều, không nên đổi nhãn thành một release STOMP MATLAB riêng không có căn cứ. Các bản tích hợp hiện ghi adapter/integration version **2.2.0**.

**6. Ba chế độ chạy và kế hoạch batch**

| Chế độ | Cách chọn | Control chính | Streaming |
| --- | --- | --- | --- |
| Chạy đơn | Một nhóm, một bản mã | Thuật toán và Bản mã mở | Được bật |
| Batch thuật toán | Checkbox MOMP/STAMP/STOMP, mỗi nhóm một dropdown bản mã | Hai dropdown nhóm/bản trên hàng chính bị khóa; chọn trong kế hoạch batch | Tự tắt và khóa |
| Batch phiên bản | Chọn nhóm; checkbox từng bản trong nhóm | Thuật toán mở, Bản mã chính khóa | Tự tắt và khóa |

Batch thuật toán mặc định chọn cả ba nhóm, dùng v9 / self-join / mSTAMP 1D. Batch phiên bản mặc định chọn tất cả các bản enabled của nhóm: MOMP 7, STAMP 4, STOMP 1. Khi dựng lại kế hoạch qua đổi mode/family, các lựa chọn được tạo lại theo mặc định; chưa có lưu cấu hình lựa chọn dài hạn.

Batch phiên bản có tối đa bốn cột, xuống hàng theo thứ tự catalog. MOMP bảy lựa chọn nằm trên hai hàng; STAMP/STOMP một hàng. Hàng batch cao tối thiểu **56 px**, MOMP bảy lựa chọn **72 px**. Không được chọn rỗng. Batch thuật toán bảo đảm tối đa một bản mỗi nhóm; so nhiều bản cùng nhóm phải dùng Batch phiên bản.

**Cách thực thi đã xác nhận:** một MATLAB con chạy các job **tuần tự**, theo thứ tự hiển thị từ trái sang phải rồi từ trên xuống dưới. Mỗi job chạy hết số Lặp trước khi chuyển job kế tiếp. Không có tùy chọn scheduler song song hiện tại. Một MATLAB con giúp UI tiếp tục phản hồi, không có nghĩa các thuật toán chạy đồng thời. Runner chưa ép `-singleCompThread`.

Nhãn **Chạy tuần tự** có tooltip và nút **?**, dùng cùng nội dung giải thích thứ tự, số lần lặp, runtime/trung vị, chi phí startup/nạp/vẽ và khác biệt với CPU thread. Chạy đồng thời có thể làm phép so sánh runtime khó kiểm soát; bản thân song song không mặc nhiên tạo cặp motif sai.

**7. Dữ liệu đang hiện trên UI**

Đếm lại bằng chính `motifdemo.datasets` trong MATLAB: **136 lựa chọn**, gồm **Synthetic + 135 file**. Đây là số mục/record trong dropdown, không phải 136 bộ dữ liệu nghiên cứu độc lập. Trong 135 file có **71 MAT đã chuẩn bị để đọc đoạn bằng matfile**; 71 là tập con, không cộng thêm vào 135.

| Nhóm nhãn/nguồn trong danh sách | Số mục file |
| --- | ---: |
| MIT-BIH Arrhythmia | 48 |
| MIT-BIH Long-Term ECG | 7 |
| MOMP benchmark | 46 |
| PAMAP2 | 14 |
| UCR | 14 |
| Electricity Load Diagrams 2011-2014 | 1 |
| Household Electric Power | 1 |
| EOG | 1 |
| Insect EPG | 1 |
| NYC Taxi | 1 |
| Penguin | 1 |
| Tổng file | 135 |

Synthetic đứng đầu; record MIT-BIH 100 có ưu tiên cao trong dữ liệu public. Sau priority, mục cùng ưu tiên được xếp theo tên. Dropdown hiện là danh sách chung; chưa có bộ lọc nhóm, tìm kiếm riêng hoặc danh sách yêu thích do dự án triển khai.

Dataset được dựng từ `SOURCES.json`, chỉ lấy đường dẫn dataset MAT/TXT/CSV chưa bị ui_enabled=false. Các MAT chuẩn bị có allowed/default variables để timestamp hoặc nhãn không thành tín hiệu mặc định. Một file chuẩn bị được đọc đúng cột và đoạn; MAT cũ/text có thể phải nạp mảng/file trước rồi mới cắt đoạn.

Không tự resample, impute, nội suy, bỏ NaN hoặc ghép record. Nếu n vượt phần còn lại, loader lấy tới cuối file và metadata ghi số mẫu thực. n=0 vẫn lấy đầy đủ phần còn lại, không bí mật giới hạn còn 4096. Synthetic sinh bằng seed cố định 21 riêng; đổi ô Seed thuật toán không sinh một Synthetic khác.

**8. Quy tắc tính phải giữ đồng bộ giữa UI và worker**

- Một vector số thực, hữu hạn; NaN/Inf làm runner từ chối. UI có thể nạp để cảnh báo trước khi chạy.
- m là số nguyên từ 4 tới floor(n/2), với n là số mẫu đã chọn cho lượt đó.
- Z-normalization từng cửa sổ dùng population standard deviation, tương đương `std(x,1)`.
- Cửa sổ hằng chính xác bị loại; không được tự thêm ngưỡng biên độ để loại cửa sổ gần hằng.
- Hai chỉ số bắt đầu phải thỏa `abs(i-j) > floor(m/2)`. Điều này vẫn cho phép một mức chồng lấn; không được mô tả thành cặp bắt buộc hoàn toàn không chồng nhau.
- Cặp được sắp tăng dần. Chỉ số local trong đoạn được chuyển sang chỉ số file bằng `global = local + first - 1`.
- d_z là norm của chênh lệch hai đoạn đã chuẩn hóa. r là `dot(zA,zB)/m`; với cùng chuẩn hóa, `d_z^2 = 2*m*(1-r)`.
- Runner kiểm tra cặp hợp lệ và tính lại d_z từ hai đoạn gốc. Kiểm tra lại khoảng cách của một cặp không tự chứng minh tối ưu toàn cục trên mọi input; oracle trong test đánh giá thêm tính đúng trên những ca đã chạy.
- Có đồng hạng thì thuật toán có thể trả cặp chỉ số khác nhưng cùng khoảng cách tối ưu.

`runAlgorithm` còn tịnh tiến/co giãn toàn chuỗi để ổn định số học trước khi gọi adapter; phép biến đổi này bảo toàn khoảng cách z-normalized từng cửa sổ. Không bỏ bước đó như một thay đổi thẩm mỹ.

**9. Biểu đồ chuỗi thời gian và điều hướng**

Đồ thị offline hiển thị một cửa sổ của tín hiệu, trục X là **chỉ số mẫu theo file**, trục Y là biên độ. A/B được vẽ đỏ trên đúng vùng đang nhìn và có ký hiệu A/B; chỉ phần nằm trong cửa sổ hiện tại được tô. Các đoạn khác của tín hiệu không đổi.

- **Cửa sổ** chỉ đổi số mẫu nhìn thấy. Tăng/giảm nó không đổi n dùng tính motif.
- **Thanh trượt ngang** chỉ mở sau khi phiên tính kết thúc/đã dừng, khi đủ dữ liệu để cuộn. Trong lúc chạy bị khóa.
- **Tới A / Tới B** đưa vùng xem tới motif của kết quả đang được chọn; chỉ mở khi có kết quả completed và đã được phép duyệt.
- Chọn kết quả qua **Chi tiết**/bấm biểu đồ thẻ cũng cập nhật kết quả mà overview đang theo dõi. Khi batch kết thúc, UI đưa overview về job hoàn tất đầu tiên.
- Với nhiều điểm hiển thị, `envelope` lấy min/max theo các khối với ngân sách khoảng 6000 điểm để giữ đỉnh hẹp. Đây là giảm điểm **chỉ để vẽ**, không giảm input tìm motif.
- Toolbar/interactivity mặc định của uiaxes overview bị tắt; điều hướng chủ yếu qua Cửa sổ, slider và Tới A/B.

**10. Thẻ so sánh kết quả**

Mỗi job có một thẻ. Tối đa ba cột; nhiều hơn ba job thì xuống hàng và khu vực thẻ cuộn dọc, mỗi hàng cao 240 px. Bảy bản MOMP tạo ba hàng thẻ.

Một thẻ có tên nhóm/bản mã, nút **?**, nút **Chi tiết** hoặc **Lý do**, khoảng chỉ số A/B theo file, biểu đồ hai đoạn, d_z, r, runtime và trạng thái.

**Chồng A/B** bật: hai đoạn được căn theo vị trí 1:m trên một trục, A liền/B đứt. Tắt: hai biểu đồ A và B cạnh nhau, cùng giới hạn biên độ. **Z-normalize** trên màn hình chính tác động lên cả các thẻ; tắt thì xem giá trị gốc. Đây luôn là tùy chọn trình bày, phép tìm motif vẫn dùng z-normalization.

Các trạng thái cần phân biệt:

| Tình huống | Ý nghĩa hiển thị |
| --- | --- |
| Chờ chạy | Job chưa bắt đầu |
| Đang tính | Đã bắt đầu; chưa có kết quả cuối |
| Tạm thời | Cặp best-so-far từ checkpoint; chưa xác nhận exact |
| Exact / completed | Lượt tính hoàn tất theo hợp đồng adapter |
| Exact · median của N lần | Job đã chạy đủ số lặp; runtime là trung vị |
| Exact trên N mẫu | Kết quả streaming chỉ áp dụng cho prefix N, có nhịp và độ trễ |
| Lượt mới lỗi/hủy · giữ exact trên N mẫu | Kết quả prefix trước vẫn được giữ |
| Chưa hoàn tất / Lỗi | Không có kết quả exact cho job đó; nút Lý do hiện thông tin nếu có |

Không gán exact cho một cặp tạm thời chỉ vì đã hiện trên biểu đồ. Hiện tại chi tiết/checkpoint được xem cho kết quả completed; một cặp partial đang chạy chưa mở popup lịch sử như kết quả cuối.

**11. Popup Chi tiết và lịch sử đo**

Popup mặc định **1280 × 810**, tên `Nhóm · Motif & các bước`. Gắn với snapshot dữ liệu và kết quả đã tính, không lấy lại input từ các ô đang hiện.

Nội dung:

1. Nhóm/bản, d_z, r, runtime; tooltip tên có tác giả/URL và tooltip runtime có các thời gian khi lặp.
2. Dòng mô tả m, khoảng A/B theo file và trạng thái cặp tại mốc.
3. Ba đồ thị: A gốc, B gốc cùng thang đo; overlay căn 1:m có tùy chọn z-normalize riêng, mặc định bật.
4. Danh sách các bước thuật toán và vùng giải thích bằng tiếng Việt. Có sáu bước cho các đường thực thi hiện tại, nội dung tùy nhóm/bản.
5. Đồ thị lịch sử checkpoint: elapsed theo trục X, khoảng cách tốt nhất theo trục Y; slider chọn mốc cập nhật cặp và đồ thị.
6. Chú thích phân biệt mô tả khái niệm với checkpoint thực. Không giả lập từng phép tính hoặc dựng ma trận khoảng cách không được đo.

Checkpoint được tiết lưu khoảng 0.25 s khi cùng phase chưa xong, có thể phát sớm hơn khi đổi phase/hoàn tất. Trace được nén khi vượt 400 mốc bằng giữ xen kẽ để giới hạn bộ nhớ. Slider đang duyệt trace đã lấy mẫu/nén, không phải toàn bộ từng thao tác nội bộ.

Nếu Lặp > 1, runtime phía trên là median; trace và kết quả lưu từ **lần cuối**, có `traceRepeat` và `traceRuntime`. Không diễn giải đường hội tụ này là trace của median. Với streaming, popup giữ prefix của nhịp đã chọn; bấm Chi tiết lại khi có kết quả nhịp mới sẽ thay popup cùng ID bằng snapshot mới.

**12. Hệ thống trợ giúp và nguồn**

Nút **?** của thuật toán có ở cạnh Bản mã chính, từng mục batch phiên bản, mỗi dropdown nhóm trong batch thuật toán và đầu thẻ kết quả. Giúp đọc trước khi chạy và trong lúc tính. Cùng một ID sử dụng chung nội dung từ `algorithmInfo`; cửa sổ trợ giúp cùng ID được tái sử dụng.

Popup giải thích mặc định **950 × 720**, có bốn tab:

- **Ý tưởng & các bước**.
- **Khác biệt & tham số**.
- **Bản tích hợp & giới hạn**.
- **Tác giả & nguồn**.

Có ba nút mở mã nguồn gốc trong MATLAB, trang nguồn và bài nghiên cứu. Đây là nội dung giải thích tĩnh theo phiên bản; khác popup Chi tiết gắn với một lượt tính. Nút **? Chạy tuần tự** mở hộp thông tin riêng về thực thi batch, không phải một tab thuật toán.

Nút **Nguồn & tác giả** mở cửa sổ mặc định **1120 × 640**, ba tab:

| Tab | Nội dung |
| --- | --- |
| Kết quả đang xem | Nhóm/bản, tác giả, URL, file nguồn, bản tích hợp, nguồn dataset |
| Kho mã MATLAB | 30 dòng từ SOURCE_CATALOG.json; nhóm, bản mã, tác giả, vai trò, trạng thái; chọn dòng để xem credit/commit/URL và mở file |
| Bộ dữ liệu mới | Năm bộ sưu tập nhập mới, tác giả dữ liệu, nơi công bố, DOI |

30 dòng nguồn không đồng nghĩa 30 lựa chọn thực thi. Bốn helper MOMP có bản tích hợp được ghi rõ **hàm hỗ trợ, không chạy độc lập**. Năm dòng bộ sưu tập không đại diện toàn bộ 136 mục dropdown dữ liệu.

**13. Luồng thực thi và đồng bộ UI**

Đường chạy chính là:

`run_motif_demo → MotifDemoApp → selectedJobs/startRun → input.mat + run.json → WorkerProcess → batchWorker hoặc realtimeWorker → runAlgorithm → adapter tích hợp → MAT kết quả + progress.jsonl → poll/consumeEvent → thẻ/overview/popup/CSV`.

Khi bấm Chạy, app chụp dữ liệu, metadata, m và các ID cho lượt chạy; tạo thư mục riêng dưới **D:/Learning/KLCN/Code/results**, lưu input/config rồi khởi chạy MATLAB `-batch`. Trong lúc bận, các điều khiển input, lựa chọn batch, Nạp và Chạy bị khóa. Các tùy chọn vẽ và trợ giúp là phần tương tác riêng.

UI đọc sự kiện `ready`, `stream_start`, `stream_waiting`, `started`, `progress`, `result`, `frame_error`, `finished`, `fatal`. Chỉ dòng JSON kết thúc bằng newline mới được tiêu thụ. Worker phải được quan sát exit trước khi đọc snapshot log để tránh bỏ sót result cuối.

Timer UI dùng fixedRate/BusyMode=drop: offline 0.3 s, streaming 0.05 s. Poll disk/process được hạn chế khoảng 4 Hz. Một event pump xử lý cả dữ liệu đến, đồ thị và event worker. `Updating` và các cờ Pending trì hoãn callback trong giao dịch render; line/legend được tái sử dụng để giảm giật. Không nên bỏ những phần này chỉ vì thấy dài hoặc tưởng timer dư thừa.

**Runtime:** bộ đếm hiện bao quanh lời gọi thực thi thuật toán/adapter. Nó không gồm startup MATLAB, nạp input, dựng/vẽ UI, bước chuẩn bị chung trước timer hoặc kiểm tra lại cặp sau timer. Nó có thể gồm overhead checkpoint/event sink phát bên trong adapter; vì thế không tự coi là số liệu benchmark thuần của bài báo. Các repeat của cùng job dùng cùng Seed. Không có cơ chế ép một CPU thread hoặc nút warm-up chuyên biệt hiện tại.

**14. Streaming: phát dữ liệu có sẵn, tính lại theo prefix**

Streaming hiện là **mô phỏng dữ liệu đến từ dataset đã chọn**, không nối trực tiếp cảm biến/socket và không phải một Matrix Profile được cập nhật incremental qua từng mẫu.

- Mỗi mốc thời gian tương ứng đúng một phần tử dataset. UI/worker dùng cùng quy tắc thời gian. Nếu callback bị chậm, các mẫu tới hạn được nhận theo thứ tự; không bỏ mẫu hoặc đọc suffix tương lai vào input thuật toán của lượt đó.
- Mỗi lượt worker gọi thuật toán trên **toàn bộ prefix đã đến**, rồi lượt kế tiếp tính lại trên prefix mới.
- Chờ ít nhất **2*m mẫu** và có cặp không hằng hợp lệ mới tính motif. m=128, nhịp 0.5 s/mẫu cần khoảng **128 s sau khi bắt đầu phát** chỉ để thu 256 mẫu, chưa kể startup/tính toán.
- Nếu phép tính lâu hơn nhịp, lượt sau lấy prefix mới nhất; không xếp hàng vô hạn từng prefix cũ.
- Cửa sổ đồ thị trượt liên tục trên lưới đứng yên, hiển thị dữ liệu đã nhận. Đầu nét chậm tối đa khoảng một nhịp để nối mượt giữa hai mẫu đã biết; nội suy vị trí nét không sửa input dùng tính motif.
- Nhịp demo không đổi sampling rate gốc. Trục thời gian streaming biểu diễn thời gian phát demo; không được gán nó thành thời gian đo vật lý của ECG/PAMAP2.
- Thẻ phân biệt N đã tính với số mẫu hiện đã nhận; độ trễ hiển thị trong lúc chạy được cập nhật theo tuổi snapshot. CSV lưu latency tính tại lúc lượt đó hoàn tất.
- Nhận hết nguồn thì tính lượt cuối và tự kết thúc. Kết quả completed gần nhất được giữ nếu lượt sau lỗi/hủy.

**15. Trạng thái, xóa kết quả và dừng**

Đổi dataset/biến/cột/Từ/n đánh dấu dữ liệu bẩn, xóa dữ liệu đã nạp và kết quả; Nạp hoặc Chạy đọc lựa chọn mới. Đổi nhóm/bản/m/mode/lựa chọn batch hoặc bật/tắt Streaming xóa kết quả cũ, đóng popup chi tiết, khóa CSV, đặt overview/trạng thái về chưa chạy. Khi Running=true, guard không xóa kết quả giữa lúc tính.

Ô **Seed** và **Lặp** hiện không có ValueChangedFcn gọi clearResults; các thao tác đổi cách vẽ/Cửa sổ cũng không xóa kết quả. Seed của kết quả đã lưu vẫn gắn với lượt chạy. Việc có cần đánh dấu kết quả thuộc cấu hình cũ khi sửa Seed/Lặp là một quyết định UX cần xem xét, chưa kết luận đây là lỗi đã tái hiện.

Nút dừng có hai mức:

1. **Dừng tính / Dừng stream** ghi file cancel; worker hủy tại checkpoint. Streaming ngừng nhận thêm mẫu, giữ kết quả prefix hoàn tất gần nhất nếu có.
2. Bấm tiếp khi nút đã thành **Buộc dừng** sẽ kết thúc process tree của **đúng MATLAB con thuộc phiên đó**. Không được kết thúc các phiên MATLAB khác.

Job bị hủy/chưa xong không trở thành exact. Khi đóng ứng dụng, app dừng stream, đóng popup chi tiết/trợ giúp được quản lý, hủy worker của mình và dọn timer. Cửa sổ nguồn được mở qua hàm riêng; kiểm tra vòng đời các cửa sổ phụ là một phần audit nên có nếu thay đổi cách quản lý popup.

**16. Lưu kết quả và CSV**

Mỗi lượt có thư mục dưới **D:/Learning/KLCN/Code/results** chứa input.mat, run.json, matlab.log, progress.jsonl, job_001.mat...; streaming còn có frame_* cho từng prefix hoàn tất hoặc lỗi. Các MAT chứa thêm metadata input, source SHA-256, integration manifest, thời gian từng repeat và trace.

**Xuất CSV** chỉ bật sau khi phiên kết thúc và có ít nhất một job completed. Bảng vẫn có thể có dòng job chưa hoàn tất, nhưng chỉ job completed có index/distance/runtime; dòng khác dùng NaN ở các cột đó.

Cột offline hiện tại: `Algorithm, Version, Status, Index1, Index2, Distance, RuntimeSeconds, m, Dataset, SegmentStart`.

Streaming bổ sung `ReceivedSamples, StreamTick, LatencySeconds, PlaybackIntervalSeconds` trên các kết quả tương ứng. Correlation, Seed, Column, Variable hoặc toàn bộ trace không có trong CSV hiện tại; nhiều thông tin này có trong result MAT. Nếu muốn mở rộng CSV, phải kiểm tra consumer/test và trình bày như thay đổi hợp đồng xuất, không âm thầm thay format.

**17. Bản đồ file để Claude Code đọc**

Các liên kết dưới dùng đường dẫn tuyệt đối của máy hiện tại. Không chuyển sửa vào src khi mục tiêu chỉ là giao diện.

| Thành phần | File |
| --- | --- |
| Entry point | [run_motif_demo.m](D:/Learning/KLCN/Code/run_motif_demo.m:1) |
| State, callback, lifecycle, cards, navigation, export | [MotifDemoApp.m](D:/Learning/KLCN/Code/ui/MotifDemoApp.m:1) |
| Dựng layout/control màn hình chính | [buildMainUI.m](D:/Learning/KLCN/Code/ui/+motifdemo/buildMainUI.m:1) |
| Nhóm/bản enabled và mặc định | [catalog.m](D:/Learning/KLCN/Code/ui/+motifdemo/catalog.m:1) |
| Catalog dữ liệu và metadata | [datasets.m](D:/Learning/KLCN/Code/ui/+motifdemo/datasets.m:1) |
| Nạp đúng kênh/đoạn | [loadDataset.m](D:/Learning/KLCN/Code/ui/+motifdemo/loadDataset.m:1) |
| Hợp đồng input | [validateInput.m](D:/Learning/KLCN/Code/ui/+motifdemo/validateInput.m:1) |
| Dispatch adapter, runtime, kiểm tra cặp | [runAlgorithm.m](D:/Learning/KLCN/Code/ui/+motifdemo/runAlgorithm.m:1) |
| Worker tuần tự và repeats | [batchWorker.m](D:/Learning/KLCN/Code/ui/+motifdemo/batchWorker.m:1) |
| Worker prefix streaming | [realtimeWorker.m](D:/Learning/KLCN/Code/ui/+motifdemo/realtimeWorker.m:1) |
| Khởi chạy/hủy MATLAB con | [WorkerProcess.m](D:/Learning/KLCN/Code/ui/+motifdemo/WorkerProcess.m:1) |
| Checkpoint/trace thực | [checkpoint.m](D:/Learning/KLCN/Code/ui/+motifdemo/checkpoint.m:1) |
| Nội dung giải thích từng phiên bản | [algorithmInfo.m](D:/Learning/KLCN/Code/ui/+motifdemo/algorithmInfo.m:1) |
| Cửa sổ trợ giúp bốn tab | [algorithmHelp.m](D:/Learning/KLCN/Code/ui/+motifdemo/algorithmHelp.m:1) |
| Các bước gắn với kết quả | [algorithmSteps.m](D:/Learning/KLCN/Code/ui/+motifdemo/algorithmSteps.m:1) |
| Popup A/B và lịch sử | [MotifDetailApp.m](D:/Learning/KLCN/Code/ui/+motifdemo/MotifDetailApp.m:1) |
| Cửa sổ nguồn | [sourceBrowser.m](D:/Learning/KLCN/Code/ui/+motifdemo/sourceBrowser.m:1) |
| Hướng dẫn hiện tại | [ui/README.md](D:/Learning/KLCN/Code/ui/README.md) |
| Nguồn/provenance | [SOURCES.json](D:/Learning/KLCN/Code/SOURCES.json), [SOURCE_CATALOG.json](D:/Learning/KLCN/Code/SOURCE_CATALOG.json) |
| Adapter và hash | [manifest.json](D:/Learning/KLCN/Code/ui/integrations/manifest.json) |
| Bộ kiểm tra chính | [run_checks.m](D:/Learning/KLCN/Code/ui/tests/run_checks.m) |

Các điểm vào quan trọng trong MotifDemoApp: `onDataset` dòng 138, `onMode` 223, `clearResults` 297, `startRun` 331, `stopRun` 403, `poll` 425, `consumeEvent` 467, `createCards` 575, `renderCard` 637, `inspectResult` 715, `drawOverview` 754, `exportResults` 991, `close` 1025. Số dòng đúng tại thời điểm tài liệu này được lập, có thể đổi sau chỉnh sửa.

**18. Bằng chứng kiểm tra đã có và giới hạn**

Đợt **ui_sync_fixes ngày 04/11/2026** có **41/41 tests đạt** trên bảy suite, cùng smoke worker, streaming, dừng/buộc dừng. Đợt thêm **Chạy tuần tự** sau đó chạy lại **12/12 tests liên quan** ở testAlgorithmHelp/testUIState, kiểm tra bốn bố cục batch, Code Analyzer và hộp thoại thật. Không cộng hai số thành 53 test độc lập; 12 là các ca có trong nhóm suite được chạy lại. Lần lập mô tả này không chạy lại các test đó.

- [Bản ghi 41 tests và worker/stream/stop](D:/Learning/KLCN/Code/review_output/2026-11-04/ui_sync_fixes/COMPLETION.md).
- [Bản ghi 12 tests và nhãn tuần tự](D:/Learning/KLCN/Code/review_output/2026-11-04/batch_execution_ui/COMPLETION.md).
- [Ảnh batch thuật toán ở 1180 × 780](D:/Learning/KLCN/Code/review_output/2026-11-04/batch_execution_ui/families-1180.png).
- [Ảnh batch MOMP bảy lựa chọn](D:/Learning/KLCN/Code/review_output/2026-11-04/batch_execution_ui/momp-versions-1180.png).
- [Ảnh batch STOMP một lựa chọn](D:/Learning/KLCN/Code/review_output/2026-11-04/batch_execution_ui/stomp-versions-1180.png).

Lệnh regression hiện hành:

```matlab
cd('D:/Learning/KLCN/Code');
run('D:/Learning/KLCN/Code/ui/tests/run_checks.m');
```

Smoke bổ sung có smoke_ui, smoke_async, smoke_imports, smoke_force_stop, smoke_realtime, smoke_smoothing trong **D:/Learning/KLCN/Code/ui/tests**. Một số smoke ghi ảnh vào docs/images; không chạy mù và ghi đè ảnh báo cáo. Riêng smoke_imports nhận output folder tùy chọn. run_checks lưu last_results.mat; nếu cần giữ bằng chứng cũ thì chạy suite trực tiếp và lưu report vào review_output mới như các đợt đã làm.

Chưa có chứng nhận mọi tổ hợp dataset/m/seed, mọi DPI hoặc xếp hạng hiệu năng. Startup MATLAB có thể chậm; bản ghi kiểm tra trước từng có lần quá 90 giây. Đồ thị exportapp có thể không chụp uialert; ảnh `execution-help.png` của đợt trước chỉ là nền UI, không phải ảnh hộp thoại. Tính đúng popup thông tin đã được kiểm tra trên cửa sổ thật.

**19. Đề xuất phạm vi audit/nâng cấp — chưa phải thay đổi được duyệt**

Các mục sau là hướng đánh giá, không phải danh sách bug đã được chứng minh:

| Ưu tiên xem xét | Vấn đề cần đánh giá | Điều kiện giữ đúng |
| --- | --- | --- |
| Cao | Phân cấp cấu hình đầu vào, kế hoạch chạy và kết quả để dễ báo cáo giáo viên | Không đổi ý nghĩa m, n, Từ, Cột và Cửa sổ |
| Cao | Tìm/filter/nhóm dataset, thông tin đơn vị/kênh và vài dataset ưu tiên | Giữ dữ liệu; không tự quyết định loại record |
| Cao | Trạng thái đang chọn, đang nạp, đang khởi động, đang tính, tạm thời, exact, hủy/lỗi | Không trộn kết quả thuộc cấu hình/prefix khác |
| Cao | Đọc thẻ kết quả khi chạy 7 bản MOMP, chữ và trục trên màn hình nhỏ | Giữ đủ A/B, d_z, r, runtime, bản mã và nút ? |
| Vừa | Diễn đạt Streaming, thời gian phát, exact theo prefix và thời gian chờ 2*m | Không hứa thuật toán online/sensor hay thời gian ECG thực |
| Vừa | Tooltip/nhãn tiếng Việt, điều hướng bàn phím, tab order, độ tương phản và dấu hiệu ngoài màu | Giữ phân biệt nét A/B và mọi đường trợ giúp |
| Vừa | Seed/Lặp được sửa sau khi có kết quả; lưu lựa chọn batch qua đổi mode | Báo cáo hành vi và đề xuất UX trước khi đổi quy tắc reset |
| Vừa | Metadata hiển thị và CSV phục vụ khả năng tái lập | Mọi mở rộng schema phải đồng bộ test/consumer |
| Vừa | Popup chi tiết/trợ giúp/nguồn và cleanup khi đóng/đổi input | Không để timer/process của lượt cũ chạy ngoài quản lý |
| Có kiểm soát | Tách trách nhiệm trong MotifDemoApp nếu layout thay nhiều | Không kéo theo viết lại worker hoặc công thức khi chưa cần |

Không yêu cầu chuyển sang web framework, tạo lại thuật toán, bổ sung scheduler song song hoặc ép số thread trong phạm vi nâng cấp trình bày hiện tại. Những thay đổi đó cần lý do, thiết kế và phê duyệt riêng.

**20. Checklist nghiệm thu cho một bản nâng cấp UI**

1. Mở bằng run_motif_demo, mặc định Synthetic/n4096/m128/MOMP v9 đúng.
2. Chạy đơn, batch nhóm và batch phiên bản chọn đúng ID; MOMP 7, STAMP 4, STOMP 1; danh mục nguồn tham khảo không lọt vào lựa chọn chạy.
3. Các nút ? mở đúng thông tin của bản đang chọn/thẻ; nhãn tuần tự không bị cắt trong batch một hàng.
4. Chọn MAT/biến/cột/Từ/n đúng, input và chỉ số file không đổi sau nâng cấp.
5. Input sai, quá ngắn, hằng, NaN/Inf báo rõ; không âm thầm thay dữ liệu.
6. Đổi cấu hình xóa/đánh dấu kết quả theo quy tắc đã thống nhất; không còn thông báo hoàn tất/xuất cũ gây hiểu nhầm.
7. Trong lúc chạy, control cần khóa bị khóa; UI tiếp tục phản hồi, không tạo event pump/timer cạnh tranh.
8. Batch thực thi tuần tự, đủ repeat một job trước job sau; runtime và trace được mô tả đúng.
9. Thẻ gốc/chuẩn hóa, chồng/tách A/B đúng mẫu và cùng thang đo khi cần.
10. Slider/Tới A/B, overview file index và màu vùng motif đúng cả khi Từ > 1.
11. Popup chi tiết đúng snapshot, m, prefix, global index và checkpoint thực.
12. Streaming chỉ chạy một bản, không lộ mẫu tương lai, không bỏ dữ liệu đến hạn, không xếp hàng prefix cũ.
13. Prefix chưa đủ điều kiện không bịa motif; completed áp dụng đúng N mẫu, lỗi/hủy mới giữ kết quả exact trước đó.
14. Dừng mềm, buộc dừng và đóng app dọn timer/process thuộc app; job chưa xong không exact.
15. CSV đúng schema, đúng chỉ số file/prefix, chỉ có số liệu hoàn tất ở dòng completed.
16. Kiểm tra bố cục đã render ổn định ở 1460×900, 1180×780 và các DPI/kích thước đích được thống nhất thêm.
17. Chạy test phù hợp thay đổi, kiểm tra cửa sổ thật cho điều không có trong ảnh export; không chỉ dựa vào ảnh chụp lúc layout đang chuyển.
18. Không ghi đè dataset, src, báo cáo Word/PDF, ảnh lịch sử hoặc manifest ngoài phạm vi đã duyệt. Thư mục hiện không có Git; không tự khởi tạo Git. Tiếp tục backup thủ công đã được chấp nhận nếu chưa có quyết định khác.

**21. Lời nhờ có thể chuyển nguyên văn cho Claude Code**

> Hãy đọc tài liệu này cùng mã UI thực tế trong D:/Learning/KLCN/Code, rồi audit và đề xuất nâng cấp MOMP Lab để tôi dùng khi báo cáo tiểu luận chuyên ngành. Trọng tâm là MOMP, bài toán tìm cặp motif giống nhau nhất trong một chuỗi với m cho trước. Giữ ba nhóm MOMP, STAMP/MASS, STOMP và các lựa chọn hiện có; SCRIMP/SCRIMP++ đóng băng. Chưa tự tinh gọn dataset.
>
> Trước hết, kiểm tra bố cục, cách chọn dữ liệu/thuật toán, trạng thái, nút trợ giúp, thẻ kết quả, biểu đồ, popup, streaming, dừng và xuất CSV. Phân biệt bug tái hiện được với đề xuất UX. Với mỗi bug, chỉ ra bước tái hiện, hành vi mong đợi/thực tế, file liên quan và nguyên nhân đã xác minh hoặc điều còn chưa biết. Với mỗi đề xuất, giải thích lợi ích khi thuyết trình và ảnh hưởng đến luồng hiện tại.
>
> Hãy trình bày một phương án cụ thể, phạm vi file và cách kiểm chứng để tôi duyệt trước khi sửa có ý nghĩa. Sau khi được duyệt, triển khai đầy đủ phần đó, giữ hợp đồng tính toán, snapshot/prefix, provenance, runtime và cleanup. Không tự sửa thuật toán, dữ liệu, nguồn gốc tác giả hoặc báo cáo trong thesis_output; không ghi đè ảnh lịch sử. Không viết lại toàn bộ ứng dụng hoặc đổi framework chỉ để làm đẹp. Tài liệu là mô tả trạng thái tại 04/11/2026, cần đối chiếu lại mã nếu có thay đổi sau thời điểm này.

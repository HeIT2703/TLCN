# MOMP v2–v6 và v9 trong ứng dụng

UI có sáu bản chính v2, v3, v4, v5, v6, v9 và giữ v9_score làm lựa chọn bổ
sung. v9 tiếp tục là mặc định theo README tác giả. Tác giả bài MOMP là
Maryam Shahcheraghi, Chin-Chia Michael Yeh, Yan Zheng, Junpeng Wang,
Zhongfang Zhuang, Liang Wang, Mahashweta Das và Eamonn Keogh.
Nguồn v2-v6: `src/MOMP/github_699300b/`, commit
`699300b25b6a13ce543c0fd88106f9c02a2ddc3a` của
[kho tác giả](https://github.com/maryam-shchgh/momp).
Bài báo: [Matrix Profile XXXI: Motif Discovery Made Faster](https://doi.org/10.1109/ICKG63256.2024.00049), ICKG 2024.

## Các nhánh thực thi

Mỗi bản có adapter `momp_vN_ui.m`; `momp_historical_ui.m` dùng chung hợp
đồng dữ liệu và các biện pháp bảo toàn chỉ số, với các nhánh theo nguồn:

| Bản | Downsampling nguồn yêu cầu | BSF ban đầu | Refinement | Nối vùng giữ lại | KTIP |
| --- | --- | --- | --- | --- | --- |
| v2 | m/16 | Inf | Tiến từ start ứng viên | Không dịch mức | v1 |
| v3 | dyadic(m)/64 | Inf | Mở hai phía | Không dịch mức | v1 |
| v4 | dyadic(m)/16 nếu m<512; /32 nếu m>=512 | Cặp ngẫu nhiên hợp lệ | Mở hai phía | Không dịch mức | v1 |
| v5 | dyadic(m)/16 nếu m<512; /128 nếu m>=512 | Cặp ngẫu nhiên hợp lệ | Mở hai phía | Dịch như cat_T | v1 |
| v6 | Như v5 | Cặp ngẫu nhiên hợp lệ | Mở hai phía | Dịch như cat_T | v2, mặc định mem=0 |
| v9 | 64 | Inf | Mở hai phía | Dịch như cat_T | v1 |
| v9_score | 512 | Cặp hợp lệ ở hai đầu trong adapter hiện có | Mở hai phía | Dịch như cat_T | v1 |

`dyadic(m)=2^floor(log2(m))`. Mức yêu cầu được giảm về một ước lũy thừa hai
của m, tối thiểu 1, không vượt m/2. Giữ nguyên mức nguồn khi đã hợp lệ.
v2/v3 giữ vòng tạo vector hiệu chỉnh KTIP; v4/v5/v6 giữ cách trừ vô hướng
của compLB. Hai cách thể hiện cùng biểu thức cận dưới trong nguồn.

## Điều chỉnh v2-v6 để tuân theo hợp đồng ứng dụng

- Cặp ngẫu nhiên dùng Seed và được chọn trực tiếp trong các cặp hợp lệ theo
  exclusion chung. Thay vòng nguồn yêu cầu khoảng cách lớn hơn m, vốn có thể
  không kết thúc ở input ngắn vẫn hợp lệ với ứng dụng.
- Refinement tính trực tiếp trên cửa sổ gốc, chặn biên và loại cửa sổ hằng.
  Bỏ NaN giả giữa hai vùng ở v2 và các cửa sổ giả qua ranh nối.
- Giữ ánh xạ chỉ số, gộp vùng trùng nhau; v2-v4 giữ giá trị gốc, v5-v6 dịch
  mức từng vùng như cat_T. Loại cửa sổ qua ranh nối khỏi MPX cuối.
- Đệm PAA bằng mẫu cuối, thay padding ngẫu nhiên của nguồn. Nới điều kiện
  coarse theo chỉ số gốc như v9 để bao phủ sai lệch alignment.
- Giữ vùng có bound không biết hoặc không vượt BSF (có margin số học).
  Điều kiện lower>=min(lower) của nguồn là dư thừa với bound hữu hạn nên bỏ.
- v6 dùng bản sao ktip_v2 với công thức nguồn, thêm checkpoint hủy. UI giữ
  mặc định memory_efficient=0. Helper vẫn có nhánh mem=1 để tham khảo; chưa
  tạo thêm lựa chọn UI riêng.
- Bỏ GUI, video và lượt full-MP phụ trong nguồn. Bước cuối dùng MPX trên các
  cửa sổ thật còn lại. Có thể kết thúc khi cận dưới loại hết vùng còn xét.

Các bản giữ chung population z-normalization, abs(i-j)>floor(m/2), loại cửa
sổ hằng và từ chối input không hữu hạn, như [INTEGRATIONS.md](INTEGRATIONS.md).
Nguồn trong src không thay đổi. Các adapter là bản tích hợp, không phải
release mới của tác giả hoặc tái lập nguyên trạng mọi thiết lập nguồn.
Những điều chỉnh có thể thay đổi runtime, diễn tiến hoặc cặp trả về khi tie.

`detail` lưu sourceVersion, requestedDownsampling, initialDownsampling,
initialBestDistance, ktipImplementation, translatedJoins, forwardOnlyRefinement
và history `[downsampling,remainingSamples,bestDistance,seconds]`.
v4-v6 có thêm scores từ các BSF và thời gian của các mức. Khi BSF ban đầu
bằng 0, score bằng 1 thay vì chia cho 0. Điểm này phục vụ phân tích hội tụ,
không phải xác suất tìm đúng motif. Không xếp hạng nhanh nhất khi chưa đo
đồng đều trên các dữ liệu và cấu hình phù hợp.

## Nút giải thích và giao diện

Nút `?` có ở ô chọn bản, từng mục batch và mỗi thẻ kết quả. Cửa sổ có bốn
tab: ý tưởng và các bước; khác biệt và tham số; bản tích hợp và giới hạn;
tác giả và nguồn. Các nút bên dưới mở mã gốc, trang nguồn và bài nghiên cứu.
Có thể đọc trước hoặc trong lúc chạy. Màn hình diễn tiến sau khi chạy lấy
nội dung đúng phiên bản từ cùng `algorithmInfo.m`.

Các ô chọn batch chia nhiều hàng; kết quả có tối đa ba cột và cuộn dọc khi
cần. v9_score được giữ như lựa chọn bổ sung; các bản AB, global và SCRIMP
không được thêm vào danh mục chạy trong thay đổi này.

## Kiểm tra

`ui/tests/testMompVersions.m` đối chiếu cả sáu bản với vét cạn độc lập,
kiểm tra các nhánh lịch giảm, khởi tạo, nối vùng, KTIP, seed và hủy.
`ui/tests/testAlgorithmHelp.m` kiểm tra nội dung riêng, callback các nút `?`,
chọn batch, bố cục và đóng cửa sổ trợ giúp. `ui/tests/run_checks.m` chạy các
bộ này cùng hồi quy thuật toán và dữ liệu hiện có. Các phép kiểm tra này
xác nhận những trường hợp đã thử, không phải chứng minh hình thức cho mọi
đầu vào có thể có.

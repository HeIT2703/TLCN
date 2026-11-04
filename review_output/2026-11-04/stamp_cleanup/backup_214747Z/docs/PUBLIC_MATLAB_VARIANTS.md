# Các bản MATLAB public, thuật toán liên quan và tác giả

Cập nhật **03/11/2026**: MOMP v2, v3, v4, v5, v6 đã có adapter thực thi,
cùng v9 mặc định và v9_score bổ sung. Nguồn gốc được bảo toàn. Các nhánh
thực thi, điều chỉnh và nút giải thích `?` được mô tả trong
[MOMP_VERSIONS.md](../ui/MOMP_VERSIONS.md). Những ghi chú khảo sát cũ bên dưới
phản ánh thời điểm thu thập, không thay thế danh mục thực thi hiện tại.

Cập nhật 11/10/2026: UI hiện có MOMP, STAMP, STOMP. Đã tải
`src/STOMP/mstamp.m`, `mstamp_par.m` và README từ kho tác giả mcyeh/mstamp,
commit `b40961528493d369bf03d8b0fbc4be48201b2594`. Header credit Chin-Chia
Michael Yeh; mã STOMP-based đa chiều được tích hợp về một cột dưới tên
**mSTAMP 1D · tích hợp**. Parallel chỉ lưu nguồn. SCRIMP/SCRIMP++ chuyển
sang lưu trữ. Mô tả khảo sát 10/09 bên dưới được giữ làm tài liệu lịch sử.


Đối chiếu ngày **10/09/2026**. Đây là danh mục nghiên cứu gồm cả nguồn đã
tải và nguồn liên quan để khảo sát sau. Đợt nhập theo hai báo cáo đã bổ sung
MATLAB MOMP GitHub, ba bản STAMP, MASS weighted/absolute và năm bộ dataset;
xem [RESEARCH_IMPORT.md](RESEARCH_IMPORT.md) để biết file cụ thể và kiểm tra.
Các mục mở rộng ở phần 5 ngoài mSTAMP cho STOMP chưa được nhập. Tải file không đồng nghĩa đã tích
hợp/benchmark tất cả các phiên bản thuật toán.

## Cách hiểu phiên bản và tác giả

- `v2`, `v3`, `v9` trong tên file là nhãn phiên bản của người viết mã.
  Không tự suy ra đó là thuật toán khác, một bản phát hành ổn định, hoặc
  phiên bản luôn nhanh hơn.
- `Matrix Profile I`, `II`, `VI`, `XI`, `XXXI` là số thứ tự các bài nghiên cứu
  trong chuỗi Matrix Profile, không phải version của cùng một file MATLAB.
- Tách **tác giả bài báo/thuật toán**, **người viết/chỉnh sửa bản mã** và
  **nguồn đang phân phối file**. Một bản code được sửa lại ở kho khác cần giữ
  cả thông tin thuật toán gốc lẫn tác giả bản sửa.
- Với dataset, tách **người tạo dữ liệu gốc** và **người tuyển chọn/công bố
  benchmark**. Không gán toàn bộ dữ liệu được tuyển chọn cho tác giả thuật toán.

## 1. MOMP

**Kho của tác giả:** [maryam-shchgh/momp](https://github.com/maryam-shchgh/momp).
GitHub profile xác nhận tên **Maryam Shahcheraghi**. README gắn kho này với
bài nghiên cứu MOMP và hướng dẫn dùng `momp_v9`.

**Tác giả bài báo:** Maryam Shahcheraghi, Chin-Chia Michael Yeh, Yan Zheng,
Junpeng Wang, Zhongfang Zhuang, Liang Wang, Mahashweta Das, Eamonn Keogh.

**Bài đã xuất bản:** *Matrix Profile XXXI: Motif Discovery Made Faster*,
IEEE ICKG 2024, [DOI: 10.1109/ICKG63256.2024.00049](https://doi.org/10.1109/ICKG63256.2024.00049).
Trang dự án và README còn dùng tên *Motif-Only Matrix Profile: Orders of
Magnitude Faster*. Khi lập tài liệu tham khảo cho bài đã xuất bản, dùng
metadata theo DOI.

Kho được kiểm tra tại commit
[`699300b25b6a13ce543c0fd88106f9c02a2ddc3a`](https://github.com/maryam-shchgh/momp/tree/699300b25b6a13ce543c0fd88106f9c02a2ddc3a).

| Nhóm | File public đã xác nhận | Ý nghĩa/giới hạn |
| --- | --- | --- |
| MOMP tự ghép một chuỗi | `momp.m`, `momp_v2.m`, `momp_v3.m`, `momp_v4.m`, `momp_v5.m`, `momp_v6.m`, `momp_v9.m` | Có nhiều bản triển khai để đối chiếu; chưa đánh giá tốc độ hoặc tính đúng của từng bản cũ |
| MOMP biến thể | `momp_v9_global.m` | Có trong kho tác giả và bộ Drive đã tải |
| MOMP AB-join | `momp_v4_AB.m`, `momp_v5_AB.m` | Dành cho quan hệ giữa hai chuỗi; cần tách khỏi benchmark self-join |
| Hàm hỗ trợ | `ktip_v1.m`, `ktip_v2.m`, `mpx.m`, `mpx_v2.m`, `mpx_v2_AB.m`, `MASS_s2.m`, `paa.m`, `cat_timeseris.m` | Số version của helper không đồng nghĩa số version thuật toán MOMP |
| Sinh dữ liệu | `genData.m` | Có lựa chọn random walk/noise; nhánh random walk tạo hai lần xuất hiện của một mẫu và thêm nhiễu |

Đã so sánh từng byte: `momp_v9.m` ở commit trên **giống hệt** file đã tải từ
Drive vào `src/MOMP/`, SHA-256
`d66e9dd3436db40487fe9df984f0ad533df720c6a686ca53efe50b5ea861a711`.

**Gói MOMP-AB chính thức:**
[Google Drive do trang dự án liên kết](https://drive.google.com/drive/folders/1ljtZET_6MzLYwoKyi6Y_ZDQBBUd19CFk).
Gói có 7 file MATLAB, gồm `momp_v5_AB.m`, `mpx_v2_AB.m`, script minh họa
`compile.m` và helper. Gói Drive và GitHub có file trùng tên nhưng kích thước
khác nhau; cần giữ riêng nguồn/commit thay vì ghi đè theo tên file.

**Tình trạng hiện tại:** bộ Drive self-join đã có đủ 9 file trong `src/MOMP`,
gồm `momp_v9_score.m` mà danh sách GitHub tại commit kiểm tra không có.
Đã bổ sung 15 file MATLAB GitHub trong `src/MOMP/github_699300b/`, gồm các
bản cũ và AB; sáu file trùng SHA-256 dùng chung ở thư mục cha. Hai file
`ktip_v1.m` và `compile.m` khác byte được giữ riêng. Gói AB **Drive** nêu ở
trên vẫn chỉ là nguồn tham khảo, chưa nhập như một distribution riêng.

## 2. STAMP

**Nguồn chính thức:** [Matrix Profile I](https://sites.google.com/site/icdmstamp).
**Người viết mã:** **Chin-Chia Michael Yeh**, ghi trong header ngày 26/01/2016.

**Tác giả bài báo:** Chin-Chia Michael Yeh, Yan Zhu, Liudmila Ulanova,
Nurjahan Begum, Yifei Ding, Hoang Anh Dau, Diego Furtado Silva, Abdullah Mueen,
Eamonn Keogh. ICDM 2016,
[DOI: 10.1109/ICDM.2016.0179](https://doi.org/10.1109/ICDM.2016.0179).

| File | Chức năng | Đã có trong thư mục thuật toán chính? |
| --- | --- | --- |
| [Time_series_Self_Join_Fast.m](https://www.dropbox.com/s/r4oeg58xdxuzjb7/Time_series_Self_Join_Fast.m?dl=1) | Self-join | Có |
| [Time_series_Self_Join_Fast_Parfor.m](https://www.dropbox.com/s/vq4zb8lnoucbmpv/Time_series_Self_Join_Fast_Parfor.m?dl=1) | Self-join song song | Có |
| [Time_series_Join_Fast.m](https://www.dropbox.com/s/qnphc5vrrqlj91o/Time_series_Join_Fast.m?dl=1) | Join hai chuỗi | Có, `src/STAMP/ab_join/` |
| [Time_series_Join_Fast_Parfor.m](https://www.dropbox.com/s/z0g6747z8ekh15v/Time_series_Join_Fast_Parfor.m?dl=1) | Join hai chuỗi song song | Có, `src/STAMP/ab_join/` |
| [interactiveMatrixProfile.m](https://www.dropbox.com/s/9fqk5x24jxx5nru/interactiveMatrixProfile.m?dl=1) | Công cụ tương tác đời đầu | Có, `src/STAMP/anytime_gui/` |

Đây là các kiểu triển khai/join khác nhau. Nguồn này không đặt chúng thành
chuỗi `STAMP_v1`, `STAMP_v2`, `STAMP_v3`.

Trang còn có các gói tái lập từng hình/bảng. Đã mở
[`figure1.zip`](https://www.dropbox.com/s/gix2xhfgnf8rgg2/figure1.zip?dl=1):
gồm `plotFigure1.m`, `README.txt`, `Time_series_Self_Join_Fast.m` và dữ liệu
`testdata-d.csv`. README dẫn nguồn dữ liệu về bài *Sustainable Operation and
Management of Data Center Chillers Using Temporal Data Mining*, KDD 2009,
của Patnaik và cộng sự. Cần giữ citation dữ liệu này cùng citation STAMP.
Gói figure1 được khảo sát ở đợt tìm nguồn trước, chưa nhập vào workspace.

## 3. MASS

**Nguồn:** [trang Abdullah Mueen / UNM](https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html).
Máy chủ trực tiếp không truy cập được trong đợt thu thập trước;
[bản lưu trang tác giả ngày 28/02/2024](https://web.archive.org/web/20240228200438id_/https://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html)
có lịch sử phiên bản và hướng dẫn citation.

| Bản mã | Vai trò | Credit trong mã/nguồn |
| --- | --- | --- |
| `findNN.m` — đời đầu của MASS | Distance profile dùng FFT | Abdullah Mueen, Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh |
| `MASS_V2.m` | Bản triển khai cải tiến năm 2017 | Abdullah Mueen, Yan Zhu, Michael Yeh, Kaveh Kamgar, Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh |
| `MASS_V3.m` | Tính theo từng khối; tham số `(x,y,k)` | Cùng nhóm credit bảy người ghi ở V2 |
| `MASS_V4.m` | Dùng DCT; tham số `(T,Q,k)` | Sheng Zhong và Abdullah Mueen |
| `MASS_weighted.m` | Distance profile có trọng số | Abdullah Mueen, Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh |
| `MASS_absolute.m` | Khoảng cách không z-normalize | Abdullah Mueen, Yan Zhu, Michael Yeh, Kaveh Kamgar, Krishnamurthy Viswanathan, Chetan Kumar Gupta, Eamonn Keogh |

`findNN.m` đã nằm trong bộ UCR ở bài thực hành *Have we ever seen a pattern
that looks just like this*. V2/V3/V4 đã nằm trong `src/MASS/`.
Weighted/absolute đã nhập vào `src/MASS/extensions/` từ các bản lưu sau:

- [MASS_weighted.m, bản lưu 18/04/2024 17:11:41 UTC](https://web.archive.org/web/20240418171141id_/https://www.cs.unm.edu/~mueen/MASS_weighted.m).
- [MASS_absolute.m, bản lưu 18/04/2024 17:26:20 UTC](https://web.archive.org/web/20240418172620id_/https://www.cs.unm.edu/~mueen/MASS_absolute.m).

**Bài báo về MASS:** Sheng Zhong và Abdullah Mueen, *MASS: distance profile
of a query over a time series*, Data Mining and Knowledge Discovery, 2024,
[DOI: 10.1007/s10618-024-01005-2](https://doi.org/10.1007/s10618-024-01005-2).
Tác giả bài này không thay thế danh sách credit của các bản code cũ.

Lưu ý: V4 DCT đã tải còn gọi helper `zNorm` không có định nghĩa trong gói
thu thập. File mang tên `MASS_V4.m` trong bài thực hành UCR là bản FFT khác.
Không chọn phiên bản chỉ dựa vào tên file. MASS vẫn giải query-vs-series;
cần một lớp exhaustive self-join nếu dùng làm baseline tìm cặp motif toàn cục.

## 4. SCRIMP / SCRIMP++

Tên đúng là **SCRIMP / SCRIMP++**.

**Tác giả bài báo:** Yan Zhu, Chin-Chia Michael Yeh, Zachary Zimmerman,
Kaveh Kamgar, Eamonn Keogh, *Matrix Profile XI: SCRIMP++: Time Series Motif
Discovery at Interactive Speeds*, ICDM 2018,
[DOI: 10.1109/ICDM.2018.00099](https://doi.org/10.1109/ICDM.2018.00099).

**Bản chính thức đã có:**
[`interactiveMatrixProfileVer3_website.m`](https://www.cs.ucr.edu/~eamonn/interactiveMatrixProfileVer3_website.m).
Header ghi công cụ gốc do Chin-Chia Michael Yeh/Eamonn Keogh, cập nhật
SCRIMP++ bởi Yan Zhu tháng 02/2018. Biến nội bộ `anytimeMode` có mode 2 cho
SCRIMP và mode 3 cho SCRIMP++; bản tải về đặt mode 3.
`Ver3` là phiên bản công cụ tương tác, không phải bằng chứng có thuật toán
độc lập tên “SCRIMP++ v3”.

**Bản bỏ GUI của bên thứ ba:**
[`SCRIMP_Codde_Test.m`](https://github.com/tanmayGIT/Quick-Matrix-Profile/blob/4245352cbeb5d11e8da73c1abc9b75f3e2b4e57e/SCRIMP_Codde_Test.m),
trong kho **Tanmoy Mondal**. Header nói đã lấy bản UCR và bỏ phần GUI.
Hàm nhận tham số `whichAnyTime`; mã có nhánh SCRIMP và SCRIMP++.
Ghi nguồn là bản chuyển thể của kho này, giữ cả credit thuật toán gốc.
Chưa kiểm chứng tuyên bố của người chuyển thể rằng các phần khác hoàn toàn
không đổi, và chưa đo tốc độ hay tính đúng của bản này.
Bản bên thứ ba này chưa được nhập; UI đang dùng integration của MOMP Lab
trích từ nguồn UCR và ghi thay đổi trong [INTEGRATIONS.md](../ui/INTEGRATIONS.md).

Trang cũ `sites.google.com/site/scrimpplusplus/` chuyển tới đăng nhập khi
kiểm tra, vì vậy không coi trang này là một liên kết tải public hiện còn
hoạt động. File trực tiếp tại UCR ở trên vẫn là nguồn đã xác nhận.

## 5. Các thuật toán/triển khai khác đáng xem

### MPX

**Tác giả code và công thức cập nhật: Kaveh Kamgar**, được ghi trực tiếp
trong cả `mpx.m` và `mpx_v2.m`. Header cũng ghi credit phần GUI/chọn motif
cho Michael Yeh và ý tưởng liên quan cho Abdullah Mueen.

Hai file đã có:

- `src/UCR_HundredQuestions/I need to find motifs faster Part I/mpx.m`.
- `src/MOMP/mpx_v2.m`.

Nguồn tương ứng là [gói UCR HundredQuestions](https://www.cs.ucr.edu/~eamonn/HundredQuestions.zip)
và [MOMP](https://sites.google.com/view/momp2024).
MPX tính Matrix Profile, phù hợp để xem xét thêm vào so sánh self-join
z-normalized. Cần kiểm tra cấu hình đầu vào trước khi benchmark; bản `mpx.m`
trong bài thực hành có gọi GUI.

### STOMP, ACAMP và ACAMP_Optimized

**Kho:** [tanmayGIT/Quick-Matrix-Profile](https://github.com/tanmayGIT/Quick-Matrix-Profile).
**Chủ kho/người cung cấp bản mã:** Tanmoy Mondal, xác nhận qua GitHub profile.
Commit kiểm tra:
[`4245352cbeb5d11e8da73c1abc9b75f3e2b4e57e`](https://github.com/tanmayGIT/Quick-Matrix-Profile/tree/4245352cbeb5d11e8da73c1abc9b75f3e2b4e57e).

Có `STOMP.m`, `ACAMP_1.m`, `ACAMP_Optimized.m`, `AAMP.m`,
`SCRIMP_Codde_Test.m` và script so sánh.

- **STOMP:** tác giả thuật toán theo bài Matrix Profile II là Yan Zhu,
  Zachary Zimmerman, Nader Shakibay Senobari, Chin-Chia Michael Yeh,
  Gareth Funning, Abdullah Mueen, Philip Brisk, Eamonn Keogh.
  `STOMP.m` trong kho này tự ghi là mã viết dựa trên `mcyeh/mstamp`;
  không ghi nhãn bản này là file nguyên gốc do UCR phát hành.
- **ACAMP/ACAMP_Optimized:** README mô tả tính Matrix Profile bằng
  z-normalized Euclidean distance. Header các file còn ẩn tác giả để review,
  đồng thời dẫn một bản thảo tên *Efficient Matrix Profile Algorithms for
  Normalized and Non-Normalized Distances*. Đã xác nhận người cung cấp mã;
  chưa xác nhận đầy đủ tác giả/citation xuất bản của bản thảo này. Cần bổ sung
  xác minh đó nếu dùng ACAMP làm thuật toán chính trong báo cáo.
- **AAMP:** dùng khoảng cách Euclidean không chuẩn hóa. Cần xếp vào thí nghiệm
  khác nếu mục tiêu hiện tại là motif sau z-normalize.

Kho có `ProteinData.mat`, `SheepDataFull.mat`, 7 file trong `ECG_Data/` và
5 file trong `Seismic Dataset/`. Đây là thông tin về người phân phối benchmark;
chưa xác minh tác giả dữ liệu gốc của từng file.

### mSTAMP — motif nhiều chiều

**Tác giả:** Chin-Chia Michael Yeh, Nickolas Kavantzas, Eamonn Keogh.
**Bài báo:** *Matrix Profile VI: Meaningful Multidimensional Motif Discovery*,
ICDM 2017. **Kho tác giả:** [mcyeh/mstamp](https://github.com/mcyeh/mstamp).

Thư mục `MATLAB/` chứa `mstamp.m`, `mstamp_any.m`, `mstamp_par.m`,
`mstamp_any_par.m`, `demo.m`, các helper và `toy_data.mat`.
Đây là mở rộng cho dữ liệu nhiều chiều; không mặc định đưa kết quả vào cùng
bảng benchmark motif một chiều.

### kNN Matrix Profile

**Tác giả:** Tanmoy Mondal, Reza Akbarinia, Florent Masseglia.
**Kho:** [tanmayGIT/kNN_Matrix_Profile](https://github.com/tanmayGIT/kNN_Matrix_Profile).
**Bài báo:** *kNN matrix profile for knowledge discovery from time series*,
Data Mining and Knowledge Discovery, 2023,
[DOI: 10.1007/s10618-022-00883-8](https://doi.org/10.1007/s10618-022-00883-8).

Kho có 61 file `.m`; README xác định các biến thể dùng max, sort và heap-max.
Đây là mở rộng từ một hàng xóm gần nhất sang k hàng xóm; hữu ích cho nghiên
cứu mở rộng hơn bài tìm một cặp motif.

### SCAMP

[SCAMP](https://github.com/zpzim/SCAMP) của Zachary Zimmerman và cộng sự là
một hướng cải tiến quy mô CPU/GPU, được trang UCR liên kết. README mô tả đây
là framework cải tiến từ GPU-STOMP. Phần thực thi chính dùng C++/CUDA và có
Python binding; không xếp vào danh sách mã thuật toán MATLAB thuần.

## 6. Dataset có nguồn tác giả để bổ sung

MIT-BIH Arrhythmia và PAMAP2 bên dưới đã tải đầy đủ. Đợt nhập hai báo cáo còn
thêm Long-Term ECG, Electricity Load Diagrams và Household Power. Tác giả,
DOI, raw/MAT và trạng thái chính xác của năm bộ trong
[dataset/README.md](../dataset/README.md). Các dataset khác dưới đây giữ vai
trò nguồn nghiên cứu, chưa nhập trừ khi hàng đó ghi đã có.

Dataset không gắn riêng với một phiên bản thuật toán. Có thể dùng chung
một chuỗi và cùng độ dài motif cho MOMP, STAMP, SCRIMP/SCRIMP++ và
MASS-baseline sau khi chuẩn hóa quy tắc xử lý đầu vào.

| Nguồn | Tác giả/người công bố có bằng chứng | Mức phù hợp |
| --- | --- | --- |
| [MOMP benchmark](https://drive.google.com/drive/folders/1aKjBtu88tuLpv4xaiYEfFm3ZUtfEYmh5) | Benchmark đi kèm bài của Maryam Shahcheraghi và nhóm MOMP; chưa có provenance đầy đủ cho người tạo từng chuỗi gốc | Ưu tiên cho tái lập MOMP; đã tải |
| [genData.m của MOMP](https://github.com/maryam-shchgh/momp/blob/699300b25b6a13ce543c0fd88106f9c02a2ddc3a/genData.m) | Script do kho tác giả Maryam Shahcheraghi cung cấp | Tạo dữ liệu tổng hợp có motif để kiểm tra; phải ghi seed/cách sinh |
| [Gói STAMP figure1](https://www.dropbox.com/s/gix2xhfgnf8rgg2/figure1.zip?dl=1) | Nhóm STAMP phân phối; README chỉ rõ nguồn chiller là Patnaik và cộng sự, KDD 2009 | Ví dụ tái lập có code và dữ liệu CSV |
| [MIT-BIH Arrhythmia Database](https://physionet.org/content/mitdb/1.0.0/) | **George Moody, Roger Mark**; trang dataset có citation gốc Moody GB, Mark RG (2001) | ECG dài, 48 bản ghi nửa giờ, hai kênh, 360 Hz; cần chọn kênh và đọc định dạng WFDB |
| [PAMAP2](https://archive.ics.uci.edu/dataset/231/pamap2+physical+activity+monitoring) | UCI ghi creator **Attila Reiss**; bài giới thiệu ghi Attila Reiss và D. Stricker | Chuỗi cảm biến hoạt động, dữ liệu `.dat`; cần chọn đối tượng/kênh/đoạn liên tục và xử lý NaN theo tài liệu |
| [UCR Time Series Classification Archive](https://www.cs.ucr.edu/~eamonn/time_series_data_2018/) | Hoang Anh Dau và nhóm UCR; trang cung cấp danh sách tác giả citation đầy đủ | Nhiều miền dữ liệu; vốn là tập chuỗi có nhãn, không tự nối các dòng thành một chuỗi dài để tìm motif |
| [toy_data.mat của mSTAMP](https://github.com/mcyeh/mstamp/blob/master/MATLAB/toy_data.mat) | Gói mã của Chin-Chia Michael Yeh, Nickolas Kavantzas, Eamonn Keogh | Demo motif nhiều chiều |
| [Quick-Matrix-Profile datasets](https://github.com/tanmayGIT/Quick-Matrix-Profile) | Xác nhận người phân phối **Tanmoy Mondal**; chưa xác minh creator gốc từng file | Có Protein, Sheep, ECG, Seismic; cần bổ sung provenance gốc nếu chọn cho báo cáo |

MIT-BIH có [DOI dataset 10.13026/C2F305](https://doi.org/10.13026/C2F305).
PAMAP2 có [DOI dataset 10.24432/C5NW2H](https://doi.org/10.24432/C5NW2H).

## 7. Gợi ý phạm vi bổ sung

Cho bài toán hiện tại — một chuỗi, một độ dài motif, khoảng cách z-normalized —
ưu tiên các bản MOMP trong kho tác giả, MPX, STOMP có nguồn rõ ràng và bản
SCRIMP/SCRIMP++ bỏ GUI. Giữ MASS như distance-profile primitive/baseline.
AB-join, mSTAMP, kNN, weighted và absolute cần nhóm thí nghiệm riêng vì
thay đổi đầu vào, đầu ra hoặc khoảng cách.

Trước khi kết luận “bản cải tiến nhanh hơn”, cần đối chiếu code và đo với cùng
exclusion zone, chuẩn hóa, xử lý đoạn hằng/NaN, điều kiện dừng, số luồng và
phạm vi đo thời gian. Danh mục này xác nhận nguồn và credit, không xác nhận
hiệu năng hay khả năng chạy độc lập của từng file.

Các citation học thuật đã đối chiếu nằm trong [REFERENCES.bib](REFERENCES.bib).

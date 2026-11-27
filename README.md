# MOMP Lab · Tìm motif trong chuỗi thời gian

MOMP Lab là ứng dụng MATLAB để tìm và so sánh các cặp đoạn con giống nhau
trong chuỗi thời gian. Ứng dụng hỗ trợ MOMP, STAMP và STOMP, xem vị trí và
khoảng cách của cặp motif, chạy nhiều cấu hình và phát lại dữ liệu theo từng mẫu.
Kho này cũng chứa nguồn thuật toán công khai, dữ liệu thí nghiệm và báo cáo
Chương 4–5.

## Lấy mã và dữ liệu

Cần quyền truy cập repo riêng tư và cài [Git LFS](https://git-lfs.com/).
Thư mục `dataset/` khoảng **8,35 GB**. Có thể lấy mã trước rồi tải riêng bộ dữ
liệu cần dùng bằng các lệnh PowerShell dưới đây.

```powershell
git lfs install
$env:GIT_LFS_SKIP_SMUDGE = '1'
git clone https://github.com/HeIT2703/TLCN.git
Remove-Item Env:GIT_LFS_SKIP_SMUDGE
Set-Location TLCN

# Tải bản MAT dùng để chạy MIT-BIH Arrhythmia record 100
git lfs pull --include="dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat"
```

Chạy `git lfs pull` trong repo để lấy toàn bộ dữ liệu LFS. Có thể chạy demo
**Synthetic** ngay khi đã có mã. Với dữ liệu công khai, tải tệp cần dùng trước
khi chọn trong ứng dụng. Xem danh mục, nhà cung cấp và giấy phép trong
[README dữ liệu](dataset/README.md), cùng đường dẫn gốc, kích thước và SHA-256
trong [SOURCES.json](SOURCES.json).

## Chạy ứng dụng

Mở thư mục gốc repo trong **MATLAB trên Windows**, rồi chạy:

```matlab
app = run_motif_demo;
```

- Ở chế độ **Chạy đơn**, chọn dữ liệu, kênh, vị trí bắt đầu, độ dài đoạn `n` và độ dài
  motif `m`. Mặc định dùng Synthetic, `n=4096` và MOMP v9. Đặt `n=0` để đọc
  từ vị trí bắt đầu tới cuối chuỗi.
- **Batch thuật toán** và **Batch phiên bản** chạy từng mục tuần tự. Brute Force
  luôn chạy đầu để đối chiếu cặp motif và làm mốc tính hệ số tăng tốc.
- **Streaming** hoạt động trong Chạy đơn, mặc định phát một mẫu mỗi 0,5 giây.
  Chế độ **Gia tăng chính xác** cập nhật kết quả theo mẫu mới. Khi đặt giới
  hạn mẫu, nó tìm motif trong cửa sổ trượt của các mẫu gần nhất. Chế độ
  **Tính lại bằng worker** chạy lại thuật toán đã chọn trên toàn bộ dữ liệu
  đã nhận.
- **MASS V4** dùng `dct` từ Signal Processing Toolbox. Lựa chọn **MOMP v9 · GPU**
  dùng môi trường Python/CuPy riêng cho bước MPX và có đường chạy CPU.

[Hướng dẫn UI](ui/README.md) mô tả các chế độ, cách đọc kết quả và các lệnh
kiểm tra. Kết quả và bản chụp đầu vào của các lượt chạy worker được lưu trong
`results/` trên máy chạy.

## Cấu trúc kho

| Đường dẫn | Nội dung |
| --- | --- |
| [run_motif_demo.m](run_motif_demo.m), [ui/](ui/) | Điểm vào MATLAB, giao diện, bộ chạy, mã tích hợp và kiểm thử |
| [src/](src/) | Mã nghiên cứu gốc của MOMP, STAMP, MASS, STOMP, SCRIMP++ và bài thực hành UCR |
| [dataset/](dataset/) | Benchmark MOMP, EOG, Penguin, Taxi, InsectEPG, dữ liệu UCR, PhysioNet và UCI |
| [bao-cao/output/experiments/](bao-cao/output/experiments/) | Script thí nghiệm và tổng hợp số liệu |
| [bao-cao/output/results_v3/](bao-cao/output/results_v3/) | Kết quả đo và bảng đối chiếu với Brute Force |
| [Báo cáo Chương 4–5](bao-cao/output/report/TIEU_LUAN_CHUYEN_NGANH_CH4_CH5.docx) | Tài liệu Word và [mã dựng báo cáo](bao-cao/output/report/build/) |
| [tools/](tools/), [docs/](docs/) | Công cụ nhập, chuyển đổi, kiểm tra dữ liệu và tài liệu kỹ thuật |

## Nguồn và phạm vi tích hợp

| Thành phần | Phiên bản và nguồn |
| --- | --- |
| MOMP | v2–v6, v9, v9 GPU và v9_score trong UI. [Bản tích hợp](ui/MOMP_VERSIONS.md) · [Trang dự án](https://sites.google.com/view/momp2024) · [Mã GitHub](https://github.com/maryam-shchgh/momp/tree/699300b25b6a13ce543c0fd88106f9c02a2ddc3a) |
| STAMP / MASS | STAMP self-join dùng `fastfindNN` (MASS V1), có lựa chọn MASS V2, V3 và V4. [Bản tích hợp](ui/STAMP_MASS_VERSIONS.md) · [Matrix Profile I](https://sites.google.com/site/icdmstamp) · [Nguồn MASS](src/MASS/README.md) |
| STOMP | Bản mSTAMP tích hợp một chiều. [Chi tiết STOMP](ui/STOMP.md) · [Mã gốc mSTAMP](https://github.com/mcyeh/mstamp/tree/b40961528493d369bf03d8b0fbc4be48201b2594) |
| SCRIMP++ và UCR | Mã lưu trữ và bài thực hành. [Matrix Profile / UCR](https://www.cs.ucr.edu/~eamonn/MatrixProfile.html) |
| Dữ liệu | Bản chuyển định dạng MAT đặt cạnh dữ liệu gốc. [Nguồn, tác giả và giấy phép](dataset/README.md) · [Quy trình nhập dữ liệu](docs/RESEARCH_IMPORT.md) |

Nguồn gốc và trạng thái từng bản nằm trong [SOURCE_CATALOG.json](SOURCE_CATALOG.json).
Các điều chỉnh khi đưa mã vào ứng dụng được ghi ở
[Nguồn và sửa đổi tích hợp](ui/INTEGRATIONS.md). Khi chạy mã độc lập trong
`src/`, chỉ thêm thư mục của bản đang dùng vào MATLAB path vì một số bản
trùng tên hàm. Bản MASS V4 gốc cần `zNorm`, như ghi trong
[README của MASS](src/MASS/README.md).

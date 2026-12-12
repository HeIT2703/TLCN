# Mã ví dụ từ UCR HundredQuestions

Nguồn: [HundredQuestions.zip](https://www.cs.ucr.edu/~eamonn/HundredQuestions.zip),
được liên kết từ [trang Matrix Profile của UCR](https://www.cs.ucr.edu/~eamonn/MatrixProfile.html).
Ngày tải: 10/09/2026.

Thư mục này chứa **39 file `.m` và 3 file README gốc**, giữ nguyên tên bài
thực hành, đường dẫn tương đối giữa các file mã và nội dung từng file.
Các README gốc vẫn mô tả bố cục phát hành ban đầu.

Dữ liệu đã được tách sang `dataset/`:

- EOG trong `dataset/STAMP/EOG/eog_sample.mat`.
- Insect EPG trong `dataset/STAMP/InsectEPG/insectVolts.mat`.
- Taxi trong `dataset/STAMP/NYC_Taxi/taxi_3_months.txt`.
- Các dữ liệu còn lại nằm trong `dataset/other/UCR_HundredQuestions/`, theo tên bài thực hành.

Hai tài liệu PDF và PowerPoint có trong ZIP gốc ở trên.
[SOURCES.json](../../SOURCES.json) ghi đường dẫn gốc bên trong ZIP để đối chiếu.

Khi chạy một bài thực hành, cần cấu hình đường dẫn tới thư mục dữ liệu tương
ứng. Chỉ đưa thư mục bài thực hành đang sử dụng vào MATLAB path: một số
file có tên trùng với thuật toán chính hoặc với bài thực hành khác.
Các script chưa được chỉnh sửa để thay đường dẫn hoặc chạy benchmark.

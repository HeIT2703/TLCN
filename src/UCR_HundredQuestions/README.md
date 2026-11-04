# Mã ví dụ từ UCR HundredQuestions

Nguồn: [HundredQuestions.zip](https://www.cs.ucr.edu/~eamonn/HundredQuestions.zip),
được liên kết từ [trang Matrix Profile của UCR](https://www.cs.ucr.edu/~eamonn/MatrixProfile.html).
Ngày tải: 10/09/2026.

Thư mục này chứa **39 file `.m` và 3 file README gốc**, giữ nguyên tên bài
thực hành, đường dẫn tương đối giữa các file mã và nội dung từng file.
Các README gốc vẫn mô tả bố cục phát hành ban đầu.

Dữ liệu đã được tách sang `dataset/`:

- EOG: `dataset/EOG/eog_sample.mat`.
- Insect EPG: `dataset/InsectEPG/insectVolts.mat`.
- Taxi: `dataset/NYC_Taxi/taxi_3_months.txt`.
- Các dữ liệu còn lại: `dataset/UCR_HundredQuestions/`, theo tên bài thực hành.

Hai tài liệu PDF/PowerPoint gốc nằm trong `docs/UCR_HundredQuestions/`.
[SOURCES.json](../../SOURCES.json) ánh xạ từng file đã giải nén về đường dẫn
gốc bên trong ZIP. Toàn bộ 62 file của ZIP đều đã được giữ lại.

Khi chạy một bài thực hành, cần cấu hình đường dẫn tới thư mục dữ liệu tương
ứng. Chỉ đưa thư mục bài thực hành đang sử dụng vào MATLAB path: một số
file có tên trùng với thuật toán chính hoặc với bài thực hành khác.
Các script chưa được chỉnh sửa để thay đường dẫn hoặc chạy benchmark.

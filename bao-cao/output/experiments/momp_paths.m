function root = momp_paths()
%MOMP_PATHS Nạp đường dẫn dùng chung cho các thực nghiệm của nhóm.
%   Trả về thư mục gốc của dự án. Chỉ thêm thư mục ui (gói +motifdemo);
%   thư mục tích hợp của từng thuật toán do motifdemo.runAlgorithm tự nạp
%   và tự gỡ sau mỗi lần chạy, tránh gọi nhầm hàm trùng tên trong src/.
here = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(fileparts(here)));
addpath(fullfile(root,'ui'));
addpath(here);
end

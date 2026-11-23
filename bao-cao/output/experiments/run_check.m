%RUN_CHECK Kiểm tra nhanh quy trình đo – tổng hợp – vẽ hình (vài phút).
%   Cách dùng (MATLAB R2025a, tại thư mục experiments):
%       matlab -batch "run_check"
%   Chạy một cấu hình nhỏ (random walk seed 1, n = 2^13, m = 256) cho cả bốn
%   thuật toán, ghi vào bao-cao/output/results_check/ (không đụng results/),
%   đối chiếu kết quả với STOMP, rồi vẽ một hình thời gian để xác nhận chuỗi
%   CSV -> hình hoạt động. Báo "RUN_CHECK_PASS=1" nếu mọi bước đều đạt.
here = fileparts(mfilename('fullpath'));
cd(here); momp_paths();
chkDir = fullfile(fileparts(here), 'results_check');
if isfolder(chkDir), rmdir(chkDir, 's'); end
mkdir(chkDir); mkdir(fullfile(chkDir, 'logs'));
maxNumCompThreads(4);
n = 2^13; m = 256; T = make_dataset("RW", n, 1);
spec = struct('dataset',"RW",'seed',1,'param',NaN,'first',1);
csv = fullfile(chkDir, 'check_runs.csv');
bench_config(csv, spec, T, m, ["momp_v9","mpx_full","stomp","stamp"], ...
    struct('logDir', fullfile(chkDir,'logs'), 'runs', containers.Map({'momp_v9','mpx_full','stomp','stamp'},{3,3,1,1})));
R = readtable(csv, 'TextType', 'string');
ref = R(R.algorithm=="stomp", :);
err = max(abs(R.motif_dist - ref.motif_dist(1)));
samePair = all(R.motif_i==ref.motif_i(1) & R.motif_j==ref.motif_j(1));
fprintf('Số lần chạy: %d; sai lệch khoảng cách lớn nhất so với STOMP: %.2e; cùng cặp: %d\n', height(R), err, samePair);
% Hình kiểm tra: trung vị thời gian theo thuật toán
algs = ["momp_v9","mpx_full","stomp","stamp"]; med = zeros(1, numel(algs));
for k = 1:numel(algs), med(k) = median(R.time_s(R.algorithm==algs(k))); end
f = figure('Visible','off'); bar(categorical(["MOMP","MPX","STOMP","STAMP"]), med);
ylabel('Thời gian trung vị (giây)'); title(sprintf('Kiểm tra nhanh: RW n = %d, m = %d', n, m));
png = fullfile(chkDir, 'check_time.png'); exportgraphics(f, png, 'Resolution', 150); close(f);
pass = err < 1e-6 && samePair && isfile(png) && height(R) == 8;
fprintf('RUN_CHECK_PASS=%d (CSV: %s, hình: %s)\n', pass, csv, png);

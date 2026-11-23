%RUN_ALL Chạy lại toàn bộ kiểm thử và thực nghiệm của Chương 4-5.
%   Cách dùng (MATLAB R2025a, tại thư mục experiments):
%       matlab -batch "run_all"
%   Toàn bộ mất khoảng 7-8 giờ trên máy của nhóm (results/env.txt). Mọi lần đo
%   được ghi nối vào results/*.csv; nếu bị ngắt, chạy lại lệnh trên sẽ bỏ qua
%   những phần đã xong. Muốn chạy lại từ đầu thì xóa thư mục results/.
%   Kiểm tra nhanh (một cấu hình nhỏ, ghi vào results_check/):
%       matlab -batch "run_check"
here = fileparts(mfilename('fullpath'));
cd(here); momp_paths();
resDir = fullfile(fileparts(here), 'results');
figDir = fullfile(fileparts(here), 'figures');
if ~isfolder(resDir), mkdir(resDir); end
if ~isfolder(fullfile(resDir,'logs')), mkdir(fullfile(resDir,'logs')); end
maxNumCompThreads(4);                 % cùng số luồng cho mọi thuật toán (ghi trong env.txt)
write_env(4);
t0 = tic;
fprintf('==== 1. Kiểm thử tính đúng (mục 4.5) ====\n');
if ~isfile(fullfile(resDir,'test_units.csv')), test_units; end
if ~isfile(fullfile(resDir,'test_lbmp.csv')), test_lbmp; end
test_lbmp_star(resDir);
if ~isfile(fullfile(resDir,'test_trace_equivalence.csv')), test_trace_equivalence; end
if ~isfile(fullfile(resDir,'test_correctness.csv')), test_correctness; end
test_incremental(resDir);             % bộ máy streaming gia tăng (mục 4.7.4)
fprintf('==== 2. Khởi động JIT: một lần cho mỗi thuật toán ====\n');
warmup_algorithms();
fprintf('==== 3. Đáp án vét cạn (chuẩn đối chiếu của TN1, mọi cấu hình n <= 2^17) ====\n');
bf_reference(resDir);
fprintf('==== 4. Thực nghiệm ====\n');
if ~isfile(fullfile(resDir,'exp0_mass_versions.csv')), exp0_mass_versions(resDir); end
ex_canonical(resDir);                 % số liệu của ví dụ xuyên suốt EOG50 (không đo thời gian)
exp9_stamp_variants(resDir);
exp8_momp_versions(resDir);
exp_eog50(resDir);
illus_momp_trace(resDir);
if ~isfile(fullfile(resDir,'exp6_logging_overhead.csv')), exp6_anytime(resDir); end
exp3_m(resDir);
exp4_noise(resDir);
exp7_real(resDir);
exp2_n(resDir);
if ~isfile(fullfile(resDir,'exp7_mp_stats.csv')), exp7_mp_stats(resDir); end
exp10_streaming(resDir);              % streaming: tính lại cả prefix so với cập nhật gia tăng
fprintf('==== 5. Tổng hợp, ngoại suy, dựng hình ====\n');
if exist('summarize_results','file') == 2, summarize_results(resDir); end
if exist('make_figures','file') == 2, make_figures(resDir, figDir); end
if exist('make_figures_v2','file') == 2, make_figures_v2(resDir, figDir); end
capture_ui(figDir, resDir);           % ảnh màn hình MOMP Lab (sau mọi phép đo thời gian)
fprintf('Hoàn tất run_all sau %.1f phút.\n', toc(t0)/60);

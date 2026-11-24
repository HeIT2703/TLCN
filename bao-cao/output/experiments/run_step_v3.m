function run_step_v3(step)
%RUN_STEP_V3 Chạy một bước của đợt thực nghiệm results_v3 trong một phiên MATLAB riêng.
%   Bộ điều phối run_v3.py gọi lần lượt:  matlab -batch "run_step_v3('exp2_n')"
%   Kết quả ghi vào bao-cao/output/results_v3 (hoặc thư mục trong biến môi trường
%   MOMP_V3_DIR); thư mục results/ của đợt đo trước giữ nguyên.
%   Mỗi bước bỏ qua các lần đo đã có trong CSV, nên chạy lại sau khi bị ngắt sẽ tiếp tục
%   từ chỗ dừng. Chế độ GPU nghiêm ngặt (MOMP_GPU_STRICT=1): lỗi GPU được ghi thành
%   OOM/GPU_ERROR thay vì âm thầm chuyển sang CPU, để cột "thiết bị" luôn đúng.
step = string(step);
here = fileparts(mfilename('fullpath'));
cd(here); momp_paths();
name = getenv('MOMP_V3_DIR'); if isempty(name), name = 'results_v3'; end
resDir = fullfile(fileparts(here), name);
if ~isfolder(resDir), mkdir(resDir); end
if ~isfolder(fullfile(resDir,'logs')), mkdir(fullfile(resDir,'logs')); end
setenv('MOMP_RESDIR', resDir);
setenv('MOMP_GPU_STRICT', '1');
maxNumCompThreads(4);                 % cùng số luồng cho mọi thuật toán (ghi trong env.txt)
fprintf('[run_step_v3] %s bắt đầu %s, kết quả: %s\n', step, string(datetime('now')), resDir);
t0 = tic;
if ~ismember(step, ["env","tests","capture_ui"])
    fprintf('==== Khởi động: một lần cho mỗi thuật toán ====\n');
    warmup_algorithms();
end
switch step
    case "env"
        write_env(4);
    case "tests"
        if ~isfile(fullfile(resDir,'test_units.csv')), test_units; end
        if ~isfile(fullfile(resDir,'test_lbmp.csv')), test_lbmp; end
        if ~isfile(fullfile(resDir,'test_lbmp_star.csv')), test_lbmp_star(resDir); end
        if ~isfile(fullfile(resDir,'test_trace_equivalence.csv')), test_trace_equivalence; end
        if ~isfile(fullfile(resDir,'test_correctness.csv')), test_correctness; end
        if ~isfile(fullfile(resDir,'test_incremental.csv')), test_incremental(resDir); end
    case "exp0_mass_versions"
        if ~isfile(fullfile(resDir,'exp0_mass_versions.csv')), exp0_mass_versions(resDir); end
    case "exp6_anytime"
        if ~isfile(fullfile(resDir,'exp6_logging_overhead.csv')), exp6_anytime(resDir); end
    case "capture_ui"
        % Ảnh màn hình MOMP Lab (sau các phép đo của những bước trước), ghi vào figures_v3.
        capture_ui(fullfile(fileparts(here), 'figures_v3'), resDir);
    case "exp7_mp_stats"
        if ~isfile(fullfile(resDir,'exp7_mp_stats.csv')), exp7_mp_stats(resDir); end
    otherwise
        feval(char(step), resDir);
end
fprintf('[run_step_v3] %s xong sau %.1f phút\n', step, toc(t0)/60);
end

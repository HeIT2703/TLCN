function bench_config(csvFile, spec, T, m, algorithms, opts)
%BENCH_CONFIG Đo thời gian một cấu hình (một chuỗi T, một m) cho nhiều thuật toán.
%   spec : struct mô tả dữ liệu (dataset, seed, param, first) để ghi vào CSV.
%   algorithms : mảng string, ví dụ ["momp_v9","mpx_full","stomp","stamp"].
%   opts.runs   : containers.Map tên thuật toán -> số lần đo cố định
%                 (không có thì theo quy tắc: lần đo đầu < 10 s thì đo 5 lần, ngược lại 3 lần).
%   opts.logDir : thư mục lưu log anytime (.mat) của từng lần đo.
%   Quy trình đo (mục 5.1.5): tic/toc bao trọn lời gọi thuật toán (bên trong
%   motifdemo.runAlgorithm hoặc run_mpx_full); không tính thời gian sinh dữ
%   liệu, vẽ hình hay ghi file. Mỗi lần đo được nối ngay vào csvFile; chạy lại
%   run_all sẽ bỏ qua các lần đo đã có (tiếp tục được nếu bị ngắt giữa chừng).
if nargin < 6, opts = struct; end
if ~isfield(opts,'logDir'), opts.logDir = ""; end
if ~isfield(opts,'runs'), opts.runs = containers.Map(); end
[doneCount, firstTime] = readDone(csvFile);
for a = algorithms
    key = makeKey(spec.dataset, spec.seed, spec.param, numel(T), m, a);
    have = 0; t1 = NaN;
    if isKey(doneCount, key), have = doneCount(key); t1 = firstTime(key); end
    if isKey(opts.runs, char(a)), nPlanned = opts.runs(char(a));
    elseif have >= 1, nPlanned = 3 + 2*(t1 < 10);
    else, nPlanned = NaN;
    end
    run = have;
    while isnan(nPlanned) || run < nPlanned
        run = run + 1;
        r = runOne(T, m, a);
        if isnan(nPlanned), nPlanned = 3 + 2*(r.runtime < 10); end
        [pr, rounds] = pruneInfo(r);
        row = {string(spec.dataset), spec.seed, spec.param, spec.first, numel(T), m, a, run, ...
            r.runtime, r.pair(1), r.pair(2), r.distance, pr, rounds, 0, maxNumCompThreads, ...
            string(datetime('now','Format','yyyy-MM-dd HH:mm:ss'))};
        appendRow(csvFile, row);
        if opts.logDir ~= "", logSave(opts.logDir, spec, numel(T), m, a, run, r); end
        fprintf('  %-9s run %d/%d: %9.3f s  (%d,%d) d=%.8f prune=%.4f\n', a, run, nPlanned, ...
            r.runtime, r.pair, r.distance, pr);
    end
end
end

function key = makeKey(dataset, seed, param, n, m, a)
key = sprintf('%s|%g|%g|%d|%d|%s', dataset, seed, param, n, m, a);
end

function r = runOne(T, m, a)
if a == "mpx_full"
    r = run_mpx_full(T, m);
    r.detail = struct; r.trace = {};
else
    r = motifdemo.runAlgorithm(T, m, a);
end
end

function [pr, rounds] = pruneInfo(r)
pr = NaN; rounds = NaN;
if isfield(r,'detail') && isfield(r.detail,'history')
    h = r.detail.history;
    rounds = size(h,1);
    if h(end,1) == 1
        pr = 1 - h(end,2)/r.n;            % tỷ lệ cắt tỉa sau mức 2-to-1 (đầu vào của bước MP chính xác)
    else
        pr = 1;                            % mọi vị trí đã bị cắt trước bước cuối
    end
end
end

function [cnt, first] = readDone(csvFile)
cnt = containers.Map(); first = containers.Map();
if ~isfile(csvFile), return; end
t = readtable(csvFile, 'TextType','string', 'Delimiter', ',');
for k = 1:height(t)
    key = makeKey(t.dataset(k), t.seed(k), t.param(k), t.n(k), t.m(k), t.algorithm(k));
    if isKey(cnt,key), cnt(key) = cnt(key) + 1; else, cnt(key) = 1; end
    if t.run(k) == 1, first(key) = t.time_s(k); end
    if ~isKey(first,key), first(key) = t.time_s(k); end
end
end

function appendRow(csvFile, row)
header = 'dataset,seed,param,first,n,m,algorithm,run,time_s,motif_i,motif_j,motif_dist,prune_rate_final,rounds,extrapolated,threads,timestamp';
newFile = ~isfile(csvFile);
fid = fopen(csvFile, 'a', 'n', 'UTF-8');
if newFile, fprintf(fid, '%s\n', header); end
fprintf(fid, '%s,%g,%.10g,%d,%d,%d,%s,%d,%.6f,%d,%d,%.12f,%.6f,%g,%d,%d,%s\n', row{1}, row{2}, row{3}, row{4}, row{5}, ...
    row{6}, row{7}, row{8}, row{9}, row{10}, row{11}, row{12}, row{13}, row{14}, row{15}, row{16}, row{17});
fclose(fid);
end

function logSave(logDir, spec, n, m, a, run, r)
if ~isfolder(logDir), mkdir(logDir); end
f = fullfile(logDir, sprintf('%s_s%g_p%g_n%d_m%d_%s_run%d.mat', spec.dataset, spec.seed, spec.param, n, m, a, run));
trace = {}; history = []; %#ok<NASGU>
if isfield(r,'trace'), trace = r.trace; end %#ok<NASGU>
if isfield(r,'detail') && isfield(r.detail,'history'), history = r.detail.history; end %#ok<NASGU>
runtime = r.runtime; pair = r.pair; distance = r.distance; algorithmDistance = r.algorithmDistance; %#ok<NASGU>
save(f, 'trace', 'history', 'runtime', 'pair', 'distance', 'algorithmDistance');
end

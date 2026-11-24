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
%   Bổ sung cho lần chạy 15 giờ (results_v3):
%     - heartbeat.json: lần đo đang chạy (bộ giám sát run_v3.py đọc để áp timeout và đo RAM);
%     - run_status.csv: TIMEOUT/OOM/GPU_ERROR; thuật toán đã hỏng ở n thì bỏ qua mọi n lớn hơn
%       của cùng (dữ liệu, m, thuật toán);
%     - run_details.csv: thiết bị, thời gian chép dữ liệu/tính toán/chuẩn bị, VRAM đỉnh,
%       số cặp đồng hạng của Baseline.
if nargin < 6, opts = struct; end
if ~isfield(opts,'logDir'), opts.logDir = ""; end
if ~isfield(opts,'runs'), opts.runs = containers.Map(); end
[doneCount, firstTime] = readDone(csvFile);
resDir = fileparts(csvFile);
blocked = readBlocked(resDir);
for a = algorithms
    key = makeKey(spec.dataset, spec.seed, spec.param, numel(T), m, a);
    bkey = sprintf('%s|%g|%g|%d|%s', spec.dataset, spec.seed, spec.param, m, a);
    if isKey(blocked, bkey) && numel(T) >= blocked(bkey)
        fprintf('  %-12s bỏ qua: đã TIMEOUT/OOM ở n = %d\n', a, blocked(bkey));
        continue;
    end
    have = 0; t1 = NaN;
    if isKey(doneCount, key), have = doneCount(key); t1 = firstTime(key); end
    if isKey(opts.runs, char(a)), nPlanned = opts.runs(char(a));
    elseif have >= 1, nPlanned = 3 + 2*(t1 < 10);
    else, nPlanned = NaN;
    end
    run = have;
    while isnan(nPlanned) || run < nPlanned
        run = run + 1;
        heartbeat(resDir, key, run, "start");
        try
            r = runOne(T, m, a);
        catch e
            if strcmp(e.identifier, 'momp:gpuFailed')
                status = "GPU_ERROR";
                if contains(lower(e.message), "outofmemory") || contains(lower(e.message), "out of memory"), status = "OOM"; end
                appendStatus(resDir, spec, numel(T), m, a, status, NaN, e.message);
                fprintf('  %-12s %s: %s\n', a, status, e.message);
                heartbeat(resDir, key, run, "end");
                break;
            end
            rethrow(e);
        end
        heartbeat(resDir, key, run, "end");
        if isnan(nPlanned), nPlanned = 3 + 2*(r.runtime < 10); end
        [pr, rounds] = pruneInfo(r);
        row = {string(spec.dataset), spec.seed, spec.param, spec.first, numel(T), m, a, run, ...
            r.runtime, r.pair(1), r.pair(2), r.distance, pr, rounds, 0, maxNumCompThreads, ...
            string(datetime('now','Format','yyyy-MM-dd HH:mm:ss'))};
        appendRow(csvFile, row);
        appendDetails(resDir, spec, numel(T), m, a, run, r);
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
elseif a == "mpx_gpu_full"
    r = run_mpx_gpu_full(T, m); r.trace = {};
elseif a == "diag_gpu"
    r = run_diag_gpu(T, m); r.trace = {};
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

function heartbeat(resDir, key, run, phase)
% Bộ giám sát (run_v3.py) đọc file này để biết lần đo nào đang chạy và từ khi nào.
hb = struct('key', key, 'run', run, 'phase', phase, 'unix', posixtime(datetime('now','TimeZone','UTC')), ...
    'pid', feature('getpid'));
fid = fopen(fullfile(resDir, 'heartbeat.json'), 'w', 'n', 'UTF-8');
if fid > 0, fprintf(fid, '%s', jsonencode(hb)); fclose(fid); end
end

function blocked = readBlocked(resDir)
% (dữ liệu|seed|param|m|thuật toán) -> n nhỏ nhất đã TIMEOUT/OOM/GPU_ERROR/CRASH.
blocked = containers.Map();
f = fullfile(resDir, 'run_status.csv');
if ~isfile(f), return; end
t = readtable(f, 'TextType', 'string', 'Delimiter', ',');
for k = 1:height(t)
    if ~ismember(t.status(k), ["TIMEOUT","OOM","GPU_ERROR","CRASH"]), continue; end
    b = sprintf('%s|%g|%g|%d|%s', t.dataset(k), t.seed(k), t.param(k), t.m(k), t.algorithm(k));
    if ~isKey(blocked, b) || t.n(k) < blocked(b), blocked(b) = t.n(k); end
end
end

function appendStatus(resDir, spec, n, m, a, status, elapsed, message)
f = fullfile(resDir, 'run_status.csv');
newFile = ~isfile(f);
fid = fopen(f, 'a', 'n', 'UTF-8');
if newFile, fprintf(fid, 'dataset,seed,param,n,m,algorithm,status,elapsed_s,message,timestamp\n'); end
msg = regexprep(char(message), '[,\r\n"]', ' ');
fprintf(fid, '%s,%g,%.10g,%d,%d,%s,%s,%.1f,%s,%s\n', spec.dataset, spec.seed, spec.param, n, m, a, status, ...
    elapsed, msg(1:min(end,200)), string(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fclose(fid);
end

function appendDetails(resDir, spec, n, m, a, run, r)
% Thiết bị và thời gian theo pha của lần đo (GPU: chép dữ liệu / tính toán / chép về / chuẩn bị CPU).
device = "cpu"; prep = NaN; h2d = NaN; compute = NaN; d2h = NaN; gpuCalls = NaN; cpuCalls = NaN;
vram = NaN; ties = NaN; second = NaN; fallback = "";
d = struct; if isfield(r, 'detail') && isstruct(r.detail), d = r.detail; end
if isfield(d, 'device') && isfield(d, 'timing')               % Baseline MASS v1
    device = string(d.device); ties = d.tieCount; second = d.secondDist; fallback = string(d.fallback);
    if device == "gpu"
        h2d = d.timing.h2d; compute = d.timing.compute; d2h = d.timing.d2h; vram = d.timing.vram;
    end
elseif isfield(d, 'gpu')
    g = d.gpu;
    if isfield(g, 'gpuCalls')                                  % MOMP v9 GPU
        gpuCalls = g.gpuCalls; cpuCalls = g.cpuCalls; device = "gpu";
        if g.gpuCalls == 0, device = "cpu"; end
        h2d = g.h2d; compute = g.compute; d2h = g.d2h; prep = g.prep; vram = g.vram; fallback = string(g.reason);
    else                                                       % MPX GPU, vét cạn GPU
        device = string(g.device); h2d = g.h2d; compute = g.compute; d2h = g.d2h; prep = g.prep; vram = g.vram;
        if isfield(g, 'reason'), fallback = string(g.reason); end
    end
end
f = fullfile(resDir, 'run_details.csv');
newFile = ~isfile(f);
fid = fopen(f, 'a', 'n', 'UTF-8');
if newFile
    fprintf(fid, 'dataset,seed,param,n,m,algorithm,run,device,time_s,prep_s,h2d_s,compute_s,d2h_s,gpu_calls,cpu_calls,vram_peak_mb,tie_count,second_dist,fallback,timestamp\n');
end
if run == 1 && isfield(d, 'tiePairs') && size(d.tiePairs, 1) > 1      % cặp đồng hạng của Baseline
    tf = fullfile(resDir, 'baseline_ties.csv');
    newTies = ~isfile(tf);
    ft = fopen(tf, 'a', 'n', 'UTF-8');
    if newTies, fprintf(ft, 'dataset,seed,param,n,m,algorithm,tie_i,tie_j,tie_tol,truncated\n'); end
    for q = 1:size(d.tiePairs, 1)
        fprintf(ft, '%s,%g,%.10g,%d,%d,%s,%d,%d,%.3e,%d\n', spec.dataset, spec.seed, spec.param, n, m, a, ...
            d.tiePairs(q,1), d.tiePairs(q,2), d.tieTol, d.tieTruncated);
    end
    fclose(ft);
end
fb = regexprep(char(fallback), '[,\r\n"]', ' ');
fprintf(fid, '%s,%g,%.10g,%d,%d,%s,%d,%s,%.6f,%.6f,%.6f,%.6f,%.6f,%g,%g,%.1f,%g,%.12g,%s,%s\n', spec.dataset, spec.seed, ...
    spec.param, n, m, a, run, device, r.runtime, prep, h2d, compute, d2h, gpuCalls, cpuCalls, vram, ties, second, ...
    fb(1:min(end,120)), string(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fclose(fid);
end

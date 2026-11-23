function exp10_streaming(resDir, parts)
%EXP10_STREAMING Streaming trong MOMP Lab: tính lại cả prefix (trước) so với cập nhật gia tăng (sau).
%   Dữ liệu: EOG50 (50 Hz theo tên tệp và bài báo) và MIT-BIH 100 (360 Hz), m = 512,
%   phát lần lượt từng mẫu của đoạn đầu 2^16 mẫu.
%   Phần "engine"   (exp10_engine.csv): bộ máy gia tăng motifdemo.IncrementalMotif
%       nhận từng mẫu; ghi chi phí mỗi mẫu (trung vị, p95, lớn nhất) trong 256 mẫu
%       cuối trước mỗi mốc n = 1024, 4096, 16384, 65536; tổng thời gian; motif tại
%       mốc so với đáp án vét cạn; số lần tính lại chống trôi và độ trôi lớn nhất.
%       Đo hai chế độ: chỉ Top-1 (P3) và có duy trì cả Matrix Profile (P4).
%   Phần "recompute" (exp10_recompute.csv, định dạng đo thô chung): cách cũ của chế
%       độ worker tính lại toàn bộ prefix mỗi lượt; đây là chi phí một lượt ở mỗi mốc n
%       với MOMP v9, MPX và STOMP (quy tắc 3/5 lần).
%   Phần "ui"       (exp10_ui.csv): chạy thật giao diện ở hai chế độ (worker / gia
%       tăng) trên cùng chuỗi nhỏ, đo thời điểm có kết quả exact đầu tiên và độ trễ
%       từ lúc prefix đến tới lúc có kết quả. Chế độ worker khởi động một MATLAB con,
%       nên phần này chạy sau cùng, khi không còn phép đo nào khác.
%   parts: tập con của ["engine","recompute","ui"] (mặc định cả ba).
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
if nargin < 2, parts = ["engine","recompute","ui"]; end
root = momp_paths(); addpath(root); maxNumCompThreads(4);
sets = struct('key',{"EOG50","MITDB100"},'fs',{50,360});
m = 512; N = 2^16; marks = [1024 4096 16384 65536]; tail = 256;
BF = table();
f = fullfile(resDir,'bf_reference.csv');
if isfile(f), BF = readtable(f,'TextType','string','Delimiter',','); end

if any(parts == "engine")
    out = fullfile(resDir,'exp10_engine.csv');
    if isfile(out), delete(out); end
    fid = fopen(out,'w','n','UTF-8');
    fprintf(fid,['dataset,fs,m,mode,n,per_sample_median_ms,per_sample_p95_ms,per_sample_max_ms,' ...
        'cumulative_s,best,bf_dist,abs_err,same_pair,bf_source,resyncs,max_drift,budget_ms\n']);
    profileErr = {};
    for s = sets
        T = load_star_dataset(s.key, N, 1);
        warm = motifdemo.IncrementalMotif(m, 4096, TrackProfile=true); warm.append(T(1:4096));  % JIT
        for mode = ["top1","profile"]
            e = motifdemo.IncrementalMotif(m, N, TrackProfile=(mode=="profile"));
            cost = zeros(N,1);
            for k = 1:N
                t0 = tic; e.append(T(k)); cost(k) = toc(t0);
                if any(k == marks)
                    w = cost(k-tail+1:k)*1000;
                    [bd, bi, bj, src] = reference(BF, s.key, T(1:k), k, m);
                    same = double(isequal(sort(e.Pair), [bi bj]));
                    fprintf(fid,'%s,%g,%d,%s,%d,%.6f,%.6f,%.6f,%.6f,%.12f,%.12f,%.3e,%d,%s,%d,%.3e,%.4f\n', ...
                        s.key, s.fs, m, mode, k, median(w), prctile(w,95), max(w), sum(cost(1:k)), ...
                        e.Best, bd, abs(e.Best-bd), same, src, e.Resyncs, e.MaxDrift, 1000/s.fs);
                    fprintf('[exp10] %-8s %-7s n=%6d  median %.3f ms  p95 %.3f ms  d=%.8f  |err|=%.1e\n', ...
                        s.key, mode, k, median(w), prctile(w,95), e.Best, abs(e.Best-bd));
                end
            end
            if mode == "profile"                       % P4: cả Matrix Profile so với MPX ở n = 2^16
                r = run_mpx_full(T, m); P = e.profile(); Q = r.profile(:); ok = isfinite(P) & isfinite(Q);
                profileErr(end+1,:) = {s.key, N, m, max(abs(P(ok) - Q(ok))), sum(isfinite(P) ~= isfinite(Q))}; %#ok<AGROW>
            end
        end
    end
    fclose(fid);
    writetable(cell2table(profileErr,'VariableNames',{'dataset','n','m','max_abs_err_vs_mpx','finite_mismatch'}), ...
        fullfile(resDir,'exp10_profile_check.csv'));
end

if any(parts == "recompute")
    csv = fullfile(resDir,'exp10_recompute.csv');
    for s = sets
        T = load_star_dataset(s.key, N, 1);
        spec = struct('dataset',s.key,'seed',NaN,'param',NaN,'first',1);
        for n = marks
            fprintf('[exp10] tính lại cả prefix: %s n = %d\n', s.key, n);
            for a = ["momp_v9","mpx_full","stomp"]
                try
                    bench_config(csv, spec, T(1:n), m, a, struct());
                catch err                               % ví dụ m = n/2 quá sát giới hạn của một bản
                    fprintf(2, '[exp10] %s n = %d: %s\n', a, n, err.message);
                    logError(resDir, s.key, n, m, a, err.message);
                end
            end
        end
    end
end

if any(parts == "ui")
    uiCompare(resDir, root);
end
end

function [d, i, j, src] = reference(BF, key, T, n, m)
% Đáp án vét cạn: lấy từ bf_reference.csv nếu có, ngược lại tính trực tiếp.
src = "bf_reference";
if ~isempty(BF)
    k = find(BF.dataset==key & BF.n==n & BF.m==m, 1);
    if ~isempty(k), d = BF.bf_dist(k); i = BF.bf_i(k); j = BF.bf_j(k); return; end
end
[~, pair] = brute_force_motif(T, m); src = "vet_can_truc_tiep";
i = pair(1); j = pair(2);
d = norm(motifdemo.normalize(T(i:i+m-1)) - motifdemo.normalize(T(j:j+m-1)));
end

function uiCompare(resDir, root)
% Cùng chuỗi, cùng nhịp phát, hai chế độ streaming của giao diện.
n = 600; m = 64; interval = 0.05; algorithm = "stomp";
T = load_star_dataset("EOG50", n, 1);
oracle = brute_force_motif(T, m);
out = fullfile(resDir,'exp10_ui.csv');
fid = fopen(out,'w','n','UTF-8');
fprintf(fid,['mode,algorithm,n,m,interval_s,first_pair_sample,first_result_s,data_ready_s,' ...
    'published,lag_median_s,lag_p95_s,lag_max_s,final_n,final_dist,oracle_dist,abs_err,wall_s\n']);
for mode = ["worker","incremental"]
    before = dir(fullfile(root,'results','tp*'));
    app = run_motif_demo(Visible="off"); cleanup = onCleanup(@() app.close());
    app.Mode.Value = 'single'; app.onMode();
    app.Family.Value = 'STOMP'; app.onFamily(); app.Version.Value = char(algorithm);
    app.M.Value = m; app.T = T;
    app.Metadata.first = 1; app.Metadata.last = n; app.Metadata.n = n; app.Metadata.originalN = 180000;
    app.Metadata.label = "EOG one hour 50 Hz";
    app.StreamToggle.Value = true; app.onStreamToggle();
    app.StreamEngine.Value = char(mode); app.StreamInterval.Value = interval;
    started = tic; app.startRun(); first = NaN; lags = []; seen = [];
    while app.Running && toc(started) < 600
        drawnow; pause(0.01);
        r = app.Results{1};
        if ~isempty(r) && isfield(r,'n') && ~ismember(r.n, seen)
            if isnan(first), first = toc(started); end
            seen(end+1) = r.n; %#ok<AGROW>
            if mode == "incremental", lags(end+1) = r.streamComputedAt - r.streamSnapshotAt; end %#ok<AGROW>
        end
    end
    wall = toc(started);
    final = app.Results{1};
    if mode == "worker"
        % Mỗi lượt worker lưu một frame; độ trễ = lúc có kết quả - lúc prefix đến.
        files = dir(fullfile(app.RunFolder,'frame_*_job_*.mat')); seen = [];
        for k = 1:numel(files)
            S = load(fullfile(files(k).folder, files(k).name), 'result');
            lags(end+1) = S.result.streamComputedAt - S.result.streamSnapshotAt; %#ok<AGROW>
            seen(end+1) = S.result.n; %#ok<AGROW>
        end
    end
    need = m + floor(m/2) + 1; if mode == "worker", need = 2*m; end
    [lagMed, lagP95, lagMax] = lagStats(lags);
    fprintf(fid,'%s,%s,%d,%d,%g,%d,%.3f,%.3f,%d,%.4f,%.4f,%.4f,%d,%.10f,%.10f,%.3e,%.2f\n', ...
        mode, algorithm, n, m, interval, need, first, need*interval, numel(unique(seen)), lagMed, ...
        lagP95, lagMax, final.n, final.distance, oracle, abs(final.distance-oracle), wall);
    fprintf('[exp10-ui] %-11s kết quả đầu %.2f s (dữ liệu đủ lúc %.2f s), %d lượt, trễ trung vị %.3f s\n', ...
        mode, first, need*interval, numel(unique(seen)), lagMed);
    clear cleanup
    % Thư mục tạm của lượt worker do chính phép đo này tạo ra.
    after = dir(fullfile(root,'results','tp*'));
    for k = find(~ismember({after.name}, {before.name}))
        rmdir(fullfile(after(k).folder, after(k).name), 's');
    end
end
fclose(fid);
end

function [md, p95, mx] = lagStats(x)
if isempty(x), md = NaN; p95 = NaN; mx = NaN; return; end
md = median(x); p95 = prctile(x, 95); mx = max(x);
end

function logError(resDir, key, n, m, a, message)
f = fullfile(resDir, 'exp10_errors.csv'); newFile = ~isfile(f);
fid = fopen(f, 'a', 'n', 'UTF-8');
if newFile, fprintf(fid, 'dataset,n,m,algorithm,message\n'); end
fprintf(fid, '%s,%d,%d,%s,"%s"\n', key, n, m, a, strrep(message, '"', ''''));
fclose(fid);
end

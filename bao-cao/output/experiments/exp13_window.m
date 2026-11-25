function exp13_window(resDir)
%EXP13_WINDOW Streaming cửa sổ trượt (giới hạn N mẫu gần nhất) của bộ máy gia tăng.
%   Ghi results_v3/exp13_window.csv (chi phí mỗi mẫu, bộ nhớ), exp13_window_trace.csv (theo khối
%   10.000 mẫu) và exp13_window_check.csv
%   (đối chiếu cặp motif của cửa sổ với đáp án tại các mốc kiểm tra).
%   Cấu hình:
%     - MITDB100 (ECG 360 Hz, cả bản ghi 650.000 mẫu), m = 512, W = 10.000 và 100.000:
%       phát lại toàn bộ bản ghi; đáp án ở mốc kiểm tra = Brute Force trên đúng W mẫu của
%       cửa sổ (đợt đo 24/11 dùng Baseline MASS v1 GPU; kiểm lại bằng exp13_window_bfcheck.m).
%     - RW seed 3 dài 1.100.000 mẫu, m = 512, W = 1.000.000: lấp đầy cửa sổ rồi trượt thêm
%       100.000 mẫu; đáp án = vét cạn GPU theo đường chéo trên 1.000.000 mẫu của cửa sổ
%       (Brute Force ở cỡ này cần khoảng 8 GB cho ma trận Z).
%   Thời gian từng mẫu đo bằng tic/toc quanh append (một mẫu mỗi lần gọi), không gồm
%   bước kiểm tra. Bộ nhớ = tổng dung lượng mảng nội bộ của bộ máy (memoryBytes).
csv = fullfile(resDir, 'exp13_window.csv'); chk = fullfile(resDir, 'exp13_window_check.csv');
done = strings(0);
if isfile(csv), t = readtable(csv, 'TextType', 'string', 'Delimiter', ','); done = t.dataset + "|" + string(t.window); end
cfgs = {"MITDB100", 360, 512, 1e4, NaN; "MITDB100", 360, 512, 1e5, NaN; "RW", NaN, 512, 1e6, 1.1e6};
for c = 1:size(cfgs, 1)
    [ds, fs, m, W, len] = cfgs{c,:};
    if any(done == ds + "|" + string(W)), continue; end
    if ds == "RW", T = make_dataset("RW", len, 3); else, T = load_star_dataset(ds, Inf, 1); end
    T = double(T(:)); n = numel(T);
    checks = unique(round([W + (n - W)/2, n]));            % mốc kiểm tra: giữa đoạn trượt và cuối dòng
    if W >= n, checks = n; end
    fprintf('[exp13] %s n=%d m=%d W=%d, kiểm tra tại %s\n', ds, n, m, W, mat2str(checks));
    e = motifdemo.IncrementalMotif(m, Inf, Window=W);
    cost = zeros(n, 1); bytes0 = NaN; t0 = tic;
    blk = 10000; memTrace = nan(ceil(n/blk), 1);
    for s = 1:n
        a = tic; e.append(T(s)); cost(s) = toc(a);
        if s == min(n, W), bytes0 = e.memoryBytes(); end
        if mod(s, blk) == 0 || s == n, memTrace(ceil(s/blk)) = e.memoryBytes(); end
        if any(s == checks)
            r = e.windowRange(); seg = T(r(1):r(2));
            if W >= 1e6, ref = run_diag_gpu(seg, m); refName = "diag_gpu";
            else, ref = motifdemo.runAlgorithm(seg, m, "brute_force"); refName = "brute_force"; end
            refPair = ref.pair + r(1) - 1; got = sort(e.Pair);
            za = motifdemo.normalize(T(got(1):got(1)+m-1)); zb = motifdemo.normalize(T(got(2):got(2)+m-1));
            status = "MISMATCH";
            if isequal(got, refPair), status = "MATCH";
            elseif abs(norm(za-zb) - ref.distance) <= 1e-9*max(1, ref.distance), status = "TIE"; end
            appendCsv(chk, 'dataset,window,m,sample,window_first,window_last,engine_i,engine_j,engine_dist,ref_algorithm,ref_i,ref_j,ref_dist,ref_time_s,status', ...
                '%s,%d,%d,%d,%d,%d,%d,%d,%.12f,%s,%d,%d,%.12f,%.3f,%s', ds, W, m, s, r(1), r(2), got(1), got(2), ...
                norm(za-zb), refName, refPair(1), refPair(2), ref.distance, ref.runtime, status);
            fprintf('  mẫu %d: cửa sổ [%d,%d] máy (%d,%d) %.6f | %s (%d,%d) %.6f -> %s\n', s, r(1), r(2), got, ...
                norm(za-zb), refName, refPair, ref.distance, status);
        end
    end
    total = toc(t0);
    % Diễn biến theo vị trí trong dòng dữ liệu (khối 10.000 mẫu): chi phí mỗi mẫu và bộ nhớ.
    for b = 1:ceil(n/blk)
        seg = cost((b-1)*blk+1:min(n, b*blk));
        appendCsv(fullfile(resDir, 'exp13_window_trace.csv'), 'dataset,window,m,block_end,median_ms,p95_ms,max_ms,memory_mb', ...
            '%s,%d,%d,%d,%.6f,%.6f,%.6f,%.4f', ds, W, m, min(n, b*blk), 1e3*median(seg), 1e3*prctile(seg, 95), ...
            1e3*max(seg), memTrace(b)/2^20);
    end
    steady = cost(min(n, W+1):n); if isempty(steady), steady = cost(ceil(n/2):n); end
    appendCsv(csv, 'dataset,fs,m,window,n,per_sample_median_ms,per_sample_p95_ms,per_sample_max_ms,steady_samples,budget_ms,memory_mb_full,memory_mb_end,compactions,resyncs,max_drift,wall_s', ...
        '%s,%g,%d,%d,%d,%.6f,%.6f,%.6f,%d,%.4f,%.3f,%.3f,%d,%d,%.3e,%.1f', ds, fs, m, W, n, 1e3*median(steady), ...
        1e3*prctile(steady, 95), 1e3*max(steady), numel(steady), 1e3/fs, bytes0/2^20, e.memoryBytes()/2^20, ...
        e.Compactions, e.Resyncs, e.MaxDrift, total);
    fprintf('  W=%d: trung vị %.3f ms/mẫu, p95 %.3f ms, bộ nhớ %.1f MB (không đổi: %d), %.0f s\n', W, ...
        1e3*median(steady), 1e3*prctile(steady,95), e.memoryBytes()/2^20, e.memoryBytes()==bytes0, total);
end
end

function appendCsv(f, header, fmt, varargin)
newFile = ~isfile(f);
fid = fopen(f, 'a', 'n', 'UTF-8');
if newFile, fprintf(fid, '%s\n', header); end
fprintf(fid, [fmt '\n'], varargin{:});
fclose(fid);
end

function exp13_window_bfcheck(resDir)
%EXP13_WINDOW_BFCHECK Kiểm lại các mốc kiểm tra của chế độ cửa sổ trượt bằng Brute Force (25/11/2026).
%   Đợt đo exp13_window (24/11/2026) đối chiếu cặp motif của cửa sổ với Baseline MASS v1 (GPU) – thuật
%   toán nay đã bỏ khỏi hệ thống. Script này đọc exp13_window_check.csv, lấy lại đúng đoạn
%   [window_first, window_last] của từng mốc (W < 10^6) và chạy Brute Force (motifdemo.runAlgorithm
%   "brute_force") trên đoạn đó; so cặp của bộ máy (engine_i, engine_j) với cặp Brute Force.
%   Không đo lại bộ máy gia tăng. Đầu ra: exp13_window_check_bf.csv.
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results_v3'); end
momp_paths(); maxNumCompThreads(4);
C = readtable(fullfile(resDir,'exp13_window_check.csv'),'TextType','string','Delimiter',',');
C = C(C.window < 1e6, :);
out = fullfile(resDir,'exp13_window_check_bf.csv');
fid = fopen(out,'w','n','UTF-8');
fprintf(fid,'dataset,window,m,sample,window_first,window_last,engine_i,engine_j,engine_dist,bf_i,bf_j,bf_dist,bf_time_s,status\n');
cache = struct;
for k = 1:height(C)
    ds = C.dataset(k);
    if ~isfield(cache, ds), cache.(ds) = double(reshape(load_star_dataset(ds, Inf, 1),[],1)); end
    T = cache.(ds);
    a = C.window_first(k); b = C.window_last(k); m = C.m(k);
    r = motifdemo.runAlgorithm(T(a:b), m, "brute_force");
    bfPair = sort(r.pair) + a - 1; got = sort([C.engine_i(k) C.engine_j(k)]);
    status = "MISMATCH";
    if isequal(got, bfPair), status = "MATCH";
    elseif abs(C.engine_dist(k) - r.distance) <= 1e-9*max(1, r.distance), status = "TIE"; end
    fprintf(fid,'%s,%d,%d,%d,%d,%d,%d,%d,%.12f,%d,%d,%.12f,%.3f,%s\n', ds, C.window(k), m, C.sample(k), a, b, ...
        got(1), got(2), C.engine_dist(k), bfPair(1), bfPair(2), r.distance, r.runtime, status);
    fprintf('[bfcheck] %s W=%d mẫu %d: máy (%d,%d) | BF (%d,%d) %.9f -> %s (%.1f s)\n', ds, C.window(k), ...
        C.sample(k), got, bfPair, r.distance, status, r.runtime);
end
fclose(fid);
end

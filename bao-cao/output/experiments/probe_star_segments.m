%PROBE_STAR_SEGMENTS Khảo sát nhanh đoạn đầu dài 2^16 của từng bộ ★ (Giai đoạn 2).
%   Ghi: số mẫu, NaN, tỷ lệ cửa sổ hằng với m = 512, thời gian MOMP một lần.
momp_paths();
outRes = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results');
[~, L] = load_star_dataset("list");
rows = {};
for k = 1:numel(L)
    [T, info] = load_star_dataset(L(k).key, 2^16, 1);
    m = 512;
    changes = [0; cumsum(diff(T) ~= 0)];
    constFrac = mean(~(changes(m:end) - changes(1:end-m+1) > 0));
    t = NaN; pr = NaN; pair = [NaN NaN]; d = NaN; msg = "";
    try
        r = motifdemo.runAlgorithm(T, m, "momp_v9");
        t = r.runtime; h = r.detail.history; pr = 1 - h(end,2)/numel(T); pair = r.pair; d = r.distance;
    catch ME
        msg = string(ME.message);
    end
    rows(end+1,:) = {L(k).key, info.totalN, info.n, info.nanCount, constFrac, t, pr, pair(1), pair(2), d, msg}; %#ok<SAGROW>
    fprintf('%-10s N=%9d n=%6d NaN=%d hằng=%.3f MOMP t=%.2f prune=%.3f (%d,%d) d=%.4f %s\n', ...
        L(k).key, info.totalN, info.n, info.nanCount, constFrac, t, pr, pair, d, msg);
end
tbl = cell2table(rows,'VariableNames',{'key','total_n','n','nan_count','const_window_frac','momp_time_s','prune_rate','motif_i','motif_j','motif_dist','error'});
writetable(tbl, fullfile(outRes,'pilot_star_segments.csv'));

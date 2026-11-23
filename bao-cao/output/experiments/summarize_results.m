function summarize_results(resDir)
%SUMMARIZE_RESULTS Tổng hợp các lần đo thô thành bảng số liệu cho Chương 5.
%   Đọc results/exp*.csv (mỗi dòng là một lần đo) và ghi:
%   - summary_exp2_n.csv, fit_exp2.csv  : thời gian theo n, ngoại suy (*)
%   - summary_exp3_m.csv                : thời gian theo m
%   - summary_exp4_noise.csv            : nhiễu và các trường hợp xấu
%   - summary_exp7_real.csv             : dữ liệu thực tế ★ (+ trung bình nhân)
%   - summary_exp2e_n.csv, fit_exp2e.csv, summary_exp3e_m.csv : ví dụ xuyên suốt EOG50
%   - summary_exp8_momp_versions.csv    : các phiên bản MOMP (tỷ lệ thời gian so với v9)
%   - summary_exp9_stamp_variants.csv   : STAMP gốc và tìm vét cạn bằng MASS V2/V3/V4
%   - summary_exp0_mass.csv             : sai số và thời gian các bản MASS (tổng hợp theo bản)
%   - exp1_correctness.csv              : đối chiếu (i, j, d) với đáp án vét cạn
%                                         (bf_reference.csv); n > 2^17 dùng STOMP/MPX
%   - exp5_cost_model.csv               : tỷ lệ cắt tỉa và speedup so với mô hình chi phí
%   - summary_exp6_overhead.csv         : chi phí ghi log anytime
%   - summary_exp6_anytime.csv          : thời điểm đạt motif cuối cùng
%   Thời gian báo cáo là TRUNG VỊ các lần đo, kèm min-max. Speedup =
%   t(thuật toán so sánh)/t(MOMP) trên cùng dữ liệu; tổng hợp nhiều bộ dùng
%   trung bình nhân. Số ngoại suy có cột extrapolated = 1 và được đánh dấu (*).
%% ---------------- Thực nghiệm 2: theo n ----------------
R2 = readRuns(fullfile(resDir,'exp2_n.csv'));
S2 = aggregate(R2);
% Ngoại suy: STOMP, MPX theo c*n^2; STAMP theo c*n^2*log2(n); c fit theo log từ mọi điểm đo thật
models = struct('stomp',@(n) n.^2, 'mpx_full',@(n) n.^2, 'stamp',@(n) n.^2.*log2(n));
fitRows = {};
nGrid = 2.^(14:20)';
ext = S2([],:);
for a = ["stomp","mpx_full","stamp"]
    s = S2(S2.algorithm==a & S2.runs >= 3, :);         % chỉ dùng điểm có đủ 3 lần đo
    f = models.(char(a));
    c = exp(mean(log(s.median_s) - log(f(s.n))));
    p = polyfit(log2(s.n), log2(s.median_s), 1);       % độ dốc log-log
    resid = max(abs(log(s.median_s) - log(c*f(s.n))));
    fitRows(end+1,:) = {a, func2str(f), c, p(1), height(s), min(s.n), max(s.n), exp(resid)-1}; %#ok<AGROW>
    for n = nGrid'
        if ~any(S2.algorithm==a & S2.n==n)              % chưa có lần đo thật nào ở n này
            row = S2(1,:); row.algorithm = a; row.n = n; row.runs = 0;
            row.median_s = c*f(n); row.min_s = NaN; row.max_s = NaN; row.extrapolated = 1;
            row.motif_i = NaN; row.motif_j = NaN; row.motif_dist = NaN; row.prune_rate = NaN; row.rounds = NaN;
            ext = [ext; row]; %#ok<AGROW>
        end
    end
end
writetable(cell2table(fitRows,'VariableNames',{'algorithm','model','c','loglog_slope','points','n_min','n_max', ...
    'max_rel_residual'}), fullfile(resDir,'fit_exp2.csv'));
S2 = sortrows([S2; ext], {'n','algorithm'});
S2 = addSpeedups(S2);
writetable(S2, fullfile(resDir,'summary_exp2_n.csv'));

%% ---------------- Thực nghiệm 3: theo m ----------------
R3 = readRuns(fullfile(resDir,'exp3_m.csv'));
S3 = aggregate(R3);
st = S2(S2.algorithm=="stamp" & S2.n==2^16 & S2.extrapolated==0, :);   % STAMP lấy từ exp2 (m = 1024)
if ~isempty(st), S3 = [S3; st(:, S3.Properties.VariableNames)]; end
S3 = addSpeedups(sortrows(S3, {'m','algorithm'}));
writetable(S3, fullfile(resDir,'summary_exp3_m.csv'));

%% ---------------- Thực nghiệm 4: nhiễu ----------------
R4 = readRuns(fullfile(resDir,'exp4_noise.csv'));
S4 = addSpeedups(aggregate(R4));
writetable(S4, fullfile(resDir,'summary_exp4_noise.csv'));

%% ---------------- Thực nghiệm 7: dữ liệu thực tế ----------------
R7 = readRuns(fullfile(resDir,'exp7_real.csv'));
S7 = addSpeedups(aggregate(R7));
mo = S7(S7.algorithm=="momp_v9", :);
gm = @(x) exp(mean(log(x(isfinite(x) & x > 0))));
gRow = {"TRUNG_BINH_NHAN", gm(mo.speedup_vs_mpx), gm(mo.speedup_vs_stomp), gm(mo.speedup_vs_stamp), height(mo)};
writetable(S7, fullfile(resDir,'summary_exp7_real.csv'));
writetable(cell2table(gRow,'VariableNames',{'label','geomean_speedup_vs_mpx','geomean_speedup_vs_stomp', ...
    'geomean_speedup_vs_stamp','datasets'}), fullfile(resDir,'summary_exp7_geomean.csv'));

%% ---------------- Thực nghiệm EOG50 (ví dụ xuyên suốt): theo n và theo m ----------------
R2e = readRuns(fullfile(resDir,'exp2e_n.csv'));
R3e = readRuns(fullfile(resDir,'exp3e_m.csv'));
if ~isempty(R2e)
    S2e = aggregate(R2e); fitE = {}; ext = S2e([],:);
    for a = ["stomp","mpx_full","stamp"]
        s = S2e(S2e.algorithm==a, :);                 % mọi điểm đo thật (STAMP 2^16 chỉ 1 lần)
        if isempty(s), continue; end
        f = models.(char(a));
        c = exp(mean(log(s.median_s) - log(f(s.n))));
        p = [NaN NaN]; if height(s) >= 2, p = polyfit(log2(s.n), log2(s.median_s), 1); end
        fitE(end+1,:) = {a, func2str(f), c, p(1), height(s), min(s.n), max(s.n), ...
            exp(max(abs(log(s.median_s) - log(c*f(s.n)))))-1}; %#ok<AGROW>
        for n = 2.^(14:17)
            if ~any(S2e.algorithm==a & S2e.n==n)
                row = s(1,:); row.n = n; row.runs = 0; row.median_s = c*f(n); row.min_s = NaN; row.max_s = NaN;
                row.extrapolated = 1; row.motif_i = NaN; row.motif_j = NaN; row.motif_dist = NaN;
                row.prune_rate = NaN; row.rounds = NaN; ext = [ext; row]; %#ok<AGROW>
            end
        end
    end
    writetable(cell2table(fitE,'VariableNames',{'algorithm','model','c','loglog_slope','points','n_min','n_max', ...
        'max_rel_residual'}), fullfile(resDir,'fit_exp2e.csv'));
    S2e = addSpeedups(sortrows([S2e; ext], {'n','algorithm'}));
    writetable(S2e, fullfile(resDir,'summary_exp2e_n.csv'));
end
if ~isempty(R3e)
    S3e = aggregate(R3e);
    if ~isempty(R2e)
        st = S2e(S2e.algorithm=="stamp" & S2e.n==2^16 & S2e.extrapolated==0, :);   % STAMP lấy từ exp2e (m = 512)
        if ~isempty(st), S3e = [S3e; st(:, S3e.Properties.VariableNames)]; end
    end
    S3e = addSpeedups(sortrows(S3e, {'m','algorithm'}));
    writetable(S3e, fullfile(resDir,'summary_exp3e_m.csv'));
end

%% ---------------- Đáp án vét cạn (chuẩn đối chiếu của TN1) ----------------
BF = readRuns(fullfile(resDir,'bf_reference.csv'));
bfKey = strings(0);
if ~isempty(BF), bfKey = groupKey(BF, false); end

%% ---------------- Thực nghiệm 8, 9: các phiên bản MOMP, các biến thể STAMP ----------------
R8 = readRuns(fullfile(resDir,'exp8_momp_versions.csv'));
R9 = readRuns(fullfile(resDir,'exp9_stamp_variants.csv'));
for e = {"momp_v9", R8, 'summary_exp8_momp_versions.csv'; "stamp", R9, 'summary_exp9_stamp_variants.csv'}'
    [base, R, file] = e{:};
    if isempty(R), continue; end
    S = aggregate(R);
    S.ratio_to_base = nan(height(S),1); S.bf_dist = S.ratio_to_base; S.abs_err_vs_bf = S.ratio_to_base;
    S.same_pair_as_bf = S.ratio_to_base; S.base = repmat(base, height(S), 1);
    sk = groupKey(S, false);
    for k = 1:height(S)
        j = find(sk == sk(k) & S.algorithm == base, 1);
        if ~isempty(j), S.ratio_to_base(k) = S.median_s(k) / S.median_s(j); end
        b = find(bfKey == sk(k), 1);
        if ~isempty(b)
            S.bf_dist(k) = BF.bf_dist(b); S.abs_err_vs_bf(k) = abs(S.motif_dist(k) - BF.bf_dist(b));
            S.same_pair_as_bf(k) = double(S.motif_i(k)==BF.bf_i(b) && S.motif_j(k)==BF.bf_j(b));
        end
    end
    writetable(S, fullfile(resDir, file));
end

%% ---------------- Thực nghiệm 0: các phiên bản MASS (tổng hợp theo bản) ----------------
f0 = fullfile(resDir,'exp0_mass_versions.csv');
if isfile(f0)
    E = readtable(f0, 'TextType','string');
    E.cfg = E.dataset + "|" + E.prep + "|" + compose('%d',E.n) + "|" + compose('%d',E.m);
    rows = {};
    for p = unique(E.prep)'
        for v = unique(E.version,'stable')'
            g = E(E.prep==p & E.version==v, :);
            ref = E(E.prep==p & E.version=="MASS_V2", :);
            [~, ia, ib] = intersect(g.cfg, ref.cfg);
            ratioV2 = exp(mean(log(g.t_call_median_ms(ia) ./ ref.t_call_median_ms(ib))));
            ok = isfinite(g.bf_median_ms) & g.bf_median_ms > 0;
            speedBF = exp(mean(log(g.bf_median_ms(ok) ./ g.t_call_median_ms(ok))));
            % fastfindNN cần fastfindNNPre: báo cả phần tiền xử lý và tổng 20 truy vấn có tính phần đó.
            rows(end+1,:) = {p, v, height(g), max(g.e_max), median(g.mae), max(g.rmse), max(g.e_rel_max), ...
                sum(g.nn_match), sum(g.queries), ratioV2, speedBF, median(g.t_call_median_ms), ...
                median(g.t_pre_ms), max(g.t_pre_ms), median(g.t_total20_s), max(g.t_total20_s)}; %#ok<AGROW>
        end
    end
    writetable(cell2table(rows,'VariableNames',{'prep','version','configs','e_max_max','mae_median','rmse_max', ...
        'e_rel_max','nn_match','queries','geomean_time_ratio_to_v2','geomean_speedup_vs_bf','t_call_median_of_medians_ms', ...
        't_pre_median_ms','t_pre_max_ms','t_total20_median_s','t_total20_max_s'}), ...
        fullfile(resDir,'summary_exp0_mass.csv'));
end

%% ---------------- Thực nghiệm 1: tính chính xác ----------------
% Chuẩn đối chiếu: đáp án vét cạn (bf_reference.csv) khi cấu hình có trong đó;
% nếu không (n > 2^17) mới dùng STOMP, rồi MPX, và ghi rõ ở cột reference.
C = {};
for e = {"exp2", R2; "exp3", R3; "exp4", R4; "exp7", R7; "exp2e", R2e; "exp3e", R3e; "exp8", R8; "exp9", R9}'
    [name, R] = e{:};
    if isempty(R), continue; end
    gk = groupKey(R, false);
    [~, firstIdx] = unique(gk, 'stable');
    keys = R(firstIdx, {'dataset','seed','param','n','m'});
    for k = 1:height(keys)
        G = R(gk == gk(firstIdx(k)), :);
        b = find(bfKey == gk(firstIdx(k)), 1);
        if ~isempty(b)
            ref = "vet_can"; dref = BF.bf_dist(b); pref = [BF.bf_i(b) BF.bf_j(b)];
        elseif any(G.algorithm=="stomp"), ref = "stomp";
        elseif any(G.algorithm=="mpx_full"), ref = "mpx_full";
        else, ref = "khong_co";
        end
        if ref == "stomp" || ref == "mpx_full"
            g = G(G.algorithm==ref, :); dref = g.motif_dist(1); pref = [g.motif_i(1) g.motif_j(1)];
        end
        for a = unique(G.algorithm, 'stable')'
            ga = G(G.algorithm==a, :);
            if ref == "khong_co"
                C(end+1,:) = {name, keys.dataset(k), keys.seed(k), keys.param(k), keys.n(k), keys.m(k), a, ref, height(ga), ...
                    NaN, NaN, NaN, NaN, NaN, NaN}; %#ok<AGROW>
            else
                err = max(abs(ga.motif_dist - dref));
                same = sum(ga.motif_i==pref(1) & ga.motif_j==pref(2));
                C(end+1,:) = {name, keys.dataset(k), keys.seed(k), keys.param(k), keys.n(k), keys.m(k), a, ref, height(ga), ...
                    sum(abs(ga.motif_dist - dref) < 1e-6), same, err, dref, pref(1), pref(2)}; %#ok<AGROW>
            end
        end
    end
end
writetable(cell2table(C,'VariableNames',{'experiment','dataset','seed','param','n','m','algorithm','reference', ...
    'runs','runs_match_dist','runs_same_pair','max_abs_dist_err','ref_dist','ref_i','ref_j'}), fullfile(resDir,'exp1_correctness.csv'));

%% ---------------- Thực nghiệm 5: mô hình chi phí ----------------
K = {};
for e = {"exp2", S2; "exp3", S3; "exp4", S4; "exp7", S7}'
    [name, S] = e{:};
    mo = S(S.algorithm=="momp_v9" & S.extrapolated==0, :);
    for k = 1:height(mo)
        p = mo.prune_rate(k);
        K(end+1,:) = {name, mo.dataset(k), mo.param(k), mo.n(k), mo.m(k), p, mo.speedup_vs_mpx(k), ...
            mo.mpx_extrapolated(k), 1/(1-p)^2, 0.5/(1-p)^2}; %#ok<AGROW>
    end
end
writetable(cell2table(K,'VariableNames',{'experiment','dataset','param','n','m','prune_rate_2to1', ...
    'speedup_vs_mpx','mpx_extrapolated','model_1_over_1mp2','model_half_1_over_1mp2'}), fullfile(resDir,'exp5_cost_model.csv'));

%% ---------------- Thực nghiệm 6: chi phí ghi log và anytime ----------------
f6 = fullfile(resDir,'exp6_logging_overhead.csv');
if isfile(f6)
    O = readtable(f6, 'TextType','string');
    rows = {};
    for a = unique(O.algorithm)'
        t1 = O.time_s(O.algorithm==a & O.mode=="co_ghi"); t0 = O.time_s(O.algorithm==a & O.mode=="khong_ghi");
        rows(end+1,:) = {a, O.n(find(O.algorithm==a,1)), median(t1), median(t0), median(t1)/median(t0)-1, numel(t1)}; %#ok<AGROW>
    end
    writetable(cell2table(rows,'VariableNames',{'algorithm','n','median_with_log_s','median_without_log_s', ...
        'relative_overhead','runs_per_mode'}), fullfile(resDir,'summary_exp6_overhead.csv'));
end
A = {};
for n = [2^16 2^17]
    for a = ["momp_v9","stamp","stomp","mpx_full"]
        f = fullfile(resDir,'logs','exp2', sprintf('RW_s1_pNaN_n%d_m1024_%s_run1.mat', n, a));
        if ~isfile(f), continue; end
        S = load(f);
        [tFinal, tFirst] = timeToFinal(S, a);
        A(end+1,:) = {n, a, S.runtime, tFinal, tFinal/S.runtime, tFirst}; %#ok<AGROW>
    end
end
if ~isempty(A)
    writetable(cell2table(A,'VariableNames',{'n','algorithm','runtime_s','time_to_final_motif_s', ...
        'fraction_of_runtime','time_first_bsf_s'}), fullfile(resDir,'summary_exp6_anytime.csv'));
end
%% ---------------- Minh họa mục 4.6: cặp motif của từng chuỗi ----------------
I = {};
for f = dir(fullfile(resDir,'logs','illus','*.mat'))'
    S = load(fullfile(f.folder, f.name));
    key = extractBefore(string(f.name), "_m");
    I(end+1,:) = {key, S.m, numel(S.T), S.res.pair(1), S.res.pair(2), S.res.distance, ...
        abs(S.res.pair(2)-S.res.pair(1)), min(S.MP), abs(S.res.distance-min(S.MP))}; %#ok<AGROW>
end
if ~isempty(I)
    writetable(cell2table(I,'VariableNames',{'dataset','m','n','motif_i','motif_j','motif_dist', ...
        'gap','mpx_min_profile','abs_diff_vs_mpx'}), fullfile(resDir,'illus_pairs.csv'));
end
fprintf('Đã tổng hợp kết quả vào %s\n', resDir);
end

%% ======================= hàm phụ =======================
function R = readRuns(f)
if ~isfile(f), R = table(); return; end
R = readtable(f, 'TextType','string', 'Delimiter', ',');
end

function k = groupKey(R, withAlg)
% Khóa nhóm dạng chuỗi (NaN được coi là bằng nhau, khác với unique trên bảng)
k = R.dataset + "|" + compose('%g', R.seed) + "|" + compose('%g', R.param) + "|" + ...
    compose('%d', R.n) + "|" + compose('%d', R.m);
if withAlg, k = k + "|" + R.algorithm; end
end

function tf = isequaln2(a, b)
tf = (a == b) | (isnan(a) & isnan(b));
end

function S = aggregate(R)
if isempty(R), S = table(); return; end
gk = groupKey(R, true);
[~, firstIdx] = unique(gk, 'stable');
keys = R(firstIdx, {'dataset','seed','param','first','n','m','algorithm'});
S = keys;
S.runs = zeros(height(S),1); S.median_s = nan(height(S),1); S.min_s = S.median_s; S.max_s = S.median_s;
S.motif_i = S.median_s; S.motif_j = S.median_s; S.motif_dist = S.median_s;
S.prune_rate = S.median_s; S.rounds = S.median_s; S.extrapolated = zeros(height(S),1);
for k = 1:height(keys)
    g = R(gk == gk(firstIdx(k)), :);
    S.runs(k) = height(g); S.median_s(k) = median(g.time_s); S.min_s(k) = min(g.time_s); S.max_s(k) = max(g.time_s);
    S.motif_i(k) = g.motif_i(1); S.motif_j(k) = g.motif_j(1); S.motif_dist(k) = g.motif_dist(1);
    S.prune_rate(k) = g.prune_rate_final(1); S.rounds(k) = g.rounds(1);
end
end

function S = addSpeedups(S)
% Speedup của MOMP so với từng thuật toán trên cùng (dataset, seed, param, n, m)
S.speedup_vs_mpx = nan(height(S),1); S.speedup_vs_stomp = S.speedup_vs_mpx; S.speedup_vs_stamp = S.speedup_vs_mpx;
S.mpx_extrapolated = zeros(height(S),1); S.stomp_extrapolated = S.mpx_extrapolated; S.stamp_extrapolated = S.mpx_extrapolated;
for k = find(S.algorithm=="momp_v9")'
    same = S.dataset==S.dataset(k) & isequaln2(S.seed,S.seed(k)) & isequaln2(S.param,S.param(k)) & S.n==S.n(k);
    for a = ["mpx_full","stomp","stamp"]
        j = find(same & S.algorithm==a & (S.m==S.m(k) | a=="stamp"), 1);
        if isempty(j), continue; end
        nm = erase(a,"_full");
        S.("speedup_vs_" + nm)(k) = S.median_s(j) / S.median_s(k);
        S.(nm + "_extrapolated")(k) = S.extrapolated(j);
    end
end
end

function [tFinal, tFirst] = timeToFinal(S, a)
% Thời điểm (giây, tính từ lúc bắt đầu thuật toán) bsf đạt đúng khoảng cách cuối cùng.
tFinal = NaN; tFirst = NaN;
final = S.algorithmDistance;
if a == "momp_v9" && ~isempty(S.history)
    h = S.history;                                   % [dsr, còn lại, bsf, giây]
    k = find(abs(h(:,3) - final) <= 1e-9*max(1,final), 1);
    if ~isempty(k), tFinal = h(k,4); end
    k1 = find(isfinite(h(:,3)), 1); if ~isempty(k1), tFirst = h(k1,4); end
    return;
end
if isempty(S.trace), tFinal = S.runtime; tFirst = S.runtime; return; end
t = cellfun(@(e) e.elapsed, S.trace);
d = cellfun(@(e) firstOr(e.distance), S.trace);
k = find(abs(d - final) <= 1e-9*max(1,final), 1);
if ~isempty(k), tFinal = t(k); else, tFinal = S.runtime; end
k1 = find(isfinite(d), 1); if ~isempty(k1), tFirst = t(k1); end
end

function v = firstOr(x)
if isempty(x), v = NaN; else, v = x(1); end
end

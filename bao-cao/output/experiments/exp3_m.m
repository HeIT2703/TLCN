function exp3_m(resDir)
%EXP3_M Thực nghiệm 3 (mục 5.4): thời gian thực thi theo độ dài motif m.
%   Random walk seed 1, n = 2^16, m = 2^7 ... 2^11.
%   MOMP và MPX đo theo quy tắc 3/5 lần; STOMP đo 1 lần mỗi m (thời gian STOMP
%   không phụ thuộc m); STAMP lấy từ exp2 (n = 2^16, m = 1024, cùng chuỗi).
%   Phần 2: thử dsr khởi đầu theo bài báo (m/32) so với mã v9 (64) bằng bản
%   ghi vết momp_v9_trace (một lần mỗi cấu hình, chỉ so số vòng và tỷ lệ cắt tỉa).
csv = fullfile(resDir,'exp3_m.csv'); logDir = fullfile(resDir,'logs','exp3');
n = 2^16; T = make_dataset("RW", n, 1);
spec = struct('dataset',"RW",'seed',1,'param',NaN,'first',1);
mList = 2.^(7:11);
for m = mList
    fprintf('[exp3] n = 2^16, m = %d\n', m);
    bench_config(csv, spec, T, m, ["momp_v9","mpx_full"], struct('logDir',logDir));
    bench_config(csv, spec, T, m, "stomp", struct('logDir',logDir,'runs',containers.Map({'stomp'},{1})));
    % Bổ sung (results_v3): bản GPU; Baseline GPU (đáp án mọi m); Baseline CPU ở hai đầu
    % m = 128 và 2048 để kiểm chứng thời gian MASS v1 hầu như không phụ thuộc m.
    bench_config(csv, spec, T, m, ["momp_v9_gpu","mpx_gpu_full"], struct('logDir',logDir));
    bench_config(csv, spec, T, m, "baseline_mass_v1_gpu", struct('logDir',logDir, ...
        'runs',containers.Map({'baseline_mass_v1_gpu'},{1})));
    if m == mList(1) || m == mList(end)
        bench_config(csv, spec, T, m, "baseline_mass_v1", struct('logDir',logDir,'runs',containers.Map({'baseline_mass_v1'},{1})));
    end
end
% ---- Phần 2: dsr khởi đầu ----
outA = fullfile(resDir,'exp3_dsr_ablation.csv'); outL = fullfile(resDir,'exp3_dsr_levels.csv');
if isfile(outA), return; end
if ~isfolder(logDir), mkdir(logDir); end
rowsA = {}; rowsL = {};
for m = mList
    rates = unique([0, m/32]);                     % 0 = để mã tự chọn (v9: min(64, m/2))
    for r0 = rates
        if r0 == 0, opts = struct; label = "ma_v9"; else, opts = struct('initialRate', r0); label = "m_chia_32"; end
        [res, tr] = run_momp_trace(T, m, opts);
        h = res.detail.history;
        prFinal = 1 - h(end,2)/n;
        rowsA(end+1,:) = {m, label, res.detail.initialDownsampling, size(h,1), prFinal, res.runtime, ...
            res.pair(1), res.pair(2), res.distance}; %#ok<AGROW>
        for k = 1:size(h,1)
            rowsL(end+1,:) = {m, label, h(k,1), h(k,2), 1 - h(k,2)/n, h(k,3), h(k,4)}; %#ok<AGROW>
        end
        fprintf('  m=%4d dsr0=%2d vòng=%d prune=%.4f t=%.2f (%d,%d)\n', m, res.detail.initialDownsampling, ...
            size(h,1), prFinal, res.runtime, res.pair);
        save(fullfile(logDir, sprintf('trace_m%d_%s.mat', m, label)), 'res', 'tr', '-v7.3');
    end
end
writetable(cell2table(rowsA,'VariableNames',{'m','schedule','initial_dsr','rounds','prune_rate_final', ...
    'time_trace_s','motif_i','motif_j','motif_dist'}), outA);
writetable(cell2table(rowsL,'VariableNames',{'m','schedule','dsr','samples_in','fraction_pruned_before', ...
    'bsf','seconds'}), outL);
end

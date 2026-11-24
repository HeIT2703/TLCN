function exp7_real(resDir)
%EXP7_REAL Thực nghiệm 7 (mục 5.8): dữ liệu thực tế - các bộ ★ của MOMP Lab.
%   Mỗi bộ lấy đoạn đầu dài n = 2^16 mẫu (từ mẫu 1), m = 512 chung cho mọi bộ.
%   Hai bộ MIT-BIH (đánh dấu ★ cả thư mục) dùng bản ghi đại diện 100 và 14046.
%   MOMP, MPX: quy tắc 3/5 lần; STOMP: 3 lần; STAMP: 1 lần (O(n^2 log n),
%   không phụ thuộc dữ liệu; dùng thêm để đối chiếu tính chính xác).
csv = fullfile(resDir,'exp7_real.csv'); logDir = fullfile(resDir,'logs','exp7');
n = 2^16; m = 512;
[~, L] = load_star_dataset("list");
info = {};
for k = 1:numel(L)
    [T, inf1] = load_star_dataset(L(k).key, n, 1);
    info(end+1,:) = {L(k).key, L(k).label, L(k).path, L(k).variable, L(k).column, inf1.first, inf1.last, ...
        inf1.totalN, L(k).fs, L(k).source}; %#ok<AGROW>
    spec = struct('dataset',L(k).key,'seed',NaN,'param',NaN,'first',1);
    fprintf('[exp7] %s (%s)\n', L(k).key, L(k).label);
    bench_config(csv, spec, T, m, ["momp_v9","mpx_full"], struct('logDir',logDir));
    bench_config(csv, spec, T, m, "stomp", struct('logDir',logDir,'runs',containers.Map({'stomp'},{3})));
    bench_config(csv, spec, T, m, "stamp", struct('logDir',logDir,'runs',containers.Map({'stamp'},{1})));
    % Bổ sung (results_v3): bản GPU; Baseline MASS v1 trên CPU và GPU (1 lần mỗi bộ).
    bench_config(csv, spec, T, m, ["momp_v9_gpu","mpx_gpu_full"], struct('logDir',logDir));
    bench_config(csv, spec, T, m, "baseline_mass_v1_gpu", struct('logDir',logDir, ...
        'runs',containers.Map({'baseline_mass_v1_gpu'},{1})));
    bench_config(csv, spec, T, m, "baseline_mass_v1", struct('logDir',logDir,'runs',containers.Map({'baseline_mass_v1'},{1})));
end
writetable(cell2table(info,'VariableNames',{'key','label','path','variable','column','first','last', ...
    'total_n','sampling_hz','source'}), fullfile(resDir,'exp7_datasets.csv'));
end

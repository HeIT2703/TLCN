function exp_eog50(resDir)
%EXP_EOG50 Ví dụ xuyên suốt EOG50 trong Chương 5 (bổ sung cho TN2 và TN3).
%   Bộ dữ liệu: EOG one hour 50 Hz (benchmark MOMP), đoạn đầu n mẫu.
%   Phần 1 (theo n, ghi exp2e_n.csv): m = 512, n = 2^14 ... 2^17 (bộ có 180.000 mẫu).
%     MOMP, MPX: quy tắc 3/5 lần mọi n; STOMP: 3 lần tới 2^17;
%     STAMP: 3 lần ở 2^14, 2^15 và 1 lần ở 2^16 (2^17 ngoại suy ở bước tổng hợp).
%   Phần 2 (theo m, ghi exp3e_m.csv): n = 2^16, m = 2^7 ... 2^11.
%     MOMP, MPX: quy tắc 3/5 lần; STOMP: 1 lần mỗi m (thời gian không phụ thuộc m).
%   Log anytime của từng lần đo nằm trong results/logs/exp2e và exp3e.
%   Bổ sung (results_v3): MOMP v9 GPU, MPX GPU (quy tắc 3/5 lần); Baseline MASS v1 CPU
%   (1 lần mỗi n) và GPU (3 lần tới 2^16, 1 lần ở 2^17; 1 lần mỗi m); vét cạn GPU theo
%   đường chéo (1 lần mỗi n).
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
spec = struct('dataset',"EOG50",'seed',NaN,'param',NaN,'first',1);
three = containers.Map({'stomp'},{3}); one = containers.Map({'stomp'},{1});
csv = fullfile(resDir,'exp2e_n.csv'); logDir = fullfile(resDir,'logs','exp2e');
m = 512;
for e = 14:17
    T = load_star_dataset("EOG50", 2^e, 1);
    fprintf('[exp2e] EOG50 n = 2^%d, m = %d\n', e, m);
    bench_config(csv, spec, T, m, ["momp_v9","mpx_full"], struct('logDir',logDir));
    bench_config(csv, spec, T, m, "stomp", struct('logDir',logDir,'runs',three));
    bench_config(csv, spec, T, m, ["momp_v9_gpu","mpx_gpu_full"], struct('logDir',logDir));
    bench_config(csv, spec, T, m, "diag_gpu", struct('logDir',logDir,'runs',containers.Map({'diag_gpu'},{1})));
    bench_config(csv, spec, T, m, "baseline_mass_v1_gpu", struct('logDir',logDir, ...
        'runs',containers.Map({'baseline_mass_v1_gpu'},{1 + 2*(e <= 16)})));
    bench_config(csv, spec, T, m, "baseline_mass_v1", struct('logDir',logDir,'runs',containers.Map({'baseline_mass_v1'},{1})));
    if e <= 15
        bench_config(csv, spec, T, m, "stamp", struct('logDir',logDir,'runs',containers.Map({'stamp'},{3})));
    elseif e == 16
        bench_config(csv, spec, T, m, "stamp", struct('logDir',logDir,'runs',containers.Map({'stamp'},{1})));
    end
end
csv = fullfile(resDir,'exp3e_m.csv'); logDir = fullfile(resDir,'logs','exp3e');
T = load_star_dataset("EOG50", 2^16, 1);
for m = 2.^(7:11)
    fprintf('[exp3e] EOG50 n = 2^16, m = %d\n', m);
    bench_config(csv, spec, T, m, ["momp_v9","mpx_full"], struct('logDir',logDir));
    bench_config(csv, spec, T, m, "stomp", struct('logDir',logDir,'runs',one));
    bench_config(csv, spec, T, m, ["momp_v9_gpu","mpx_gpu_full"], struct('logDir',logDir));
    bench_config(csv, spec, T, m, "baseline_mass_v1_gpu", struct('logDir',logDir, ...
        'runs',containers.Map({'baseline_mass_v1_gpu'},{1})));
end
end

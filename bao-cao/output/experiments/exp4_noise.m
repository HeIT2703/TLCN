function exp4_noise(resDir)
%EXP4_NOISE Thực nghiệm 4 (mục 5.5): ảnh hưởng của nhiễu và các trường hợp xấu.
%   n = 2^16, m = 1024.
%   - RW + N(sigma), sigma = 0, 0.1, 0.25, 0.5, 1, 2 (tái lập ý tưởng Hình 46);
%   - NOISE (nhiễu thuần) và SINE (chu kỳ P = 300, không chia hết m) - Hình 44.
%   MOMP, MPX: quy tắc 3/5 lần; STOMP: 1 lần mỗi chuỗi.
%   Ngoài ra lưu phân phối MP, lbMP 2-to-1 và bsf cho RW, NOISE, SINE (Hình 44)
%   và TLB của lbMP theo từng mức nhiễu.
csv = fullfile(resDir,'exp4_noise.csv'); logDir = fullfile(resDir,'logs','exp4');
n = 2^16; m = 1024;
cases = {"RWN",0; "RWN",0.1; "RWN",0.25; "RWN",0.5; "RWN",1; "RWN",2; "NOISE",NaN; "SINE",300};
one = containers.Map({'stomp'},{1});
for c = 1:size(cases,1)
    [name, param] = cases{c,:};
    if isnan(param), T = make_dataset(name, n, 1); else, T = make_dataset(name, n, 1, param); end
    spec = struct('dataset',name,'seed',1,'param',param,'first',1);
    fprintf('[exp4] %s param=%g\n', name, param);
    bench_config(csv, spec, T, m, ["momp_v9","mpx_full"], struct('logDir',logDir));
    bench_config(csv, spec, T, m, "stomp", struct('logDir',logDir,'runs',one));
    % Bổ sung (results_v3): MOMP v9 GPU và Baseline GPU (đáp án).
    bench_config(csv, spec, T, m, "momp_v9_gpu", struct('logDir',logDir));
    bench_config(csv, spec, T, m, "baseline_mass_v1_gpu", struct('logDir',logDir, ...
        'runs',containers.Map({'baseline_mass_v1_gpu'},{1})));
end
% ---- Phân phối MP / lbMP 2-to-1 / bsf và TLB theo nhiễu ----
outD = fullfile(logDir, 'distributions.mat'); outT = fullfile(resDir, 'exp4_tlb.csv');
if isfile(outD) && isfile(outT), return; end
if ~isfolder(logDir), mkdir(logDir); end
dist = struct('name',{},'param',{},'MP',{},'lb2',{},'bsf',{});
rows = {};
for c = 1:size(cases,1)
    [name, param] = cases{c,:};
    if isnan(param), T = make_dataset(name, n, 1); else, T = make_dataset(name, n, 1, param); end
    [Tn, ~, ~, cl] = momp_prepare(T, m, "MOMP"); %#ok<ASGLU>
    MP = mpx_v2(Tn, floor(m/2)+1, m, (1:n)');
    ktip = ktip_v1(Tn, m, 64);
    ok = isfinite(MP);
    for dd = [64 32 16 8 4 2]
        lb = lbmp_full_level(Tn, m, dd, ktip);
        tlb = 1 - norm(MP(ok) - max(0, lb(ok))) / norm(MP(ok));
        rows(end+1,:) = {name, param, dd, tlb, mean(lb(ok) > min(MP)), mean(lb(ok) > MP(ok) + 1e-9)}; %#ok<AGROW>
        if dd == 2, lb2 = lb; end
    end
    dist(end+1) = struct('name',name,'param',param,'MP',MP,'lb2',lb2,'bsf',min(MP)); %#ok<AGROW>
    clear cl
end
save(outD, 'dist', '-v7.3');
writetable(cell2table(rows,'VariableNames',{'dataset','param','dsr','tlb','frac_lb_above_bsf','lb_violation_rate'}), outT);
end

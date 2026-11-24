%TEST_LBMP Kiểm chứng tính chất cận dưới của lbMP (mục 4.5.2 của báo cáo).
%   Với mỗi chuỗi và mỗi mức dsr (64, 32, ..., 2), nhóm tính trên TOÀN chuỗi:
%     - MP chính xác (mpx_v2, đã đối chiếu brute force ở U9);
%     - AMP = sqrt(dsr)*MP(PAA) tăng mẫu lại (như Hình 37 của Chương 3);
%     - lbMP theo đúng mã (lbmp_full_level, sao chép từ momp_v9_ui.m);
%     - lbMP "chặt chẽ": trừ KTIP lớn nhất thay vì nhỏ nhất (đối chứng).
%   Đầu ra: results/test_lbmp.csv (tỷ lệ vi phạm, vi phạm lớn nhất, TLB) và
%   results/logs/lbmp_profiles.mat (dữ liệu vẽ hình).
momp_paths();
outRes = getenv('MOMP_RESDIR');   % lần chạy results_v3 đặt biến này; mặc định results/
if isempty(outRes), outRes = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
cases = {};
for seed = 1:3
    rng(seed,'twister'); T = cumsum(randn(2^14,1));
    cases(end+1,:) = {"RW", seed, T, 256}; %#ok<SAGROW>
    cases(end+1,:) = {"RW", seed, T, 1024}; %#ok<SAGROW>
end
rows = {}; profiles = struct('dataset',{},'seed',{},'m',{},'MP',{},'levels',{});
for c = 1:size(cases,1)
    [name, seed, T, m] = cases{c,:};
    [Tn, valid, ~, cl] = momp_prepare(T, m, "MOMP"); %#ok<ASGLU>
    MP = mpx_v2(Tn, floor(m/2)+1, m, (1:numel(Tn))');
    [dstar, istar] = min(MP);
    ktip = ktip_v1(Tn, m, 64);
    lev = struct('dd',{},'lower',{},'strict',{},'ampUp',{});
    for dd = [64 32 16 8 4 2]
        [lower, ampUp, kUp] = lbmp_full_level(Tn, m, dd, ktip);
        kmax = max(kUp);
        strict = ampUp - kUp - kmax;
        ok = isfinite(MP);
        tol = 1e-9;
        vLower = mean(lower(ok) > MP(ok) + tol);
        vStrict = mean(strict(ok) > MP(ok) + tol);
        vAmp = mean(ampUp(ok) > MP(ok) + tol);
        tlb = @(lb) 1 - norm(MP(ok) - max(0,lb(ok))) / norm(MP(ok));
        % Vị trí của cặp motif thật: nếu lbMP > d* ở đó thì motif có thể bị cắt nhầm
        ip = istar; jp = find(abs(MP - dstar) < 1e-9 & (1:numel(MP))' ~= ip, 1);
        danger = lower(ip) > dstar + tol;
        rows(end+1,:) = {name, seed, numel(T), m, dd, vAmp, vLower, max(lower(ok)-MP(ok)), tlb(lower), ...
            vStrict, tlb(strict), dstar, lower(ip), danger}; %#ok<SAGROW>
        lev(end+1) = struct('dd',dd,'lower',lower,'strict',strict,'ampUp',ampUp); %#ok<SAGROW>
        fprintf('%s s=%d m=%4d dsr=%2d | AMP>MP %.2f%% | lbMP>MP %.4f%% (max %.3g) TLB %.3f | chặt: vi phạm %.4f%% TLB %.3f | lb tại motif %.3f vs d* %.3f\n', ...
            name, seed, m, dd, 100*vAmp, 100*vLower, max(lower(ok)-MP(ok)), tlb(lower), 100*vStrict, tlb(strict), lower(ip), dstar);
    end
    profiles(end+1) = struct('dataset',name,'seed',seed,'m',m,'MP',MP,'levels',lev); %#ok<SAGROW>
    clear cl
end
tbl = cell2table(rows,'VariableNames',{'dataset','seed','n','m','dsr','amp_violation_rate', ...
    'lbmp_violation_rate','lbmp_max_violation','tlb','strict_violation_rate','strict_tlb', ...
    'motif_dist','lbmp_at_motif','motif_at_risk'});
writetable(tbl, fullfile(outRes,'test_lbmp.csv'));
save(fullfile(outRes,'logs','lbmp_profiles.mat'),'profiles','-v7.3');

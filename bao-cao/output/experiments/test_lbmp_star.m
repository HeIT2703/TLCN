function test_lbmp_star(resDir)
%TEST_LBMP_STAR Kiểm chứng lbMP <= MP trên dữ liệu thực tế ★ (bổ sung cho mục 4.5.2).
%   Đoạn đầu 2^15 mẫu của mỗi bộ ★, m = 512, các mức dsr 64 ... 2.
out = fullfile(resDir,'test_lbmp_star.csv');
if isfile(out), return; end
momp_paths();
[~, L] = load_star_dataset("list");
rows = {}; m = 512;
for k = 1:numel(L)
    T = load_star_dataset(L(k).key, 2^15, 1);
    [Tn, ~, ~, cl] = momp_prepare(T, m, "MOMP"); %#ok<ASGLU>
    MP = mpx_v2(Tn, floor(m/2)+1, m, (1:numel(Tn))');
    ktip = ktip_v1(Tn, m, 64);
    ok = isfinite(MP);
    for dd = [64 32 16 8 4 2]
        [lb, ampUp] = lbmp_full_level(Tn, m, dd, ktip);
        rows(end+1,:) = {L(k).key, numel(T), m, dd, mean(ampUp(ok) > MP(ok) + 1e-9), ...
            mean(lb(ok) > MP(ok) + 1e-9), max(lb(ok) - MP(ok)), ...
            1 - norm(MP(ok) - max(0, lb(ok))) / norm(MP(ok))}; %#ok<AGROW>
    end
    fprintf('%-10s xong\n', L(k).key);
    clear cl
end
writetable(cell2table(rows,'VariableNames',{'dataset','n','m','dsr','amp_violation_rate', ...
    'lbmp_violation_rate','lbmp_max_violation','tlb'}), out);
end

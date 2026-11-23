function exp7_mp_stats(resDir)
%EXP7_MP_STATS Đặc trưng MP của từng bộ ★ (mục 5.8), không đo thời gian.
%   Với mỗi bộ (n = 2^16 mẫu đầu, m = 512): tính MP chính xác bằng MPX, lấy
%   bsf = min(MP), trung vị MP, tỷ số tương phản median(MP)/bsf (lớn nghĩa là
%   motif nổi bật so với phần còn lại), và tỷ lệ vị trí có lbMP 2-to-1 vượt bsf
%   (phần chắc chắn bị cắt ở vòng cuối nếu bsf đã đạt giá trị cuối), TLB của lbMP
%   2-to-1 và tỷ số trung vị KTIP 2-to-1 / trung vị MP.
%   Ghi results/exp7_mp_stats.csv. Chạy sau run_all (không chạy song song phép đo nào).
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'results'); end
momp_paths();
n = 2^16; m = 512;
[~, L] = load_star_dataset("list");
rows = {};
for k = 1:numel(L)
    T = load_star_dataset(L(k).key, n, 1);
    [Tn, ~, ~, cl] = momp_prepare(T, m, "MOMP"); %#ok<ASGLU>
    MP = mpx_v2(Tn, floor(m/2)+1, m, (1:numel(Tn))');
    ok = isfinite(MP);
    bsf = min(MP(ok));
    ktip = ktip_v1(Tn, m, 64);
    lb2 = lbmp_full_level(Tn, m, 2, ktip);
    tlb2 = 1 - norm(MP(ok) - max(0, lb2(ok))) / norm(MP(ok));      % TLB như mục 2.3.6, lbMP âm chốt về 0
    kt2 = median(ktip(1:numel(MP), 1)) / median(MP(ok));            % KTIP mức 2-to-1 so với trung vị MP
    rows(end+1,:) = {L(k).key, bsf, median(MP(ok)), median(MP(ok))/bsf, mean(MP(ok) <= 1.5*bsf), ...
        mean(lb2(ok) > bsf), tlb2, kt2}; %#ok<AGROW>
    fprintf('[exp7_mp_stats] %-10s bsf=%.4f median=%.4f contrast=%.2f lb2>bsf=%.3f\n', L(k).key, rows{end,2}, ...
        rows{end,3}, rows{end,4}, rows{end,6});
    clear cl
end
writetable(cell2table(rows, 'VariableNames', {'dataset','bsf','mp_median','contrast_median_over_bsf', ...
    'frac_mp_within_1p5_bsf','frac_lb2_above_bsf','tlb_2to1','ktip2_over_mp_median'}), fullfile(resDir, 'exp7_mp_stats.csv'));
end

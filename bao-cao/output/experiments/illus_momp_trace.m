function illus_momp_trace(resDir)
%ILLUS_MOMP_TRACE Dữ liệu cho mục 4.6: quá trình thực thi MOMP qua từng vòng.
%   Chạy bản ghi vết momp_v9_trace (đã kiểm tra tương đương với momp_v9_ui)
%   trên đoạn đầu 2^16 mẫu của vài bộ ★ (m = 512) và một random walk
%   (n = 2^16, m = 1024). Lưu lbMP, bsf, vùng sống sót mỗi vòng vào logs/illus.
logDir = fullfile(resDir,'logs','illus'); if ~isfolder(logDir), mkdir(logDir); end
cases = {"EOG50",512; "STATOR",512; "CINC",512; "PENGUIN",512; "RW",1024};
rows = {};
for c = 1:size(cases,1)
    [key, m] = cases{c,:};
    f = fullfile(logDir, sprintf('%s_m%d.mat', key, m));
    if key == "RW", T = make_dataset("RW", 2^16, 1); else, T = load_star_dataset(key, 2^16, 1); end
    if ~isfile(f)
        [res, tr] = run_momp_trace(T, m);
        % MP chính xác trên toàn chuỗi để vẽ đối chiếu
        mp = run_mpx_full(T, m);
        MP = mp.profile;
        save(f, 'res', 'tr', 'MP', 'T', 'm', '-v7.3');
    else
        S = load(f); res = S.res; tr = S.tr;
    end
    for k = 1:numel(tr)
        rows(end+1,:) = {key, m, tr(k).dd, tr(k).nw, 1 - tr(k).nw/numel(T), tr(k).bestBefore, tr(k).bestAfter, ...
            numel(tr(k).targets), tr(k).seconds}; %#ok<AGROW>
    end
end
writetable(cell2table(rows,'VariableNames',{'dataset','m','dsr','samples_in','fraction_pruned_before', ...
    'bsf_before_refine','bsf_after_refine','targets','seconds'}), fullfile(resDir,'illus_rounds.csv'));
end

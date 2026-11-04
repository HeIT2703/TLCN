function export_results()
%EXPORT_RESULTS Xuất số liệu E1-E6 sang results/summary.json và CSV (không kèm trace).
here = fileparts(mfilename('fullpath')); res = fullfile(here,'results');
S = struct();
for e = ["E1","E2","E3","E4","E5","E6"]
    f = fullfile(res, e + ".mat"); if ~isfile(f), continue; end
    t = load(f); R = t.R;
    rows = rmfield(R, 'trace');
    for k = 1:numel(rows)
        if isempty(rows(k).history), rows(k).history = zeros(0,4); end
        rows(k).history = num2cell(rows(k).history, 2);
    end
    S.(e) = rows;
    T = struct2table(rmfield(R, {'trace','history'}));
    writetable(T, fullfile(res, e + ".csv"));
end
f = fullfile(res,'REPEATS.mat');
if isfile(f), t = load(f); S.REPEATS = t.out; writetable(struct2table(rmfield(t.out,'runtimes')), fullfile(res,'REPEATS.csv')); end
f = fullfile(res,'MPDIST.mat');
if isfile(f), t = load(f); S.MPDIST = rmfield(t.out,'P'); end
f = fullfile(res,'E6.mat');
if isfile(f)
    % Chỉ số hội tụ: thời điểm đầu tiên best-so-far chạm khoảng cách motif cuối cùng.
    t = load(f); R = t.R; final = min([R.distance]); C = [];
    for r = R
        tr = r.trace; hit = r.runtime; first = NaN; firstRatio = NaN; at = nan(1,3);
        if ~isempty(tr)
            k = find(tr(:,2) <= final + 1e-9*max(1,final), 1);
            if ~isempty(k), hit = min(hit, tr(k,1)); end
            first = tr(1,1); firstRatio = tr(1,2)/final;
            marks = [0.5 1 2];
            for q = 1:3
                j = find(tr(:,1) <= marks(q), 1, 'last');
                if ~isempty(j), at(q) = tr(j,2)/final; end
            end
        end
        C = [C, struct('id',r.id,'runtime',r.runtime,'tHit',hit,'firstTime',first, ...
            'firstRatio',firstRatio,'ratioAt05',at(1),'ratioAt1',at(2),'ratioAt2',at(3), ...
            'nTrace',size(tr,1))]; %#ok<AGROW>
    end
    S.CONV = C;
end
fid = fopen(fullfile(res,'summary.json'),'w','n','UTF-8');
fprintf(fid, '%s', jsonencode(S, 'PrettyPrint', true)); fclose(fid);
disp('exported');
end

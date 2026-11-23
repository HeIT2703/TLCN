%PILOT_TIMING Giai đoạn 2: chạy thử để ước lượng hằng số thời gian.
%   Random walk, n = 2^13 và 2^14, m = 256. Mỗi cấu hình chạy 1 lần
%   khởi động rồi 1 lần đo (chỉ để ước lượng, không đưa vào báo cáo).
root = momp_paths();
out = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results','pilot_timing.csv');
rows = {};
for e = [13 14]
    n = 2^e; m = 256; seed = 1;
    rng(seed,'twister'); T = cumsum(randn(n,1));
    for id = ["momp_v9","stomp","stamp","mpx_full"]
        for rep = 0:1
            if id == "mpx_full"
                r = run_mpx_full(T,m,21);
            else
                r = motifdemo.runAlgorithm(T,m,id);
            end
            if rep == 1
                rows(end+1,:) = {n,m,char(id),r.runtime,r.pair(1),r.pair(2),r.distance}; %#ok<SAGROW>
                fprintf('%-9s n=%6d m=%4d t=%8.3f s pair=(%d,%d) d=%.10f\n', id, n, m, r.runtime, r.pair(1), r.pair(2), r.distance);
            end
        end
    end
end
tbl = cell2table(rows,'VariableNames',{'n','m','algorithm','time_s','motif_i','motif_j','motif_dist'});
writetable(tbl,out);

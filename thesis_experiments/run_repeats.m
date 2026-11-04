function run_repeats()
%RUN_REPEATS Đo lặp MOMP và MPX (các lần chạy ngắn, dễ dao động) sau khi khởi động.
% Mỗi cấu hình MOMP/MPX: E1 chạy 5 lần, E3/E4/E5 chạy 3 lần; lưu mọi thời gian
% và trung vị vào results/REPEATS.mat. Kết quả motif được kiểm tra trùng với lần đo gốc.
here = fileparts(mfilename('fullpath'));
addpath(here); addpath('D:/Learning/KLCN/Code/ui');
fprintf('MATLAB %s | threads=%d | %s\n', version, maxNumCompThreads, char(datetime));
% Khởi động: nạp hàm, biên dịch JIT, cấp phát bộ nhớ (không ghi nhận).
T = load_series("CinC", 1, 32768);
for k = 1:2, bench_one(T, 1024, "momp_v9"); bench_custom(T, 1024, "mpx"); end
out = []; file = fullfile(here,'results','REPEATS.mat');
for e = ["E1","E3","E4","E5"]
    S = load(fullfile(here,'results', e + ".mat")); R = S.R;
    reps = 3; if e == "E1", reps = 5; end
    for r = R(ismember([R.id], ["momp_v9","mpx"]))
        if ~startsWith(r.status, "ok"), continue; end
        T = series_for(e, r);
        t = nan(1, reps); d = nan(1, reps);
        for q = 1:reps
            if r.id == "mpx", x = bench_custom(T, r.m, "mpx"); else, x = bench_one(T, r.m, "momp_v9"); end
            t(q) = x.runtime; d(q) = x.distance;
        end
        if any(abs(d - r.distance) > 1e-6*max(1,r.distance)), error('repeats:Mismatch','Khoảng cách khác lần đo gốc'); end
        row = struct('experiment',e,'dataset',r.dataset,'id',r.id,'n',r.n,'m',r.m,'noise',r.noise, ...
            'runtimes',t,'median',median(t),'min',min(t),'max',max(t));
        out = [out, row]; %#ok<AGROW>
        save(file, 'out');
        fprintf('[%s] %-10s %-8s n=%d m=%d noise=%g  median=%.3f  (%.3f – %.3f)\n', e, r.dataset, r.id, ...
            r.n, r.m, r.noise, row.median, row.min, row.max);
    end
end
disp('REPEATS_DONE');
end

function T = series_for(e, r)
switch e
    case "E4"
        T0 = load_series("CinC", 1, 65536); s = std(T0);
        rng(7); T = T0 + r.noise*s*randn(size(T0));
    case "E5"
        n = 65536; t = (1:n)';
        if r.dataset == "WhiteNoise", rng(3); T = randn(n,1);
        else, rng(4); T = sin(2*pi*t/500) + 0.05*randn(n,1); end
    otherwise
        T = load_series(r.dataset, 1, r.n);
end
end

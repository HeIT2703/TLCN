function exp6_anytime(resDir)
%EXP6_ANYTIME Thực nghiệm 6 (mục 5.7): chi phí của việc ghi log anytime.
%   Log anytime (bsf theo thời gian) của MOMP, STAMP, STOMP được lưu trong
%   các lần đo của exp2 (results/logs/exp2). Để biết việc ghi log có làm chậm
%   thuật toán hay không, nhóm chạy cùng một chuỗi hai chế độ xen kẽ:
%     "co_ghi"    : motifdemo.checkpoint thật (ui/+motifdemo);
%     "khong_ghi" : bản rỗng trong experiments/noop_checkpoint đứng đầu path.
%   Random walk seed 1, m = 1024; n = 2^15 (STAMP: n = 2^14 cho đỡ tốn thời gian).
%   Mỗi chế độ 3 lần, lặp xen kẽ hai lượt để giảm ảnh hưởng nhiệt độ/xung nhịp CPU.
momp_paths();
here = fileparts(mfilename('fullpath'));
noop = fullfile(here, 'noop_checkpoint');
m = 1024;
cases = {"mpx_full", 2^15; "stomp", 2^15; "momp_v9", 2^15; "stamp", 2^14};
rows = {};
cleanup = onCleanup(@()rmpathQuiet(noop));
for c = 1:size(cases,1)
    [a, n] = cases{c,:};
    T = make_dataset("RW", n, 1);
    for pass = 1:2
        for mode = ["co_ghi","khong_ghi"]
            if mode == "khong_ghi", addpath(noop, '-begin'); else, rmpathQuiet(noop); end
            for k = 1:3
                if a == "mpx_full", r = run_mpx_full(T, m); else, r = motifdemo.runAlgorithm(T, m, a); end
                rows(end+1,:) = {a, n, m, mode, pass, k, r.runtime, string(which('motifdemo.checkpoint'))}; %#ok<AGROW>
            end
        end
    end
    fprintf('[exp6] %s xong\n', a);
end
rmpathQuiet(noop);
tbl = cell2table(rows, 'VariableNames', {'algorithm','n','m','mode','pass','run','time_s','checkpoint_file'});
writetable(tbl, fullfile(resDir,'exp6_logging_overhead.csv'));
end

function rmpathQuiet(p)
if contains(path, p), rmpath(p); end
end

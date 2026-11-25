function exp2_n(resDir)
%EXP2_N Thực nghiệm 2 (mục 5.3): thời gian thực thi theo độ dài chuỗi n.
%   Random walk seed 1, m = 1024 (m mặc định), n = 2^14 ... 2^20.
%   Chạy thật: MOMP mọi n; MPX tới 2^18; STOMP tới 2^17; STAMP tới 2^16.
%   Các mức lớn hơn được ngoại suy ở bước tổng hợp (summarize_results.m),
%   đánh dấu (*). Thêm 1 lần MPX ở n = 2^19 để kiểm chứng kết quả MOMP.
%   MOMP v9 GPU và MPX GPU mọi n (quy tắc 3/5 lần); vét cạn GPU theo đường chéo (1 lần mọi n).
%   Đáp án đối chiếu: Brute Force (bf_ref_v4.m, tới 2^19). Các lần đo Baseline MASS v1 của đợt
%   23–24/11/2026 (commit 5763322) không còn được dùng.
%   Thứ tự hai lượt: lượt 1 chạy các bản GPU (nhanh) cho mọi n;
%   lượt 2 chạy các bản CPU theo n tăng dần. Nhờ vậy nếu hết ngân sách 15 giờ thì chỉ mất
%   các lần đo CPU ở n lớn nhất (được ngoại suy), không mất số liệu GPU.
%   Bộ giám sát run_v3.py áp timeout từng lần đo; quá hạn thì bỏ các n lớn hơn.
csv = fullfile(resDir,'exp2_n.csv'); logDir = fullfile(resDir,'logs','exp2');
m = 1024;
maxExp = containers.Map({'momp_v9','mpx_full','stomp','stamp'}, {20, 18, 17, 16});
spec = struct('dataset',"RW",'seed',1,'param',NaN,'first',1);

% Lượt 1: các bản GPU cho mọi n
for e = 14:20
    n = 2^e; T = make_dataset("RW", n, 1);
    fprintf('[exp2] lượt GPU: n = 2^%d, m = %d\n', e, m);
    bench_config(csv, spec, T, m, ["momp_v9_gpu","mpx_gpu_full"], struct('logDir',logDir));
    bench_config(csv, spec, T, m, "diag_gpu", struct('logDir',logDir,'runs',containers.Map({'diag_gpu'},{1})));
end

% Lượt 2: các bản CPU theo n tăng dần
for e = 14:20
    n = 2^e; T = make_dataset("RW", n, 1);
    algs = strings(0);
    for a = ["momp_v9","mpx_full","stomp","stamp"]
        if e <= maxExp(char(a)), algs(end+1) = a; end %#ok<AGROW>
    end
    fprintf('[exp2] lượt CPU: n = 2^%d, m = %d: %s\n', e, m, strjoin(algs, ', '));
    bench_config(csv, spec, T, m, algs, struct('logDir',logDir));
    if e == 19
        % một lần MPX duy nhất, chỉ để đối chiếu tính chính xác của MOMP ở n = 2^19
        bench_config(csv, spec, T, m, "mpx_full", struct('logDir',logDir, ...
            'runs',containers.Map({'mpx_full'},{1})));
    end
end
end

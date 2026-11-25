function warmup_algorithms()
%WARMUP_ALGORITHMS Một lần chạy khởi động cho mỗi thuật toán ở đầu phiên MATLAB.
%   Mục đích: nạp và biên dịch JIT mã MATLAB, nạp bộ nhớ đệm trước khi đo.
%   Kết quả không ghi vào CSV (mục 5.1.5).
T = make_dataset("RW", 2^13, 99); m = 256;
for a = ["momp_v9","mpx_full","stomp","stamp","brute_force","mass_v2","mass_v3","mass_v4","momp_v9_gpu","mpx_gpu_full","diag_gpu"]
    t = tic;
    switch a
        case {"mass_v2","mass_v3","mass_v4"}, motifdemo.runAlgorithm(T(1:2^11), 128, a);   % chuỗi ngắn: MASS_V4 chậm
        case "mpx_full", run_mpx_full(T, m);
        case "mpx_gpu_full", run_mpx_gpu_full(T, m);
        case "diag_gpu", run_diag_gpu(T, m);
        otherwise, motifdemo.runAlgorithm(T, m, a);
    end
    fprintf('  khởi động %-9s %.2f s\n', a, toc(t));
end
end

function warmup_algorithms()
%WARMUP_ALGORITHMS Một lần chạy khởi động cho mỗi thuật toán ở đầu phiên MATLAB.
%   Mục đích: nạp và biên dịch JIT mã MATLAB, nạp bộ nhớ đệm trước khi đo.
%   Kết quả không ghi vào CSV (mục 5.1.5).
T = make_dataset("RW", 2^13, 99); m = 256;
for a = ["momp_v9","mpx_full","stomp","stamp"]
    t = tic;
    if a == "mpx_full", run_mpx_full(T, m); else, motifdemo.runAlgorithm(T, m, a); end
    fprintf('  khởi động %-9s %.2f s\n', a, toc(t));
end
end

function bf_recheck_n18(resDir)
%BF_RECHECK_N18 Đo lại một lần Brute Force ở RW seed 1, m = 1024, n = 2^18 (25/11/2026).
%   Lần đo trong bf_ref_v4.csv (2143 s) tăng 8,5 lần so với n = 2^17, lệch xa bậc n^2. Script này
%   chạy lại đúng cấu hình đó trong một phiên MATLAB riêng, máy không chạy việc khác, để biết số đo
%   trước có phải ngoại lệ. Không sửa bf_ref_v4.csv; ghi bf_ref_v4_recheck.csv.
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results_v3'); end
momp_paths(); maxNumCompThreads(4);
T = make_dataset("RW", 2^18, 1);
motifdemo.runAlgorithm(make_dataset("RW", 2^13, 1), 128, "brute_force");   % khởi động
r = motifdemo.runAlgorithm(T, 1024, "brute_force");
out = fullfile(resDir,'bf_ref_v4_recheck.csv'); newFile = ~isfile(out);
fid = fopen(out,'a','n','UTF-8');
if newFile, fprintf(fid,'dataset,seed,n,m,bf_i,bf_j,bf_dist,time_s,threads,when\n'); end
fprintf(fid,'RW,1,%d,1024,%d,%d,%.12f,%.4f,%d,%s\n', 2^18, r.pair, r.distance, r.runtime, maxNumCompThreads, ...
    string(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fclose(fid);
fprintf('[recheck] RW n=2^18 m=1024: (%d,%d) d=%.8f  %.1f s\n', r.pair, r.distance, r.runtime);
end

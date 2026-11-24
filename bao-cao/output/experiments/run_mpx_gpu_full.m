function result = run_mpx_gpu_full(T, m, seed)
%RUN_MPX_GPU_FULL Như run_mpx_full nhưng vòng lặp MPX chạy trên GPU (mpx_gpu, float64).
%   Chuẩn bị dữ liệu giống hệt motifdemo.runAlgorithm (kiểm tra đầu vào,
%   trừ hằng số và chia biên độ chung) rồi gọi đúng hàm mpx_v2 trong
%   ui/integrations/MOMP với cùng exclusion zone |i-j| > floor(m/2).
%   Kết quả dùng làm mốc "MP cổ điển" của mô hình chi phí MOMP.
if nargin < 3, seed = 21; end
root = momp_paths();
[T,valid] = motifdemo.validateInput(T,m); %#ok<ASGLU>
Traw = T; T = T - T(1); amplitude = max(abs(T));
if amplitude > 0, T = T/amplitude; end
integration = fullfile(root,'ui','integrations','MOMP');
gpuDir = fullfile(root,'ui','integrations','GPU');
previousPath = path; cleanupPath = onCleanup(@()path(previousPath));
addpath(integration,'-begin'); addpath(gpuDir,'-begin');
previousRng = rng; cleanupRng = onCleanup(@()rng(previousRng)); rng(seed,'twister');
c = struct('cancelFile',"",'sink',[],'clock',tic,'last',-inf, ...
    'phase',"",'trace',{{}},'traceCompactions',0);
motifdemo.context("set",c);
started = tic;
[P,~,locations,~,info] = mpx_gpu(T, floor(m/2)+1, m, (1:numel(T))');
runtime = toc(started);
[distance,~] = min(P);
pair = sort(locations(:,1)');
za = motifdemo.normalize(Traw(pair(1):pair(1)+m-1));
zb = motifdemo.normalize(Traw(pair(2):pair(2)+m-1));
result = struct('id',"mpx_gpu_full",'pair',pair,'distance',norm(za-zb), ...
    'algorithmDistance',distance,'runtime',runtime,'n',numel(T),'m',m, ...
    'seed',seed,'profile',P,'detail',struct('gpu',info));
end

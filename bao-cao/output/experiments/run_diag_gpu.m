function result = run_diag_gpu(T, m)
%RUN_DIAG_GPU Vét cạn trên GPU theo đường chéo (diag_top1_gpu), dùng làm phép kiểm tra chéo
%   độc lập với Baseline MASS v1 ở n lớn. Chuẩn bị dữ liệu giống motifdemo.runAlgorithm
%   (kiểm tra đầu vào, trừ mẫu đầu, chia biên độ chung); khoảng cách cuối tính lại trực
%   tiếp trên dữ liệu gốc.
root = momp_paths();
[T,valid] = motifdemo.validateInput(T,m);
Traw = T; T = T - T(1); amplitude = max(abs(T));
if amplitude > 0, T = T/amplitude; end
previousPath = path; cleanupPath = onCleanup(@()path(previousPath));
addpath(fullfile(root,'ui','integrations','GPU'),'-begin');
c = struct('cancelFile',"",'sink',[],'clock',tic,'last',-inf,'phase',"",'trace',{{}},'traceCompactions',0);
motifdemo.context("set",c);
started = tic;
[distance, pair, detail] = diag_top1_gpu(T, m, valid);
runtime = toc(started);
pair = sort(pair);
za = motifdemo.normalize(Traw(pair(1):pair(1)+m-1));
zb = motifdemo.normalize(Traw(pair(2):pair(2)+m-1));
result = struct('id',"diag_gpu",'pair',pair,'distance',norm(za-zb),'algorithmDistance',distance, ...
    'runtime',runtime,'n',numel(T),'m',m,'detail',struct('gpu',detail));
end

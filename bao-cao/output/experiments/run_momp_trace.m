function [result, trace] = run_momp_trace(T, m, opts, seed)
%RUN_MOMP_TRACE Gọi momp_v9_trace với cùng bước chuẩn bị như runAlgorithm.
if nargin < 3, opts = struct; end
if nargin < 4, seed = 21; end
[Tn, valid, Traw, cleanup] = momp_prepare(T, m, "MOMP", seed); %#ok<ASGLU>
started = tic;
[best, pair, detail, trace] = momp_v9_trace(Tn, m, false, valid, opts);
runtime = toc(started);
pair = sort(pair(:)');
za = motifdemo.normalize(Traw(pair(1):pair(1)+m-1));
zb = motifdemo.normalize(Traw(pair(2):pair(2)+m-1));
result = struct('pair',pair,'distance',norm(za-zb),'algorithmDistance',best, ...
    'runtime',runtime,'detail',detail);
end

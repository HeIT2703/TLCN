function r = bench_custom(T,m,kind)
%BENCH_CUSTOM Chạy hai mốc so sánh không có trên UI nhưng cần cho Chương 5:
%   "mpx"     : MPX (họ SCAMP) tính Matrix Profile đầy đủ trên toàn chuỗi -
%               chính là thuật toán MP nền ở bước cuối của MOMP, nhưng KHÔNG cắt tỉa.
%   "scrimpp" : SCRIMP++ (PreSCRIMP + SCRIMP, anytimeMode = 3), bản UCR đã bỏ GUI.
% Tiền xử lý, exclusion zone floor(m/2), seed và kiểm tra lại khoảng cách
% giống hệt motifdemo.runAlgorithm để so sánh công bằng.
root = 'D:/Learning/KLCN/Code';
[T,valid] = motifdemo.validateInput(T(:),m);
Traw = T; T = T - T(1); a = max(abs(T)); if a>0, T = T/a; end
oldPath = path; c1 = onCleanup(@()path(oldPath));
oldRng = rng; c2 = onCleanup(@()rng(oldRng)); rng(21,'twister');
c = struct('cancelFile',"",'sink',[],'clock',tic,'last',-inf,'phase',"", ...
    'trace',{{}},'traceCompactions',0);
motifdemo.context("set",c);
started = tic;
switch kind
    case "mpx"
        addpath(fullfile(root,'ui','integrations','MOMP'),'-begin');
        [P,~,loc] = mpx_v2(T,floor(m/2)+1,m,(1:numel(T))');
        [distance,~] = min(P); pair = loc(:,1)';
    case "scrimpp"
        addpath(fullfile(root,'ui','integrations','SCRIMP'),'-begin');
        [P,I] = scrimp_core(T,m,3);
        P(~valid) = inf; [distance,i] = min(P); pair = [i,I(i)];
end
runtime = toc(started);
pair = sort(pair);
za = motifdemo.normalize(Traw(pair(1):pair(1)+m-1));
zb = motifdemo.normalize(Traw(pair(2):pair(2)+m-1));
d = norm(za-zb);
if pair(2)-pair(1) <= floor(m/2) || abs(d-distance) > 1e-5*max(1,sqrt(m))
    error('bench:Invalid','%s trả về cặp không hợp lệ (%g / %g)',kind,distance,d);
end
cc = motifdemo.context("get"); tr = zeros(0,2);
for k = 1:numel(cc.trace)
    e = cc.trace{k};
    if ~isempty(e.distance), tr(end+1,:) = [e.elapsed, e.distance]; end %#ok<AGROW>
end
r = struct('id',string(kind),'n',numel(T),'m',m,'runtime',runtime, ...
    'i',pair(1),'j',pair(2),'distance',d,'pruneRate',NaN,'initialDsr',NaN, ...
    'history',[],'trace',tr);
fprintf('%-8s n=%7d m=%5d  t=%9.3fs  pair=(%d,%d)  d=%.6f\n', ...
    r.id, r.n, r.m, r.runtime, r.i, r.j, r.distance);
end

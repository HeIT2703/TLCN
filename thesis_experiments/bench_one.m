function r = bench_one(T,m,id)
%BENCH_ONE Chạy một thuật toán qua motifdemo.runAlgorithm (cùng hợp đồng với UI)
% và trả về các số đo dùng cho Chương 4-5.
res = motifdemo.runAlgorithm(T(:),m,id);
r = struct('id',string(id),'n',numel(T),'m',m,'runtime',res.runtime, ...
    'i',res.pair(1),'j',res.pair(2),'distance',res.distance, ...
    'pruneRate',NaN,'initialDsr',NaN,'history',[],'trace',[]);
if isfield(res.detail,'history')
    h = res.detail.history;
    r.history = h;
    r.initialDsr = res.detail.initialDownsampling;
    last = h(end,:);
    if last(1)==1, r.pruneRate = 1 - last(2)/numel(T); else, r.pruneRate = 1; end
end
% Đường hội tụ best-so-far theo thời gian (từ checkpoint đo thực).
tr = zeros(0,2);
for k=1:numel(res.trace)
    e = res.trace{k};
    if ~isempty(e.distance), tr(end+1,:) = [e.elapsed, e.distance]; end %#ok<AGROW>
end
r.trace = tr;
fprintf('%-8s n=%7d m=%5d  t=%9.3fs  pair=(%d,%d)  d=%.6f  prune=%.3f\n', ...
    r.id, r.n, r.m, r.runtime, r.i, r.j, r.distance, r.pruneRate);
end

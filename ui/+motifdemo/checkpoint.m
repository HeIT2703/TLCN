function checkpoint(done, total, phase, distances, indices, extra)
%CHECKPOINT Report measured work, and cooperatively stop at a safe boundary.
if nargin < 6, extra = struct; end
c = motifdemo.context("get");
if strlength(c.cancelFile)>0 && isfile(c.cancelFile)
    error('motifdemo:Cancelled','Người dùng đã dừng lần chạy.');
end
elapsed = toc(c.clock);
if elapsed-c.last < .25 && done < total && string(phase)==c.phase, return; end
c.last = elapsed;
c.phase=string(phase);
pair = []; distance = [];
if ~isempty(distances) && ~isempty(indices)
    if isscalar(distances) && numel(indices)==2
        pair = sort(indices(:)'); distance = distances;
    else
        eligible = isfinite(distances) & indices(:)>0;
        if any(eligible)
            p = distances(:); p(~eligible)=inf;
            [distance,i] = min(p); pair=sort([i,indices(i)]);
        end
    end
end
if ~isempty(pair) && (any(~isfinite(pair)) || pair(1)<1 || pair(1)==pair(2))
    pair=[]; distance=[];
end
event = struct('kind',"progress",'done',done,'total',total,'phase',phase, ...
    'elapsed',elapsed,'pair',pair,'distance',distance,'extra',extra);
% Retain measured checkpoints even without an event sink. Compact old samples
% for bounded memory; never invent intermediate work or distance matrices.
c.trace{end+1}=event;
if numel(c.trace)>400
    c.trace=c.trace(1:2:end);c.traceCompactions=c.traceCompactions+1;
end
motifdemo.context("set",c);
if ~isempty(c.sink),c.sink(event);end
end

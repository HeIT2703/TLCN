function [rows,summary,tip]=resultRows(entries,meta,m)
%RESULTROWS Position/time table and one-line batch summary for result cards.
%   entries: cell array, one per job, each struct with id/family/version and
%   optionally status/pair/distance/correlation/runtime/runtimes/n (or []).
%   meta: run metadata (first, samplingHz). Pairs are local, 1-based.
%   Only "completed" rows are exact; "partial" rows stay labelled tạm thời.
%   Cột 12-13 đối chiếu với Brute Force (theo định nghĩa) khi Batch có kết quả Brute Force:
%   "Khớp" khi cùng cặp {i, j}; "Khớp (đồng hạng)" khi cặp thuộc nhóm đồng hạng của
%   Brute Force; "Khác" kèm chênh lệch d_z. Speedup = runtime Brute Force / runtime của dòng.
if nargin<3,m=NaN;end
fs=NaN;if isfield(meta,'samplingHz'),fs=meta.samplingHz;end
first=1;if isfield(meta,'first'),first=meta.first;end
rows=cell(numel(entries),13);exact=false(1,numel(entries));pairs=nan(numel(entries),2);
distances=nan(1,numel(entries));names=strings(1,numel(entries));
for k=1:numel(entries)
    r=entries{k};
    rows(k,:)={k,'','Chờ chạy','—','—','—','—','—','—','—','—','—','—'};
    if isempty(r),continue;end
    name=motifdemo.familyName(r.family)+" · "+erase(string(r.version)," · tích hợp");
    dev=deviceNote(r);if dev~="",name=name+" "+dev;end
    names(k)=name;
    rows{k,2}=char(name);
    status=string(r.status);
    switch status
        case "completed"
            label="Exact";
            if isfield(r,'runtimes') && numel(r.runtimes)>1,label=label+sprintf(" · median %d lần",numel(r.runtimes));end
            if isfield(r,'streamTick'),label=sprintf("Exact trên %d mẫu",r.n);end
        case "partial",label="Tạm thời (chưa exact)";
        case "waiting",label="Chờ chạy";
        case "error",label="Lỗi";
        case "cancelled",label="Đã hủy";
        otherwise,label="Chưa hoàn tất";
    end
    rows{k,3}=char(label);
    if ~ismember(status,["completed","partial"]) || ~isfield(r,'pair') || numel(r.pair)~=2,continue;end
    len=m;if isfield(r,'m'),len=r.m;end
    g=sort(reshape(r.pair,1,[]))+first-1;
    rows(k,4:6)={sprintf('%d–%d',g(1),g(1)+len-1),sprintf('%d–%d',g(2),g(2)+len-1),sprintf('%d',g(2)-g(1))};
    tA=motifdemo.sampleTime(g(1),fs);tB=motifdemo.sampleTime(g(2),fs);
    if strlength(tA)>0,rows(k,7:8)={char(tA),char(tB)};end
    rows{k,9}=sprintf('%.5g',r.distance);
    if status=="completed"
        rows{k,10}=sprintf('%.5f',r.correlation);rows{k,11}=sprintf('%.4f',r.runtime);
        exact(k)=true;pairs(k,:)=g;distances(k)=r.distance;
    end
end
% ---- đối chiếu với Brute Force ----
base=0;
for k=1:numel(entries)
    r=entries{k};
    if ~isempty(r) && isfield(r,'family') && string(r.family)=="BRUTEFORCE" && exact(k),base=k;break;end
end
matched=0;compared=0;
if base>0
    rb=entries{base};pb=sort(reshape(rb.pair,1,[]));db=rb.distance;tb=rb.runtime;
    ties=zeros(0,2);
    if isfield(rb,'detail') && isstruct(rb.detail) && isfield(rb.detail,'tiePairs'),ties=rb.detail.tiePairs;end
    for k=find(exact)
        r=entries{k};p=sort(reshape(r.pair,1,[]));
        if k==base
            rows(k,12:13)={'Mốc','1×'};continue;
        end
        compared=compared+1;
        if isequal(p,pb)
            label='Khớp';matched=matched+1;
        elseif ~isempty(ties) && ismember(p,ties,'rows')
            label='Khớp (đồng hạng)';matched=matched+1;
        else
            label=sprintf('Khác · Δd=%.2g',r.distance-db);
        end
        rows{k,12}=label;
        if isfinite(tb) && r.runtime>0,rows{k,13}=sprintf('%.3g×',tb/r.runtime);end
    end
end
summary="";tip="";
total=numel(entries);done=nnz(exact);
if total==0 || done==0
    if total>1,summary=sprintf("%d job chạy tuần tự",total);end
    return;
end
unique_=unique(pairs(exact,:),'rows');
if total==1
    summary=sprintf("Exact · A %d · B %d · cách %d mẫu",pairs(exact,1),pairs(exact,2),pairs(exact,2)-pairs(exact,1));
elseif size(unique_,1)==1
    summary=sprintf("%d/%d exact · cùng cặp A %d · B %d",done,total,unique_(1,1),unique_(1,2));
    tip="Các thuật toán exact trả về cùng vị trí A/B.";
else
    [best,where]=min(distances);
    summary=sprintf("%d/%d exact · %d cặp khác nhau · d_z nhỏ nhất %.5g (%s)",done,total,size(unique_,1),best,names(where));
    spread=max(distances(exact))-best;
    tip=sprintf("Chênh lệch d_z giữa các job exact: %.3g. Khi chênh lệch ≈ 0, các cặp khác nhau là đồng hạng (cùng khoảng cách tối ưu).",spread);
end
if compared>0
    summary=string(summary)+sprintf(" · khớp Brute Force %d/%d",matched,compared);
end
summary=string(summary);tip=string(tip);
end

function s=deviceNote(r)
% Nhãn thiết bị thực tế của bản GPU: rỗng khi chạy đúng trên GPU (hoặc bản CPU).
s="";
if ~isfield(r,'detail') || ~isstruct(r.detail),return;end
d=r.detail;
if isfield(d,'device') && isfield(d,'fallback') && strlength(string(d.fallback))>0
    s="→ CPU (dự phòng)";                     % bản GPU không chạy được trên GPU
elseif isfield(d,'gpu') && isstruct(d.gpu) && isfield(d.gpu,'gpuCalls')
    if strlength(string(d.gpu.reason))>0
        s="→ CPU (dự phòng)";                 % MOMP v9 GPU gặp lỗi GPU
    elseif d.gpu.gpuCalls==0
        s="→ CPU (chuỗi ngắn)";               % mọi bước MPX đều dưới ngưỡng dùng GPU
    end
end
end

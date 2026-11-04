function [rows,summary,tip]=resultRows(entries,meta,m)
%RESULTROWS Position/time table and one-line batch summary for result cards.
%   entries: cell array, one per job, each struct with id/family/version and
%   optionally status/pair/distance/correlation/runtime/runtimes/n (or []).
%   meta: run metadata (first, samplingHz). Pairs are local, 1-based.
%   Only "completed" rows are exact; "partial" rows stay labelled tạm thời.
if nargin<3,m=NaN;end
fs=NaN;if isfield(meta,'samplingHz'),fs=meta.samplingHz;end
first=1;if isfield(meta,'first'),first=meta.first;end
rows=cell(numel(entries),11);exact=false(1,numel(entries));pairs=nan(numel(entries),2);
distances=nan(1,numel(entries));names=strings(1,numel(entries));
for k=1:numel(entries)
    r=entries{k};
    rows(k,:)={k,'','Chờ chạy','—','—','—','—','—','—','—','—'};
    if isempty(r),continue;end
    name=string(r.family)+" · "+erase(string(r.version)," · tích hợp");names(k)=name;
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
summary=string(summary);tip=string(tip);
end

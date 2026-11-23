function [lower, ampUp, kUp] = lbmp_full_level(T, m, dd, ktip)
%LBMP_FULL_LEVEL lbMP ở một mức dd trên TOÀN chuỗi (chưa cắt tỉa).
%   Sao chép nguyên các dòng 36-62 của ui/integrations/MOMP/momp_v9_ui.m
%   với work = T và map = 1:n (vòng đầu tiên của MOMP luôn ở trạng thái
%   này). Dùng cho mục 4.5.2: so sánh lbMP với MP chính xác ở mọi mức dsr.
%   Đầu vào T phải đã qua momp_prepare (đã nạp thư mục tích hợp MOMP).
n = numel(T); L = n - m + 1; exclusion = floor(m/2);
work = T; map = (1:n)';
% --- các dòng dưới đây giống momp_v9_ui.m ---
nw=numel(work); padded=[work;repmat(work(end),mod(-nw,dd),1)];
[down,~]=paa(padded,numel(padded)/dd);
paddedMap=[map;map(end)+(1:mod(-nw,dd))'];
coarseMap=paddedMap(1:dd:end);
[amp,~,~]=mpx_v2(down,max(1,exclusion+1-(dd-1)),m/dd,coarseMap,true);
amp(~isfinite(amp))=0;
current=ktip(:,log2(dd));
starts=1:dd:nw-m+1;
originalStarts=map(starts);
k=current(min(originalStarts,L));
lowerCoarse=sqrt(dd)*amp(1:numel(starts))-k;
lower=-inf(size(k));
for i=1:numel(k)
    candidate=lowerCoarse-k(i);candidate(i)=NaN;
    lower=max(lower,candidate);
end
lower=repelem(lower,dd); lower=lower(1:nw-m+1);
% --- hết phần sao chép ---
ampUp = repelem(sqrt(dd)*amp(1:numel(starts)), dd); ampUp = ampUp(1:L);
kUp = repelem(k, dd); kUp = kUp(1:L);
end

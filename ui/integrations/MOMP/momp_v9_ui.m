function [best,pair,detail] = momp_v9_ui(T,m,scoreVariant,valid)
%MOMP_V9_UI Index-preserving integration of Shahcheraghi et al.'s MOMP v9.
% Source: src/MOMP/momp_v9.m and momp_v9_score.m, ICKG 2024.
% Uses the source KTIP triangle-bound formula, approximate MP, refinement,
% and multiresolution pruning. Changes are listed in ui/INTEGRATIONS.md.
% MPX covariance formulas: Kaveh Kamgar. This is a project integration,
% not an upstream release, and its runtime includes these corrections.
n=numel(T); L=n-m+1; exclusion=floor(m/2);
cap=64;if scoreVariant,cap=512;end
dd=min(cap,2^floor(log2(m/2)));
while mod(m,dd)~=0, dd=dd/2; end
initialRate=dd; stages=log2(dd)+1; step=0;
map=(1:n)'; work=T; pair=[nan nan];best=inf;
if scoreVariant
    positions=find(valid);
    pair=[positions(1),positions(end)];
    best=norm(motifdemo.normalize(T(pair(1):pair(1)+m-1))- ...
        motifdemo.normalize(T(pair(2):pair(2)+m-1)));
end
ktip=ktip_v1(T,m,dd);
history=zeros(0,4);
while true
    motifdemo.checkpoint(step,stages,"MOMP · PAA 1/"+dd,best,pair, ...
        struct('remainingSamples',numel(work),'initialSamples',n));
    if dd==1
        % Only real windows are eligible; minlag is inclusive in MPX.
        [P,~,locations]=mpx_v2(work,exclusion+1,m,map);
        [value,~]=min(P);
        if isfinite(value) && value<best
            pair=map(locations(:,1))';best=value;
        end
        history(end+1,:)=[dd,numel(work),best,toc(motifdemo.context("get").clock)];
        break;
    end
    % Complete PAA blocks with a repeated endpoint, never a fabricated motif.
    nw=numel(work); padded=[work;repmat(work(end),mod(-nw,dd),1)];
    [down,~]=paa(padded,numel(padded)/dd);
    % Alignment changes the gap between two starts by at most dd-1 samples.
    % Relax exclusion by this amount in ORIGINAL coordinates, not compressed
    % positions. Every eligible original pair retains an eligible coarse pair.
    paddedMap=[map;map(end)+(1:mod(-nw,dd))'];
    coarseMap=paddedMap(1:dd:end);
    [amp,~,locations]=mpx_v2(down,max(1,exclusion+1-(dd-1)),m/dd,coarseMap,true);
    coarseStarts=(locations(:,1)-1)*dd+1;
    if all(isfinite(coarseStarts)) && all(coarseStarts<=numel(map))
        anchors=map(coarseStarts);
        [best,pair]=refineOriginal(T,m,anchors,dd,valid,best,pair);
    end
    % Constant PAA projections carry no normalized lower-bound information.
    amp(~isfinite(amp))=0;
    % Exact KTIP and lower-bound expressions from the upstream compLB.
    current=ktip(:,log2(dd));
    starts=1:dd:nw-m+1;
    originalStarts=map(starts);
    k=current(min(originalStarts,L));
    lowerCoarse=sqrt(dd)*amp(1:numel(starts))-k;
    % Closed-form O(n/dd) equivalent of max over j~=i of (lowerCoarse - k(j)).
    nk=numel(k);
    if nk<=1
        lower=-inf(size(k));
    else
        [min1,idx1]=min(k,[],'omitnan');
        if isnan(min1)
            lower=-inf(size(k));
        else
            k2=k;k2(idx1)=NaN;
            min2=min(k2,[],'omitnan');
            minOther=repmat(min1,size(k));
            minOther(idx1)=min2;
            lower=lowerCoarse-minOther;
            if isnan(min2), lower(idx1)=-inf; end
            lower(isnan(lowerCoarse))=-inf;
        end
    end
    lower=repelem(lower,dd); lower=lower(1:nw-m+1);
    % All cells above best can be dropped. Retain margin as in upstream.
    targets=find(lower<=best+1e-10*max(1,best) | isnan(lower));
    history(end+1,:)=[dd,nw,best,toc(motifdemo.context("get").clock)]; %#ok<AGROW>
    if isempty(targets), break; end
    [work,map]=pruneOriginal(T,m,map,targets);
    dd=dd/2;step=step+1;
end
detail=struct('initialDownsampling',initialRate,'history',history, ...
    'historyColumns',["downsampling","remainingSamples","bestDistance","seconds"]);
end

function [best,pair]=refineOriginal(T,m,anchors,dd,valid,best,pair)
% Avoid concatenation-generated windows and enforce exclusion in original units.
L=numel(T)-m+1;
starts=unique([max(1,anchors(1)-dd+1):min(L,anchors(1)+dd-1), ...
    max(1,anchors(2)-dd+1):min(L,anchors(2)+dd-1)]);
starts=starts(valid(starts));
if numel(starts)<2,return;end
% The neighborhoods are small; exact direct distances create a valid upper bound.
Z=zeros(m,numel(starts));
for i=1:numel(starts), Z(:,i)=motifdemo.normalize(T(starts(i):starts(i)+m-1));end
for i=1:numel(starts)-1
    eligible=find(starts>starts(i)+floor(m/2));
    if isempty(eligible),continue;end
    d=sqrt(sum((Z(:,eligible)-Z(:,i)).^2,1));
    [v,p]=min(d);
    if v<best,best=v;pair=[starts(i),starts(eligible(p))];end
end
end

function [work,map]=pruneOriginal(T,m,map,targets)
% Keep overlapping neighborhoods once; translate each segment as upstream cat_T.
margin=floor(m/4);
edges=[1;find(diff(targets)>1)+1;numel(targets)+1];
ranges=zeros(numel(edges)-1,2);
for k=1:numel(edges)-1
    ranges(k,:)=[max(1,targets(edges(k))-margin), ...
        min(numel(map),targets(edges(k+1)-1)+m-1+margin)];
end
keep=false(numel(map),1);
for k=1:size(ranges,1),keep(ranges(k,1):ranges(k,2))=true;end
map=map(keep);work=T(map);
breaks=[1;find(diff(map)>1)+1;numel(map)+1];
for k=2:numel(breaks)-1
    first=breaks(k);last=breaks(k+1)-1;
    work(first:last)=work(first:last)+(work(first-1)-work(first));
end
end

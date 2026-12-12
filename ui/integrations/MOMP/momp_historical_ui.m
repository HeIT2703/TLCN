function [best,pair,detail]=momp_historical_ui(T,m,version,valid)
%MOMP_HISTORICAL_UI Source-specific self-join paths for MOMP v2 through v6.
% Shared safeguards enforce the MOMP Lab contract without replacing these
% versions with v9. Schedules, initialization, refinement neighborhoods,
% lower-bound loop style, join translation and KTIP implementation follow
% their respective upstream files. See ui/INTEGRATIONS.md for adaptations.
n=numel(T);L=n-m+1;exclusion=floor(m/2);
switch version
    case 2,requested=m/16;
    case 3,requested=2^floor(log2(m))/64;
    case 4
        if m<512,requested=2^floor(log2(m))/16;else,requested=2^floor(log2(m))/32;end
    case {5,6}
        if m<512,requested=2^floor(log2(m))/16;else,requested=2^floor(log2(m))/128;end
    otherwise,error('motifdemo:MompVersion','Unsupported historical MOMP version.');
end
% Historical sources assume dyadic divisibility. Preserve their requested
% schedule whenever possible; other valid m values use a safe dyadic divisor.
dd=2^floor(log2(max(1,min(requested,m/2))));
while mod(m,dd)~=0,dd=dd/2;end
initialRate=dd;stages=log2(dd)+1;step=0;
map=(1:n)';work=T;best=inf;pair=[nan nan];
translatedJoins=version>=5;randomInitial=version>=4;
if randomInitial
    % Choose an eligible pair directly; the source's retry-until-gap>m loop
    % can never finish for some otherwise valid short inputs.
    positions=find(valid);left=positions(positions<positions(end)-exclusion);
    i=left(randi(numel(left)));right=positions(positions>i+exclusion);
    j=right(randi(numel(right)));pair=[i j];
    best=norm(motifdemo.normalize(T(i:i+m-1))-motifdemo.normalize(T(j:j+m-1)));
end
initialBest=best;
phase="MOMP v"+version;
motifdemo.checkpoint(0,stages,phase+" · KTIP",best,pair);
ktipName="ktip_v1";
if dd==1
    ktip=zeros(L,0);
elseif version==6
    % Upstream v6 defaults to precomputing all KTIP columns (mem=0).
    ktip=ktip_v2(T,m,dd,false);ktipName="ktip_v2";
else
    ktip=ktip_v1(T,m,dd);
end
if version==6,ktipName="ktip_v2";end
history=zeros(0,4);
while true
    motifdemo.checkpoint(step,stages,phase+" · PAA 1/"+dd,best,pair, ...
        struct('remainingSamples',numel(work),'initialSamples',n));
    if dd==1
        [P,~,locations]=mpx_v2(work,exclusion+1,m,map);
        value=min(P);
        if isfinite(value) && value<best
            best=value;pair=map(locations(:,1))';
        end
        history(end+1,:)=[dd,numel(work),best,toc(motifdemo.context("get").clock)]; %#ok<AGROW>
        break;
    end
    nw=numel(work);padding=mod(-nw,dd);
    padded=[work;repmat(work(end),padding,1)];
    [down,~]=paa(padded,numel(padded)/dd);
    paddedMap=[map;map(end)+(1:padding)'];coarseMap=paddedMap(1:dd:end);
    % The coarse eligibility relaxation covers up to dd-1 samples of
    % alignment error. Artificial coarse windows may only loosen the bound.
    [amp,~,locations]=mpx_v2(down,max(1,exclusion+1-(dd-1)),m/dd,coarseMap,true);
    coarseStarts=(locations(:,1)-1)*dd+1;
    if all(isfinite(coarseStarts)) && all(coarseStarts<=numel(map))
        [best,pair]=refineOriginal(T,m,map(coarseStarts),dd,valid,best,pair,version);
    end
    amp(~isfinite(amp))=0;
    starts=1:dd:nw-m+1;originalStarts=map(starts);
    current=ktip(:,log2(dd));k=current(min(originalStarts,L));
    % An undefined cohort correction provides no pruning information.
    k(~isfinite(k))=inf;
    camp=sqrt(dd)*amp(1:numel(starts))-k;
    % Closed-form O(n/dd) equivalent of max_{j~=i}(camp - k(j)).
    nk=numel(k);
    if nk<=1
        lower=-inf(size(k));
    else
        [min1,idx1]=min(k,[],'omitnan');
        if isnan(min1) || isinf(min1)
            lower=-inf(size(k));
        else
            k2=k;k2(idx1)=NaN;
            min2=min(k2,[],'omitnan');
            minOther=repmat(min1,size(k));
            minOther(idx1)=min2;
            lower=camp-minOther;
            if isnan(min2) || isinf(min2), lower(idx1)=-inf; end
            lower(~isfinite(camp))=-inf;
        end
    end
    lower=repelem(lower,dd);lower=lower(1:nw-m+1);
    % The historical min(lower) <= lower condition is redundant. Retain
    % unknown bounds and roundoff margin so they cannot discard a real pair.
    targets=find(lower<=best+1e-10*max(1,best) | isnan(lower));
    history(end+1,:)=[dd,nw,best,toc(motifdemo.context("get").clock)]; %#ok<AGROW>
    if isempty(targets),break;end
    [work,map]=pruneRegions(T,m,map,targets,translatedJoins);
    dd=dd/2;step=step+1;
end
scores=zeros(0,2);
if randomInitial
    values=[initialBest;history(:,3)];times=[0;history(:,4)];
    if initialBest==0,convergence=ones(size(values));
    else,convergence=1-(values-best)/initialBest;end
    scores=[times,convergence];
end
detail=struct('sourceVersion',"v"+version,'requestedDownsampling',requested, ...
    'initialDownsampling',initialRate,'initialBestDistance',initialBest, ...
    'ktipImplementation',ktipName,'ktipMode',"precomputed", ...
    'translatedJoins',translatedJoins,'forwardOnlyRefinement',version==2, ...
    'history',history,'historyColumns', ...
    ["downsampling","remainingSamples","bestDistance","seconds"],'scores',scores);
end

function [best,pair]=refineOriginal(T,m,anchors,dd,valid,best,pair,version)
% v2 searches forward from each coarse start; v3-v6 extend to its left too.
L=numel(T)-m+1;left=dd-1;if version==2,left=0;end
starts=unique([max(1,anchors(1)-left):min(L,anchors(1)+dd-1), ...
    max(1,anchors(2)-left):min(L,anchors(2)+dd-1)]);
starts=starts(valid(starts));
if numel(starts)<2,return;end
Z=zeros(m,numel(starts));
for i=1:numel(starts),Z(:,i)=motifdemo.normalize(T(starts(i):starts(i)+m-1));end
for i=1:numel(starts)-1
    eligible=find(starts>starts(i)+floor(m/2));
    if isempty(eligible),continue;end
    distances=sqrt(sum((Z(:,eligible)-Z(:,i)).^2,1));
    [value,j]=min(distances);
    if value<best,best=value;pair=[starts(i),starts(eligible(j))];end
end
end

function [work,map]=pruneRegions(T,m,map,targets,translate)
% v2-v4 concatenate unshifted regions. v5-v6 apply the upstream cat_T shift.
margin=floor(m/4);edges=[1;find(diff(targets)>1)+1;numel(targets)+1];
keep=false(numel(map),1);
for k=1:numel(edges)-1
    first=max(1,targets(edges(k))-margin);
    last=min(numel(map),targets(edges(k+1)-1)+m-1+margin);
    keep(first:last)=true;
end
map=map(keep);work=T(map);
if translate
    breaks=[1;find(diff(map)>1)+1;numel(map)+1];
    for k=2:numel(breaks)-1
        first=breaks(k);last=breaks(k+1)-1;
        work(first:last)=work(first:last)+(work(first-1)-work(first));
    end
end
end

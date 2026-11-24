function result = runAlgorithm(T,m,id,options)
%RUNALGORITHM Unified fixed-m motif contract; timer excludes I/O and plotting.
arguments
    T
    m
    id
    options.Seed (1,1) double = 21
    options.CancelFile (1,1) string = ""
    options.Sink = []
end
catalog=motifdemo.catalog(); entry=catalog([catalog.id]==string(id));
if isempty(entry) || ~entry.enabled, error('motifdemo:Unavailable','Bản mã chưa được tích hợp.'); end
[T,valid]=motifdemo.validateInput(T,m);
% Translation/scaling of the full series preserves every z-normalized window.
% Centering reduces catastrophic cancellation in the historical FFT formulas.
Traw=T; T=T-T(1); amplitude=max(abs(T));
if amplitude>0, T=T/amplitude; end
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
integration=fullfile(root,'ui','integrations',entry.family);
if startsWith(string(id),"mass_"), integration=fullfile(root,'ui','integrations','MASS'); end
previousPath=path; cleanupPath=onCleanup(@()path(previousPath));
if isfolder(integration), addpath(integration,'-begin'); end
% Baseline và các bản GPU dùng thêm thư mục BASELINE/GPU (cầu nối CuPy, mpx_gpu).
if startsWith(string(id),"baseline_") || endsWith(string(id),"_gpu")
    addpath(fullfile(root,'ui','integrations','GPU'),'-begin');
    addpath(fullfile(root,'ui','integrations','BASELINE'),'-begin');
end
previousRng=rng; cleanupRng=onCleanup(@()rng(previousRng)); rng(options.Seed,'twister');
c=struct('cancelFile',options.CancelFile,'sink',options.Sink,'clock',tic,'last',-inf, ...
    'phase',"",'trace',{{}},'traceCompactions',0);
motifdemo.context("set",c);
started=tic;
switch string(id)
    case "momp_v2"
        [distance,pair,detail]=momp_v2_ui(T,m,valid);
    case "momp_v3"
        [distance,pair,detail]=momp_v3_ui(T,m,valid);
    case "momp_v4"
        [distance,pair,detail]=momp_v4_ui(T,m,valid);
    case "momp_v5"
        [distance,pair,detail]=momp_v5_ui(T,m,valid);
    case "momp_v6"
        [distance,pair,detail]=momp_v6_ui(T,m,valid);
    case "baseline_mass_v1"
        [distance,pair,detail]=baseline_mass_v1(T,m,valid,"cpu");
    case "baseline_mass_v1_gpu"
        [distance,pair,detail]=baseline_mass_v1(T,m,valid,"gpu");
    case "momp_v9_gpu"
        [distance,pair,detail]=momp_v9_gpu_ui(T,m,false,valid);
    case {"momp_v9","momp_score"}
        [distance,pair,detail]=momp_v9_ui(T,m,string(id)=="momp_score",valid);
    case "stamp"
        [P,I]=Time_series_Self_Join_Fast(T,m);
        P(~valid)=inf; [distance,i]=min(P);pair=[i,I(i)];detail=struct;
    case {"mass_v2","mass_v3","mass_v4"}
        [distance,pair]=motifdemo.massSearch(T,m,string(id),valid);detail=struct;
    case "stomp"
        [P,I,detail]=stomp_mstamp_ui(T,m,valid);
        P(~valid)=inf;[distance,i]=min(P);pair=[i,I(i)];
    case "stream_incr"
        % Replay the whole input through the streaming engine, sample by sample.
        engine=motifdemo.IncrementalMotif(m,numel(T));
        for s=1:numel(T),engine.append(T(s));end
        distance=engine.Best;pair=engine.Pair;
        detail=struct('updates',engine.Updates,'resyncs',engine.Resyncs,'maxDrift',engine.MaxDrift);
end
runtime=toc(started);
pair=sort(pair(:)');
if numel(pair)~=2 || any(~isfinite(pair)) || any(pair<1) || any(pair>numel(T)-m+1) ...
        || pair(2)-pair(1)<=floor(m/2) || any(~valid(pair)) || ~isfinite(distance)
    error('motifdemo:InvalidResult','%s trả về cặp motif không hợp lệ: %s (d=%g).',id,mat2str(pair),distance);
end
za=motifdemo.normalize(Traw(pair(1):pair(1)+m-1));
zb=motifdemo.normalize(Traw(pair(2):pair(2)+m-1));
recomputed=norm(za-zb);
if abs(recomputed-distance)>1e-5*max(1,sqrt(m))
    error('motifdemo:Numerical','Khoảng cách trả về không khớp hai đoạn gốc (%.9g / %.9g).',distance,recomputed);
end
result=struct('id',entry.id,'family',entry.family,'version',entry.version, ...
    'author',entry.author,'source',entry.source,'sourceFile',entry.file, ...
    'adapterVersion',"2.2.0",'status',"completed",'exact',true,'pair',pair, ...
    'distance',recomputed,'algorithmDistance',distance,'correlation',dot(za,zb)/m, ...
    'runtime',runtime,'n',numel(T),'m',m,'exclusionZone',floor(m/2), ...
    'seed',options.Seed,'detail',detail,'matlabVersion',string(version));
motifdemo.checkpoint(1,1,"Hoàn tất",recomputed,pair);
c=motifdemo.context("get");
result.trace=c.trace;result.traceCompactions=c.traceCompactions;
result.traceRuntime=runtime;
end

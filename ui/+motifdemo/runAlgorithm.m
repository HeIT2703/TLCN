function result = runAlgorithm(T,m,id,options)
%RUNALGORITHM Unified fixed-m motif contract; timer excludes I/O and plotting.
% Catalog entries with an 'original' id run the authors' code through run_original
% (ui/integrations/ORIGINAL), the same adapter used by the thesis experiments.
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
if strlength(entry.original)>0
    result=runOriginalEntry(T,m,entry,options);
    return;
end
% stream_incr: the project's streaming engine. Translation of the full series preserves every
% z-normalized window and reduces cancellation in its recurrences.
Traw=T; T=T-T(1); amplitude=max(abs(T));
if amplitude>0, T=T/amplitude; end
previousRng=rng; cleanupRng=onCleanup(@()rng(previousRng)); rng(options.Seed,'twister');
c=struct('cancelFile',options.CancelFile,'sink',options.Sink,'clock',tic,'last',-inf, ...
    'phase',"",'trace',{{}},'traceCompactions',0);
motifdemo.context("set",c);
started=tic;
switch string(id)
    case "stream_incr"
        % Replay the whole input through the streaming engine, sample by sample.
        engine=motifdemo.IncrementalMotif(m,numel(T));
        for s=1:numel(T),engine.append(T(s));end
        distance=engine.Best;pair=engine.Pair;
        detail=struct('updates',engine.Updates,'resyncs',engine.Resyncs,'maxDrift',engine.MaxDrift);
    otherwise
        error('motifdemo:Unavailable','Bản mã chưa được tích hợp.');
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

function result=runOriginalEntry(T,m,entry,options)
% Authors' original code through the shared adapter. T is passed unchanged (no centering or
% scaling), exactly as in the experiments. The original code has no progress checkpoints:
% the UI stops such a run by ending the worker process.
if strlength(options.CancelFile)>0 && isfile(options.CancelFile)
    error('motifdemo:Cancelled','Người dùng đã dừng lần chạy.');
end
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
adapter=fullfile(root,'ui','integrations','ORIGINAL');
previousPath=path; cleanupPath=onCleanup(@()path(previousPath));
addpath(adapter,'-begin');
previousRng=rng; cleanupRng=onCleanup(@()rng(previousRng));
c=struct('cancelFile',options.CancelFile,'sink',options.Sink,'clock',tic,'last',-inf, ...
    'phase',"",'trace',{{}},'traceCompactions',0);
motifdemo.context("set",c);
r=run_original(T,m,entry.original,Seed=options.Seed);
if r.status~="ok"
    error('motifdemo:Original','%s (mã gốc) dừng với lỗi: %s',entry.version,r.message);
end
pair=r.pair;
za=motifdemo.normalize(T(pair(1):pair(1)+m-1));
zb=motifdemo.normalize(T(pair(2):pair(2)+m-1));
detail=struct('codeSource',"original",'adapter',"ui/integrations/ORIGINAL/run_original.m", ...
    'files',r.files,'sha256',r.sha256,'parameters',r.parameters, ...
    'reportedDistance',r.reportedDistance,'separation',r.separation);
result=struct('id',entry.id,'family',entry.family,'version',entry.version, ...
    'author',entry.author,'source',entry.source,'sourceFile',entry.file, ...
    'adapterVersion',"3.0.0 · mã gốc",'status',"completed",'exact',true,'pair',pair, ...
    'distance',r.distance,'algorithmDistance',r.reportedDistance,'correlation',dot(za,zb)/m, ...
    'runtime',r.runtime,'n',numel(T),'m',m,'exclusionZone',floor(m/2), ...
    'seed',options.Seed,'detail',detail,'matlabVersion',string(version));
motifdemo.checkpoint(1,1,"Hoàn tất",r.distance,pair);
c=motifdemo.context("get");
result.trace=c.trace;result.traceCompactions=c.traceCompactions;
result.traceRuntime=r.runtime;
end

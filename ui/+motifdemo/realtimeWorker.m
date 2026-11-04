function realtimeWorker(config,T,meta,folder)
%REALTIMEWORKER Recompute exact motifs on growing prefixes of a dataset.
% One MATLAB process remains alive for one selected algorithm/version.
% If computation falls behind, the next round takes the latest arrived prefix
% instead of accumulating an unbounded queue of obsolete rounds.
catalog=motifdemo.catalog();ids=string(config.ids);
if numel(ids)~=1
    error('motifdemo:StreamSingle','Streaming chỉ hỗ trợ Chạy đơn với một bản mã.');
end
interval=config.streamInterval;
validateattributes(interval,{'numeric'},{'scalar','real','finite','positive'});
cancelFile=string(fullfile(folder,'cancel'));
manifest=jsondecode(fileread(fullfile(config.root,'SOURCES.json')));
files=manifest.files;if ~iscell(files),files=num2cell(files);end
paths=cellfun(@(f)string(f.path),files);
integrationManifest=jsondecode(fileread(fullfile(config.root,'ui','integrations','manifest.json')));
epoch=motifdemo.utcSeconds();lastCount=0;
motifdemo.writeEvent(folder,struct('kind',"stream_start",'epoch',epoch, ...
    'sourceN',numel(T),'samplesPerTick',1,'interval',interval));
while ~isfile(cancelFile)
    [count,tick]=motifdemo.streamPosition(numel(T),interval,motifdemo.utcSeconds()-epoch);
    if count<=lastCount,pause(.05);continue;end
    lastCount=count;prefix=T(1:count);
    snapshotMeta=meta;snapshotMeta.n=count;snapshotMeta.last=meta.first+count-1;
    frame=struct('n',count,'streamTick',tick,'streamStartedAt',epoch, ...
        'streamSnapshotAt',epoch+tick*interval,'streamSourceN',numel(T), ...
        'streamSamplesPerTick',1,'streamInterval',interval);
    if count<2*config.m
        event=frame;event.kind="stream_waiting";
        event.message=sprintf('Đang thu thập · %d/%d mẫu · cần ít nhất %d mẫu',count,numel(T),2*config.m);
        motifdemo.writeEvent(folder,event);continue;
    end
    try
        motifdemo.validateInput(prefix,config.m);
    catch exception
        if ~strcmp(exception.identifier,'motifdemo:NoPair'),rethrow(exception);end
        event=frame;event.kind="stream_waiting";event.message=string(exception.message);
        motifdemo.writeEvent(folder,event);
        if count==numel(T),break;end
        continue;
    end
    for job=1:numel(ids)
        if isfile(cancelFile),break;end
        entry=catalog([catalog.id]==ids(job));
        event=frame;event.kind="started";event.job=job;event.id=ids(job);
        motifdemo.writeEvent(folder,event);
        timings=[];
        try
            for repeat=1:config.repeats
                result=motifdemo.runAlgorithm(prefix,config.m,ids(job), ...
                    Seed=config.seed,CancelFile=cancelFile, ...
                    Sink=@(e)sendProgress(folder,e,job,repeat,frame));
                timings(end+1)=result.runtime; %#ok<AGROW>
            end
            result.runtime=median(timings);result.runtimes=timings;result.traceRepeat=config.repeats;
            result.dataset=snapshotMeta;result.globalPair=result.pair+meta.first-1;
            index=find(paths==entry.file,1);result.sourceSHA256=string(files{index}.sha256);
            result.integrationManifest=integrationManifest;
            fields=fieldnames(frame);
            for k=1:numel(fields),result.(fields{k})=frame.(fields{k});end
            result.executionMode="realtime";result.streamComputedAt=motifdemo.utcSeconds();
            result.streamLatency=max(0,result.streamComputedAt-result.streamSnapshotAt);
            file=sprintf('frame_%06d_job_%03d.mat',tick,job);
            save(fullfile(folder,file),'result');
            save(fullfile(folder,sprintf('job_%03d.mat',job)),'result');
            event=frame;event.kind="result";event.job=job;event.file=file;event.status=result.status;
            motifdemo.writeEvent(folder,event);
        catch exception
            status="error";if strcmp(exception.identifier,'motifdemo:Cancelled'),status="cancelled";end
            result=struct('id',ids(job),'family',entry.family,'version',entry.version, ...
                'status',status,'exact',false,'message',string(exception.message), ...
                'identifier',string(exception.identifier),'runtime',NaN,'n',count,'streamTick',tick);
            save(fullfile(folder,sprintf('frame_%06d_job_%03d_failed.mat',tick,job)),'result');
            % An interrupted new round must not erase a completed older prefix.
            event=frame;event.kind="frame_error";event.job=job;event.message=result.message;event.status=status;
            motifdemo.writeEvent(folder,event);
        end
    end
    if count==numel(T),break;end
end
motifdemo.writeEvent(folder,struct('kind',"finished",'cancelled',isfile(cancelFile),'n',lastCount));
end
function sendProgress(folder,event,job,repeat,frame)
fields=fieldnames(frame);
for k=1:numel(fields),event.(fields{k})=frame.(fields{k});end
event.job=job;event.repeat=repeat;motifdemo.writeEvent(folder,event);
end

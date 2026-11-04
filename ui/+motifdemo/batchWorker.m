function batchWorker(configPath)
%BATCHWORKER Separate MATLAB process; sequential jobs, one shared dataset.
folder=fileparts(configPath);
try
    config=jsondecode(fileread(configPath));
    input=load(fullfile(folder,'input.mat'),'T','meta');
    T=input.T;meta=input.meta;
    motifdemo.writeEvent(folder,struct('kind',"ready"));
    if isfield(config,'executionMode') && string(config.executionMode)=="realtime"
        motifdemo.realtimeWorker(config,T,meta,folder);return;
    end
    catalog=motifdemo.catalog();ids=string(config.ids);cancelFile=string(fullfile(folder,'cancel'));
    for job=1:numel(ids)
        if isfile(cancelFile),break;end
        entry=catalog([catalog.id]==ids(job));
        motifdemo.writeEvent(folder,struct('kind',"started",'job',job,'id',ids(job)));
        timings=[];result=struct;
        try
            for repeat=1:config.repeats
                result=motifdemo.runAlgorithm(T,config.m,ids(job), ...
                    Seed=config.seed,CancelFile=cancelFile, ...
                    Sink=@(e)sendProgress(folder,e,job,repeat));
                timings(end+1)=result.runtime; %#ok<AGROW>
            end
            result.runtime=median(timings);result.runtimes=timings;
            result.traceRepeat=config.repeats;
            result.dataset=meta;result.globalPair=result.pair+meta.first-1;
            manifest=jsondecode(fileread(fullfile(config.root,'SOURCES.json')));
            files=manifest.files;
            if ~iscell(files),files=num2cell(files);end
            paths=cellfun(@(f)string(f.path),files);
            index=find(paths==entry.file,1);
            result.sourceSHA256=string(files{index}.sha256);
            result.integrationManifest=jsondecode(fileread(fullfile(config.root,'ui','integrations','manifest.json')));
        catch exception
            status="error";
            if strcmp(exception.identifier,'motifdemo:Cancelled'),status="cancelled";end
            result=struct('id',ids(job),'family',entry.family,'version',entry.version, ...
                'status',status,'exact',false,'message',string(exception.message), ...
                'identifier',string(exception.identifier),'runtime',NaN,'runtimes',timings);
        end
        save(fullfile(folder,sprintf('job_%03d.mat',job)),'result');
        motifdemo.writeEvent(folder,struct('kind',"result",'job',job,'status',result.status));
        if isfile(cancelFile),break;end
    end
    motifdemo.writeEvent(folder,struct('kind',"finished",'cancelled',isfile(cancelFile)));
catch exception
    motifdemo.writeEvent(folder,struct('kind',"fatal",'message',string(getReport(exception,'extended','hyperlinks','off'))));
    rethrow(exception);
end
end
function sendProgress(folder,event,job,repeat)
event.job=job;event.repeat=repeat;motifdemo.writeEvent(folder,event);
end

function smoke_realtime
% Single-algorithm streaming: one element/tick, growing-prefix exact answers.
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(root);
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
assert(app.StreamInterval.Value==.5 && ~app.StreamToggle.Value);
assert(motifdemo.streamPosition(48,.5,.499)==0);
assert(motifdemo.streamPosition(48,.5,.5)==1);
assert(motifdemo.streamPosition(48,.5,1.499)==2);
assert(motifdemo.streamPosition(48,.1,.3)==3);
assert(motifdemo.streamPosition(48,.5,100)==48);
app.StreamToggle.Value=true;app.onStreamToggle();assert(app.WindowSize.Value==64);
for mode=["families","versions"]
    app.Mode.Value=char(mode);app.onMode();
    assert(~app.StreamToggle.Value && strcmp(app.StreamToggle.Enable,'off'));
    assert(strcmp(app.StreamInterval.Enable,'off') && numel(app.selectedJobs())>=2);
end
config=struct('ids',["momp_v9","stamp"],'streamInterval',.5);
try
    motifdemo.realtimeWorker(config,ones(8,1),struct,root);
    error('test:ExpectedFailure','Expected the single-job guard.');
catch exception
    assert(strcmp(exception.identifier,'motifdemo:StreamSingle'));
end
fprintf('STREAMING_SINGLE_MODE_GATE_PASS=1\n');
rng(91);T=randn(48,1);q=randn(4,1);later=randn(4,1);
T(3:6)=q;T(9:12)=q+.05*randn(4,1);T(41:44)=later;T(45:48)=later;
checked=0;rounds=0;
for family=["MOMP","STAMP","STOMP"]
    app.Mode.Value='single';app.Family.Value=char(family);app.onFamily();app.M.Value=4;
    fixture(app,T);app.StreamToggle.Value=true;app.StreamEngine.Value='worker';app.StreamInterval.Value=.12;
    app.startRun();assert(app.Running && app.RealtimeMode && isempty(app.RunData));
    assert(isscalar(app.JobIds) && isempty(app.StreamTimer));
    waitFor(app,120,T);
    assert(app.ReceivedCount==48 && app.CanBrowse && isempty(app.PollTimer));
    assert(strcmp(app.StreamToggle.Enable,'on') && strcmp(app.StreamInterval.Enable,'on'));
    config=jsondecode(fileread(fullfile(app.RunFolder,'run.json')));
    assert(config.streamInterval==.12 && ~isfield(config,'samplesPerSecond'));
    files=dir(fullfile(app.RunFolder,'frame_*_job_*.mat'));prefixes=[];
    for k=1:numel(files)
        assert(~contains(files(k).name,'failed'),'Streaming job failed: %s',files(k).name);
        saved=load(fullfile(files(k).folder,files(k).name),'result');r=saved.result;
        assert(r.exact && r.status=="completed" && r.streamTick==r.n);
        assert(r.streamSamplesPerTick==1 && r.streamInterval==.12);
        assert(abs(r.streamSnapshotAt-(r.streamStartedAt+r.n*.12))<1e-6);
        assert(all(r.pair+r.m-1<=r.n));
        assert(r.dataset.last==5000+r.n && isequal(r.globalPair,r.pair+5000));
        assert(abs(r.distance-oracle(T(1:r.n),4))<2e-6);
        prefixes(end+1)=r.n;checked=checked+1; %#ok<AGROW>
    end
    assert(numel(unique(prefixes))>=2);
    assert(isscalar(app.Results) && app.Results{1}.n==48 && app.Results{1}.distance<1e-8);
    assert(contains(app.CardStatuses{1}.Text,'48 mẫu'));
    rounds=rounds+numel(unique(prefixes));
    fprintf('STREAMING_FAMILY_PASS=%s PREFIXES=%d\n',family,numel(unique(prefixes)));
end
% Popup keeps a measured snapshot after the live prefix advances.
final=app.Results;earlier=find(prefixes<48,1);
saved=load(fullfile(files(earlier).folder,files(earlier).name),'result');
app.Results={saved.result};app.RunData=T(1:saved.result.n);
app.RunMetadata=saved.result.dataset;app.ReceivedCount=saved.result.n;
detail=app.inspectResult(1);assert(detail.Result.n==saved.result.n);
app.Results=final;app.receiveThrough(48);
assert(isequal(detail.Data,T(1:detail.Result.n)) && detail.Result.n<48);
latest=app.inspectResult(1);assert(latest.Result.n==48 && ~isgraphics(detail.Figure));
csv=fullfile(app.RunFolder,'realtime_summary.csv');app.exportResults(csv);summary=readtable(csv);
assert(summary.ReceivedSamples==48 && summary.StreamTick==48 && summary.PlaybackIntervalSeconds==.12);
assert(oracle(T(1:min(prefixes)),4)>1e-4 && oracle(T,4)<1e-8);
fprintf('STREAMING_PREFIX_ORACLE_PASS=%d PREFIXES=%d\nSTREAMING_FUTURE_DATA_ISOLATION_PASS=1\n',checked,rounds);
% Stop during collection: no fabricated motif, reception stays frozen.
app.Mode.Value='single';app.Family.Value='MOMP';app.onFamily();app.M.Value=8;
fixture(app,T);app.StreamToggle.Value=true;app.StreamEngine.Value='worker';app.StreamInterval.Value=.5;app.startRun();started=tic;
while app.ReceivedCount<2 && app.Running && toc(started)<60,drawnow;pause(.02);end
assert(app.Running && app.ReceivedCount<16 && isempty(app.Results{1}));
app.stopRun();frozen=app.ReceivedCount;waitFor(app,30,T);
assert(app.ReceivedCount==frozen && numel(app.RunData)==frozen);
assert(~app.Results{1}.exact && isempty(app.StreamTimer) && isempty(app.PollTimer));
fprintf('STREAMING_WAITING_STOP_PASS=1 RECEIVED=%d\n',frozen);
% Stop after an exact result, before reaching the end of the dataset.
app.M.Value=4;app.clearResults();fixture(app,T);
app.StreamToggle.Value=true;app.StreamEngine.Value='worker';app.StreamInterval.Value=.2;app.startRun();started=tic;
while app.Running && toc(started)<60
    drawnow;pause(.02);
    if ~isempty(app.Results{1}) && app.Results{1}.status=="completed",break;end
end
assert(app.Running && app.ReceivedCount<48 && app.Results{1}.exact);
previous=app.Results{1};app.stopRun();frozen=app.ReceivedCount;waitFor(app,30,T);
assert(app.ReceivedCount==frozen && app.Results{1}.exact);
assert(app.Results{1}.n>=previous.n && app.Results{1}.n<=frozen);
fprintf('STREAMING_RESULT_STOP_PASS=1\nSTREAMING_REALTIME_SMOKE_PASS=1\n');
end
function waitFor(app,seconds,T)
started=tic;
while app.Running && toc(started)<seconds
    drawnow;pause(.02);
    if isfinite(app.StreamEpoch)
        snapshot=app.RunData;count=numel(snapshot);
        allowed=motifdemo.streamPosition(numel(T),app.PlaybackInterval,motifdemo.utcSeconds()-app.StreamEpoch);
        assert(count<=allowed && isequal(snapshot,T(1:count)));
    end
end
assert(~app.Running,'Streaming did not finish: %s',app.Status.Text);
end
function fixture(app,T)
app.T=T;app.Metadata.first=5001;app.Metadata.last=5000+numel(T);
app.Metadata.n=numel(T);app.Metadata.originalN=5000+numel(T);
app.Metadata.label="Synthetic · single-sample streaming";app.WindowSize.Value=12;
end
function best=oracle(T,m)
% Direct population z-distance, independent of FFT/Matrix Profile code.
best=inf;
for i=1:numel(T)-m+1
    a=T(i:i+m-1);sa=std(a,1);if sa==0,continue;end
    a=(a-mean(a))/sa;
    for j=i+floor(m/2)+1:numel(T)-m+1
        b=T(j:j+m-1);sb=std(b,1);if sb==0,continue;end
        best=min(best,norm(a-(b-mean(b))/sb));
    end
end
end

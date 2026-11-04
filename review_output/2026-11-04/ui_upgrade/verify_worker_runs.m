% End-to-end checks with the real child MATLAB worker after the UI upgrade.
% Writes evidence only into this folder and new run folders under results/.
here=fileparts(mfilename('fullpath'));shots=fullfile(here,'screens');if ~isfolder(shots),mkdir(shots);end
root='D:\Learning\KLCN\Code';cd(root);addpath(root,fullfile(root,'ui'));
report=struct;
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
app.Figure.Position=[40 40 1460 900];

%% 1) Single MOMP v9 · MIT-BIH record 100 · m=180 · n=4096 (oracle from the earlier audit)
app.Dataset.Value='dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat';app.onDataset();
app.M.Value=180;app.Count.Value=4096;assert(app.loadData());
app.startRun();waitFor(app,300);
r=app.Results{1};
assert(string(r.status)=="completed" && r.exact,'single: %s',jsonencode(r));
assert(isequal(r.globalPair,[660 3280]),'single pair %s',mat2str(r.globalPair));
assert(abs(r.distance-0.9483537208092343)<1e-9,'single distance %.16g',r.distance);
xl=app.OverviewAxes.XLim;assert(xl(1)<=660 && xl(2)>=839,'A not in view');
data=app.ResultTable.Data;
assert(isequal(data(1,[3 4 5 7 8]),{'Exact','660–839','3280–3459','1.831 s','9.108 s'}),'table %s',strjoin(string(data(1,:)),' | '));
assert(numel(findobj(app.CardRawA{1},'Tag','card-raw'))==1 && numel(findobj(app.CardAxesA{1},'Type','line'))==2);
settle();exportapp(app.Figure,fullfile(shots,'w1-single-ecg-worker-1460.png'));
csv=fullfile(here,'w1-single.csv');app.exportResults(csv);
T1=readtable(csv);
assert(isequal(T1.Properties.VariableNames,{'Algorithm','Version','Status','Index1','Index2','Distance','RuntimeSeconds','m','Dataset','SegmentStart'}));
report.single=struct('runFolder',app.RunFolder,'pair',r.globalPair,'distance',r.distance,'runtime',r.runtime, ...
    'tableRow',{data(1,:)},'csvColumns',{T1.Properties.VariableNames});
fprintf('W1_SINGLE_PASS\n');

%% 2) Batch thuật toán · same input
app.Mode.Value='families';app.onMode();app.startRun();waitFor(app,400);
pairs=cellfun(@(x)x.globalPair,app.Results,'UniformOutput',false);
assert(all(cellfun(@(x)string(x.status)=="completed",app.Results)));
assert(all(cellfun(@(p)isequal(p,[660 3280]),pairs)),'families pairs differ');
assert(startsWith(string(app.BatchSummary.Text),"3/3 exact · cùng cặp A 660 · B 3280"),app.BatchSummary.Text);
settle();exportapp(app.Figure,fullfile(shots,'w2-families-ecg-worker-1460.png'));
app.ResultView.Value='table';app.onResultView();settle();
exportapp(app.Figure,fullfile(shots,'w2-families-table-worker-1460.png'));
app.ResultView.Value='cards';app.onResultView();
app.exportResults(fullfile(here,'w2-families.csv'));
report.families=struct('runFolder',app.RunFolder,'summary',string(app.BatchSummary.Text), ...
    'runtimes',cellfun(@(x)x.runtime,app.Results));
fprintf('W2_FAMILIES_PASS\n');

%% 3) Batch phiên bản · MOMP 7 bản · Synthetic m=128
app.Dataset.Value='synthetic';app.onDataset();app.M.Value=128;app.Count.Value=4096;assert(app.loadData());
app.Mode.Value='versions';app.Family.Value='MOMP';app.onFamily();
assert(numel(app.selectedJobs())==7);
app.startRun();waitFor(app,600);
assert(all(cellfun(@(x)string(x.status)=="completed",app.Results)));
d=cellfun(@(x)x.distance,app.Results);assert(max(d)-min(d)<1e-6);
app.Figure.Position=[40 40 1180 780];settle();
exportapp(app.Figure,fullfile(shots,'w3-momp7-worker-1180.png'));
report.versions=struct('runFolder',app.RunFolder,'summary',string(app.BatchSummary.Text),'distances',d, ...
    'overviewInnerHeight',app.OverviewAxes.InnerPosition(4));
app.Figure.Position=[40 40 1460 900];
fprintf('W3_VERSIONS_PASS\n');

%% 4) Streaming STOMP · 48 samples · m=4 · 0.12 s/sample; display must not run ahead
rng(91);T=randn(48,1);q=randn(4,1);later=randn(4,1);
T(3:6)=q;T(9:12)=q+.05*randn(4,1);T(41:44)=later;T(45:48)=later;
app.Mode.Value='single';app.Family.Value='STOMP';app.onFamily();app.M.Value=4;
app.T=T;app.Metadata.first=5001;app.Metadata.last=5048;app.Metadata.n=48;app.Metadata.originalN=5048;
app.WindowSize.Value=12;app.StreamToggle.Value=true;app.StreamInterval.Value=.12;
app.startRun();started=tic;observations=0;
while app.Running && toc(started)<180
    drawnow;pause(.1);
    if isfinite(app.StreamEpoch)
        % Query graphics first, then the received count: a property query may
        % let a queued callback deliver samples, which would make an earlier
        % count stale (see verify_stream_ordering.m).
        series=findobj(app.MiniAxes,'Tag','minimap-series');
        line=findobj(app.OverviewAxes,'Tag','overview-series');
        count=numel(app.RunData);
        allowed=motifdemo.streamPosition(48,app.PlaybackInterval,motifdemo.utcSeconds()-app.StreamEpoch);
        assert(count<=allowed && isequal(app.RunData,T(1:count)));
        % Stricter than visibility: even a hidden map may hold no future sample.
        drawn=series.XData(isfinite(series.XData));
        if ~isempty(drawn),assert(max(drawn)<=count,'minimap ahead: %g > %d',max(drawn),count);end
        if strcmp(line.Visible,'on')
            assert(max(line.UserData)<=count,'overview ahead: max %g > count %d (received %d, streaming %d, xlim %s, n %d)', ...
                max(line.UserData),count,app.ReceivedCount,app.Streaming,mat2str(app.OverviewAxes.XLim,4),numel(line.UserData));
        end
        observations=observations+1;
    end
end
assert(~app.Running,'stream timeout: %s',app.Status.Text);
r=app.Results{1};assert(string(r.status)=="completed" && r.n==48);
settle();exportapp(app.Figure,fullfile(shots,'w4-stream-finished-1460.png'));
report.stream=struct('runFolder',app.RunFolder,'observations',observations,'pair',r.globalPair, ...
    'distance',r.distance,'tableRow',{app.ResultTable.Data(1,:)});
app.StreamToggle.Value=false;app.onStreamToggle();
fprintf('W4_STREAM_PASS observations=%d\n',observations);

%% 5) Dừng mềm và buộc dừng
app.Family.Value='STAMP';app.onFamily();app.Dataset.Value='synthetic';app.onDataset();
app.Count.Value=4096;app.M.Value=64;assert(app.loadData());app.Repeats.Value=20;
app.startRun();waitProgress(app);app.stopRun();waitFor(app,60);
soft=app.Results{1};assert(~soft.exact && ismember(string(soft.status),["cancelled","not_completed"]));
app.startRun();waitProgress(app);app.stopRun();app.stopRun();
assert(~app.Running);hard=app.Results{1};
assert(~hard.exact && string(hard.status)=="not_completed");
assert(isempty(app.PollTimer) && ~app.Process.isAlive());
assert(string(app.ViewSlider.Enable)=="on",'browsing reopens after stop');
report.stop=struct('soft',string(soft.status),'hard',string(hard.status));
app.Repeats.Value=1;
fprintf('W5_STOP_PASS\n');

fid=fopen(fullfile(here,'worker_verification.json'),'w','n','UTF-8');
fprintf(fid,'%s',jsonencode(report,'PrettyPrint',true));fclose(fid);
fprintf('WORKER_VERIFICATION_DONE\n');

function waitFor(app,seconds)
started=tic;reported=-inf;
while app.Running && toc(started)<seconds
    drawnow;pause(.2);
    if toc(started)-reported>20,fprintf('STATUS=%s\n',app.Status.Text);reported=toc(started);end
end
assert(~app.Running,'timeout: %s',app.Status.Text);
end

function waitProgress(app)
started=tic;
while isempty(fieldnames(app.LastProgress)) && app.Running && toc(started)<180
    drawnow;pause(.2);
end
assert(app.Running,'Expected an active job to stop.');
end

function settle()
drawnow;pause(2.5);drawnow;pause(.5);drawnow;
end

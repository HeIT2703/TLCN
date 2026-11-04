function evidence=verify_ui_sync_native(phase)
% Read-only application audit. Only new audit/run artifacts are written.
out=fileparts(mfilename('fullpath'));root=fileparts(fileparts(fileparts(out)));
addpath(root,fullfile(root,'ui'));phase=string(phase);
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
try
    switch phase
        case "catalog"
            evidence=auditCatalog(app,out);
        case "batch"
            evidence=auditBatch(app,out);
        case "stream"
            evidence=auditStream(app,out);
        case "stop"
            evidence=auditStop(app);
        otherwise
            error('uiAudit:Phase','Unknown audit phase.');
    end
    evidence.completed=true;
    writeJson(fullfile(out,phase+".json"),evidence);
    fprintf('UI_AUDIT_PHASE_COMPLETED=%s\n',phase);
catch exception
    writeJson(fullfile(out,phase+".json"),struct('completed',false, ...
        'identifier',string(exception.identifier),'message',string(exception.message), ...
        'report',string(getReport(exception,'extended','hyperlinks','off'))));
    rethrow(exception);
end
end

function evidence=auditCatalog(app,out)
families=["MOMP","STAMP","STOMP"];counts=[7 4 1];ids=cell(1,3);
assert(isequal(string(app.Family.Items),families));
assert(string(app.Version.Value)=="momp_v9");
for f=1:3
    app.Family.Value=char(families(f));app.onFamily();
    ids{f}=string(app.Version.ItemsData);assert(numel(ids{f})==counts(f));
    for id=ids{f}
        app.Version.Value=char(id);callback=app.VersionHelp.ButtonPushedFcn;
        callback(app.VersionHelp,[]);
        info=app.HelpWindows{end}.UserData;
        % Cached dialogs need not be the last item: inspect by requested ID.
        window=app.showAlgorithmHelp(id);info=window.UserData;
        assert(string(info.id)==id && isfile(fullfile(app.Root,info.sourceFile)));
        assert(numel(findobj(window,'Type','uitab'))==4);
    end
    app.Mode.Value='versions';app.onMode();assert(isequal(app.selectedJobs(),ids{f}));
    app.JobIds=ids{f};app.Results=cell(1,numel(ids{f}));app.createCards();
    for k=1:numel(ids{f})
        button=findobj(app.Plan,'Tag',char("variant-help-"+ids{f}(k)));
        callback=button.ButtonPushedFcn;callback(button,[]);
        callback=app.CardHelpButtons{k}.ButtonPushedFcn;callback(app.CardHelpButtons{k},[]);
        assert(isgraphics(app.showAlgorithmHelp(ids{f}(k))));
    end
    app.Mode.Value='single';app.onMode();
end
enabled=app.Catalog([app.Catalog.enabled]);assert(numel(enabled)==12);
assert(~any(contains([enabled.id],["scrimp","parallel","_AB","global"])));
app.Mode.Value='families';app.onMode();
assert(isequal(app.selectedJobs(),["momp_v9","stamp","stomp"]));
app.PlanVersions{1}.Value='momp_v2';button=findobj(app.Plan,'Tag','family-help-MOMP');
callback=button.ButtonPushedFcn;callback(button,[]);
window=app.showAlgorithmHelp("momp_v2");assert(string(window.UserData.id)=="momp_v2");

browser=app.showSource();browser.Visible='off';browserCleanup=onCleanup(@()delete(browser));
sources=findobj(browser,'Tag','source-catalog');datasets=findobj(browser,'Tag','dataset-credits');
catalog=jsondecode(fileread(fullfile(app.Root,'SOURCE_CATALOG.json')));
rows=catalog.sources;if iscell(rows),rows=[rows{:}];end
assert(size(sources.Data,1)==30 && size(datasets.Data,1)==5);
for k=1:numel(rows)
    assert(isfile(fullfile(app.Root,rows(k).path)));
    sources.CellSelectionCallback(sources,struct('Indices',[k 1]));
    assert(strcmp(findobj(browser,'Text','Mở file đã chọn').Enable,'on'));
end
tabs=findobj(browser,'Type','uitabgroup');tabs.SelectedTab=findobj(browser,'Title','Kho mã MATLAB');
sources.CellSelectionCallback(sources,struct('Indices',[1 1]));
% A hidden native table is rendered by exportapp before its pixel bounds update.
exportapp(browser,fullfile(out,'source-catalog-30.png'));waitLayout(sources,700,150);
app.Mode.Value='versions';app.Family.Value='MOMP';app.onFamily();
app.JobIds=app.selectedJobs();app.Results=cell(1,7);app.createCards();
assert(numel(app.CardHelpButtons)==7 && strcmp(app.Cards.Scrollable,'on'));
assert(numel(app.Plan.RowHeight)==2 && numel(app.Cards.RowHeight)==3);
drawnow;exportapp(app.Figure,fullfile(out,'momp-seven-choices-1460.png'));
app.Figure.Position=[70 70 1180 780];drawnow;
exportapp(app.Figure,fullfile(out,'momp-seven-choices-1180.png'));
evidence=struct('families',families,'counts',counts,'ids',{ids},'sourceRows',30, ...
    'datasetCreditRows',5,'allSourceLinksExist',true,'helpTabs',4, ...
    'versionBatchCardHelpChecked',12,'parallelAndScrimpNotRunnable',true);
end

function evidence=auditBatch(app,out)
app.Dataset.Value='dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat';app.onDataset();
app.Count.Value=4096;app.M.Value=180;assert(app.loadData());
app.Mode.Value='families';app.onMode();app.Repeats.Value=2;
app.startRun();assert(app.Running);
assert(strcmp(app.RunButton.Enable,'off') && strcmp(app.StopButton.Enable,'on'));
assert(strcmp(app.Dataset.Enable,'off') && strcmp(app.Mode.Enable,'off'));
app.showAlgorithmHelp("momp_v9");waitRun(app,180);
records=cell(1,3);
for k=1:3
    r=app.Results{k};assert(r.status=="completed" && r.exact);
    assert(isequal(r.pair,[660 3280]) && abs(r.distance-.948353720809)<1e-6);
    assert(numel(r.runtimes)==2 && r.runtime==median(r.runtimes) && r.traceRepeat==2);
    assert(strlength(r.sourceSHA256)==64 && string(r.adapterVersion)=="2.2.0");
    assert(isequal(r.globalPair,r.pair+app.RunMetadata.first-1));
    records{k}=struct('id',r.id,'pair',r.pair,'distance',r.distance,'runtimes',r.runtimes);
end
assert(app.CanBrowse && strcmp(app.ViewSlider.Enable,'on'));
app.Overlay.Value=false;app.Normalized.Value=false;app.plotMotifs();
for k=1:3
    r=app.Results{k};a=findobj(app.CardAxesA{k},'DisplayName','A');b=findobj(app.CardAxesB{k},'DisplayName','B');
    assert(isequal(a.YData(:),app.RunData(r.pair(1):r.pair(1)+r.m-1)));
    assert(isequal(b.YData(:),app.RunData(r.pair(2):r.pair(2)+r.m-1)));
    assert(isequal(app.CardAxesA{k}.YLim,app.CardAxesB{k}.YLim));
end
app.Overlay.Value=true;app.Normalized.Value=true;app.plotMotifs();
app.moveView(1);assert(app.OverviewAxes.XLim(1)==1);
app.moveView(app.ViewSlider.Limits(2));assert(app.OverviewAxes.XLim(2)==4096);
for k=1:3
    detail=app.inspectResult(k);r=app.Results{k};
    assert(numel(detail.Steps.Items)==6 && ~isempty(detail.Trace));
    a=findobj(detail.AxesA,'Tag','detail-raw');
    assert(isequal(a.XData,r.globalPair(1)+(0:r.m-1)));
    detail.selectTrace(1);detail.selectTrace(numel(detail.Trace));
    assert(contains(detail.PairInfo.Text,'exact'));
end
app.showResult(1);app.goToMotif(2);drawnow;
exportapp(app.Figure,fullfile(out,'public-three-families-1460.png'));
app.Figure.Position=[70 70 1180 780];drawnow;
exportapp(app.Figure,fullfile(out,'public-three-families-1180.png'));
completedStatus=string(app.Status.Text);
app.exportResults(fullfile(out,'public-three-families.csv'));
summary=readtable(fullfile(out,'public-three-families.csv'));
assert(height(summary)==3 && all(summary.Index1==660) && all(summary.Index2==3280));
assert(all(abs(summary.Distance-.948353720809)<1e-6));
lastStatus=string(app.Status.Text);oldWindows=app.Details;
app.Mode.Value='single';app.onMode();
assert(isempty(app.Results) && strcmp(app.ExportButton.Enable,'off'));
assert(all(cellfun(@(d)~isgraphics(d.Figure),oldWindows)));
retainedStatus=string(app.Status.Text);
exportapp(app.Figure,fullfile(out,'status-after-clearing-results.png'));
evidence=struct('workerFolder',app.RunFolder,'records',{records},'csvRows',height(summary), ...
    'togglesAndRawSamples',true,'navigation',true,'resultPopups',3, ...
    'controlsLockedAndRestored',strcmp(app.RunButton.Enable,'on'), ...
    'completedStatus',completedStatus,'lastActionStatus',lastStatus, ...
    'statusAfterNewSelection',retainedStatus,'clearedResults',isempty(app.Results), ...
    'statusUnchangedAfterClear',retainedStatus==lastStatus);
end

function evidence=auditStream(app,out)
app.Count.Value=48;app.M.Value=4;assert(app.loadData());
app.Family.Value='STOMP';app.onFamily();app.StreamToggle.Value=true;app.onStreamToggle();
app.WindowSize.Value=16;app.StreamInterval.Value=.15;
app.startRun();assert(app.Running && app.RealtimeMode && isscalar(app.JobIds));
assert(strcmp(app.WindowSize.Enable,'off') && isempty(app.StreamTimer));
clock=tic;observations=0;
while app.Running && toc(clock)<180
    drawnow;pause(.03);
    if isfinite(app.StreamEpoch)
        snapshot=app.RunData;count=numel(snapshot);
        allowed=motifdemo.streamPosition(48,.15,motifdemo.utcSeconds()-app.StreamEpoch);
        assert(count<=allowed && isequal(snapshot,app.RunSource(1:count)));
        observations=observations+1;
    end
end
assert(~app.Running,'Stream timed out: %s',app.Status.Text);
assert(app.ReceivedCount==48 && app.Results{1}.exact && app.Results{1}.n==48);
assert(isempty(app.PollTimer) && isempty(app.StreamTimer) && app.CanBrowse);
files=dir(fullfile(app.RunFolder,'frame_*_job_*.mat'));prefixes=[];
for k=1:numel(files)
    saved=load(fullfile(files(k).folder,files(k).name),'result');r=saved.result;
    assert(r.status=="completed" && r.exact && r.n<=48);
    assert(abs(r.distance-oracle(app.RunSource(1:r.n),4))<2e-6);
    prefixes(end+1)=r.n; %#ok<AGROW>
end
assert(numel(unique(prefixes))>=2);
app.exportResults(fullfile(out,'stream-summary.csv'));
summary=readtable(fullfile(out,'stream-summary.csv'));
assert(summary.ReceivedSamples==48 && summary.StreamTick==48);
detail=app.inspectResult(1);assert(detail.Result.n==48 && numel(detail.Data)==48);
drawnow;exportapp(app.Figure,fullfile(out,'stream-completed.png'));
evidence=struct('workerFolder',app.RunFolder,'received',48,'prefixes',unique(prefixes), ...
    'oracleComparisons',numel(prefixes),'futureIsolationObservations',observations, ...
    'finalPair',app.Results{1}.pair,'finalDistance',app.Results{1}.distance, ...
    'csvAndSnapshotPopup',true,'timersCleaned',true);
end

function evidence=auditStop(app)
app.Family.Value='STAMP';app.onFamily();app.Count.Value=8192;app.M.Value=128;
assert(app.loadData());app.Repeats.Value=20;app.startRun();clock=tic;
while isempty(fieldnames(app.LastProgress)) && app.Running && toc(clock)<180
    drawnow;pause(.2);
end
assert(app.Running && ~isempty(fieldnames(app.LastProgress)));
app.stopRun();assert(isfile(fullfile(app.RunFolder,'cancel')));waitRun(app,35);
assert(~app.Results{1}.exact && ismember(string(app.Results{1}.status),["cancelled","not_completed"]));
cooperative=struct('workerFolder',app.RunFolder,'status',app.Results{1}.status, ...
    'exact',app.Results{1}.exact,'controlsRestored',strcmp(app.RunButton.Enable,'on'));
app.startRun();assert(app.Running);pid=app.Process.Id;
app.stopRun();app.stopRun();clock=tic;
while app.Process.isAlive() && toc(clock)<10,drawnow;pause(.1);end
assert(~app.Process.isAlive() && ~app.Running && ~app.Results{1}.exact);
assert(isempty(app.PollTimer) && isempty(app.StreamTimer));
evidence=struct('cooperative',cooperative,'forcedWorkerFolder',app.RunFolder, ...
    'forcedOwnedPid',pid,'forcedStatus',app.Results{1}.status,'exact',app.Results{1}.exact, ...
    'timersCleaned',true,'controlsRestored',strcmp(app.RunButton.Enable,'on'));
end

function waitRun(app,seconds)
clock=tic;
while app.Running && toc(clock)<seconds,drawnow;pause(.2);end
assert(~app.Running,'Worker timeout: %s',app.Status.Text);
end

function waitLayout(control,width,height)
clock=tic;
while toc(clock)<5
    drawnow;
    if control.Position(3)>width && control.Position(4)>height,return;end
    pause(.05);
end
error('uiAudit:Layout','Native layout did not settle.');
end

function best=oracle(T,m)
best=inf;
for i=1:numel(T)-m+1
    a=T(i:i+m-1);sa=std(a,1);if sa==0,continue;end;a=(a-mean(a))/sa;
    for j=i+floor(m/2)+1:numel(T)-m+1
        b=T(j:j+m-1);sb=std(b,1);if sb==0,continue;end
        best=min(best,norm(a-(b-mean(b))/sb));
    end
end
end

function writeJson(file,value)
fid=fopen(file,'w','n','UTF-8');assert(fid>=0);cleanup=onCleanup(@()fclose(fid));
fprintf(fid,'%s',jsonencode(value));
end

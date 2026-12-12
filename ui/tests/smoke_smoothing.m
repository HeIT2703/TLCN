function smoke_smoothing(visible)
% Verify actual moving view, source isolation, graphics reuse and render cost.
if nargin<1,visible="off";end
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(root);
app=run_motif_demo(Visible=string(visible));cleanup=onCleanup(@()app.close());
app.Figure.Position=[70 70 1180 780];
positions=zeros(21,2);
for k=1:21
    [positions(k,:),head]=motifdemo.streamViewport(2,16,1+(k-1)*.025,.5);
    assert(head<=2 && abs(diff(positions(k,:))-15)<1e-12);
end
assert(positions(1,2)==1 && positions(end,2)==2);
assert(all(abs(diff(positions(:,2))-.05)<1e-12));

% Match the baseline's three-card fixture and moving overview.
app.Mode.Value='families';app.onMode();app.JobIds=app.selectedJobs();
app.Results=cell(1,3);app.RunData=app.T;app.RunMetadata=app.Metadata;app.createCards();
r=struct('pair',[701 2801],'m',128,'status',"completed", ...
    'distance',.18,'correlation',.999,'runtime',.03);
for k=1:3
    entry=app.Catalog([app.Catalog.id]==app.JobIds(k));
    r.id=entry.id;r.family=entry.family;r.version=entry.version;app.Results{k}=r;
end
app.refreshResults();drawnow;
lineA=findobj(app.CardAxesA{1},'DisplayName','A');
lineB=findobj(app.CardAxesA{1},'DisplayName','B');
overviewLine=findobj(app.OverviewAxes,'Tag','overview-series');
overview=zeros(1,8);cards=overview;
for k=1:8
    app.ViewStart=1+128*k;t=tic;app.drawOverview(r.pair);drawnow;overview(k)=toc(t);
    t=tic;app.refreshResults();drawnow;cards(k)=toc(t);
    assert(isequal(overviewLine,findobj(app.OverviewAxes,'Tag','overview-series')));
    assert(isequal(lineA,findobj(app.CardAxesA{1},'DisplayName','A')));
    assert(isequal(lineB,findobj(app.CardAxesA{1},'DisplayName','B')));
end
app.Overlay.Value=false;app.plotMotifs();
assert(lineB.Parent==app.CardAxesB{1});
app.Normalized.Value=false;app.plotMotifs();
assert(isequal(lineA.YData(:),app.RunData(701:828)));
app.Overlay.Value=true;app.Normalized.Value=true;app.plotMotifs();
assert(lineB.Parent==app.CardAxesA{1});
assert(norm(lineA.YData(:)-motifdemo.normalize(app.RunData(701:828)))<1e-12);
fprintf('SMOOTHING_GRAPHICS_REUSE_PASS=1 OVERVIEW_MEDIAN=%.4f CARDS_MEDIAN=%.4f\n',median(overview),median(cards));

% Observe the production timer, not a standalone animation. Arrival remains
% discrete while axis limits take intermediate positions within that prefix.
app.clearResults();app.Mode.Value='single';app.onMode();app.M.Value=4;
rng(133);T=randn(32,1);T(25:28)=T(17:20);
app.T=T;app.Metadata.first=5001;app.Metadata.last=5032;
app.Metadata.n=32;app.Metadata.originalN=5032;app.Metadata.label="Smoothing regression";
app.WindowSize.Value=12;app.StreamInterval.Value=.5;app.StreamToggle.Value=true;app.StreamEngine.Value='worker';
app.startRun();assert(app.PollTimer.Period==.05 && isempty(app.StreamTimer));
started=tic;counts=[];left=[];times=[];receivedAt=[];
while app.Running && toc(started)<120
    drawnow;pause(.02);
    if app.ReceivedCount==0,continue;end
    % Read one immutable snapshot. The 50 ms timer can advance the live
    % properties between two separate reads in this observer.
    snapshot=app.RunData;count=numel(snapshot);
    allowed=motifdemo.streamPosition(32,.5,motifdemo.utcSeconds()-app.StreamEpoch);
    assert(count<=allowed,'Received %d samples, clock permits %d.',count,allowed);
    assert(isequal(snapshot,T(1:count)),'Received snapshot differs from the source prefix.');
    counts(end+1)=count;times(end+1)=toc(started); %#ok<AGROW>
    assert(abs(diff(app.OverviewAxes.XLim)-11*.5)<1e-12);
    line=findobj(app.OverviewAxes,'Tag','overview-series');
    plotted=get(line,{'XData','YData','Visible','UserData'});
    if string(plotted{3})=="on"
        local=plotted{4}(:);
        left(end+1)=local(1)*.5-plotted{1}(1); %#ok<AGROW>
        assert(all(local>=1 & local<=app.ReceivedCount),'Animation exposed future samples.');
        assert(isequal(plotted{2}(:),T(local)),'Animation altered signal samples.');
        tip=findobj(app.OverviewAxes,'Tag','stream-tip');
        tipState=get(tip,{'XData','Visible'});
        if string(tipState{2})=="on",assert(abs(tipState{1}-11*.5)<1e-10);end
    else
        left(end+1)=NaN; %#ok<AGROW>
    end
    if isscalar(counts) || counts(end)~=counts(end-1),receivedAt(end+1)=times(end);end %#ok<AGROW>
end
assert(~app.Running && app.ReceivedCount==32,'Realtime smoothing run failed: %s',app.Status.Text);
intermediate=0;largestJump=0;frameIntervals=[];
for count=unique(counts)
    ids=find(counts==count & isfinite(left));p=left(ids);changed=find(diff(p)>1e-6);
    intermediate=max(intermediate,numel(unique(round(p,4))));
    if ~isempty(changed)
        largestJump=max(largestJump,max(diff(p)));
        frameIntervals=[frameIntervals diff(times(ids(changed+1)))]; %#ok<AGROW>
    end
end
assert(intermediate>=4,'Expected intermediate viewport positions during a received block.');
assert(isempty(app.PollTimer) && isempty(app.StreamTimer) && app.CanBrowse);
assert(app.Results{1}.exact && app.Results{1}.n==32);
assert(strcmp(app.ViewSlider.Enable,'on'));
app.goToMotif(1);before=app.ViewStart;app.WindowSize.Value=8;app.changeWindow();
assert(app.ViewStart==before,'Resizing a completed view should retain its position.');
app.moveView(1);assert(app.OverviewAxes.XLim(1)==.5);
stats=struct('overviewSeconds',overview,'cardsSeconds',cards, ...
    'intermediatePositionsPerBlock',intermediate,'largestObservedViewStep',largestJump, ...
    'observedFrameIntervals',frameIntervals,'receivedAtSeconds',receivedAt, ...
    'receivedSamples',32,'intervalSeconds',.5,'samplesPerTick',1, ...
    'fixedViewport',true,'futureDataIsolation',true,'graphicsReuse',true);
fid=fopen(fullfile(root,'results','ecg_smoothing_measurements.json'),'w');
fprintf(fid,'%s',jsonencode(stats));fclose(fid);
% exportapp blocks MATLAB while collecting the UI. Keep it outside the
% measured stream so screenshot generation cannot introduce dropped ticks.
if string(visible)=="on"
    app.goToMotif(1);drawnow;
    out=fullfile(root,'results','smoke-images');if ~isfolder(out),mkdir(out);end
    exportapp(app.Figure,fullfile(out,'momp-realtime-smooth.png'));
end
fprintf('SMOOTHING_REALTIME_PASS=1 INTERMEDIATE_POSITIONS=%d\nSMOOTHING_SMOKE_PASS=1\n',intermediate);
end

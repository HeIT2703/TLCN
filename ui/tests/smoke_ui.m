root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(root,fullfile(root,'ui','tests'));
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());drawnow;
assert(numel(app.T)==4096);
assert(isequal(app.Family.Items,{'MOMP','STAMP','STOMP'}));
% Offline preview can be browsed right after Nạp (UI upgrade 04/11/2026).
assert(diff(app.OverviewAxes.XLim)<numel(app.T)-1 && strcmp(app.ViewSlider.Enable,'on'));
app.Mode.Value='families';app.onMode();assert(numel(app.selectedJobs())==3);
app.Mode.Value='versions';app.Family.Value='STAMP';app.onFamily();assert(numel(app.selectedJobs())==4);
app.Mode.Value='families';app.onMode();app.M.Value=128;
app.RunData=app.T;app.RunMetadata=app.Metadata;app.RunMetadata.first=5001;app.RunMetadata.last=9096;
app.JobIds=["momp_v9","stamp","stomp"];app.Results=cell(1,3);
for k=1:3,app.Results{k}=motifdemo.runAlgorithm(app.RunData,128,app.JobIds(k));end
app.refreshResults();app.showResult(1);app.CanBrowse=true;app.updateNavigation();drawnow;
assert(numel(app.CardAxesA)==3);
for k=1:3
    r=app.Results{k};line=findobj(app.CardAxesA{k},'Type','line','DisplayName','A');
    expected=motifdemo.normalize(app.RunData(r.pair(1):r.pair(1)+127));
    assert(max(abs(line.YData(:)-expected))<1e-12);
    assert(contains(app.CardTitles{k}.Text,r.family) && contains(app.CardMetrics{k}.Text,'s'));
end
app.Normalized.Value=false;app.Overlay.Value=false;app.plotMotifs();
assert(all(cellfun(@(ax)strcmp(ax.Visible,'on'),app.CardAxesB)));
for k=1:3
    r=app.Results{k};a=findobj(app.CardAxesA{k},'DisplayName','A');b=findobj(app.CardAxesB{k},'DisplayName','B');
    assert(isequal(a.YData(:),app.RunData(r.pair(1):r.pair(1)+127)));
    assert(isequal(b.YData(:),app.RunData(r.pair(2):r.pair(2)+127)));
    assert(isequal(app.CardAxesA{k}.YLim,app.CardAxesB{k}.YLim));
end
app.Normalized.Value=true;app.Overlay.Value=true;app.plotMotifs();
app.goToMotif(2);assert(~isempty(findobj(app.OverviewAxes,'Tag','overview-motif-B')));
app.moveView(1);assert(app.OverviewAxes.XLim(1)==5001);
app.moveView(app.ViewSlider.Limits(2));assert(app.OverviewAxes.XLim(2)==9096);
app.Running=true;frozen=app.ViewStart;app.moveView(1);assert(app.ViewStart==frozen);
app.updateNavigation();assert(strcmp(app.ViewSlider.Enable,'off'));app.Running=false;
% Realtime cannot be started as a replay of an already completed batch.
app.startStream();assert(~app.Streaming && isempty(app.StreamTimer));
app.goToMotif(1);
for k=1:3
    detail=app.inspectResult(k);r=app.Results{k};
    a=findobj(detail.AxesA,'Tag','detail-raw');b=findobj(detail.AxesB,'Tag','detail-raw');
    assert(isequal(a.XData,r.pair(1)+(5000:5127)));
    assert(isequal(b.YData(:),app.RunData(r.pair(2):r.pair(2)+127)));
    assert(isequal(detail.AxesA.YLim,detail.AxesB.YLim));
    assert(numel(detail.Steps.Items)>=5 && numel(detail.Trace)>0);
    detail.selectTrace(1);assert(contains(detail.TraceInfo.Text,'Mốc 1/'));
    detail.selectTrace(numel(detail.Trace));assert(contains(detail.PairInfo.Text,'exact'));
    detail.Normalized.Value=false;detail.selectTrace(numel(detail.Trace));
    line=findobj(detail.OverlayAxes,'DisplayName','A');
    assert(isequal(line.YData(:),app.RunData(r.pair(1):r.pair(1)+127)));
    detail.Normalized.Value=true;detail.selectTrace(numel(detail.Trace));
    if k==1
        out=fullfile(root,'docs','images');if ~isfolder(out),mkdir(out);end
        exportapp(detail.Figure,fullfile(out,'motif-detail.png'));
    end
end
drawnow;exportapp(app.Figure,fullfile(out,'momp-streaming-ui.png'));
app.Figure.Position=[70 70 1180 780];drawnow;exportapp(app.Figure,fullfile(out,'momp-streaming-compact.png'));
% Worker exit must be observed before reading its final event snapshot.
app.RunFolder=string(tempname(fullfile(root,'results')));mkdir(app.RunFolder);
r=app.Results{1};result=r;save(fullfile(app.RunFolder,'job_001.mat'),'result');
motifdemo.writeEvent(app.RunFolder,struct('kind',"ready"));
app.JobIds="momp_v9";app.Results={[]};app.createCards();app.Running=true;app.EventCount=0;
app.Process=PollExitFixture(app.RunFolder);app.poll();
assert(~app.Running && string(app.Results{1}.status)=="completed" && app.Results{1}.exact);
details=app.Details;app.clearResults();
assert(isempty(app.Details) && all(cellfun(@(d)~isgraphics(d.Figure),details)));
assert(isempty(app.OverviewPair) && ~app.CanBrowse && isempty(app.StreamTimer));
fprintf('UI_FINAL_EVENT_PASS=1\nUI_SMOKE_PASS=1\n');

% Read-only audit probe: creates hidden app windows, writes only to scratchpad.
out='C:\Users\lamhu\AppData\Local\Temp\claude\35069f0350b2baa2\15ce86de-f08d-42ca-aa9e-1f72967f6d47\scratchpad\probe';
if ~isfolder(out),mkdir(out);end
root='D:\Learning\KLCN\Code';cd(root);addpath(root,fullfile(root,'ui'));
report=struct;
report.matlab=version;
% 1) uidropdown item styling support
try
    f=uifigure('Visible','off');dd=uidropdown(f,'Items',{'a','b'});
    s=uistyle('FontWeight','bold','FontColor',[.6 .1 .1]);addStyle(dd,s,'item',2);
    report.dropdownItemStyle="supported";delete(f);
catch e
    report.dropdownItemStyle="error: "+string(e.message);
end
% 2) preview browsing and default layout
app=run_motif_demo(Visible="off");
app.Figure.Position=[70 70 1460 900];drawnow;pause(2);drawnow;
report.previewSliderEnable=string(app.ViewSlider.Enable);
report.previewToAEnable=string(app.ToA.Enable);
report.previewViewState=string(app.ViewState.Text);
report.previewWindow=app.WindowSize.Value;report.previewN=numel(app.T);
% Simulate a completed single run (same contract as testUIState fixture)
app.JobIds=app.selectedJobs();app.RunData=app.T;app.RunMetadata=app.Metadata;
app.Results=cell(1,numel(app.JobIds));
for k=1:numel(app.JobIds)
    r=motifdemo.runAlgorithm(app.T,app.M.Value,app.JobIds(k));
    r.dataset=app.Metadata;r.globalPair=r.pair+app.Metadata.first-1;app.Results{k}=r;
end
app.createCards();app.consumeEvent(struct('kind',"finished",'cancelled',false));
drawnow;pause(2);drawnow;
pair=app.CurrentResult.pair;m=app.CurrentResult.m;view=[app.ViewStart app.ViewStart+round(app.WindowSize.Value)-1];
report.single.pair=pair;report.single.view=view;
report.single.AVisible=pair(1)>=view(1) && pair(1)+m-1<=view(2);
report.single.BVisible=pair(2)>=view(1) && pair(2)+m-1<=view(2);
report.single.overviewInner=app.OverviewAxes.InnerPosition;
report.single.cardInner=app.CardAxesA{1}.InnerPosition;
exportapp(app.Figure,fullfile(out,'single-1460-after-run.png'));
d=app.inspectResult(1);drawnow;pause(2);drawnow;
report.detail.overlayLines=numel(findobj(d.OverlayAxes,'Type','line'));
report.detail.historyLines=numel(findobj(d.ProgressAxes,'Type','line'));
report.detail.traceN=numel(d.Trace);
vals=cellfun(@(e)double(isscalar(e.distance) && isfinite(e.distance) && numel(e.pair)==2),d.Trace);
report.detail.traceValidMask=vals;
exportapp(d.Figure,fullfile(out,'detail-popup.png'));
app.closeDetails();
% 3) batch versions at 1180x780
app.Figure.Position=[70 70 1180 780];
app.Mode.Value='versions';cb=app.Mode.ValueChangedFcn;cb(app.Mode,[]);
drawnow;pause(3);drawnow;
report.versions1180.overviewInner=app.OverviewAxes.InnerPosition;
report.versions1180.overviewOuter=app.OverviewAxes.OuterPosition;
report.versions1180.overviewParentWidth=app.OverviewAxes.Parent.Position;
report.versions1180.cardCount=numel(app.CardAxesA);
exportapp(app.Figure,fullfile(out,'versions-1180-before-run.png'));
app.Figure.Position=[70 70 1460 900];drawnow;pause(2);drawnow;
report.versions1460.overviewInner=app.OverviewAxes.InnerPosition;
exportapp(app.Figure,fullfile(out,'versions-1460-before-run.png'));
% 4) Source browser lifecycle
before=numel(findall(groot,'Type','figure','Name','Nguồn & tác giả'));
w1=app.showSource();w2=app.showSource();drawnow;
report.sourceWindowsOpened=numel(findall(groot,'Type','figure','Name','Nguồn & tác giả'))-before;
report.sourceVisibleWhileAppHidden=string(w1.Visible);
app.close();drawnow;
report.sourceWindowsAfterClose=numel(findall(groot,'Type','figure','Name','Nguồn & tác giả'))-before;
delete(findall(groot,'Type','figure','Name','Nguồn & tác giả'));
fid=fopen(fullfile(out,'probe.json'),'w','n','UTF-8');fprintf(fid,'%s',jsonencode(report,'PrettyPrint',true));fclose(fid);
disp(jsonencode(report,'PrettyPrint',true));

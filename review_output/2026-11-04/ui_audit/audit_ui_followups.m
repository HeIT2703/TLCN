function evidence=audit_ui_followups
% Replay actual saved results to inspect resize and post-completion clearing.
out=fileparts(mfilename('fullpath'));root=fileparts(fileparts(fileparts(out)));
batch=jsondecode(fileread(fullfile(out,'batch.json')));
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
app.Dataset.Value='dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat';app.onDataset();
app.M.Value=180;app.Count.Value=4096;assert(app.loadData());
app.Mode.Value='families';app.onMode();
app.RunData=app.T;app.RunMetadata=app.Metadata;app.RunFolder=string(batch.workerFolder);
app.JobIds=["momp_v9","stamp","stomp"];app.Results=cell(1,3);
for k=1:3
    saved=load(fullfile(app.RunFolder,sprintf('job_%03d.mat',k)),'result');
    app.Results{k}=saved.result;
end
app.createCards();app.showResult(1);app.CanBrowse=true;app.updateNavigation();
app.consumeEvent(struct('kind',"finished",'cancelled',false));
app.goToMotif(2);drawnow;
exportapp(app.Figure,fullfile(out,'layout-replay-1460.png'));
app.Figure.Position=[70 70 1180 780];drawnow;
before=struct('position',app.OverviewAxes.Position,'outer',app.OverviewAxes.OuterPosition, ...
    'tightInset',app.OverviewAxes.TightInset);
exportapp(app.Figure,fullfile(out,'layout-replay-1180-first.png'));
drawnow;
exportapp(app.Figure,fullfile(out,'layout-replay-1180-settled.png'));
after=struct('position',app.OverviewAxes.Position,'outer',app.OverviewAxes.OuterPosition, ...
    'tightInset',app.OverviewAxes.TightInset);
completed=string(app.Status.Text);
app.Mode.Value='single';callback=app.Mode.ValueChangedFcn;callback(app.Mode,[]);
cleared=isempty(app.Results) && isempty(fieldnames(app.CurrentResult));
retained=string(app.Status.Text);
drawnow;exportapp(app.Figure,fullfile(out,'completion-status-after-new-mode-first.png'));
drawnow;exportapp(app.Figure,fullfile(out,'completion-status-after-new-mode.png'));
browser=app.showSource();browser.Visible='off';browserCleanup=onCleanup(@()delete(browser));
sources=findobj(browser,'Tag','source-catalog');datasets=findobj(browser,'Tag','dataset-credits');
staleTest=struct('file',"ui/tests/smoke_imports.m",'line',38, ...
    'expectedSources',38,'actualSources',size(sources.Data,1),'actualDatasets',size(datasets.Data,1));
try
    assert(size(sources.Data,1)==38 && size(datasets.Data,1)==5);
    staleTest.assertionFailed=false;
catch assertion
    staleTest.assertionFailed=true;staleTest.message=string(assertion.message);
end
evidence=struct('completedStatus',completed,'statusAfterNewMode',retained, ...
    'resultsCleared',cleared,'exportDisabled',strcmp(app.ExportButton.Enable,'off'), ...
    'completionStatusRetained',completed==retained,'beforeResizeRender',before, ...
    'afterResizeRender',after,'replaySource',string(batch.workerFolder),'staleSmokeAssertion',staleTest);
fid=fopen(fullfile(out,'followups.json'),'w','n','UTF-8');assert(fid>=0);
fileCleanup=onCleanup(@()fclose(fid));fprintf(fid,'%s',jsonencode(evidence));
fprintf('UI_AUDIT_FOLLOWUPS_COMPLETED=1 COMPLETION_STATUS_RETAINED=%d\n',completed==retained);
end

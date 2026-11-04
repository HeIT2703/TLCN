function evidence=verify_ui_sync_followups
% Replay the fresh smoke worker output through normal completion/reset callbacks.
out=fileparts(mfilename('fullpath'));root=fileparts(fileparts(fileparts(out)));
batch=jsondecode(fileread(fullfile(out,'batch.json')));
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close()); %#ok<NASGU>
app.Dataset.Value='dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat';app.onDataset();
app.M.Value=180;app.Count.Value=4096;assert(app.loadData());
app.Mode.Value='families';app.onMode();
app.RunData=app.T;app.RunMetadata=app.Metadata;app.RunFolder=string(batch.workerFolder);
app.JobIds=["momp_v9","stamp","stomp"];app.Results=cell(1,3);
for k=1:3
    saved=load(fullfile(app.RunFolder,sprintf('job_%03d.mat',k)),'result');
    app.Results{k}=saved.result;
end
app.createCards();app.consumeEvent(struct('kind',"finished",'cancelled',false));
completed=string(app.Status.Text);assert(startsWith(completed,"Hoàn tất"));
app.Figure.Position=[70 70 1180 780];drawnow;
exportapp(app.Figure,fullfile(out,'batch-layout-first.png'));drawnow;
exportapp(app.Figure,fullfile(out,'batch-layout.png'));
app.Mode.Value='single';callback=app.Mode.ValueChangedFcn;callback(app.Mode,[]);
assert(isempty(app.Results) && isempty(fieldnames(app.CurrentResult)));
assert(strcmp(app.ExportButton.Enable,'off'));
reset=string(app.Status.Text);assert(startsWith(reset,"Chưa chạy"));
drawnow;exportapp(app.Figure,fullfile(out,'status-reset-first.png'));drawnow;
exportapp(app.Figure,fullfile(out,'status-reset.png'));

browser=app.showSource();browser.Visible='off';browserCleanup=onCleanup(@()delete(browser)); %#ok<NASGU>
sources=findobj(browser,'Tag','source-catalog');datasets=findobj(browser,'Tag','dataset-credits');
catalog=jsondecode(fileread(fullfile(root,'SOURCE_CATALOG.json')));rows=catalog.sources;
if iscell(rows),rows=[rows{:}];end
manifest=jsondecode(fileread(fullfile(root,'SOURCES.json')));
assert(size(sources.Data,1)==numel(rows));
assert(size(datasets.Data,1)==numel(manifest.dataset_collections));
expected=["src/MOMP/ktip_v1.m","src/MOMP/github_699300b/ktip_v2.m", ...
    "src/MOMP/mpx_v2.m","src/MOMP/paa.m"];
for path=expected
    index=find(string({rows.path})==path);assert(isscalar(index));
    assert(contains(string(sources.Data{index,5}),"Có bản tích hợp"));
    assert(contains(string(sources.Data{index,5}),"không chạy độc lập"));
    sources.CellSelectionCallback(sources,struct('Indices',[index 1]));
end
tabs=findobj(browser,'Type','uitabgroup');tabs.SelectedTab=findobj(browser,'Title','Kho mã MATLAB');
drawnow;exportapp(browser,fullfile(out,'helper-status-first.png'));drawnow;
exportapp(browser,fullfile(out,'helper-status.png'));
evidence=struct('freshWorkerFolder',string(batch.workerFolder),'completedStatus',completed, ...
    'statusAfterNewMode',reset,'completionStatusReset',completed~=reset, ...
    'resultsCleared',true,'exportDisabled',true,'sourceRows',size(sources.Data,1), ...
    'datasetCollectionRows',size(datasets.Data,1),'integratedHelperLabelsChecked',4);
fid=fopen(fullfile(out,'followups.json'),'w','n','UTF-8');assert(fid>=0);
fileCleanup=onCleanup(@()fclose(fid));fprintf(fid,'%s',jsonencode(evidence)); %#ok<NASGU>
fprintf('UI_SYNC_FOLLOWUPS_PASS=1 STATUS=%s\n',reset);
end

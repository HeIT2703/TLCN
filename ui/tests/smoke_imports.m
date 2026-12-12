function smoke_imports(out)
% New public dataset selection -> real worker -> plots, plus the source browser.
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(root);
if nargin<1,out=fullfile(root,'results','smoke-images');end
if ~isfolder(out),mkdir(out);end
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
app.M.Value=180;
app.Dataset.Value='dataset/other/Electricity_Load_Diagrams/matlab/electricity_load.mat';app.onDataset();
assert(app.Column.Value==182 && isequal(app.Variable.Items,{'T'}) && app.M.Value==180);
assert(app.loadData() && string(app.Metadata.channelName)=="MT_182");
app.Dataset.Value='dataset/other/PAMAP2/matlab/optional/subject101.mat';app.onDataset();
assert(app.First.Value>1 && app.Column.Value==20 && isequal(app.Variable.Items,{'T'}));
assert(app.loadData() && all(isfinite(app.T)));

app.Dataset.Value='dataset/STOM/MIT_BIH_Arrhythmia/matlab/record_100.mat';app.onDataset();
assert(app.First.Value==1 && app.Column.Value==1 && app.M.Value==180);
app.Mode.Value='families';app.onMode();app.startRun();
assert(app.Running,'Public dataset worker did not start.');
started=tic;reported=-inf;
while app.Running && toc(started)<180
    drawnow;pause(.2);
    if toc(started)-reported>15
        fprintf('IMPORT_UI_STATUS=%s\n',app.Status.Text);reported=toc(started);
    end
end
assert(~app.Running,'Public dataset worker timeout: %s',app.Status.Text);
assert(numel(app.Results)==4 && all(cellfun(@(r)string(r.status)=="completed" && r.exact,app.Results)));
distances=cellfun(@(r)r.distance,app.Results);assert(max(distances)-min(distances)<1e-5);
app.showResult(1);drawnow;
assert(string(app.RunMetadata.channelName)=="MLII");
assert(numel(app.CardAxesA)==4);
for k=1:4
    lines=findobj(app.CardAxesA{k},'Type','line');
    assert(numel(lines)==2 && all(arrayfun(@(l)numel(l.XData)==180,lines)));
end
exportapp(app.Figure,fullfile(out,'momp-ecg-demo.png'));

browser=app.showSource();browserCleanup=onCleanup(@()delete(browser));drawnow;
sources=findobj(browser,'Tag','source-catalog');datasets=findobj(browser,'Tag','dataset-credits');
catalog=jsondecode(fileread(fullfile(root,'SOURCE_CATALOG.json')));
manifest=jsondecode(fileread(fullfile(root,'SOURCES.json')));
assert(size(sources.Data,1)==numel(catalog.sources) && ...
    size(datasets.Data,1)==numel(manifest.dataset_collections));
rows=catalog.sources;if iscell(rows),rows=[rows{:}];end
sourcePaths=string({rows.path});
requiredPaths=[app.Catalog([app.Catalog.enabled]).file];
srcRequired=requiredPaths(startsWith(requiredPaths,"src/"));
assert(all(ismember(srcRequired,sourcePaths)),'A runnable source is missing.');
assert(all(arrayfun(@(p)isfile(fullfile(root,p)),requiredPaths)),'A runnable catalog file is missing.');
policy=jsondecode(fileread(fullfile(root,'ui','tests','fixtures','excluded_variants.json')));
assert(~any(ismember(string(policy.paths),sourcePaths)),'An excluded variant returned.');
tabs=findobj(browser,'Type','uitabgroup');library=findobj(browser,'Title','Kho mã MATLAB');
tabs.SelectedTab=library;
sources.CellSelectionCallback(sources,struct('Indices',[1 1]));drawnow;
assert(strcmp(findobj(browser,'Text','Mở file đã chọn').Enable,'on'));
exportapp(browser,fullfile(out,'source-browser.png'));
tabs.SelectedTab=findobj(browser,'Title','Bộ dữ liệu mới');drawnow;
exportapp(browser,fullfile(out,'dataset-credits.png'));
fprintf('IMPORT_UI_SMOKE_PASS=1 RESULTS=%s\n',app.RunFolder);
end

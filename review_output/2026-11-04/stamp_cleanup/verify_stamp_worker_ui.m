function evidence=verify_stamp_worker_ui
% Real native UI -> child MATLAB -> events -> saved results and help tabs.
taskRoot='D:/Learning/KLCN/Code';taskOut=fileparts(mfilename('fullpath'));
addpath(taskRoot,fullfile(taskRoot,'ui'));
taskApp=run_motif_demo(Visible="off");taskCleanup=onCleanup(@()taskApp.close());
taskApp.Dataset.Value='dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat';
taskApp.onDataset();taskApp.M.Value=180;taskApp.Count.Value=4096;
assert(taskApp.loadData());
taskApp.Family.Value='STAMP';taskApp.onFamily();
assert(string(taskApp.Version.Value)=="stamp");
taskApp.Mode.Value='versions';taskApp.onMode();
taskIds=["stamp","mass_v2","mass_v3","mass_v4"];
assert(isequal(taskApp.selectedJobs(),taskIds));
taskApp.Repeats.Value=2;taskApp.startRun();
assert(taskApp.Running,'Worker failed to start: %s',taskApp.Status.Text);
taskClock=tic;
while taskApp.Running && toc(taskClock)<180,drawnow;pause(.2);end
assert(~taskApp.Running,'Worker timeout after the project smoke-test budget of 180 seconds: %s',taskApp.Status.Text);
taskRecords=cell(1,4);
for taskK=1:4
    taskR=taskApp.Results{taskK};
    assert(string(taskR.status)=="completed",'%s',jsonencode(taskR));
    assert(taskR.exact && numel(taskR.runtimes)==2 && ~isempty(taskR.trace));
    assert(taskR.runtime==median(taskR.runtimes) && taskR.traceRepeat==2);
    assert(strlength(taskR.sourceSHA256)==64);
    assert(string(taskR.adapterVersion)=="2.2.0");
    assert(string(taskR.integrationManifest.integration_version)=="2.2.0");
    assert(isequal(taskR.pair,[660 3280]));
    assert(abs(taskR.distance-0.948353720809)<1e-6);
    taskRecords{taskK}=struct('id',taskR.id,'pair',taskR.pair, ...
        'distance',taskR.distance,'runtimes',taskR.runtimes, ...
        'sourceSHA256',taskR.sourceSHA256,'traceCount',numel(taskR.trace));
end
assert(taskApp.CanBrowse && numel(taskApp.CardAxesA)==4);
taskApp.showResult(4);drawnow;
exportapp(taskApp.Figure,fullfile(taskOut,'stamp-four-choices-1460.png'));
taskApp.Figure.Position=[70 70 1180 780];drawnow;
exportapp(taskApp.Figure,fullfile(taskOut,'stamp-four-choices-1180.png'));
taskApp.exportResults(fullfile(taskOut,'stamp_worker_comparison.csv'));
taskHelp=taskApp.showAlgorithmHelp("mass_v3");
taskTabs=findobj(taskHelp,'Type','uitabgroup');
taskTitles=["Ý tưởng & các bước","Khác biệt & tham số"];
taskFiles=["mass-v3-help-steps.png","mass-v3-help-parameters.png"];
for taskK=1:2
    taskChildren=taskTabs.Children;
    taskTabs.SelectedTab=taskChildren(arrayfun(@(t)string(t.Title)==taskTitles(taskK),taskChildren));
    waitHelpLayout(taskHelp);exportapp(taskHelp,fullfile(taskOut,taskFiles(taskK)));
end
taskHelp=taskApp.showAlgorithmHelp("mass_v4");waitHelpLayout(taskHelp);
exportapp(taskHelp,fullfile(taskOut,'mass-v4-help-steps.png'));
taskHelp=taskApp.showAlgorithmHelp("stamp");waitHelpLayout(taskHelp);
exportapp(taskHelp,fullfile(taskOut,'stamp-help-steps.png'));
taskSource=motifdemo.sourceBrowser(taskRoot,"Kiểm tra danh mục sau tinh gọn");
taskSource.Visible='off';taskSourceCleanup=onCleanup(@()delete(taskSource));
taskTable=findobj(taskSource,'Tag','source-catalog');assert(size(taskTable.Data,1)==30);
evidence=struct('passed',true,'ids',taskIds,'repeats',2, ...
    'workerFolder',taskApp.RunFolder,'records',{taskRecords}, ...
    'sourceCatalogRows',size(taskTable.Data,1),'nativeExports',6,'matlab',string(version));
taskFid=fopen(fullfile(taskOut,'worker_ui_verification.json'),'w');assert(taskFid>=0);
fprintf(taskFid,'%s',jsonencode(evidence));fclose(taskFid);
fprintf('STAMP_WORKER_UI_PASS=4 jobs x 2 repeats; source dialog 30 rows; 6 exports\n');
fprintf('WORKER_FOLDER=%s\n',taskApp.RunFolder);
end

function waitHelpLayout(window)
% Native web-backed figures finish grid layout after their first draw.
% Capture only once the active text area fills its tab, within a fixed limit.
tabs=findobj(window,'Type','uitabgroup');layoutClock=tic;
while toc(layoutClock)<5
    drawnow;
    area=findobj(tabs.SelectedTab,'Tag','algorithm-help-text');
    if area.Position(3)>.8*tabs.Position(3) && area.Position(4)>.8*tabs.Position(4)
        return;
    end
    pause(.05);
end
error('stampVerification:HelpLayout','Help layout did not finish within five seconds.');
end

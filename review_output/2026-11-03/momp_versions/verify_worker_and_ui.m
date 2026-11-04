function evidence=verify_worker_and_ui
%VERIFY_WORKER_AND_UI Exercise the real six-version batch, then export its UI.
taskRoot='D:/Learning/KLCN/Code';
taskOut=fileparts(mfilename('fullpath'));
addpath(taskRoot,fullfile(taskRoot,'ui'));
taskApp=run_motif_demo(Visible="off");
taskCleanup=onCleanup(@()taskApp.close());
taskIds=["momp_v2","momp_v3","momp_v4","momp_v5","momp_v6","momp_v9"];
taskApp.Dataset.Value='dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat';
taskApp.onDataset();taskApp.M.Value=180;taskApp.Count.Value=4096;
assert(taskApp.loadData());
taskApp.Mode.Value='versions';taskApp.onMode();
for taskK=1:numel(taskApp.PlanChecks)
    taskApp.PlanChecks{taskK}.Value=ismember(taskApp.PlanIds(taskK),taskIds);
end
assert(isequal(taskApp.selectedJobs(),taskIds));
taskApp.Repeats.Value=2;taskApp.startRun();
assert(taskApp.Running,'Six-version UI worker did not start: %s',taskApp.Status.Text);
taskClock=tic;
while taskApp.Running && toc(taskClock)<55
    drawnow;pause(.2);
end
assert(~taskApp.Running,'Worker timeout after 55 seconds: %s',taskApp.Status.Text);
taskRecords=cell(1,6);
for taskK=1:6
    taskR=taskApp.Results{taskK};
    assert(string(taskR.status)=="completed",'%s',jsonencode(taskR));
    assert(taskR.exact && numel(taskR.runtimes)==2);
    assert(taskR.runtime==median(taskR.runtimes));
    assert(taskR.traceRepeat==2 && ~isempty(taskR.trace));
    assert(strlength(taskR.sourceSHA256)==64);
    assert(string(taskR.integrationManifest.integration_version)=="2.1.0");
    assert(isequal(taskR.pair,[660 3280]));
    assert(isfile(fullfile(taskApp.RunFolder,sprintf('job_%03d.mat',taskK))));
    taskRecords{taskK}=struct('id',taskR.id,'pair',taskR.pair, ...
        'distance',taskR.distance,'runtimes',taskR.runtimes, ...
        'sourceSHA256',taskR.sourceSHA256,'traceCount',numel(taskR.trace));
end
assert(taskApp.CanBrowse && numel(taskApp.CardAxesA)==6);
taskApp.showResult(6);drawnow;
exportapp(taskApp.Figure,fullfile(taskOut,'momp-six-versions-1460.png'));
taskApp.Figure.Position=[70 70 1180 780];drawnow;
exportapp(taskApp.Figure,fullfile(taskOut,'momp-six-versions-1180.png'));
scroll(taskApp.Cards,'bottom');drawnow;
exportapp(taskApp.Figure,fullfile(taskOut,'momp-six-versions-1180-bottom.png'));
taskHelp=taskApp.showAlgorithmHelp("momp_v6");
taskTabs=findobj(taskHelp,'Type','uitabgroup');
taskTitles=["Ý tưởng & các bước","Khác biệt & tham số", ...
    "Bản tích hợp & giới hạn","Tác giả & nguồn"];
taskFiles=["steps","differences","integration","source"];
for taskK=1:4
    taskChildren=taskTabs.Children;
    taskTabs.SelectedTab=taskChildren(arrayfun(@(t)string(t.Title)==taskTitles(taskK),taskChildren));
    drawnow;
    exportapp(taskHelp,fullfile(taskOut,"momp-v6-help-"+taskFiles(taskK)+".png"));
end
evidence=struct('passed',true,'ids',taskIds,'repeats',2, ...
    'workerFolder',taskApp.RunFolder,'records',{taskRecords}, ...
    'screenshots',7,'matlab',string(version));
taskFid=fopen(fullfile(taskOut,'worker_ui_verification.json'),'w');
assert(taskFid>=0);fprintf(taskFid,'%s',jsonencode(evidence));fclose(taskFid);
fprintf('SIX_VERSION_WORKER_PASS=6 jobs x 2 repeats; 7 native UI exports\n');
fprintf('WORKER_FOLDER=%s\n',taskApp.RunFolder);
end

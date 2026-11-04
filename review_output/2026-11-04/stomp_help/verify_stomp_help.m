function evidence=verify_stomp_help(runRegression)
% Existing regressions plus native UI inspection of the approved STOMP scope.
if nargin<1,runRegression=true;end
taskOut=fileparts(mfilename('fullpath'));
taskRoot=fileparts(fileparts(fileparts(taskOut)));
addpath(taskRoot,fullfile(taskRoot,'ui'));
if runRegression
    taskResults=runtests({fullfile(taskRoot,'ui/tests/testAlgorithmHelp.m'), ...
        fullfile(taskRoot,'ui/tests/testAlgorithms.m')});
    taskTests=struct('names',string({taskResults.Name}), ...
        'passed',[taskResults.Passed],'failed',[taskResults.Failed], ...
        'incomplete',[taskResults.Incomplete],'seconds',[taskResults.Duration]);
    writeJson(fullfile(taskOut,'regression_tests.json'),taskTests);
else
    taskTests=jsondecode(fileread(fullfile(taskOut,'regression_tests.json')));
end
assert(all(taskTests.passed) && ~any(taskTests.failed) && ~any(taskTests.incomplete), ...
    'Existing regression tests failed; inspect regression_tests.json.');

taskApp=run_motif_demo(Visible="off");taskCleanup=onCleanup(@()taskApp.close());
taskApp.Family.Value='STOMP';taskApp.onFamily();
taskEntries=taskApp.Catalog([taskApp.Catalog.enabled] & [taskApp.Catalog.family]=="STOMP");
assert(numel(taskEntries)==1 && taskEntries.id=="stomp" && taskEntries.default);
assert(isequal(string(taskApp.Version.ItemsData),"stomp"));
callback=taskApp.VersionHelp.ButtonPushedFcn;callback(taskApp.VersionHelp,[]);
assert(string(taskApp.HelpWindows{end}.UserData.id)=="stomp");
taskApp.Mode.Value='versions';taskApp.onMode();
assert(isequal(taskApp.selectedJobs(),"stomp"));
taskButton=findobj(taskApp.Plan,'Tag','variant-help-stomp');
callback=taskButton.ButtonPushedFcn;callback(taskButton,[]);
assert(string(taskApp.HelpWindows{end}.UserData.id)=="stomp");
taskApp.Mode.Value='families';taskApp.onMode();
assert(isequal(string(taskApp.PlanVersions{3}.ItemsData),"stomp"));
taskButton=findobj(taskApp.Plan,'Tag','family-help-STOMP');
callback=taskButton.ButtonPushedFcn;callback(taskButton,[]);
assert(string(taskApp.HelpWindows{end}.UserData.id)=="stomp");
taskApp.JobIds="stomp";taskApp.Results=cell(1,1);taskApp.createCards();
callback=taskApp.CardHelpButtons{1}.ButtonPushedFcn;callback(taskApp.CardHelpButtons{1},[]);
assert(string(taskApp.HelpWindows{end}.UserData.id)=="stomp");

% Follow the real loader, including its conversion of stored ADC integers.
taskApp.Dataset.Value='dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat';
taskApp.onDataset();taskApp.Column.Value=1;taskApp.First.Value=1;
taskApp.Count.Value=4096;taskApp.M.Value=180;
assert(taskApp.loadData());taskT=taskApp.T;taskM=taskApp.M.Value;
taskResult=motifdemo.runAlgorithm(taskT,taskM,"stomp",Seed=21);
taskOtherSeed=motifdemo.runAlgorithm(taskT,taskM,"stomp",Seed=777);
assert(isequal(taskResult.pair,[660 3280]));
assert(abs(taskResult.distance-.948353720809)<1e-6);
assert(isequal(taskResult.pair,taskOtherSeed.pair));
assert(isequal(taskResult.detail.profile,taskOtherSeed.detail.profile));
assert(taskResult.detail.fftRows==1 && taskResult.detail.recurrenceRows==3916);
taskInfo=motifdemo.algorithmInfo("stomp");
[taskTitles,taskDescriptions]=motifdemo.algorithmSteps(taskResult);
assert(numel(taskTitles)==6 && numel(taskDescriptions)==6);
assert(isequal(taskDescriptions([2,4:6]),taskInfo.steps([2,4:6])));
assert(startsWith(taskDescriptions(3),taskInfo.steps(3)));
assert(contains(taskDescriptions(3),'1 hàng FFT, 3916 hàng truy hồi'));
taskMeta=taskApp.Metadata;
save(fullfile(taskOut,'stomp_ecg_result.mat'),'taskResult','taskMeta');

taskHelp=taskApp.HelpWindows{end};taskTabs=findobj(taskHelp,'Type','uitabgroup');
taskTabNames=["Ý tưởng & các bước","Khác biệt & tham số", ...
    "Bản tích hợp & giới hạn","Tác giả & nguồn"];
taskFiles=["stomp-help-steps.png","stomp-help-parameters.png", ...
    "stomp-help-integration.png","stomp-help-sources.png"];
for taskK=1:4
    taskChildren=taskTabs.Children;
    taskTabs.SelectedTab=taskChildren(arrayfun(@(t)string(t.Title)==taskTabNames(taskK),taskChildren));
    taskArea=findobj(taskTabs.SelectedTab,'Tag','algorithm-help-text');
    waitSize(taskArea,800,450);
    exportapp(taskHelp,fullfile(taskOut,taskFiles(taskK)));
end
taskDetail=motifdemo.MotifDetailApp(taskResult,taskT,taskMeta,Visible="off");
taskDetailCleanup=onCleanup(@()taskDetail.close());
taskDetail.Steps.Value=3;taskDetail.showStep();
waitSize(taskDetail.StepText,250,150);
assert(contains(strjoin(string(taskDetail.StepText.Value)),'3916 hàng truy hồi'));
exportapp(taskDetail.Figure,fullfile(taskOut,'stomp-result-recurrence.png'));

taskAnalysisFiles=["ui/+motifdemo/algorithmInfo.m","ui/+motifdemo/algorithmSteps.m"];
taskAnalysis=cell(1,2);
for taskK=1:2
    taskAnalysis{taskK}=struct('file',taskAnalysisFiles(taskK), ...
        'issues',checkcode(fullfile(taskRoot,taskAnalysisFiles(taskK)),'-id'));
end
writeJson(fullfile(taskOut,'static_analysis.json'),taskAnalysis);
evidence=struct('passed',true,'runnableSTOMP',string(taskEntries.id), ...
    'nativeHelpButtonLocations',4,'nativeHelpTabs',4,'nativeExports',5, ...
    'dataset',taskMeta,'n',4096,'m',180,'pair',taskResult.pair, ...
    'distance',taskResult.distance,'seedInvariant',[21 777], ...
    'fftRows',taskResult.detail.fftRows,'recurrenceRows',taskResult.detail.recurrenceRows, ...
    'matlab',string(version),'adapterVersion',taskResult.adapterVersion);
writeJson(fullfile(taskOut,'native_verification.json'),evidence);
fprintf('STOMP_HELP_PASS: %d existing tests; four ? locations; four tabs; five exports\n',numel(taskTests.passed));
fprintf('STOMP_ECG_PAIR=%s DISTANCE=%.15g FFT_ROWS=%d RECURRENCE_ROWS=%d\n', ...
    mat2str(taskResult.pair),taskResult.distance,taskResult.detail.fftRows,taskResult.detail.recurrenceRows);
end

function waitSize(control,minWidth,minHeight)
% Native grid layout is asynchronous; capture only after the text box fits.
taskClock=tic;
while toc(taskClock)<5
    drawnow;
    if control.Position(3)>minWidth && control.Position(4)>minHeight,return;end
    pause(.05);
end
error('stompVerification:Layout','Text box did not finish native layout within five seconds.');
end

function writeJson(file,value)
taskFid=fopen(file,'w','n','UTF-8');assert(taskFid>=0);
taskFileCleanup=onCleanup(@()fclose(taskFid));
fprintf(taskFid,'%s',jsonencode(value));
end

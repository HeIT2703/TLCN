function tests=testUIState
% Exercise user callbacks after completed/exported results, without a worker.
tests=functiontests(localfunctions);
end

function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(root,fullfile(root,'ui'));testCase.TestData.root=root;
end

function testModeChangeAfterCompletion(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
app.Mode.Value='families';invokeChange(app.Mode);completeSelection(app);
verifyTrue(testCase,startsWith(string(app.Status.Text),"Hoàn tất"));
app.Mode.Value='single';invokeChange(app.Mode);
verifyClearedSelection(testCase,app);
end

function testVersionChangeAfterExport(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
completeSelection(app);
target=string(tempname)+".csv";app.exportResults(target);
fileCleanup=onCleanup(@()delete(target));
verifyTrue(testCase,startsWith(string(app.Status.Text),"Đã xuất:"));
app.Family.Value='STAMP';invokeChange(app.Family);completeSelection(app);
app.Version.Value='mass_v2';invokeChange(app.Version);
verifyClearedSelection(testCase,app);
end

function testRelatedSelectionCallbacks(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
completeSelection(app);app.Family.Value='STAMP';invokeChange(app.Family);
verifyClearedSelection(testCase,app);
completeSelection(app);app.M.Value=192;invokeChange(app.M);
verifyClearedSelection(testCase,app);

app.Mode.Value='versions';invokeChange(app.Mode);completeSelection(app);
app.PlanChecks{2}.Value=false;invokeChange(app.PlanChecks{2});
verifyClearedSelection(testCase,app);

app.Mode.Value='families';invokeChange(app.Mode);completeSelection(app);
app.PlanVersions{3}.Value='mass_v2';invokeChange(app.PlanVersions{3});  % cột 1 Brute Force, cột 3 STAMP
verifyClearedSelection(testCase,app);

app.Mode.Value='single';invokeChange(app.Mode);completeSelection(app);
app.StreamToggle.Value=true;invokeChange(app.StreamToggle);
verifyClearedSelection(testCase,app);
verifyEqual(testCase,string(app.StreamInterval.Enable),"on");
app.StreamToggle.Value=false;invokeChange(app.StreamToggle);
verifyClearedSelection(testCase,app);
verifyEqual(testCase,string(app.StreamInterval.Enable),"off");
end

function testBusyClearPreservesProgress(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
completeSelection(app);previousResults=app.Results;
app.Running=true;app.Status.Text='Đang tính · trạng thái tiến trình';
app.clearResults();
verifyEqual(testCase,app.Results,previousResults);
verifyEqual(testCase,string(app.Status.Text),"Đang tính · trạng thái tiến trình");
app.Running=false;
end

function testDataChangeAndLoadKeepTheirStatuses(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
completeSelection(app);app.First.Value=2;invokeChange(app.First);
verifyEqual(testCase,string(app.Status.Text),"Lựa chọn dữ liệu đã thay đổi");
verifyEmpty(testCase,app.T);verifyEmpty(testCase,app.Results);
verifyTrue(testCase,app.loadData());
verifyTrue(testCase,startsWith(string(app.Status.Text),"Sẵn sàng"));
verifyEqual(testCase,app.Metadata.first,2);
end

function testCancelAndErrorEventsKeepTheirStatuses(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
app.JobIds="momp_v9";app.Results={[]};app.createCards();
app.consumeEvent(struct('kind',"finished",'cancelled',true));
verifyTrue(testCase,startsWith(string(app.Status.Text),"Đã dừng"));
verifyFalse(testCase,app.Results{1}.exact);
app.Results={[]};app.createCards();
app.consumeEvent(struct('kind',"fatal",'message',"Lỗi kiểm tra worker"));
verifyEqual(testCase,string(app.Status.Text),"Lỗi worker: Lỗi kiểm tra worker");
verifyFalse(testCase,app.Results{1}.exact);
end

function app=newFixture()
app=run_motif_demo(Visible="off");
app.Count.Value=512;app.M.Value=128;assert(app.loadData());
end

function completeSelection(app)
app.JobIds=app.selectedJobs();app.RunData=app.T;app.RunMetadata=app.Metadata;
app.Results=cell(1,numel(app.JobIds));
for k=1:numel(app.JobIds)
    result=motifdemo.runAlgorithm(app.T,app.M.Value,app.JobIds(k));
    % Match batchWorker's persisted result contract for the CSV callback.
    result.dataset=app.Metadata;result.globalPair=result.pair+app.Metadata.first-1;
    app.Results{k}=result;
end
app.createCards();app.consumeEvent(struct('kind',"finished",'cancelled',false));
end

function invokeChange(control)
callback=control.ValueChangedFcn;callback(control,[]);
end

function verifyClearedSelection(testCase,app)
verifyEmpty(testCase,app.Results);
verifyEmpty(testCase,fieldnames(app.CurrentResult));
verifyEqual(testCase,string(app.ExportButton.Enable),"off");
verifyEqual(testCase,string(app.OverviewName.Text),"Chưa chạy");
verifyTrue(testCase,startsWith(string(app.Status.Text),"Chưa chạy"));
end

function closeFixture(app)
% These fixtures never launch a worker; the busy guard is simulated locally.
app.Running=false;app.close();
end

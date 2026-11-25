function run_suites
%RUN_SUITES Cổng kiểm thử sau khi sửa lỗi Brute Force trong tiến trình Batch (SHA-256 mã nhóm) và tên hiển thị (25/11/2026).
%   Chạy smoke_realtime, smoke_smoothing (luồng worker) rồi toàn bộ bộ
%   kiểm thử UI bằng runtests. Bằng chứng ghi vào thư mục này; không ghi
%   ui/tests/last_results.mat, không chạy smoke_ui.m.
out=fileparts(mfilename('fullpath'));
root=fileparts(fileparts(fileparts(out)));
addpath(root,fullfile(root,'ui'),fullfile(root,'ui','tests'));
smoke=struct('name',{},'passed',{},'seconds',{},'message',{});
for name=["smoke_realtime","smoke_smoothing"]
    t=tic;msg="";ok=true;
    try, feval(name);catch e, ok=false;msg=string(e.message);end
    smoke(end+1)=struct('name',name,'passed',ok,'seconds',toc(t),'message',msg); %#ok<AGROW>
    fprintf('[%s] passed=%d (%.1f s) %s\n',name,ok,toc(t),msg);
end
writetable(struct2table(smoke),fullfile(out,'smoke_results.csv'));
suites=["testAlgorithms","testMompVersions","testAlgorithmHelp","testUIState","testMainView", ...
    "testMassCandidateMask","testDataAndPublicRuns","testImportedDatasets","testIncrementalMotif","testBruteForce"];
files=fullfile(root,'ui','tests',suites+".m");
results=runtests(cellstr(files));
disp(results);
report=table(string({results.Name})',[results.Passed]',[results.Failed]',[results.Incomplete]',[results.Duration]', ...
    'VariableNames',{'name','passed','failed','incomplete','seconds'});
writetable(report,fullfile(out,'suite_results.csv'));
save(fullfile(out,'suite_results.mat'),'report','smoke');
fprintf('SUITES passed=%d failed=%d incomplete=%d total=%d\n',sum(report.passed),sum(report.failed),sum(report.incomplete),height(report));
end

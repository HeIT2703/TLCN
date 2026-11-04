function run_tests_report()
%RUN_TESTS_REPORT Chạy bộ kiểm thử của MOMP Lab và ghi tóm tắt cho mục 4.4.5.
root = 'D:/Learning/KLCN/Code'; addpath(fullfile(root,'ui'));
files = {fullfile(root,'ui','tests','testAlgorithms.m'), fullfile(root,'ui','tests','testDataAndPublicRuns.m'), ...
    fullfile(root,'ui','tests','testImportedDatasets.m')};
results = runtests(files);
disp(table(results));
s = struct('total',numel(results),'passed',sum([results.Passed]),'failed',sum([results.Failed]), ...
    'incomplete',sum([results.Incomplete]),'seconds',sum([results.Duration]), ...
    'names',{{results.Name}},'date',char(datetime('now','Format','dd/MM/yyyy')),'matlab',version);
fid = fopen(fullfile(root,'thesis_experiments','results','tests.json'),'w','n','UTF-8');
fprintf(fid,'%s',jsonencode(s,'PrettyPrint',true)); fclose(fid);
fprintf('TESTS total=%d passed=%d failed=%d incomplete=%d\n', s.total, s.passed, s.failed, s.incomplete);
end

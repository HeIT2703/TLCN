root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'ui'));
results=runtests({fullfile(root,'ui','tests','testAlgorithms.m'), ...
    fullfile(root,'ui','tests','testDataAndPublicRuns.m'), ...
    fullfile(root,'ui','tests','testImportedDatasets.m')});
disp(results);
report=struct('name',string({results.Name}),'passed',[results.Passed], ...
    'failed',[results.Failed],'incomplete',[results.Incomplete],'seconds',[results.Duration]);
save(fullfile(root,'ui','tests','last_results.mat'),'report');
assertSuccess(results);

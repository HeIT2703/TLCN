% Static analysis of changed UI files plus the UI-facing suites.
% Writes only into this folder; does not touch ui/tests/last_results.mat.
here=fileparts(mfilename('fullpath'));
root='D:\Learning\KLCN\Code';cd(root);addpath(root,fullfile(root,'ui'));
files=fullfile(root,'ui',{'MotifDemoApp.m','+motifdemo\buildMainUI.m','+motifdemo\MotifDetailApp.m', ...
    '+motifdemo\sourceBrowser.m','+motifdemo\plotPair.m','+motifdemo\plotRaw.m','+motifdemo\palette.m', ...
    '+motifdemo\sampleTime.m','+motifdemo\featuredDatasets.m','+motifdemo\conceptHelp.m', ...
    '+motifdemo\resultRows.m','tests\testMainView.m'});
issues=checkcode(files,'-id');
lines=strings(0,1);
for k=1:numel(files)
    for j=1:numel(issues{k})
        lines(end+1,1)=sprintf('%s:%d %s %s',files{k},issues{k}(j).line,issues{k}(j).id,issues{k}(j).message); %#ok<SAGROW>
    end
end
writelines(lines,fullfile(here,'static_analysis.txt'));
fprintf('CHECKCODE_ISSUES=%d\n',numel(lines));disp(lines);
suites=evalin('base','exist(''SUITES'',''var'')');
if suites,names=evalin('base','SUITES');else,names=["testMainView","testUIState","testAlgorithmHelp"];end
results=runtests(cellstr(fullfile(root,'ui','tests',names+".m")));
disp(table(results));
report=struct('name',string({results.Name}),'passed',[results.Passed],'failed',[results.Failed], ...
    'incomplete',[results.Incomplete],'seconds',[results.Duration]);
tag=strjoin(names,'_');
fid=fopen(fullfile(here,"tests_"+tag+".json"),'w','n','UTF-8');fprintf(fid,'%s',jsonencode(report,'PrettyPrint',true));fclose(fid);
for k=find([results.Failed])
    fprintf('FAILED %s\n%s\n',results(k).Name,results(k).Details.DiagnosticRecord(1).Report);
end
fprintf('PASSED=%d FAILED=%d INCOMPLETE=%d\n',nnz([results.Passed]),nnz([results.Failed]),nnz([results.Incomplete]));

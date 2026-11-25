function run_recheck
%RUN_RECHECK Chạy lại hai bộ test liên quan sau khi gộp kiểm tra số học của stamp_mass_ui (24/11/2026).
out=fileparts(mfilename('fullpath'));root=fileparts(fileparts(fileparts(out)));
addpath(root,fullfile(root,'ui'),fullfile(root,'ui','tests'));
results=runtests(cellstr(fullfile(root,'ui','tests',["testMassCandidateMask","testBruteForce"]+".m")));
disp(results);
report=table(string({results.Name})',[results.Passed]',[results.Failed]',[results.Duration]', ...
    'VariableNames',{'name','passed','failed','seconds'});
writetable(report,fullfile(out,'recheck_results.csv'));
fprintf('RECHECK passed=%d failed=%d total=%d\n',sum(report.passed),sum(report.failed),height(report));
end

% All eight UI suites (run_checks list) without overwriting ui/tests/last_results.mat.
assignin('base','SUITES',["testAlgorithms","testMompVersions","testAlgorithmHelp","testUIState", ...
    "testMainView","testMassCandidateMask","testDataAndPublicRuns","testImportedDatasets"]);
run('D:\Learning\KLCN\Code\review_output\2026-11-04\ui_upgrade\run_quick_checks.m');

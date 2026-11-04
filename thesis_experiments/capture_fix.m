function capture_fix()
%CAPTURE_FIX Chụp lại ảnh streaming (cửa sổ rộng) và tab "Kho mã MATLAB".
root = 'D:/Learning/KLCN/Code'; addpath(root); addpath(fullfile(root,'ui'));
out = fullfile(root,'thesis_experiments','figures');
app = run_motif_demo(Visible="off"); c = onCleanup(@()app.close());
app.Dataset.Value = 'dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat'; app.onDataset();
app.First.Value = 1; app.Count.Value = 1800; app.M.Value = 256;
app.Mode.Value = 'single'; app.onMode();
app.StreamToggle.Value = true; app.onStreamToggle();
app.StreamInterval.Value = 0.01;
assert(app.loadData());
app.WindowSize.Value = 900;
app.startRun();
t = tic; while app.Running && toc(t) < 300, drawnow; pause(0.2); end
drawnow; pause(0.5);
exportapp(app.Figure, fullfile(out,'ui_streaming_ecg.png'));
w = app.showSource(); drawnow;
tg = findall(w,'Type','uitabgroup');
tabs = tg(1).Children; tg(1).SelectedTab = tabs(2); drawnow; pause(0.5);
exportapp(w, fullfile(out,'ui_sources.png')); close(w);
disp('CAPTURE_FIX_DONE');
end

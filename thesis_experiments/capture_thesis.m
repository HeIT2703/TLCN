function capture_thesis()
%CAPTURE_THESIS Chụp ảnh giao diện MOMP Lab cho Chương 4 (chạy sau khi đo xong).
root = 'D:/Learning/KLCN/Code'; addpath(root); addpath(fullfile(root,'ui'));
out = fullfile(root,'thesis_experiments','figures');

% 1) Batch thuật toán (MOMP, STAMP, STOMP) trên EEG CinC, m = 1024
app = run_motif_demo(Visible="off"); c1 = onCleanup(@()app.close());
app.Dataset.Value = 'dataset/MOMP/CinC_Challenge/CinC_Challenge.mat'; app.onDataset();
app.First.Value = 1; app.Count.Value = 32768; app.M.Value = 1024;
app.Mode.Value = 'families'; app.onMode();
app.startRun(); waitRun(app, 900);
app.showResult(1); drawnow; pause(0.5);
exportapp(app.Figure, fullfile(out,'ui_main_batch.png'));
for k = 1:numel(app.Results)
    r = app.Results{k};
    fprintf('UI_RESULT %s pair=%s d=%.6f t=%.3f\n', r.id, mat2str(r.pair), r.distance, r.runtime);
end

% 2) Cửa sổ chi tiết của MOMP: chọn bước "Lower bound & pruning"
d = app.inspectResult(1); drawnow; pause(0.5);
d.Steps.Value = min(5, numel(d.Steps.Items)); d.showStep(); drawnow; pause(0.3);
exportapp(d.Figure, fullfile(out,'ui_detail_momp.png'));

% 3) Cửa sổ Nguồn & tác giả
w = app.showSource(); drawnow; pause(0.5);
exportapp(w, fullfile(out,'ui_sources.png')); close(w);
clear c1

% 4) Chạy đơn + streaming trên ECG MIT-BIH 100 (m = 256, 0,01 s/mẫu)
app = run_motif_demo(Visible="off"); c2 = onCleanup(@()app.close());
app.Dataset.Value = 'dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat'; app.onDataset();
app.First.Value = 1; app.Count.Value = 1800; app.M.Value = 256;
app.Mode.Value = 'single'; app.onMode();
app.StreamToggle.Value = true; app.onStreamToggle();
app.StreamInterval.Value = 0.01; app.WindowSize.Value = 900;
app.startRun(); waitRun(app, 300);
drawnow; pause(0.5);
exportapp(app.Figure, fullfile(out,'ui_streaming_ecg.png'));
disp('CAPTURE_DONE');
end

function waitRun(app, limit)
t = tic;
while app.Running && toc(t) < limit
    drawnow; pause(0.2);
end
if app.Running, error('capture:Timeout','Worker chưa xong sau %d s', limit); end
end

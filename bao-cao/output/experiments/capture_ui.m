function capture_ui(figDir, resDir)
%CAPTURE_UI Chụp các màn hình MOMP Lab cho mục 4.7 bằng exportapp.
%   Ghi vào bao-cao/output/figures (không ghi vào docs/images) và ghi kết quả
%   của lần chạy dùng để chụp vào results/ui_capture.csv để văn bản trích số.
%   Dữ liệu: bộ ★ EOG one hour 50 Hz (ví dụ xuyên suốt của Chương 4-5).
%   1) ui_main.png   : Batch thuật toán (Brute Force, MOMP, STAMP, STOMP)
%   2) ui_table.png  : chế độ xem "Bảng vị trí & thời gian"
%   3) ui_detail.png : cửa sổ chi tiết của MOMP (MotifDetailApp)
%   4) ui_stream.png : chế độ Streaming đang chạy với bộ máy "Gia tăng chính xác"
%   Chỉ chạy khi không có phép đo thời gian nào đang diễn ra.
here = fileparts(mfilename('fullpath'));
if nargin < 1, figDir = fullfile(fileparts(here), 'figures'); end
if nargin < 2, resDir = fullfile(fileparts(here), 'results'); end
root = momp_paths();
addpath(root);
if ~isfolder(figDir), mkdir(figDir); end
app = run_motif_demo(Visible="off");
cleanup = onCleanup(@() app.close());
app.Figure.Position = [40 40 1500 920];

% ---------- 1-3: Batch thuật toán trên EOG one hour 50 Hz ----------
app.Dataset.Value = 'dataset/MOMP/EOG_one_hour_50_Hz/EOG_one_hour_50_Hz.mat'; app.onDataset();
app.First.Value = 1; app.Count.Value = 16384; app.M.Value = 512;
app.Mode.Value = 'families'; app.onMode();
assert(app.loadData(), 'Không nạp được dữ liệu');
app.startRun();
assert(app.Running, 'Worker không khởi động');
waitRun(app, 900);
ok = cellfun(@(r) ~isempty(r) && string(r.status)=="completed", app.Results);
assert(all(ok), 'Có lần chạy chưa hoàn tất');
dists = cellfun(@(r) r.distance, app.Results);
assert(max(dists) - min(dists) < 1e-6, 'Các thuật toán không cho cùng khoảng cách');
pairs = cell2mat(cellfun(@(r) r.pair(:)', app.Results(:), 'UniformOutput', false));
assert(all(all(pairs == pairs(1,:))), 'Các thuật toán không cho cùng cặp');
ids = cellfun(@(r) string(r.id), app.Results);
k = find(startsWith(ids, "momp"), 1);
app.showResult(k); settle();
exportOne(app.Figure, fullfile(figDir, 'ui_main.png'));
app.ResultView.Value = 'table'; app.onResultView(); settle();
exportOne(app.Figure, fullfile(figDir, 'ui_table.png'));
app.ResultView.Value = 'cards'; app.onResultView(); settle();
d = app.inspectResult(k); settle();
d.Figure.Position(3:4) = [1400 860]; settle();
exportOne(d.Figure, fullfile(figDir, 'ui_detail.png'));
rows = {};
for j = 1:numel(app.Results)
    r = app.Results{j};
    rows(end+1,:) = {"batch", "exact", r.id, r.family, r.n, r.m, r.pair(1), r.pair(2), r.distance, r.correlation, r.runtime, "batch"}; %#ok<AGROW>
end
app.closeDetails();

% ---------- 4: Streaming (Chạy đơn, bộ máy gia tăng chính xác) ----------
app.Mode.Value = 'single'; app.onMode();
app.Family.Value = 'MOMP'; app.onFamily();
app.Count.Value = 4096; app.M.Value = 128;
app.StreamToggle.Value = true; app.onStreamToggle();
app.StreamEngine.Value = 'incremental'; app.StreamInterval.Value = 0.02;
assert(app.loadData(), 'Không nạp được dữ liệu streaming');
app.WindowSize.Value = 512;   % sau khi nạp (nạp đặt lại mặc định 64): đủ rộng để thấy trọn một đoạn m = 128
app.startRun();
started = tic; shotTaken = false;
while app.Running && toc(started) < 300 && ~shotTaken
    drawnow; pause(0.1);
    r = app.Results{1};
    if ~isempty(r) && isfield(r, 'n') && string(r.status)=="completed" && r.n >= 1600
        % Đóng băng giao diện: dừng hai timer cập nhật, xử lý nốt các sự kiện đang chờ và vẽ một
        % lần, để ảnh chụp và dòng ghi vào CSV là cùng một trạng thái của thẻ kết quả.
        stop(app.PollTimer);
        if ~isempty(app.StreamTimer) && isvalid(app.StreamTimer), stop(app.StreamTimer); end
        app.poll(true); settle();
        shown = app.Results{1}; state = "exact";
        if ~isempty(app.LiveResults) && ~isempty(app.LiveResults{1}), shown = app.LiveResults{1}; state = "tam_thoi"; end
        exportOne(app.Figure, fullfile(figDir, 'ui_stream.png'));
        rc = NaN; if isfield(shown, 'correlation'), rc = shown.correlation; end
        rt = NaN; if isfield(shown, 'runtime'), rt = shown.runtime; elseif isfield(shown, 'elapsed'), rt = shown.elapsed; end
        eng = "realtime"; if isfield(shown, 'executionMode'), eng = string(shown.executionMode); end
        rows(end+1,:) = {"stream", state, shown.id, shown.family, shown.n, shown.m, shown.pair(1), shown.pair(2), ...
            shown.distance, rc, rt, eng}; %#ok<AGROW>
        shotTaken = true;
        start(app.PollTimer);
        if ~isempty(app.StreamTimer) && isvalid(app.StreamTimer), start(app.StreamTimer); end
        app.stopRun();
    end
end
if app.Running, app.stopRun(); waitRun(app, 60); end
assert(shotTaken, 'Chưa chụp được màn hình streaming');
writetable(cell2table(rows, 'VariableNames', {'mode','state','id','family','n','m','motif_i','motif_j', ...
    'distance','correlation','runtime_s','engine'}), fullfile(resDir, 'ui_capture.csv'));
fprintf('Đã chụp giao diện vào %s\n', figDir);
end

function waitRun(app, limit)
started = tic;
while app.Running && toc(started) < limit
    drawnow; pause(0.2);
end
assert(~app.Running, 'Hết thời gian chờ lần chạy');
end

function settle()
for k = 1:5, drawnow; pause(0.2); end
end

function exportOne(fig, file)
try
    exportapp(fig, file, 'Resolution', 200);
catch
    exportapp(fig, file);
end
end

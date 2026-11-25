function make_figures_v3(resDir, figDir)
%MAKE_FIGURES_V3 Các hình của đợt đo results_v3: thời gian theo n có Brute Force và bản GPU, speedup trên dữ
%   liệu thực tế, và diễn biến chi phí/bộ nhớ của chế độ cửa sổ trượt.
%   Đọc v4_time.csv (python summarize_v4.py; thời gian Brute Force lấy từ bf_ref_v4.csv, một lần đo mỗi
%   cấu hình; cấu hình đo lại bằng bf_recheck_n18.m dùng thời gian đo lại) và exp13_window_trace.csv; ghi
%   PNG 300 dpi vào figDir.
%   Chạy sau khi đợt đo kết thúc (không chạy song song với phép đo thời gian).
here = fileparts(mfilename('fullpath'));
if nargin < 1 || isempty(resDir), resDir = fullfile(fileparts(here), 'results_v3'); end
if nargin < 2 || isempty(figDir), figDir = fullfile(fileparts(here), 'figures_v3'); end
if ~isfolder(figDir), mkdir(figDir); end
set(groot, 'defaultAxesFontName','Times New Roman', 'defaultTextFontName','Times New Roman', ...
    'defaultLegendFontName','Times New Roman', 'defaultAxesFontSize',10, 'defaultTextFontSize',10);
jobs = {"ch5_time_n_gpu", @() figTimeN(resDir, figDir); "ch5_real_v3", @() figReal(resDir, figDir); ...
        "ch5_window_trace", @() figWindow(resDir, figDir)};
for k = 1:size(jobs, 1)
    try
        jobs{k,2}(); fprintf('  Đã vẽ %s\n', jobs{k,1});
    catch ME
        fprintf(2, '  LỖI khi vẽ %s: %s\n', jobs{k,1}, ME.message);
    end
end
close all;
end

function s = sty(a)
switch string(a)
    case "momp_v9",              s = {[0.80 0.10 0.15], '-',  'o', 'MOMP'};
    case "momp_v9_gpu",          s = {[0.80 0.10 0.15], '--', 'o', 'MOMP GPU'};
    case "mpx_full",             s = {[0.45 0.45 0.45], '-',  'd', 'MPX'};
    case "mpx_gpu_full",         s = {[0.45 0.45 0.45], '--', 'd', 'MPX GPU'};
    case "stomp",                s = {[0.10 0.55 0.25], '-',  '^', 'STOMP'};
    case "stamp",                s = {[0.12 0.35 0.75], '-',  's', 'STAMP'};
    case "brute_force",          s = {[0 0 0],          '-',  'x', 'Brute Force (1 lần đo)'};
    case "diag_gpu",             s = {[0.55 0.35 0.10], ':',  '+', 'Quét đường chéo GPU'};
    otherwise,                   s = {[0 0 0], '-', 'none', char(a)};
end
end

function f = newFig(wcm, hcm)
f = figure('Visible','off','Units','centimeters','Position',[2 2 wcm hcm],'Color','w');
end

function save(f, figDir, name)
exportgraphics(f, fullfile(figDir, [name '.png']), 'Resolution', 300);
close(f);
end

function figTimeN(resDir, figDir)
V = readtable(fullfile(resDir, 'v4_time.csv'), 'TextType','string', 'Delimiter', ',');
V = V(V.experiment == "exp2", :);
[~, iu] = unique(V.n); B = V(iu, :); B = B(~isnan(B.bf_time_s), :);       % Brute Force: một lần đo mỗi n
B.algorithm(:) = "brute_force"; B.median_s = B.bf_time_s; V = [V; B];
f = newFig(16, 12); ax = axes(f); hold(ax, 'on'); grid(ax, 'on'); box(ax, 'on');
algs = ["brute_force","stamp","stomp","mpx_full","mpx_gpu_full","momp_v9","momp_v9_gpu","diag_gpu"];
h = gobjects(0); lab = strings(0);
for a = algs
    r = sortrows(V(V.algorithm == a, :), 'n');
    if isempty(r), continue; end
    s = sty(a);
    h(end+1) = loglog(ax, r.n, r.median_s, 'Color', s{1}, 'LineStyle', s{2}, 'Marker', s{3}, 'LineWidth', 1.2); %#ok<AGROW>
    lab(end+1) = s{4}; %#ok<AGROW>
end
set(ax, 'XScale', 'log', 'YScale', 'log');
ns = unique(V.n);
xticks(ax, ns); xticklabels(ax, compose('2^{%d}', round(log2(ns))));
xlabel(ax, 'n (random walk, m = 1.024)'); ylabel(ax, 'Thời gian (giây, trung vị)');
legend(ax, h, lab, 'Location', 'southoutside', 'NumColumns', 3);
save(f, figDir, 'ch5_time_n_gpu');
end

function figReal(resDir, figDir)
V = readtable(fullfile(resDir, 'v4_time.csv'), 'TextType','string', 'Delimiter', ',');
V = V(V.experiment == "exp7", :);
ds = unique(V.dataset);
B = V(V.algorithm == "momp_v9", :); B.algorithm(:) = "brute_force"; B.median_s = B.bf_time_s; V = [V; B];
pairs = {"brute_force","momp_v9","MOMP so với Brute Force (1 lần đo)"; "mpx_full","momp_v9", ...
    "MOMP so với MPX"; "mpx_gpu_full","momp_v9_gpu","Tham khảo: MOMP GPU so với MPX GPU"};
S = nan(numel(ds), size(pairs, 1));
for i = 1:numel(ds)
    for k = 1:size(pairs, 1)
        a = V(V.dataset == ds(i) & V.algorithm == pairs{k,1}, :); b = V(V.dataset == ds(i) & V.algorithm == pairs{k,2}, :);
        if ~isempty(a) && ~isempty(b), S(i,k) = a.median_s(1) / b.median_s(1); end
    end
end
f = newFig(16, 9.5); ax = axes(f);
bh = bar(ax, categorical(ds, ds), S, 'grouped');
cols = [0 0 0; 0.55 0.55 0.55; 0.80 0.10 0.15];
for k = 1:numel(bh), bh(k).FaceColor = cols(k,:); end
set(ax, 'YScale', 'log'); grid(ax, 'on'); yline(ax, 1, 'k-');
ylim(ax, [10^floor(log10(min(S(:), [], 'omitnan'))), 10^ceil(log10(max(S(:), [], 'omitnan')))]);
ylabel(ax, 'Speedup (lần, thang log)');
legend(ax, string(pairs(:,3)), 'Location', 'northoutside', 'NumColumns', 2);
save(f, figDir, 'ch5_real_v3');
end

function figWindow(resDir, figDir)
Tt = readtable(fullfile(resDir, 'exp13_window_trace.csv'), 'TextType','string', 'Delimiter', ',');
cfg = unique(Tt(:, {'dataset','window'}), 'rows');
f = newFig(16, 11);
tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');
ax1 = nexttile(tl); hold(ax1, 'on'); grid(ax1, 'on'); box(ax1, 'on');
ax2 = nexttile(tl); hold(ax2, 'on'); grid(ax2, 'on'); box(ax2, 'on');
cols = lines(height(cfg)); lab = strings(height(cfg), 1);
for k = 1:height(cfg)
    r = sortrows(Tt(Tt.dataset == cfg.dataset(k) & Tt.window == cfg.window(k), :), 'block_end');
    lab(k) = sprintf('%s, W = %s', cfg.dataset(k), regexprep(sprintf('%d', cfg.window(k)), '\d(?=(\d{3})+$)', '$0.'));
    plot(ax1, r.block_end, r.median_ms, '-', 'Color', cols(k,:), 'LineWidth', 1.2);
    plot(ax2, r.block_end, r.memory_mb, '-', 'Color', cols(k,:), 'LineWidth', 1.2);
end
set(ax1, 'YScale', 'log'); ylabel(ax1, '(a) ms mỗi mẫu (trung vị khối)');
S = readtable(fullfile(resDir, 'exp13_window.csv'), 'TextType','string', 'Delimiter', ',');
bud = S.budget_ms(S.dataset == "MITDB100");
if ~isempty(bud)
    yline(ax1, bud(1), 'k--', sprintf('1/fs = %s ms (360 Hz)', strrep(sprintf('%.2f', bud(1)), '.', ',')), ...
        'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom', 'FontSize', 9, ...
        'FontName', 'Times New Roman');
end
v = [Tt.median_ms; bud(:)]; v = v(v > 0);
ylim(ax1, [10^floor(log10(min(v))), 10^(ceil(log10(max(v))) + 1)]);
ylabel(ax2, '(b) Bộ nhớ bộ máy (MB)'); xlabel(ax2, 'Vị trí trên dòng dữ liệu (mẫu)');
legend(ax1, ax1.Children(end:-1:end-height(cfg)+1), lab, 'Location', 'northeast', 'NumColumns', 2);
save(f, figDir, 'ch5_window_trace');
end

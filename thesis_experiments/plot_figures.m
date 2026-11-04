function plot_figures(only)
%PLOT_FIGURES Vẽ toàn bộ hình cho Chương 4-5 từ results/E*.mat -> figures/*.png
here = fileparts(mfilename('fullpath'));
addpath(here); addpath('D:/Learning/KLCN/Code/ui');
res = fullfile(here,'results'); out = fullfile(here,'figures');
if ~isfolder(out), mkdir(out); end
S = struct();
for e = ["E1","E2","E3","E4","E5","E6"]
    f = fullfile(res, e + ".mat");
    if isfile(f), t = load(f); S.(e) = t.R; end
end
S = apply_repeats(S, res);
C = colors();
diagram_architecture(out);
diagram_momp(out);
if nargin && string(only)=="diagrams", return; end
if isfield(S,'E1')
    fig_series(S.E1, out, C); fig_motifs(S.E1, out, C);
    fig_stages(S.E1, out, C); fig_runtime(S.E1, out, C);
end
fig_speedup(S, out, C);
if isfield(S,'E2'), fig_scaling(S.E2, out, C); end
if isfield(S,'E3'), fig_m(S.E3, out, C); end
if isfield(S,'E4'), fig_noise(S.E4, out, C); end
if isfield(S,'E5'), fig_bad(S.E5, out, C); end
if isfield(S,'E6'), fig_convergence(S.E6, out, C); end
end

% ------------------------------------------------------------------ helpers
function S = apply_repeats(S, res)
% Thay thời gian MOMP/MPX bằng trung vị các lần đo lặp (results/REPEATS.mat) nếu có.
f = fullfile(res,'REPEATS.mat'); if ~isfile(f), return; end
t = load(f); Q = t.out;
for q = Q
    e = char(q.experiment); if ~isfield(S,e), continue; end
    R = S.(e);
    k = find([R.id]==q.id & [R.dataset]==q.dataset & [R.n]==q.n & [R.m]==q.m & ...
        ((isnan([R.noise]) & isnan(q.noise)) | [R.noise]==q.noise), 1);
    if ~isempty(k), R(k).runtime = q.median; S.(e) = R; end
end
end

function C = colors()
% Bảng màu phân loại cố định (đã kiểm tra CVD); màu đi theo thuật toán.
C.ids    = ["momp_v9","mpx","stomp","scrimpp","stamp","mass_v2"];
C.names  = ["MOMP","MPX (MP đầy đủ)","STOMP","SCRIMP++","STAMP","MASS (vét cạn)"];
C.hex    = ["#2a78d6","#eb6834","#1baf7a","#eda100","#e87ba4","#008300"];
C.marker = ["o","s","^","d","v","p"];
C.ink = [0.32 0.32 0.31]; C.grid = [0.88 0.88 0.87]; C.muted = [0.55 0.55 0.53];
end

function c = rgb(h), h = char(h); c = sscanf(h(2:end),'%2x%2x%2x',[1 3])/255; end

function k = slot(C,id), k = find(C.ids == string(id),1); end

function f = newfig(w,h)
f = figure('Visible','off','Color','w','Units','centimeters','Position',[1 1 w h]);
set(f,'DefaultAxesFontName','Times New Roman','DefaultTextFontName','Times New Roman', ...
    'DefaultAxesFontSize',10,'DefaultTextFontSize',10);
end

function style(ax,C)
set(ax,'Box','off','TickDir','out','LineWidth',0.75,'XColor',C.ink,'YColor',C.ink, ...
    'GridColor',C.grid,'GridAlpha',1,'MinorGridAlpha',0,'Layer','bottom');
grid(ax,'on');
end

function writefig(f,out,name)
exportgraphics(f, fullfile(out, name + ".png"), 'Resolution', 220);
close(f);
fprintf('saved %s\n', name);
end

function r = pick(R, dataset, id)
r = R([R.dataset]==dataset & [R.id]==id);
end

function name = dsname(d)
map = containers.Map( ...
    {'randomwalk','ECG','EOG50','Penguin','Insect','Wind','CinC','Stator','Resp','Water','WhiteNoise','NoisySine'}, ...
    {'Random walk','ECG (MIT-BIH 100)','EOG 50 Hz','Penguin','Insect EPG','Wind Turbine','EEG (CinC)','Stator Winding','Respiration','Water Demand','Nhiễu trắng','Sin + nhiễu'});
name = string(map(char(d)));
end

% ------------------------------------------------------------------ diagrams
function box(x,y,w,h,txt,face,fs,bold)
if nargin < 7, fs = 9; end
if nargin < 8, bold = false; end
a = annotation('textbox',[x y w h],'String',txt,'FitBoxToText','off', ...
    'HorizontalAlignment','center','VerticalAlignment','middle', ...
    'BackgroundColor',face,'EdgeColor',[0.35 0.35 0.35],'LineWidth',0.75, ...
    'FontName','Times New Roman','FontSize',fs,'Interpreter','none','Margin',3);
if bold, a.FontWeight = 'bold'; end
end

function arrow(x1,y1,x2,y2)
annotation('arrow',[x1 x2],[y1 y2],'LineWidth',0.9,'HeadLength',6,'HeadWidth',6, ...
    'Color',[0.25 0.25 0.25]);
end

function diagram_architecture(out)
f = newfig(16,12.5);
own = [0.86 0.92 0.99]; integ = [1.00 0.92 0.85]; orig = [0.93 0.93 0.92]; data = [0.89 0.96 0.91];
x0 = 0.03; W = 0.70; h = 0.13; gap = 0.055;
ys = 0.83 - (0:4)*(h+gap);
box(x0,ys(1),W,h,{'GIAO DIỆN NGƯỜI DÙNG (MATLAB App)', ...
    'MotifDemoApp.m: cửa sổ chính  ·  MotifDetailApp.m: popup chi tiết', ...
    'sourceBrowser.m: nguồn & tác giả  ·  streamViewport.m: hiển thị realtime'},own);
box(x0,ys(2),W,h,{'TIẾN TRÌNH TÍNH TOÁN RIÊNG (worker)', ...
    'WorkerProcess.m: khởi chạy phiên MATLAB con qua .NET', ...
    'batchWorker.m / realtimeWorker.m: chạy job, ghi progress.jsonl'},own);
box(x0,ys(3),W,h,{'LỚP HỢP ĐỒNG CHUNG', ...
    'runAlgorithm.m: chuẩn hóa, exclusion floor(m/2), đo thời gian, kiểm tra', ...
    'validateInput.m  ·  loadDataset.m  ·  checkpoint.m (best-so-far theo thời gian)'},own);
box(x0,ys(4),W,h,{'BẢN TÍCH HỢP (ui/integrations) — có ghi patch', ...
    'momp_v9_ui.m, ktip_v1.m, paa.m, mpx_v2.m  ·  Time_series_Self_Join_Fast.m', ...
    'stomp_mstamp_ui.m  ·  MASS_V2/V3/V4.m + massSearch.m'},integ);
box(x0,ys(5),W,h,{'MÃ NGUỒN GỐC CỦA TÁC GIẢ (src/) — giữ nguyên, có SHA-256', ...
    'MOMP: M. Shahcheraghi et al.  ·  STAMP, mSTAMP/STOMP: C.-C. M. Yeh', ...
    'MASS: A. Mueen et al.  ·  SCRIMP++: Y. Zhu et al.'},orig);
for k = 1:4, arrow(x0+W/2, ys(k), x0+W/2, ys(k+1)+h); end
box(0.78,ys(3)-0.02,0.19,h+0.04,{'DỮ LIỆU (dataset/)','MIT-BIH ECG, EOG,','EEG, benchmark','MOMP, UCR, UCI'},data);
arrow(0.78, ys(3)+h/2, x0+W, ys(3)+h/2);
% chú giải
ly = 0.015;
box(0.03,ly,0.04,0.035,'',own); annotation('textbox',[0.075 ly 0.22 0.035],'String','Phần nhóm tự xây dựng', ...
    'EdgeColor','none','FontName','Times New Roman','FontSize',9,'VerticalAlignment','middle');
box(0.33,ly,0.04,0.035,'',integ); annotation('textbox',[0.375 ly 0.28 0.035],'String','Tích hợp từ mã gốc (có sửa đổi)', ...
    'EdgeColor','none','FontName','Times New Roman','FontSize',9,'VerticalAlignment','middle');
box(0.69,ly,0.04,0.035,'',orig); annotation('textbox',[0.735 ly 0.25 0.035],'String','Mã gốc, không sửa', ...
    'EdgeColor','none','FontName','Times New Roman','FontSize',9,'VerticalAlignment','middle');
writefig(f,out,"fig_architecture");
end

function diagram_momp(out)
f = newfig(16,15.5);
c1 = [0.86 0.92 0.99]; c2 = [1.00 0.92 0.85]; c3 = [0.89 0.96 0.91]; c4 = [0.97 0.95 0.80];
X = 0.20; W = 0.50; h = 0.062; s = 0.088;
y = 0.92 - (0:9)*s;
box(X,y(1),W,h,{'Đầu vào: chuỗi T (n điểm), độ dài motif m'},c3);
box(X,y(2),W,h,{'dsr ← min(64, 2^⌊log2(m/2)⌋), bsf ← ∞','KTIP ← ktip_v1(T, m, dsr)   (tính một lần)'},c1);
box(X,y(3),W,h,{'Giảm mẫu PAA:  T'' ← paa(T_còn lại, dsr)'},c1);
box(X,y(4),W,h,{'AMP: Matrix Profile thô trên T''  (mpx_v2, m/dsr)'},c1);
box(X,y(5),W,h,{'Tinh chỉnh bsf trên chuỗi gốc quanh cặp ứng viên','(refineOriginal)'},c1);
box(X,y(6),W,h,{'Cận dưới: lb_i = √dsr·AMP_i − KTIP_i − min_{j≠i} KTIP_j'},c1);
box(X,y(7),W,h,{'Cắt tỉa: bỏ mọi vùng có lb > bsf  (pruneOriginal)'},c2);
box(X,y(8),W,h,{'dsr ← dsr / 2'},c1);
box(X+0.08,y(9),W-0.16,h,{'dsr = 1 ?'},c4);
box(X,y(10),W,h,{'MP chính xác (mpx_v2) trên phần còn lại','→ cặp motif (i, j) và khoảng cách bsf'},c3);
for k = 1:9, arrow(X+W/2, y(k), X+W/2, y(k+1)+h); end
annotation('textbox',[X+W/2+0.015 y(10)+h+0.004 0.08 0.022],'String','Có','EdgeColor','none', ...
    'FontName','Times New Roman','FontSize',9);
% nhánh "Không" quay về bước PAA
xr = X+W+0.06;
annotation('line',[X+W-0.08 xr],[y(9)+h/2 y(9)+h/2],'LineWidth',0.9,'Color',[0.25 0.25 0.25]);
annotation('line',[xr xr],[y(9)+h/2 y(3)+h/2],'LineWidth',0.9,'Color',[0.25 0.25 0.25]);
arrow(xr, y(3)+h/2, X+W, y(3)+h/2);
annotation('textbox',[xr+0.005 (y(9)+y(3))/2 0.12 0.03],'String','Không','EdgeColor','none', ...
    'FontName','Times New Roman','FontSize',9);
annotation('textbox',[0.005 (y(3)+y(8))/2 0.17 0.06],'String',{'Vòng lặp','"cắt tỉa rồi','tăng độ mịn"'}, ...
    'EdgeColor','none','FontName','Times New Roman','FontSize',9,'HorizontalAlignment','center');
writefig(f,out,"fig_momp_flow");
end

% ------------------------------------------------------------------ chapter 4
function fig_series(R, out, C)
ds = unique([R.dataset],'stable');
f = newfig(16,19);
tl = tiledlayout(f,numel(ds)/2,2,'TileSpacing','compact','Padding','compact');
for k = 1:numel(ds)
    r = pick(R, ds(k), "momp_v9");
    T = load_series(ds(k), 1, r.n);
    ax = nexttile(tl); hold(ax,'on'); style(ax,C); grid(ax,'off');
    plot(ax, T, 'Color', [0.6 0.6 0.6], 'LineWidth', 0.4);
    idx = r.i:r.i+r.m-1; plot(ax, idx, T(idx), 'Color', rgb(C.hex(1)), 'LineWidth', 1.1);
    idx = r.j:r.j+r.m-1; plot(ax, idx, T(idx), 'Color', rgb(C.hex(2)), 'LineWidth', 1.1);
    title(ax, sprintf('%s  (m = %d)', dsname(ds(k)), r.m), 'FontWeight','normal','FontSize',9);
    xlim(ax,[1 r.n]); ax.YTick = []; ax.XAxis.Exponent = 0;
    if k > numel(ds)-2, xlabel(ax,'Chỉ số mẫu'); else, ax.XTickLabel = []; end
end
lg = legend(nexttile(tl,1), {'Chuỗi','Đoạn A','Đoạn B'}, 'Orientation','horizontal');
lg.Layout.Tile = 'north'; lg.Box = 'off';
writefig(f,out,"fig_datasets");
end

function fig_motifs(R, out, C)
ds = ["CinC","EOG50","Wind","Resp","Stator","ECG"];
f = newfig(16,13);
tl = tiledlayout(f,3,2,'TileSpacing','compact','Padding','compact');
for k = 1:numel(ds)
    r = pick(R, ds(k), "momp_v9");
    T = load_series(ds(k), 1, r.n);
    a = zn(T(r.i:r.i+r.m-1)); b = zn(T(r.j:r.j+r.m-1));
    ax = nexttile(tl); hold(ax,'on'); style(ax,C);
    plot(ax, a, '-', 'Color', rgb(C.hex(1)), 'LineWidth', 1.2);
    plot(ax, b, '--', 'Color', rgb(C.hex(2)), 'LineWidth', 1.2);
    short = replace(dsname(ds(k)), " (MIT-BIH 100)", "");
    title(ax, sprintf('%s: A = %d, B = %d, d = %s', short, r.i, r.j, strrep(sprintf('%.3f',r.distance),'.',',')), ...
        'FontWeight','normal','FontSize',9);
    xlim(ax,[1 r.m]);
    if k > 4, xlabel(ax,'Vị trí trong motif'); end
    if mod(k,2)==1, ylabel(ax,'z-score'); end
end
lg = legend(nexttile(tl,1), {'Đoạn A','Đoạn B'}, 'Orientation','horizontal');
lg.Layout.Tile = 'north'; lg.Box = 'off';
writefig(f,out,"fig_motifs");
end

function z = zn(x), x = x(:); z = (x-mean(x))/std(x,1); end

function fig_stages(R, out, C)
ds = ["CinC","Stator","Wind","ECG"];
f = newfig(16,7.5);
tl = tiledlayout(f,1,2,'TileSpacing','compact','Padding','compact');
ax1 = nexttile(tl); hold(ax1,'on'); style(ax1,C);
ax2 = nexttile(tl); hold(ax2,'on'); style(ax2,C);
for k = 1:numel(ds)
    r = pick(R, ds(k), "momp_v9"); h = r.history;
    x = log2(h(:,1));
    remaining = 100*h(:,2)/r.n;
    c = rgb(C.hex(k)); mk = C.marker(k);
    plot(ax1, x, remaining, ['-' char(mk)], 'Color', c, 'MarkerFaceColor', c, 'MarkerSize', 5, 'LineWidth', 1.4);
    b = h(:,3); b(~isfinite(b)) = NaN;
    plot(ax2, x, b/r.distance, ['-' char(mk)], 'Color', c, 'MarkerFaceColor', c, 'MarkerSize', 5, 'LineWidth', 1.4);
end
for ax = [ax1 ax2]
    set(ax,'XDir','reverse'); xt = 0:6; ax.XTick = xt;
    ax.XTickLabel = compose('%d', 2.^xt); xlabel(ax,'Tỷ lệ giảm mẫu dsr (vòng lặp đi từ trái sang phải)');
end
ylabel(ax1,'Dữ liệu được xử lý (% n)'); ylim(ax1,[0 105]);
ylabel(ax2,'bsf / khoảng cách motif cuối cùng'); set(ax2,'YScale','log');
title(ax1,'(a) Phần dữ liệu được xử lý ở mỗi vòng','FontWeight','normal','FontSize',9);
title(ax2,'(b) Hội tụ của best-so-far','FontWeight','normal','FontSize',9);
lg = legend(ax1, arrayfun(@dsname, ds), 'Orientation','horizontal');
lg.Layout.Tile = 'north'; lg.Box = 'off';
writefig(f,out,"fig_momp_stages");
end

% ------------------------------------------------------------------ chapter 5
function fig_runtime(R, out, C)
ds = unique([R.dataset],'stable');
f = newfig(16,10);
ax = axes(f); hold(ax,'on'); style(ax,C);
offsets = linspace(-0.3,0.3,numel(C.ids));
for a = 1:numel(C.ids)
    t = nan(1,numel(ds));
    for k = 1:numel(ds), r = pick(R, ds(k), C.ids(a)); if ~isempty(r), t(k) = r.runtime; end, end
    c = rgb(C.hex(a));
    plot(ax, t, (1:numel(ds))+offsets(a), char(C.marker(a)), 'MarkerFaceColor', c, ...
        'MarkerEdgeColor', 'w', 'MarkerSize', 7, 'LineWidth', 0.5, 'DisplayName', C.names(a));
end
set(ax,'XScale','log','YDir','reverse','YTick',1:numel(ds),'YTickLabel',arrayfun(@dsname,ds));
ylim(ax,[0.4 numel(ds)+0.6]); xlabel(ax,'Thời gian chạy (giây, thang log)');
lg = legend(ax,'Location','southoutside','Orientation','horizontal','NumColumns',3); lg.Box = 'off';
writefig(f,out,"fig_runtime_datasets");
end

function fig_speedup(S, out, C)
P = []; G = strings(0);
labels = struct('E1','Thí nghiệm E1 (10 bộ dữ liệu)','E2','E2 (thay đổi n)','E3','E3 (thay đổi m)', ...
    'E4','E4 (thêm nhiễu)','E5','E5 (trường hợp xấu)');
for e = ["E1","E2","E3","E4","E5"]
    if ~isfield(S,e), continue; end
    R = S.(e);
    for r = R([R.id]=="momp_v9")
        q = R([R.id]=="mpx" & [R.dataset]==r.dataset & [R.n]==r.n & [R.m]==r.m & ...
            (isnan([R.noise]) | [R.noise]==r.noise));
        if isempty(q), continue; end
        P(end+1,:) = [r.pruneRate, q(1).runtime/r.runtime]; %#ok<AGROW>
        G(end+1) = e; %#ok<AGROW>
    end
end
if isempty(P), return; end
f = newfig(16,9);
ax = axes(f); hold(ax,'on'); style(ax,C);
p = linspace(0,0.95,200);
plot(ax, p, 0.5./(1-p).^2, '-', 'Color', C.muted, 'LineWidth', 1.4, 'DisplayName', 'Mô hình bài báo: 0,5 / (1 − p)^2');
yline(ax, 1, ':', 'Color', C.ink, 'LineWidth', 1, 'DisplayName', 'Hòa vốn (tăng tốc = 1)');
groups = unique(G,'stable');
for g = 1:numel(groups)
    sel = G == groups(g); c = rgb(C.hex(g));
    plot(ax, P(sel,1), P(sel,2), char(C.marker(g)), 'MarkerFaceColor', c, 'MarkerEdgeColor', 'w', ...
        'MarkerSize', 7, 'DisplayName', labels.(groups(g)));
end
set(ax,'YScale','log'); xlim(ax,[0 1]); ylim(ax,[0.3 40]);
xlabel(ax,'Tỷ lệ cắt tỉa p (trước bước MP chính xác)');
ylabel(ax,'Tăng tốc MOMP so với MPX (lần)');
lg = legend(ax,'Location','northwest'); lg.Box = 'off';
writefig(f,out,"fig_speedup_prune");
end

function fig_scaling(R, out, C)
ds = unique([R.dataset],'stable');
f = newfig(16,8.5);
tl = tiledlayout(f,1,numel(ds),'TileSpacing','compact','Padding','compact');
for k = 1:numel(ds)
    ax = nexttile(tl); hold(ax,'on'); style(ax,C);
    for a = 1:numel(C.ids)
        rr = R([R.dataset]==ds(k) & [R.id]==C.ids(a));
        if isempty(rr), continue; end
        [n,o] = sort([rr.n]); t = [rr.runtime]; t = t(o); c = rgb(C.hex(a));
        plot(ax, n, t, ['-' char(C.marker(a))], 'Color', c, 'MarkerFaceColor', c, ...
            'MarkerSize', 5, 'LineWidth', 1.4, 'DisplayName', C.names(a));
    end
    set(ax,'XScale','log','YScale','log'); ax.XTick = 2.^(13:18);
    ax.XTickLabel = compose('2^{%d}', 13:18);
    xlabel(ax,'Độ dài chuỗi n'); if k==1, ylabel(ax,'Thời gian chạy (giây)'); end
    title(ax, sprintf('(%c) %s, m = 1024', 'a'+k-1, dsname(ds(k))), 'FontWeight','normal','FontSize',9);
end
lg = legend(nexttile(tl,1),'Orientation','horizontal','NumColumns',3); lg.Layout.Tile = 'south'; lg.Box = 'off';
writefig(f,out,"fig_scaling_n");
end

function fig_m(R, out, C)
f = newfig(16,7.5);
tl = tiledlayout(f,1,2,'TileSpacing','compact','Padding','compact');
ax = nexttile(tl); hold(ax,'on'); style(ax,C);
for id = ["momp_v9","mpx","stomp"]
    a = slot(C,id); rr = R([R.id]==id); [m,o] = sort([rr.m]); t = [rr.runtime]; c = rgb(C.hex(a));
    plot(ax, m, t(o), ['-' char(C.marker(a))], 'Color', c, 'MarkerFaceColor', c, 'MarkerSize', 5, ...
        'LineWidth', 1.4, 'DisplayName', C.names(a));
end
set(ax,'XScale','log'); ax.XTick = [128 256 512 1024 2048 4096];
xlabel(ax,'Độ dài motif m'); ylabel(ax,'Thời gian chạy (giây)'); ylim(ax,[0 inf]);
title(ax,'(a) Thời gian chạy','FontWeight','normal','FontSize',9);
lg = legend(ax,'Location','northeast'); lg.Box = 'off';
ax = nexttile(tl); hold(ax,'on'); style(ax,C);
rr = R([R.id]=="momp_v9"); [m,o] = sort([rr.m]); p = 100*[rr.pruneRate];
bar(ax, categorical(string(m),string(m)), p(o), 0.6, 'FaceColor', rgb(C.hex(1)), 'EdgeColor', 'none');
xlabel(ax,'Độ dài motif m'); ylabel(ax,'Tỷ lệ cắt tỉa của MOMP (%)'); ylim(ax,[0 100]);
title(ax,'(b) Tỷ lệ cắt tỉa','FontWeight','normal','FontSize',9);
writefig(f,out,"fig_effect_m");
end

function fig_noise(R, out, C)
f = newfig(16,7.5);
tl = tiledlayout(f,1,2,'TileSpacing','compact','Padding','compact');
levels = unique([R.noise]); lab = strrep(compose('%g',levels),'.',','); cats = categorical(lab, lab);
ax = nexttile(tl); hold(ax,'on'); style(ax,C);
for id = ["momp_v9","mpx"]
    a = slot(C,id); t = arrayfun(@(L) R([R.id]==id & [R.noise]==L).runtime, levels); c = rgb(C.hex(a));
    plot(ax, cats, t, ['-' char(C.marker(a))], 'Color', c, 'MarkerFaceColor', c, 'MarkerSize', 5, ...
        'LineWidth', 1.4, 'DisplayName', C.names(a));
end
xlabel(ax,'Mức nhiễu (× độ lệch chuẩn của chuỗi)'); ylabel(ax,'Thời gian chạy (giây)'); ylim(ax,[0 inf]);
title(ax,'(a) Thời gian chạy','FontWeight','normal','FontSize',9);
lg = legend(ax,'Location','southeast'); lg.Box = 'off';
ax = nexttile(tl); hold(ax,'on'); style(ax,C);
p = arrayfun(@(L) 100*R([R.id]=="momp_v9" & [R.noise]==L).pruneRate, levels);
bar(ax, cats, p, 0.6, 'FaceColor', rgb(C.hex(1)), 'EdgeColor', 'none');
xlabel(ax,'Mức nhiễu (× độ lệch chuẩn của chuỗi)'); ylabel(ax,'Tỷ lệ cắt tỉa của MOMP (%)'); ylim(ax,[0 100]);
title(ax,'(b) Tỷ lệ cắt tỉa','FontWeight','normal','FontSize',9);
writefig(f,out,"fig_effect_noise");
end

function fig_bad(R, out, C)
ds = unique([R.dataset],'stable'); ids = ["momp_v9","mpx","stomp"];
T = zeros(numel(ds),numel(ids));
for k = 1:numel(ds), for a = 1:numel(ids), T(k,a) = pick(R,ds(k),ids(a)).runtime; end, end
f = newfig(16,7);
ax = axes(f); hold(ax,'on'); style(ax,C);
b = bar(ax, categorical(arrayfun(@dsname,ds)), T, 0.75, 'EdgeColor','w','LineWidth',1);
for a = 1:numel(ids), b(a).FaceColor = rgb(C.hex(slot(C,ids(a)))); b(a).DisplayName = C.names(slot(C,ids(a))); end
ylabel(ax,'Thời gian chạy (giây)');
lg = legend(ax,'Location','northeastoutside'); lg.Box = 'off';
writefig(f,out,"fig_bad_cases");
end

function fig_convergence(R, out, C)
% Dòng thời gian: thời điểm best-so-far chạm đúng motif cuối cùng và thời điểm chạy xong.
final = min([R.distance]);
order = ["momp_v9","scrimpp","stamp","stomp","mpx"];
f = newfig(16,7.5);
ax = axes(f); hold(ax,'on'); style(ax,C);
for k = 1:numel(order)
    r = R([R.id]==order(k)); a = slot(C, r.id); c = rgb(C.hex(a));
    tr = r.trace; hit = r.runtime; first = r.runtime;
    if ~isempty(tr)
        first = tr(1,1);
        q = find(tr(:,2) <= final + 1e-9*max(1,final), 1);
        if ~isempty(q), hit = min(hit, tr(q,1)); end
    end
    plot(ax, [max(first,1e-2) r.runtime], [k k], '-', 'Color', [c 0.45], 'LineWidth', 5);
    plot(ax, hit, k, 'o', 'MarkerSize', 9, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', c, 'LineWidth', 2);
    plot(ax, r.runtime, k, 's', 'MarkerSize', 8, 'MarkerFaceColor', c, 'MarkerEdgeColor', c);
    text(ax, r.runtime*1.15, k, sprintf('%s s', strrep(sprintf('%.2f', r.runtime), '.', ',')), ...
        'Color', C.ink, 'FontSize', 9, 'VerticalAlignment', 'middle');
end
set(ax,'XScale','log','YDir','reverse','YTick',1:numel(order), ...
    'YTickLabel',arrayfun(@(id) C.names(slot(C,id)), order));
ylim(ax,[0.4 numel(order)+0.6]); xlim(ax,[1e-2 2e3]);
xlabel(ax,'Thời gian (giây, thang log)');
h1 = plot(ax, nan, nan, 'o', 'MarkerSize', 8, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', C.ink, 'LineWidth', 1.5);
h2 = plot(ax, nan, nan, 's', 'MarkerSize', 7, 'MarkerFaceColor', C.ink, 'MarkerEdgeColor', C.ink);
h3 = plot(ax, nan, nan, '-', 'Color', [C.muted 0.6], 'LineWidth', 5);
lg = legend(ax, [h3 h1 h2], {'Đang chạy (có best-so-far)', 'Tìm thấy đúng motif', 'Chạy xong'}, ...
    'Location','southoutside','Orientation','horizontal'); lg.Box = 'off';
writefig(f,out,"fig_convergence");
end

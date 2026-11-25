function make_figures_v2(resDir, figDir, which)
%MAKE_FIGURES_V2 Các hình bổ sung của đợt nâng cấp Chương 4-5.
%   Mọi giá trị đọc từ results/*.csv và results/logs (không gõ số tay); các sơ
%   đồ khối chỉ chứa tên hàm, tên file và công thức. PNG 300 dpi + bản .fig.
%   which: danh sách tên hình cần vẽ (mặc định: tất cả).
if nargin < 1 || isempty(resDir), resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
if nargin < 2 || isempty(figDir), figDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'figures'); end
if nargin < 3, which = "all"; end
momp_paths();
if ~isfolder(figDir), mkdir(figDir); end
set(groot, 'defaultAxesFontName','Times New Roman', 'defaultTextFontName','Times New Roman', ...
    'defaultLegendFontName','Times New Roman', 'defaultAxesFontSize',10, 'defaultTextFontSize',10);
jobs = {
    "ch4_architecture",     @() figArchitecture(figDir)
    "ch4_eog50_pair",       @() figEog50Pair(resDir, figDir)
    "ch4_distance_profile", @() figDistanceProfile(resDir, figDir)
    "ch4_paa_levels",       @() figPaaLevels(resDir, figDir)
    "ch4_mass_pipeline",    @() figMassPipeline(figDir)
    "ch4_mass_error_time",  @() figMassErrorTime(resDir, figDir)
    "ch4_mp_orders",        @() figMpOrders(figDir)
    "ch4_momp_versions",    @() figMompVersions(resDir, figDir)
    "ch4_ktip_compare",     @() figKtipCompare(resDir, figDir)
    "ch4_lbmp_eog50",       @() figLbmpEog50(resDir, figDir)
    "ch4_streaming_arch",   @() figStreamingArch(figDir)
    "ch5_workflow",         @() figWorkflow(figDir)
    "ch5_star_thumbs",      @() figStarThumbs(resDir, figDir)
    "ch5_eog50_scaling",    @() figEog50Scaling(resDir, figDir)
    "ch5_streaming",        @() figStreaming(resDir, figDir)
    };
for k = 1:size(jobs,1)
    if ~any(which == "all") && ~any(which == jobs{k,1}), continue; end
    try
        jobs{k,2}();
        fprintf('  Đã vẽ %s\n', jobs{k,1});
    catch ME
        fprintf(2, '  LỖI khi vẽ %s: %s\n', jobs{k,1}, ME.message);
    end
end
close all;
end

%% ======================= kiểu dáng chung =======================
function s = algoStyle(a)
switch string(a)
    case "momp_v9",     s = struct('color',[0.80 0.10 0.15],'line','-', 'marker','o','name','MOMP');
    case "stamp",       s = struct('color',[0.12 0.35 0.75],'line','-.','marker','s','name','STAMP');
    case "stomp",       s = struct('color',[0.10 0.55 0.25],'line','--','marker','^','name','STOMP');
    case "mpx_full",    s = struct('color',[0.45 0.45 0.45],'line',':', 'marker','d','name','MPX');
    case "fastfindNN",  s = struct('color',[0.12 0.35 0.75],'line','-.','marker','s','name','MASS V1 (fastfindNN)');
    case "MASS_V2",     s = struct('color',[0.80 0.10 0.15],'line','-', 'marker','o','name','MASS V2');
    case "MASS_V3",     s = struct('color',[0.85 0.55 0.10],'line','--','marker','^','name','MASS V3');
    case "MASS_V4",     s = struct('color',[0.45 0.25 0.65],'line',':', 'marker','d','name','MASS V4');
    case "bf",          s = struct('color',[0 0 0],'line','-','marker','x','name','Theo định nghĩa');
    case "incr",        s = struct('color',[0 0 0],'line','-','marker','o','name','Gia tăng (Top-1)');
    case "incr_mp",     s = struct('color',[0.85 0.55 0.10],'line','--','marker','v','name','Gia tăng (cả MP)');
    otherwise,          s = struct('color',[0 0 0],'line','-','marker','none','name',char(a));
end
end

function f = newFig(wcm, hcm)
f = figure('Visible','off','Units','centimeters','Position',[2 2 wcm hcm],'Color','w');
end

function styleAx(ax)
set(ax,'FontName','Times New Roman','FontSize',10,'Box','off','TickDir','out','LineWidth',0.6);
grid(ax,'on'); ax.GridAlpha = 0.15; ax.MinorGridAlpha = 0.08;
end

function saveFig(f, figDir, name)
exportgraphics(f, fullfile(figDir, name + ".png"), 'Resolution', 300);
savefig(f, fullfile(figDir, name + ".fig"));
close(f);
end

function T = readT(resDir, name)
T = readtable(fullfile(resDir, name), 'TextType','string');
end

function s = vn(s)
s = regexprep(char(s), '(\d)\.(\d)', '$1,$2');
end

function s = thousands(x)
s = regexprep(sprintf('%d', round(x)), '(\d)(?=(\d{3})+$)', '$1.');
end

function commaTicks(ax)
% Cố định vị trí vạch trước khi thay nhãn: nếu không, khi xuất ảnh ở kích thước khác MATLAB
% chọn lại vạch chia nhưng giữ nhãn cũ, làm nhãn lệch khỏi giá trị thật.
if strcmp(ax.XScale,'linear'), ax.XTick = ax.XTick; ax.XTickLabel = cellfun(@vn, ax.XTickLabel, 'UniformOutput', false); end
if strcmp(ax.YScale,'linear'), ax.YTick = ax.YTick; ax.YTickLabel = cellfun(@vn, ax.YTickLabel, 'UniformOutput', false); end
end

function panelLabel(ax, txt)
% Nhãn (a), (b) dùng tiêu đề căn trái của trục: MATLAB chừa chỗ cho tiêu đề nên nhãn không bị cắt ở
% mép hình và không chồng lên nhãn số của trục tung.
title(ax, txt, 'FontWeight','bold', 'FontSize',10, 'Interpreter','none');
ax.TitleHorizontalAlignment = 'left';
end

function drawBox(ax,x,y,w,h,txt,c,fs)
if nargin < 8, fs = 9; end
rectangle(ax,'Position',[x-w/2 y-h/2 w h],'Curvature',0.12,'FaceColor',c,'EdgeColor',[0.3 0.3 0.3],'LineWidth',0.8);
text(ax,x,y,txt,'HorizontalAlignment','center','VerticalAlignment','middle','FontSize',fs, ...
    'FontName','Times New Roman','Interpreter','tex');
end

function drawDiamond(ax,x,y,w,h,txt)
patch(ax,[x-w/2 x x+w/2 x],[y y+h/2 y y-h/2],[1 0.98 0.85],'EdgeColor',[0.3 0.3 0.3],'LineWidth',0.8);
text(ax,x,y,txt,'HorizontalAlignment','center','FontSize',9,'FontName','Times New Roman','Interpreter','tex');
end

function arrow(ax,x1,y1,x2,y2)
% Mũi tên thẳng từ (x1,y1) tới (x2,y2), đầu mũi tên tam giác nhỏ.
v = [x2-x1, y2-y1]; L = norm(v); u = v/L; nrm = [-u(2) u(1)]; h = 1.6; w = 0.9;
tip = [x2 y2]; base = tip - h*u;
plot(ax,[x1 base(1)],[y1 base(2)],'k-','LineWidth',0.8);
patch(ax,[tip(1) base(1)+w*nrm(1) base(1)-w*nrm(1)],[tip(2) base(2)+w*nrm(2) base(2)-w*nrm(2)],'k','EdgeColor','none');
end

function [x, lo, hi] = minmaxDecimate(y, bins)
% Giảm điểm để vẽ: min/max theo khối, giữ đỉnh hẹp (chỉ dùng khi vẽ).
y = y(:); n = numel(y); bins = min(bins, n);
edges = round(linspace(0, n, bins+1));
x = zeros(bins,1); lo = x; hi = x;
for k = 1:bins
    seg = y(edges(k)+1:edges(k+1)); x(k) = (edges(k)+edges(k+1)+1)/2;
    lo(k) = min(seg); hi(k) = max(seg);
end
end

%% ======================= Chương 4: sơ đồ =======================
function figArchitecture(figDir)
% Kiến trúc chương trình và đường đi của số liệu từ phép đo tới báo cáo.
f = newFig(16, 12.5); ax = axes(f,'Position',[0 0 1 1]); axis(ax,[0 100 0 80]); axis(ax,'off'); hold(ax,'on');
c1 = [0.93 0.95 0.99]; c2 = [0.99 0.94 0.90]; c3 = [0.92 0.97 0.92]; c4 = [0.96 0.96 0.96];
drawBox(ax,50,73,92,8,{'Mã gốc của tác giả (src/, giữ nguyên, SHA-256 trong SOURCES.json)', ...
    'MOMP v2–v6, v9, v9\_score · STAMP (Yeh) · mSTAMP · MASS V2–V4 · MPX (Kamgar)'},c4);
drawBox(ax,50,60,92,8,{'Lớp tích hợp (ui/integrations/): momp\_v9\_ui, ktip\_v1, paa, mpx\_v2,', ...
    'Time\_series\_Self\_Join\_Fast, stomp\_mstamp\_ui, MASS\_V2/V3/V4 – mỗi thay đổi có bản diff'},c1);
drawBox(ax,50,47,92,8,{'Hàm dùng chung (ui/+motifdemo/): runAlgorithm (kiểm tra, biến đổi chung, đo giờ,', ...
    'tính lại d_z), validateInput, normalize, checkpoint, IncrementalMotif (streaming gia tăng)'},c1);
drawBox(ax,24,32,44,9,{'MOMP Lab (ui/MotifDemoApp.m)','Chạy đơn · Batch · Streaming'},c3);
drawBox(ax,76,32,44,9,{'Thực nghiệm (bao-cao/output/experiments/)','run\_all.m, bf\_reference, exp0–exp10'},c2);
drawBox(ax,76,18,44,8,{'results/*.csv (mỗi dòng một lần đo),','logs/*.mat, env.txt'},c2);
drawBox(ax,76,5,44,8,{'summarize\_results → summary\_*.csv;','make\_figures → figures/*.png'},c2);
drawBox(ax,24,10,40,12,{'Báo cáo (build\_report.py):','mọi số trong bảng/hình đọc từ','results/*.csv; chú thích ghi tên','script và file nguồn'},c4);
arrow(ax,50,69,50,64.2); arrow(ax,50,56,50,51.2);
arrow(ax,35,43,26,36.6); arrow(ax,65,43,74,36.6);
arrow(ax,76,27.5,76,22.2); arrow(ax,76,14,76,9.2); arrow(ax,54,5,44.2,8);
text(ax,50,40,{'cùng một hàm runAlgorithm','cho giao diện và thực nghiệm'},'FontSize',8.5,'FontAngle','italic', ...
    'HorizontalAlignment','center','Interpreter','none');
saveFig(f, figDir, "ch4_architecture");
end

function figMassPipeline(figDir)
% Luồng tính distance profile bằng MASS và điểm khác nhau giữa các bản.
f = newFig(16, 8.5); ax = axes(f,'Position',[0 0 1 1]); axis(ax,[0 100 0 50]); axis(ax,'off'); hold(ax,'on');
c1 = [0.93 0.95 0.99]; c2 = [0.99 0.94 0.90]; c3 = [0.92 0.97 0.92];
drawBox(ax,12,40,20,8,{'Truy vấn Q (m điểm)','đảo ngược, đệm 0'},c1);
drawBox(ax,12,26,20,8,{'Chuỗi T (n điểm)','μ_i, σ_i mọi i'},c1);
drawBox(ax,38,40,20,8,{'FFT(Q đảo)'},c2);
drawBox(ax,38,26,20,8,{'FFT(T) (một lần','cho mọi truy vấn)'},c2);
drawBox(ax,62,33,18,8,{'nhân từng','phần tử, IFFT'},c2);
drawBox(ax,86,33,24,10,{'QT_i, i = 1..n−m+1','d_i = \surd(2m(1 − r_i))'},c3);
arrow(ax,22,40,27.8,40); arrow(ax,22,26,27.8,26); arrow(ax,48,40,52.8,35); arrow(ax,48,26,52.8,31);
arrow(ax,71,33,73.8,33);
text(ax,3,11,{'fastfindNN (trong STAMP): đệm tới 2n, FFT(T) tính trước (fastfindNNPre), σ từ hai tổng tích lũy.', ...
    'MASS_V2: tích chập "valid" độ dài n, σ bằng movstd.', ...
    'MASS_V3: chia T thành khối độ dài k, FFT từng khối.', ...
    'MASS_V4: tích chập bằng DCT (biến đổi cosin), không sinh phần ảo do làm tròn.'}, ...
    'FontSize',10,'VerticalAlignment','middle','Interpreter','none');
saveFig(f, figDir, "ch4_mass_pipeline");
end

function figMpOrders(figDir)
% Thứ tự tính các phần tử của ma trận khoảng cách: STAMP, STOMP, MPX.
L = 14; ex = 2; f = newFig(16, 6.2);
rng(3); order = randperm(L);
titles = {'(a) STAMP: hàng, ngẫu nhiên','(b) STOMP: hàng, tuần tự','(c) MPX: theo đường chéo'};
for p = 1:3
    ax = subplot(1,3,p); hold(ax,'on'); axis(ax,'equal'); axis(ax,[0.5 L+0.5 0.5 L+0.5]); set(ax,'YDir','reverse');
    for i = 1:L
        for j = 1:L
            if abs(i-j) <= ex
                c = [0.85 0.85 0.85];
            else
                switch p
                    case 1, v = find(order == i)/L;
                    case 2, v = i/L;
                    case 3, v = (abs(j-i)-ex)/(L-ex);
                end
                c = interp1([0 1],[1 0.92 0.80; 0.80 0.10 0.15],min(1,max(0,v)));
            end
            rectangle(ax,'Position',[j-0.5 i-0.5 1 1],'FaceColor',c,'EdgeColor',[1 1 1],'LineWidth',0.4);
        end
    end
    if p == 1
        for i = 1:L, text(ax,L+0.9,i,sprintf('%d',find(order==i)),'FontSize',6.5,'Interpreter','none'); end
    end
    set(ax,'XTick',[],'YTick',[]); ax.XAxis.Visible = 'off'; ax.YAxis.Visible = 'off';
    title(ax,titles{p},'FontWeight','normal','FontSize',9,'Interpreter','none');
end
annotation(f,'textbox',[0.02 0.0 0.96 0.09],'String', ...
    'Ô xám: vùng loại trừ |i − j| ≤ ⌊m/2⌋. Màu đậm dần theo thứ tự được tính; số bên phải (a) là lượt của từng hàng.', ...
    'EdgeColor','none','FontSize',10,'HorizontalAlignment','center','FontName','Times New Roman','Interpreter','none');
saveFig(f, figDir, "ch4_mp_orders");
end

function figStreamingArch(figDir)
% Hai chế độ streaming của MOMP Lab: worker và cập nhật gia tăng.
f = newFig(16, 11); ax = axes(f,'Position',[0 0 1 1]); axis(ax,[0 100 0 70]); axis(ax,'off'); hold(ax,'on');
c1 = [0.93 0.95 0.99]; c2 = [0.99 0.94 0.90]; c3 = [0.92 0.97 0.92]; c4 = [0.96 0.96 0.96];
text(ax,25,67,'(a) Worker: tính lại cả tiền tố','FontWeight','bold','HorizontalAlignment','center','Interpreter','none');
text(ax,75,67,'(b) Gia tăng: cập nhật trong giao diện','FontWeight','bold','HorizontalAlignment','center','Interpreter','none');
drawBox(ax,25,58,44,7,{'Giao diện: đồng hồ phát 1 mẫu/nhịp'},c1);
drawBox(ax,25,46,44,9,{'Khởi động MATLAB con (matlab -batch)','một lần cho mỗi lượt Chạy'},c4);
drawBox(ax,25,33,44,9,{'Mỗi lượt: runAlgorithm trên toàn bộ','prefix 1..N (MOMP/STAMP/STOMP)'},c2);
drawBox(ax,25,21,44,8,{'Ghi 2 file MAT + 1 dòng progress.jsonl'},c2);
drawBox(ax,25,9,44,8,{'Giao diện đọc lại progress.jsonl (4 Hz)','và vẽ kết quả của prefix cũ hơn'},c1);
arrow(ax,25,54.5,25,50.7); arrow(ax,25,41.5,25,37.7); arrow(ax,25,28.5,25,25.2); arrow(ax,25,17,25,13.2);
plot(ax,[47 49 49 47.2],[33 33 58 58],'k:','LineWidth',0.8); text(ax,49.6,45,'lặp','FontSize',8,'Interpreter','none');
drawBox(ax,75,58,44,7,{'Giao diện: đồng hồ phát 1 mẫu/nhịp'},c1);
drawBox(ax,75,45,44,11,{'IncrementalMotif.append(x): một đoạn mới k,','hàng hiệp phương sai cập nhật theo đường chéo,','d(j,k) với mọi j ≤ k − ⌊m/2⌋ − 1'},c3);
drawBox(ax,75,30,44,9,{'bsf_N = min(bsf_{N−1}, min_j d(j,k))','(exact trên N mẫu đã nhận)'},c3);
drawBox(ax,75,17,44,8,{'Tính lại chính xác mỗi 1024 đoạn','(chống trôi số, ghi độ trôi lớn nhất)'},c4);
drawBox(ax,75,6,44,7,{'Vẽ ngay kết quả của prefix vừa nhận'},c1);
arrow(ax,75,54.5,75,50.7); arrow(ax,75,39.5,75,34.7); arrow(ax,75,25.5,75,21.2); arrow(ax,75,13,75,9.7);
saveFig(f, figDir, "ch4_streaming_arch");
end

function figWorkflow(figDir)
% Quy trình đo của Chương 5 và đường đi của đáp án Brute Force.
f = newFig(16, 9.5); ax = axes(f,'Position',[0 0 1 1]); axis(ax,[0 100 0 60]); axis(ax,'off'); hold(ax,'on');
c1 = [0.93 0.95 0.99]; c2 = [0.99 0.94 0.90]; c3 = [0.92 0.97 0.92];
drawBox(ax,12.5,50,23,8,{'run\_v3.py: mỗi TN một','phiên MATLAB, 4 luồng'},c1);
drawBox(ax,38,50,22,8,{'Khởi động JIT + GPU','1 lần/thuật toán'},c1);
drawBox(ax,63,50,22,8,{'Lần đo 1','(tic/toc quanh lời gọi)'},c2);
drawDiamond(ax,88,50,20,10,'< 10 s ?');
drawBox(ax,88,34,20,9,{'đúng: 5 lần','sai: 3 lần'},c2);
drawBox(ax,61,34,24,9,{'Mỗi lần: 1 dòng CSV, log,','timeout, RAM/VRAM'},c2);
drawBox(ax,25,34,38,9,{'summarize\_results, summarize\_v4:','trung vị, S, GM, ngoại suy (*)'},c3);
drawBox(ax,22,14,34,10,{'Brute Force mỗi cấu hình (bf\_ref\_v4)','→ MATCH/TIE/MISMATCH (TN1)'},c3);
drawBox(ax,72,14,46,10,{'build\_report: bảng/hình đọc summary\_*.csv,','chú thích ghi file và script nguồn'},c1);
arrow(ax,24,50,26.8,50); arrow(ax,49,50,51.8,50); arrow(ax,74,50,77.8,50); arrow(ax,88,45,88,38.7);
arrow(ax,78,34,73.2,34); arrow(ax,49,34,44.2,34); arrow(ax,22,19,22,29.3); arrow(ax,36,29.5,60,19.2);
saveFig(f, figDir, "ch5_workflow");
end

%% ======================= Chương 4: ví dụ xuyên suốt EOG50 =======================
function S = canon(resDir)
S = load(fullfile(resDir,'logs','ex_canonical.mat'));
end

function figEog50Pair(resDir, figDir)
S = canon(resDir); T = S.T; m = S.m; fs = S.fs; n = numel(T);
f = newFig(16, 11.5);
ax = subplot(2,2,[1 2]); hold(ax,'on'); styleAx(ax);
[x, lo, hi] = minmaxDecimate(T, 2000); tmin = (x-1)/fs/60;
fill(ax,[tmin; flipud(tmin)],[lo; flipud(hi)],[0.55 0.55 0.55],'EdgeColor','none');
yl = [min(T) max(T)]; yl = yl + [-1 1]*0.05*diff(yl);
for p = 1:2
    i0 = [S.iA S.iB]; c = {[0.80 0.10 0.15],[0.12 0.35 0.75]};
    t0 = (i0(p)-1)/fs/60; t1 = (i0(p)+m-2)/fs/60;
    patch(ax,[t0 t1 t1 t0],[yl(1) yl(1) yl(2) yl(2)],c{p},'FaceAlpha',0.25,'EdgeColor',c{p});
    text(ax,t1,yl(2),sprintf(' %c', 'A'+p-1),'Color',c{p},'FontWeight','bold','VerticalAlignment','top','Interpreter','none');
end
ylim(ax,yl); xlim(ax,[0 (n-1)/fs/60]); xlabel(ax,'Thời gian từ đầu file (phút)'); ylabel(ax,'Biên độ gốc');
panelLabel(ax,'(a)'); commaTicks(ax);
ax = subplot(2,2,3); hold(ax,'on'); styleAx(ax); k = (0:m-1)'/fs;
plot(ax,k,S.A,'-','Color',[0.80 0.10 0.15],'LineWidth',0.9); plot(ax,k,S.B,'--','Color',[0.12 0.35 0.75],'LineWidth',0.9);
xlabel(ax,'Thời gian trong đoạn (s)'); ylabel(ax,'Biên độ gốc'); legend(ax,{'A','B'},'Location','best','Box','off');
panelLabel(ax,'(b)'); commaTicks(ax);
ax = subplot(2,2,4); hold(ax,'on'); styleAx(ax);
plot(ax,k,S.zA,'-','Color',[0.80 0.10 0.15],'LineWidth',0.9); plot(ax,k,S.zB,'--','Color',[0.12 0.35 0.75],'LineWidth',0.9);
xlabel(ax,'Thời gian trong đoạn (s)'); ylabel(ax,'Sau chuẩn hóa Z'); legend(ax,{'A','B'},'Location','best','Box','off');
panelLabel(ax,'(c)'); commaTicks(ax);
saveFig(f, figDir, "ch4_eog50_pair");
end

function figDistanceProfile(resDir, figDir)
S = canon(resDir); m = S.m; fs = S.fs; ex = floor(m/2); L = numel(S.dp);
f = newFig(16, 6.5); ax = axes(f); hold(ax,'on'); styleAx(ax);
t = ((1:L)'-1)/fs/60;
plot(ax,t,S.dp,'-','Color',[0.35 0.35 0.35],'LineWidth',0.5);
yl = [0 max(S.dp(isfinite(S.dp)))*1.05];
z0 = (max(1,S.iA-ex)-1)/fs/60; z1 = (min(L,S.iA+ex)-1)/fs/60;
patch(ax,[z0 z1 z1 z0],[yl(1) yl(1) yl(2) yl(2)],[0.85 0.85 0.85],'FaceAlpha',0.8,'EdgeColor','none');
plot(ax,(S.iA-1)/fs/60,0,'^','Color',[0.80 0.10 0.15],'MarkerFaceColor',[0.80 0.10 0.15],'MarkerSize',6);
plot(ax,(S.nnIdx-1)/fs/60,S.dp(S.nnIdx),'o','Color',[0.12 0.35 0.75],'MarkerFaceColor',[0.12 0.35 0.75],'MarkerSize',6);
% Láng giềng nằm gần mép phải: đặt nhãn sang trái điểm để không bị cắt.
text(ax,(S.nnIdx-1)/fs/60-0.012*t(end),S.dp(S.nnIdx),sprintf('láng giềng gần nhất B (vị trí %s)', thousands(S.nnIdx)), ...
    'HorizontalAlignment','right','VerticalAlignment','middle','FontSize',8.5,'Interpreter','none', ...
    'BackgroundColor','w','Margin',1);
text(ax,z1,yl(2)*0.95,'  vùng loại trừ quanh A','FontSize',8.5,'Interpreter','none');
uistack(findobj(ax,'Type','line'),'top'); uistack(findobj(ax,'Type','text'),'top');
ylim(ax,yl); xlim(ax,[0 t(end)]); xlabel(ax,'Vị trí bắt đầu đoạn so sánh (phút từ đầu file)');
ylabel(ax,'d(A, T_{j,m})'); commaTicks(ax);
saveFig(f, figDir, "ch4_distance_profile");
end

function figPaaLevels(resDir, figDir)
S = canon(resDir); m = S.m; zA = S.zA;
f = newFig(16, 5.5);
for k = 1:3
    ax = subplot(1,3,k); hold(ax,'on'); styleAx(ax);
    d = S.paaLevels(k); v = (S.paaA{k} - mean(S.A))/std(S.A,1);
    plot(ax,1:m,zA,'-','Color',[0.7 0.7 0.7],'LineWidth',0.6);
    stairs(ax,[(0:numel(v)-1)*d+1, m],[v; v(end)],'-','Color',[0.80 0.10 0.15],'LineWidth',1.1);
    title(ax,sprintf('dsr = %d (%d điểm)', d, m/d),'FontWeight','normal','FontSize',9,'Interpreter','none');
    xlim(ax,[1 m]); set(ax,'XTick',m/4:m/4:m); xlabel(ax,'Vị trí trong đoạn A'); if k == 1, ylabel(ax,'Giá trị (chuẩn hóa theo A)'); end
    commaTicks(ax);
end
saveFig(f, figDir, "ch4_paa_levels");
end

function figKtipCompare(resDir, figDir)
C = readT(resDir,'ex_canonical.csv'); v = @(key) C.value(C.key==key);
levels = [2 4 8 16 32 64];
e = arrayfun(@(d) v("ktip_med_eog_"+d), levels) / v("mp_med_eog");
w = arrayfun(@(d) v("ktip_med_mit_"+d), levels) / v("mp_med_mit");
f = newFig(14, 6.5); ax = axes(f); hold(ax,'on'); styleAx(ax);
b = bar(ax, categorical(string(levels), string(levels)), [e(:) w(:)], 'grouped');
b(1).FaceColor = [0.80 0.10 0.15]; b(2).FaceColor = [0.12 0.35 0.75];
hl = yline(ax,1,'k--');
xlabel(ax,'Mức dsr'); ylabel(ax,'Trung vị KTIP_{dsr} / trung vị MP');
ylim(ax,[0 1.45*max([e(:); w(:)])]);   % chừa chỗ cho chú giải phía trên các cột
legend(ax,[b(1) b(2) hl],{'EOG50','MIT-BIH 100','Trung vị KTIP = trung vị MP'},'Location','northwest','Box','off'); commaTicks(ax);
saveFig(f, figDir, "ch4_ktip_compare");
end

function figLbmpEog50(resDir, figDir)
S = canon(resDir); m = S.m; fs = S.fs; L = numel(S.MP);
bsf = min(S.MP(isfinite(S.MP)));
show = [1 3 6];                                         % dsr = 64, 16, 2 (thứ tự trong S.levels)
f = newFig(16, 9);
for p = 1:3
    ax = subplot(3,1,p); hold(ax,'on'); styleAx(ax);
    k = show(p); lb = max(0, S.lb(:,k));
    [x, ~, hiM] = minmaxDecimate(S.MP, 1500); [~, ~, hiL] = minmaxDecimate(lb, 1500);
    [~, loM] = minmaxDecimate(S.MP, 1500);
    t = (x-1)/fs/60;
    fill(ax,[t; flipud(t)],[loM; flipud(hiM)],[0.6 0.6 0.6],'EdgeColor','none','FaceAlpha',0.6);
    plot(ax,t,hiL,'-','Color',[0.12 0.35 0.75],'LineWidth',0.7);
    yline(ax,bsf,'-','Color',[0.80 0.10 0.15],'LineWidth',0.9);
    pr = mean(lb(1:L) > bsf);
    title(ax,sprintf('dsr = %d · lbMP > bsf tại %s vị trí', S.levels(k), vn(sprintf('%.1f%%',100*pr))), ...
        'FontWeight','normal','FontSize',9,'Interpreter','none');
    xlim(ax,[0 t(end)]); if p == 3, xlabel(ax,'Vị trí (phút từ đầu file)'); end
    ylim(ax,[0 1.6*max(S.MP(isfinite(S.MP)))]);   % chừa dải trên cho chú giải, không đè lên MP
    ylabel(ax,'Khoảng cách'); commaTicks(ax);
    if p == 1, legend(ax,{'MP (MPX)','lbMP (giá trị âm vẽ bằng 0)','bsf = min MP'},'Location','north','Box','off','Orientation','horizontal'); end
end
saveFig(f, figDir, "ch4_lbmp_eog50");
end

%% ======================= Chương 4: MASS, phiên bản MOMP =======================
function figMassErrorTime(resDir, figDir)
% Lưới chung của Chương 4–5 (exp0_mass_grid.csv): RW, EOG50; n = 2^15, 2^16; m = 128, 512, 1024.
E = readT(resDir,'exp0_mass_grid.csv');
rng(1);                                   % độ rung ngang của điểm cố định, hình vẽ lại giống hệt
vers = ["fastfindNN","MASS_V2","MASS_V3","MASS_V4"];
f = newFig(16, 8.5); tl = tiledlayout(f, 1, 2, 'TileSpacing','compact', 'Padding','compact');
ax = nexttile(tl, 1); hold(ax,'on'); styleAx(ax); set(ax,'YScale','log');
for v = 1:numel(vers)
    for p = ["affine","raw"]
        g = E(E.version==vers(v) & E.prep==p, :);
        s = algoStyle(vers(v)); jit = (p=="raw")*0.18 - 0.09;
        mk = s.marker; if p == "raw", face = 'w'; else, face = s.color; end
        plot(ax, v + jit + 0.04*randn(height(g),1), max(g.e_rel_max, 1e-17), mk, 'Color', s.color, ...
            'MarkerFaceColor', face, 'MarkerSize', 4, 'LineStyle','none');
    end
end
set(ax,'XTick',1:numel(vers),'XTickLabel',{'V1','V2','V3','V4'}); xlim(ax,[0.5 numel(vers)+0.5]);
ylabel(ax,'e_{rel} lớn nhất'); title(ax,'(a) Sai số tương đối','FontWeight','normal','FontSize',9);
xlabel(ax,'đặc: dữ liệu đã biến đổi affine;  rỗng: dữ liệu gốc','FontSize',9.5,'Interpreter','none');
ax = nexttile(tl, 2); hold(ax,'on'); styleAx(ax); set(ax,'XScale','log','YScale','log');
sel = E.dataset=="EOG50" & E.prep=="affine" & E.n==max(E.n); g0 = E(sel,:); ms = unique(g0.m);
h = gobjects(0); names = {};
for v = vers
    g = g0(g0.version==v,:); [~, o] = sort(g.m); s = algoStyle(v);
    h(end+1) = plot(ax,g.m(o),g.t_call_median_ms(o),'LineStyle',s.line,'Marker',s.marker,'Color',s.color, ...
        'MarkerFaceColor',s.color,'MarkerSize',4,'LineWidth',1); names{end+1} = s.name; %#ok<AGROW>
end
g = g0(g0.version==vers(2),:); [~, o] = sort(g.m); s = algoStyle("bf");
h(end+1) = plot(ax,g.m(o),g.bf_median_ms(o),'LineStyle',s.line,'Marker',s.marker,'Color',s.color,'LineWidth',1);
names{end+1} = s.name;
set(ax,'XTick',ms,'XTickLabel',arrayfun(@(x) sprintf('%d',x),ms,'UniformOutput',false));
xlabel(ax,sprintf('m (EOG50, n = 2^{%d})',log2(max(E.n)))); ylabel(ax,'ms cho một truy vấn (trung vị)');
lg = legend(ax,h,names,'NumColumns',3,'Box','off','FontSize',8); lg.Layout.Tile = 'south';   % chú giải chung dưới hai bảng
title(ax,'(b) Thời gian một truy vấn','FontWeight','normal','FontSize',9);
saveFig(f, figDir, "ch4_mass_error_time");
end

function figMompVersions(resDir, figDir)
S = readT(resDir,'summary_exp8_momp_versions.csv');
vers = ["momp_v2","momp_v3","momp_v4","momp_v5","momp_v6","momp_v9","momp_score"];
labels = {'v2','v3','v4','v5','v6','v9','v9\_score'};
sets = ["EOG50","RW","CINC","MITDB100"];
M = nan(numel(sets), numel(vers)); bad = false(size(M));
for i = 1:numel(sets)
    for j = 1:numel(vers)
        r = S(S.dataset==sets(i) & S.algorithm==vers(j), :);
        if ~isempty(r), M(i,j) = r.median_s(1); bad(i,j) = ~(r.abs_err_vs_bf(1) < 1e-6); end
    end
end
f = newFig(16, 7); ax = axes(f); hold(ax,'on'); styleAx(ax); set(ax,'YScale','log');
b = bar(ax, M, 'grouped'); cm = parula(numel(vers)+1);
for j = 1:numel(vers), b(j).FaceColor = cm(j,:); end
for j = 1:numel(vers)
    x = b(j).XEndPoints;
    for i = find(bad(:,j))', text(ax,x(i),M(i,j),'×','HorizontalAlignment','center','VerticalAlignment','bottom', ...
            'Color',[0.8 0 0],'FontWeight','bold','Interpreter','none'); end
end
set(ax,'XTick',1:numel(sets),'XTickLabel',{'EOG50','Random walk','CinC','MIT-BIH 100'});
ylabel(ax,'Thời gian (s, trung vị)'); legend(ax,labels,'Location','northeastoutside','Box','off');
yl = ylim(ax); ylim(ax,[yl(1) max(M(:))*1.35]);   % chừa khoảng trống phía trên cột cao nhất
title(ax,sprintf('n = 2^{%d}, m = %d; × : khoảng cách khác đáp án Brute Force quá 10^{-6}',log2(S.n(1)),S.m(1)), ...
    'FontWeight','normal','FontSize',9);
saveFig(f, figDir, "ch4_momp_versions");
end

%% ======================= Chương 5 =======================
function figStarThumbs(resDir, figDir)
[~, L] = load_star_dataset("list");
BF = readT(resDir,'bf_reference.csv');
f = newFig(16, 15); n = 2^16; m = 512;
for k = 1:numel(L)
    ax = subplot(4,3,k); hold(ax,'on'); styleAx(ax); grid(ax,'off');
    T = load_star_dataset(L(k).key, n, 1);
    [x, lo, hi] = minmaxDecimate(T, 600);
    fill(ax,[x; flipud(x)],[lo; flipud(hi)],[0.45 0.45 0.45],'EdgeColor','none');
    r = BF(BF.dataset==L(k).key & BF.n==n & BF.m==m, :);
    yl = [min(lo) max(hi)]; if diff(yl) == 0, yl = yl + [-1 1]; end
    if ~isempty(r)
        xline(ax,r.bf_i(1),'-','Color',[0.80 0.10 0.15],'LineWidth',1.1);
        xline(ax,r.bf_j(1),'--','Color',[0.12 0.35 0.75],'LineWidth',1.1);
    end
    ylim(ax,yl); xlim(ax,[1 numel(T)]); set(ax,'XTick',[],'YTick',[]);
    lab = L(k).key;
    if isfinite(L(k).fs) && L(k).fs >= 1, lab = lab + " · " + vn(sprintf('%g',L(k).fs)) + " Hz";
    elseif isfinite(L(k).fs), lab = lab + " · 1 mẫu/" + vn(sprintf('%g',1/L(k).fs/60)) + " phút"; end
    title(ax,lab,'FontWeight','normal','FontSize',8.5,'Interpreter','none');
end
ax = subplot(4,3,12); axis(ax,'off');
text(ax,0,0.6,{'Đoạn đầu 2^{16} mẫu, m = 512.','Vạch đỏ liền: A;','vạch xanh đứt: B','(cặp Brute Force, bf\_reference.csv).'},'FontSize',8.5);
saveFig(f, figDir, "ch5_star_thumbs");
end

function figEog50Scaling(resDir, figDir)
S2 = readT(resDir,'summary_exp2e_n.csv'); S3 = readT(resDir,'summary_exp3e_m.csv');
algs = ["momp_v9","mpx_full","stomp","stamp"];
f = newFig(16, 7);
ax = subplot(1,2,1); hold(ax,'on'); styleAx(ax); set(ax,'XScale','log','YScale','log'); h = gobjects(0); names = {};
for a = algs
    g = sortrows(S2(S2.algorithm==a,:),'n'); if isempty(g), continue; end
    s = algoStyle(a); real = g.extrapolated==0;
    h(end+1) = plot(ax,g.n(real),g.median_s(real),'LineStyle',s.line,'Marker',s.marker,'Color',s.color, ...
        'MarkerFaceColor',s.color,'MarkerSize',4,'LineWidth',1); names{end+1} = s.name; %#ok<AGROW>
    if any(~real)
        last = find(real,1,'last'); e = [last; find(~real)];
        plot(ax,g.n(e),g.median_s(e),':','Marker',s.marker,'Color',s.color,'MarkerSize',4,'LineWidth',1);
    end
end
ns = unique(S2.n); set(ax,'XTick',ns,'XTickLabel',arrayfun(@(x) sprintf('2^{%d}',log2(x)),ns,'UniformOutput',false));
xlabel(ax,'n (m = 512)'); ylabel(ax,'Thời gian (s, trung vị)'); legend(ax,h,names,'Location','northwest','Box','off','FontSize',8);
panelLabel(ax,'(a)');
ax = subplot(1,2,2); hold(ax,'on'); styleAx(ax); set(ax,'XScale','log','YScale','log');
for a = ["momp_v9","mpx_full","stomp"]
    g = sortrows(S3(S3.algorithm==a,:),'m'); if isempty(g), continue; end
    s = algoStyle(a);
    plot(ax,g.m,g.median_s,'LineStyle',s.line,'Marker',s.marker,'Color',s.color,'MarkerFaceColor',s.color,'MarkerSize',4,'LineWidth',1);
end
ms = unique(S3.m); set(ax,'XTick',ms,'XTickLabel',arrayfun(@(x) sprintf('%d',x),ms,'UniformOutput',false));
ylim(ax,[min(S3.median_s)*0.8 max(S3.median_s)*1.25]);   % không cắt điểm thấp nhất ở mép trục
xlabel(ax,'m (n = 2^{16})'); ylabel(ax,'Thời gian (s, trung vị)'); panelLabel(ax,'(b)');
saveFig(f, figDir, "ch5_eog50_scaling");
end

function figStreaming(resDir, figDir)
E = readT(resDir,'exp10_engine.csv'); R = readT(resDir,'exp10_recompute.csv'); U = readT(resDir,'exp10_ui.csv');
sets = ["EOG50","MITDB100"]; f = newFig(16, 13);
tl = tiledlayout(f, 2, 2, 'TileSpacing','compact', 'Padding','compact');
for p = 1:2
    ax = nexttile(tl, p); hold(ax,'on'); styleAx(ax); set(ax,'XScale','log','YScale','log');
    h = gobjects(0); names = {};
    for mode = ["top1","profile"]
        g = sortrows(E(E.dataset==sets(p) & E.mode==mode,:),'n'); s = algoStyle(ternary(mode=="top1","incr","incr_mp"));
        h(end+1) = plot(ax,g.n,g.per_sample_median_ms,'LineStyle',s.line,'Marker',s.marker,'Color',s.color, ...
            'MarkerFaceColor',s.color,'MarkerSize',4,'LineWidth',1); names{end+1} = s.name; %#ok<AGROW>
    end
    for a = ["momp_v9","mpx_full","stomp"]
        g = R(R.dataset==sets(p) & R.algorithm==a,:); if isempty(g), continue; end
        ns = unique(g.n); med = arrayfun(@(x) median(g.time_s(g.n==x))*1000, ns); s = algoStyle(a);
        h(end+1) = plot(ax,ns,med,'LineStyle',s.line,'Marker',s.marker,'Color',s.color,'MarkerSize',4,'LineWidth',1); %#ok<AGROW>
        names{end+1} = [s.name ' (tính lại cả prefix)']; %#ok<AGROW>
    end
    budget = E.budget_ms(find(E.dataset==sets(p),1));
    h(end+1) = yline(ax,budget,'--','Color',[0.3 0.3 0.3],'LineWidth',0.9); %#ok<AGROW>
    names{end+1} = 'Khoảng cách giữa hai mẫu 1/fs'; %#ok<AGROW>
    text(ax,max(E.n)*1.3,budget,sprintf('1/fs = %s ms', vn(sprintf('%.3g',budget))), ...   % mép phải, trên đường đứt
        'HorizontalAlignment','right','VerticalAlignment','bottom','FontSize',8,'Interpreter','none');
    nsAll = unique(E.n); set(ax,'XTick',nsAll,'XTickLabel',arrayfun(@(x) sprintf('2^{%d}',log2(x)),nsAll,'UniformOutput',false));
    xlim(ax,[min(nsAll)/1.4 max(nsAll)*1.4]); yl = ylim(ax); set(ax,'YTick',10.^(floor(log10(yl(1))):ceil(log10(yl(2)))));
    xlabel(ax,'Số mẫu đã nhận n'); if p == 1, ylabel(ax,'ms cho mỗi kết quả mới'); end
    title(ax,ternary(p==1,'(a) EOG50, m = 512','(b) MIT-BIH 100, m = 512'),'FontWeight','normal','FontSize',9);
    if p == 1
        lg = legend(ax,h,names,'Box','off','FontSize',8,'NumColumns',3); lg.Layout.Tile = 'north';
    end
end
ax = nexttile(tl, [1 2]); hold(ax,'on'); styleAx(ax);
modes = ["worker","incremental"]; vals = nan(2,2);
for k = 1:2
    r = U(U.mode==modes(k),:);
    if ~isempty(r), vals(k,:) = [r.first_result_s(1) - r.data_ready_s(1), r.lag_median_s(1)]; end
end
b = bar(ax, vals, 'grouped'); b(1).FaceColor = [0.55 0.55 0.55]; b(2).FaceColor = [0 0 0];
for j = 1:2                                  % ghi giá trị trên từng cột
    x = b(j).XEndPoints; y = b(j).YEndPoints;
    for k = 1:numel(x)
        text(ax,x(k),y(k),[vn(sprintf('%.3g',y(k))) ' s'],'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom','FontSize',8,'Interpreter','none');
    end
end
ylim(ax,[0 max(vals(:))*1.25]);
set(ax,'XTick',1:2,'XTickLabel',{'Tính lại bằng worker','Gia tăng trong giao diện'});
ylabel(ax,'Giây'); legend(ax,{'Chờ thêm sau khi đủ dữ liệu cho cặp đầu tiên','Trễ trung vị: prefix đến → có kết quả'}, ...
    'Location','northeast','Box','off','FontSize',8);
title(ax,vn(sprintf('(c) Chạy thật giao diện (EOG50, %d mẫu, m = %d, nhịp %g s/mẫu)',U.n(1),U.m(1),U.interval_s(1))), ...
    'FontWeight','normal','FontSize',9,'Interpreter','none');
commaTicks(ax);
saveFig(f, figDir, "ch5_streaming");
end

function v = ternary(c, a, b)
if c, v = a; else, v = b; end
end

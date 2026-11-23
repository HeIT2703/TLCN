function make_figures(resDir, figDir, which)
%MAKE_FIGURES Dựng toàn bộ hình của Chương 4-5 từ results/*.csv và results/logs.
%   Không gõ số tay vào hình: mọi giá trị đọc từ file kết quả.
%   Mỗi thuật toán giữ một màu, một kiểu đường cố định (xem algoStyle).
%   Xuất PNG 300 dpi (exportgraphics) và bản .fig vào figDir.
%   which: danh sách tên hình cần vẽ (mặc định: tất cả).
if nargin < 3, which = "all"; end
momp_paths();
if ~isfolder(figDir), mkdir(figDir); end
set(groot, 'defaultAxesFontName','Times New Roman', 'defaultTextFontName','Times New Roman', ...
    'defaultLegendFontName','Times New Roman', 'defaultAxesFontSize',10, 'defaultTextFontSize',10);
jobs = {
    "ch4_flowchart",       @() figFlowchart(figDir)
    "ch4_prune_schematic", @() figPruneSchematic(figDir)
    "ch4_lbmp_check",      @() figLbmpCheck(resDir, figDir)
    "ch4_illus",           @() figIllustration(resDir, figDir)
    "ch5_time_n",          @() figTimeN(resDir, figDir)
    "ch5_prune_n",         @() figPruneN(resDir, figDir)
    "ch5_time_m",          @() figTimeM(resDir, figDir)
    "ch5_noise",           @() figNoise(resDir, figDir)
    "ch5_distributions",   @() figDistributions(resDir, figDir)
    "ch5_cost_model",      @() figCostModel(resDir, figDir)
    "ch5_anytime",         @() figAnytime(resDir, figDir)
    "ch5_real",            @() figReal(resDir, figDir)
    "ch5_real_motifs",     @() figRealMotifs(resDir, figDir)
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
% Màu và kiểu đường cố định cho mọi hình của hai chương.
switch string(a)
    case "momp_v9",  s = struct('color',[0.80 0.10 0.15],'line','-', 'marker','o','name','MOMP');
    case "stamp",    s = struct('color',[0.12 0.35 0.75],'line','-.','marker','s','name','STAMP');
    case "stomp",    s = struct('color',[0.10 0.55 0.25],'line','--','marker','^','name','STOMP');
    case "mpx_full", s = struct('color',[0.45 0.45 0.45],'line',':', 'marker','d','name','MPX (bước cuối của MOMP)');
    otherwise,       s = struct('color',[0 0 0],'line','-','marker','none','name',char(a));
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

function s = pct(x)
s = vn(sprintf('%.1f%%', 100*x));
end

function s = vn(s)
% Dấu phẩy thập phân trong chữ của hình (ví dụ 0.5 -> 0,5), giữ nguyên số nguyên.
s = regexprep(char(s), '(\d)\.(\d)', '$1,$2');
end

function s = thousands(x)
% Số nguyên có dấu chấm phân cách hàng nghìn (65536 -> 65.536).
s = regexprep(sprintf('%d', round(x)), '(\d)(?=(\d{3})+$)', '$1.');
end

function commaTicks(ax)
% Đổi nhãn vạch chia thập phân sang dấu phẩy (chỉ trục tuyến tính).
% Cố định vị trí vạch trước khi thay nhãn: nếu không, khi xuất ảnh ở kích thước khác MATLAB
% chọn lại vạch chia nhưng giữ nhãn cũ, làm nhãn lệch khỏi giá trị thật.
if strcmp(ax.XScale,'linear'), ax.XTick = ax.XTick; ax.XTickLabel = cellfun(@vn, ax.XTickLabel, 'UniformOutput', false); end
if strcmp(ax.YScale,'linear'), ax.YTick = ax.YTick; ax.YTickLabel = cellfun(@vn, ax.YTickLabel, 'UniformOutput', false); end
end

%% ======================= Chương 4 =======================
function figFlowchart(figDir)
% Sơ đồ luồng xử lý của momp_v9_ui (mục 4.4.1); nhãn ghi kèm dòng giả mã Bảng 2-6.
f = newFig(15, 17); ax = axes(f,'Position',[0 0 1 1]); axis(ax,[0 100 0 120]); axis(ax,'off'); hold(ax,'on');
box = @(x,y,w,h,txt,c) drawBox(ax,x,y,w,h,txt,c);
c1 = [0.93 0.95 0.99]; c2 = [0.99 0.94 0.90]; c3 = [0.92 0.97 0.92];
box(50,113,62,8,{'Đầu vào: chuỗi T (n điểm), độ dài motif m'},c1);
box(50,101,74,10,{'Chuẩn bị (runAlgorithm): kiểm tra đầu vào, mặt nạ đoạn hằng,','trừ T(1) và chia biên độ chung'},c1);
box(50,88,74,9,{'dsr = min(64, m/2);  bsf = ∞;  KTIP = ktip\_v1(T, m, dsr)','(Bảng 2 dòng 1-4, Bảng 3)'},c1);
box(50,74,80,10,{'PAA với tỷ lệ dsr → MP trên chuỗi giảm mẫu (mpx\_v2) = AMP','(Bảng 4 dòng 2-3)'},c2);
box(50,61,80,9,{'Tinh chỉnh bsf quanh cặp ứng viên trên chuỗi gốc (refineOriginal)','(Bảng 2 dòng 8, Bảng 5)'},c2);
box(50,48,80,9,{'lbMP(i) = √dsr·AMP(i) − KTIP(i) − min_{j≠i} KTIP(j), tăng mẫu lại','(Bảng 4 dòng 4-6)'},c2);
box(50,35,80,9,{'Giữ vị trí có lbMP ≤ bsf, mở lề, hợp nhất, ghép nối (pruneOriginal)','(Bảng 2 dòng 9-10, Bảng 6);  dsr = dsr/2 (dòng 11)'},c2);
drawDiamond(ax,50,22,34,9,'dsr = 1 ?');
box(50,8,80,9,{'MP chính xác trên phần sống sót (mpx\_v2, loại cửa sổ qua chỗ nối)','→ cặp motif (i, j) và khoảng cách d  (Bảng 2 dòng 12-14)'},c3);
arrowV(ax,50,109,106); arrowV(ax,50,96,92.5); arrowV(ax,50,83.5,79); arrowV(ax,50,69,65.5);
arrowV(ax,50,56.5,52.5); arrowV(ax,50,43.5,39.5); arrowV(ax,50,30.5,26.5); arrowV(ax,50,17.5,12.5);
text(ax,52,15,'Đúng','FontSize',9,'FontName','Times New Roman');
% nhánh "Sai": quay lại bước PAA
plot(ax,[67 95 95 90],[22 22 74 74],'k-','LineWidth',0.8); arrowH(ax,95,90.5,74);
text(ax,70,26,{'Sai: lặp lại ở','mức mịn gấp đôi'},'FontSize',9,'FontName','Times New Roman');
saveFig(f, figDir, "ch4_flowchart");
end

function drawBox(ax,x,y,w,h,txt,c)
rectangle(ax,'Position',[x-w/2 y-h/2 w h],'Curvature',0.15,'FaceColor',c,'EdgeColor',[0.3 0.3 0.3],'LineWidth',0.8);
text(ax,x,y,txt,'HorizontalAlignment','center','VerticalAlignment','middle','FontSize',9.5, ...
    'FontName','Times New Roman','Interpreter','tex');
end

function drawDiamond(ax,x,y,w,h,txt)
patch(ax,[x-w/2 x x+w/2 x],[y y+h/2 y y-h/2],[1 0.98 0.85],'EdgeColor',[0.3 0.3 0.3],'LineWidth',0.8);
text(ax,x,y,txt,'HorizontalAlignment','center','FontSize',10,'FontName','Times New Roman');
end

function arrowV(ax,x,y1,y2)
plot(ax,[x x],[y1 y2+1.2],'k-','LineWidth',0.8);
patch(ax,[x-1 x+1 x],[y2+1.4 y2+1.4 y2],'k','EdgeColor','none');
end

function arrowH(ax,x1,x2,y)
plot(ax,[x1 x2+1.2],[y y],'k-','LineWidth',0.8);
patch(ax,[x2+1.4 x2+1.4 x2],[y+1 y-1 y],'k','EdgeColor','none');
end

function figPruneSchematic(figDir)
% Minh họa cắt tỉa và ghép nối bằng chính hàm pruneOriginal (tách nguyên văn từ momp_v9_ui.m).
root = momp_paths();
tmp = fullfile(tempdir,'momp_fig_extract');
extract_local_functions(fullfile(root,'ui','integrations','MOMP','momp_v9_ui.m'), "pruneOriginal", tmp);
addpath(tmp);
T = make_dataset("RW", 700, 4); m = 64; map = (1:700)';
targets = [100:120, 140:150, 420:430]';           % ba nhóm vị trí có lbMP <= bsf (giả định để minh họa)
[work, map2] = pruneOriginal(T, m, map, targets);
margin = floor(m/4);
f = newFig(15, 10.5);
ax1 = subplot(2,1,1); hold(ax1,'on'); styleAx(ax1);
yl = [min(T)-1 max(T)+1];
runs = {[100 120],[140 150],[420 430]};
for r = 1:numel(runs)
    a = runs{r}(1); b = runs{r}(2);
    patch(ax1,[a-margin a b+m-1+margin b+m-1+margin a-margin],[yl(1) yl(1) yl(1) yl(2) yl(2)],[0.85 0.92 1], ...
        'EdgeColor','none','FaceAlpha',0.6,'HandleVisibility','off');
end
plot(ax1,1:700,T,'Color',[0.25 0.25 0.25],'LineWidth',0.8,'DisplayName','Chuỗi gốc T');
plot(ax1,targets,T(targets),'.','Color',[0.80 0.10 0.15],'MarkerSize',8,'DisplayName','Vị trí có lbMP ≤ bsf');
kept = false(700,1); kept(map2) = true;
plot(ax1,find(~kept),repmat(yl(1)+0.3,sum(~kept),1),'.','Color',[0.6 0.6 0.6],'MarkerSize',3,'DisplayName','Bị cắt tỉa');
ylim(ax1,yl); xlim(ax1,[1 700]);
xlabel(ax1,'Chỉ số gốc'); ylabel(ax1,'Giá trị');
title(ax1,sprintf('(a) Vùng giữ lại = [t_{đầu} − %d, t_{cuối} + m − 1 + %d]; hai vùng đầu chồng nhau được hợp nhất', margin, margin), ...
    'FontWeight','normal','FontSize',9.5);
legend(ax1,'Location','northoutside','Orientation','horizontal','Box','off','FontSize',9);
ax2 = subplot(2,1,2); hold(ax2,'on'); styleAx(ax2);
plot(ax2,1:numel(work),work,'Color',[0.12 0.35 0.75],'LineWidth',0.9,'DisplayName','Chuỗi sau ghép (đã tịnh tiến mức)');
br = find(diff(map2) > 1);
for b = br'
    xline(ax2,b+0.5,'--','Color',[0.80 0.10 0.15],'LineWidth',0.9,'HandleVisibility','off');
    patch(ax2,[b-m+2 b b b-m+2],[min(work)-1 min(work)-1 max(work)+1 max(work)+1],[1 0.88 0.88], ...
        'EdgeColor','none','FaceAlpha',0.5,'DisplayName','Cửa sổ đi qua chỗ nối (bị loại ở bước MP chính xác)');
    text(ax2,b+3,max(work)+0.9,sprintf('chỗ nối: %d → %d',map2(b),map2(b+1)),'FontSize',9,'Color',[0.80 0.10 0.15], ...
        'VerticalAlignment','top');   % nằm trong trục, không chạm tiêu đề
end
xlim(ax2,[1 numel(work)]); ylim(ax2,[min(work)-1 max(work)+1]);
xlabel(ax2,'Vị trí trong chuỗi sau cắt tỉa (map lưu chỉ số gốc)'); ylabel(ax2,'Giá trị');
title(ax2,sprintf('(b) Còn %d/%d điểm; mảng map giữ chỉ số gốc để vùng loại trừ và kết quả tính theo T', numel(work), 700), ...
    'FontWeight','normal','FontSize',9.5);
legend(ax2,'Location','northoutside','Orientation','horizontal','Box','off','FontSize',9);
saveFig(f, figDir, "ch4_prune_schematic");
end

function figLbmpCheck(resDir, figDir)
S = load(fullfile(resDir,'logs','lbmp_profiles.mat')); P = S.profiles;
k = find([P.seed]==1 & [P.m]==1024, 1); pr = P(k);
V = readT(resDir,'test_lbmp.csv'); V = V(V.seed==1 & V.m==1024,:);
MP = pr.MP; x = (1:numel(MP))';
f = newFig(15, 11);
ax1 = subplot(2,1,1); hold(ax1,'on'); styleAx(ax1);
lv = pr.levels([pr.levels.dd]==16);
plot(ax1,x,MP,'k-','LineWidth',0.9,'DisplayName','MP chính xác');
plot(ax1,x,lv.ampUp,'-','Color',[0.12 0.35 0.75],'LineWidth',0.7,'DisplayName','AMP 16-to-1 (√dsr·MP trên PAA)');
over = lv.ampUp > MP + 1e-9;
plot(ax1,x(over),lv.ampUp(over),'.','Color',[0.80 0.10 0.15],'MarkerSize',4,'DisplayName','AMP > MP');
xlim(ax1,[1 numel(MP)]);
ylabel(ax1,'Khoảng cách ED_{z}');
title(ax1,sprintf('(a) AMP 16-to-1 vượt MP tại %s vị trí: AMP không phải cận dưới', pct(V.amp_violation_rate(V.dsr==16))), ...
    'FontWeight','normal');
legend(ax1,'Location','northoutside','Orientation','horizontal','Box','off');
ax2 = subplot(2,1,2); hold(ax2,'on'); styleAx(ax2);
plot(ax2,x,MP,'k-','LineWidth',0.9,'DisplayName','MP chính xác');
cols = [0.65 0.80 0.95; 0.30 0.55 0.85; 0.05 0.25 0.60];
dds = [16 4 2];
for q = 1:3
    lv = pr.levels([pr.levels.dd]==dds(q));
    plot(ax2,x,max(0,lv.lower),'-','Color',cols(q,:),'LineWidth',0.8, ...
        'DisplayName',vn(sprintf('lbMP %d-to-1 (TLB = %.2f)', dds(q), V.tlb(V.dsr==dds(q)))));
end
xlim(ax2,[1 numel(MP)]); xlabel(ax2,'Vị trí i của đoạn con'); ylabel(ax2,'Khoảng cách ED_{z}');
title(ax2,sprintf('(b) lbMP (giá trị âm chốt về 0) luôn ≤ MP: tỷ lệ vi phạm %s ở mọi mức dsr', pct(max(V.lbmp_violation_rate))), ...
    'FontWeight','normal');
legend(ax2,'Location','northoutside','Orientation','horizontal','Box','off');
saveFig(f, figDir, "ch4_lbmp_check");
end

function figIllustration(resDir, figDir)
% Mục 4.6: chuỗi minh họa, cặp motif và lbMP/bsf/vùng bị cắt qua từng vòng.
key = "EOG50"; m = 512;
cand = readT(resDir,'illus_rounds.csv');
S = load(fullfile(resDir,'logs','illus',sprintf('%s_m%d.mat',key,m)));
T = S.T; res = S.res; tr = S.tr; MP = S.MP; n = numel(T);
% (1) Chuỗi và cặp motif
f = newFig(15, 9);
ax1 = subplot(2,1,1); hold(ax1,'on'); styleAx(ax1);
plot(ax1,1:n,T,'Color',[0.3 0.3 0.3],'LineWidth',0.5);
for q = 1:2
    i = res.pair(q);
    plot(ax1,i:i+m-1,T(i:i+m-1),'-','Color',[0.80 0.10 0.15],'LineWidth',1.4);
    al = 'left'; if i > n/2, al = 'right'; end
    text(ax1,i,max(T(i:i+m-1)),sprintf(' %c = %s ',char('A'+q-1),thousands(i)),'Color',[0.80 0.10 0.15],'FontSize',9, ...
        'VerticalAlignment','bottom','HorizontalAlignment',al);
end
xlim(ax1,[1 n]); xlabel(ax1,'Chỉ số mẫu'); ylabel(ax1,'Biên độ');
title(ax1,sprintf('(a) EOG one hour 50 Hz, n = %s, m = %d: cặp motif Top-1 (đỏ)', thousands(n), m),'FontWeight','normal');
ylim(ax1, [min(T) max(T)*1.25]);
ax2 = subplot(2,1,2); hold(ax2,'on'); styleAx(ax2);
za = motifdemo.normalize(T(res.pair(1):res.pair(1)+m-1)); zb = motifdemo.normalize(T(res.pair(2):res.pair(2)+m-1));
plot(ax2,0:m-1,za,'-','Color',[0.80 0.10 0.15],'LineWidth',1.1,'DisplayName',sprintf('A: T(%d : %d)',res.pair(1),res.pair(1)+m-1));
plot(ax2,0:m-1,zb,'-','Color',[0.12 0.35 0.75],'LineWidth',1.1,'DisplayName',sprintf('B: T(%d : %d)',res.pair(2),res.pair(2)+m-1));
xlim(ax2,[0 m-1]); xlabel(ax2,'Vị trí trong đoạn con'); ylabel(ax2,'Giá trị chuẩn hóa Z');
title(ax2,vn(sprintf('(b) Hai đoạn sau chuẩn hóa Z, khoảng cách d = %.4f', res.distance)),'FontWeight','normal');
legend(ax2,'Location','best','Box','off');
saveFig(f, figDir, "ch4_illus_series");
% (2) lbMP, bsf và vùng bị cắt tỉa ở từng vòng (kiểu Hình 41)
lev = tr([tr.dd] > 1);
f = newFig(15, 3.2*numel(lev)+1.5);
for q = 1:numel(lev)
    ax = subplot(numel(lev),1,q); hold(ax,'on'); styleAx(ax);
    L = lev(q);
    lbFull = nan(n-m+1,1); starts = L.map(1:L.nw-m+1); lbFull(starts) = L.lower;
    survivors = false(n-m+1,1); survivors(starts) = true;
    keep = false(n-m+1,1); tg = starts(L.targets); keep(tg) = true;
    yl = [0 max(MP)*1.32];
    prunedNow = survivors & ~keep;
    shadeMask(ax, prunedNow, yl, [0.98 0.85 0.85]);
    shadeMask(ax, ~survivors, yl, [0.92 0.92 0.92]);
    plot(ax,1:n-m+1,MP,'-','Color',[0.6 0.6 0.6],'LineWidth',0.5);
    plot(ax,1:n-m+1,max(0,lbFull),'-','Color',[0.12 0.35 0.75],'LineWidth',0.7);
    yline(ax,L.bestAfter,'-','Color',[0.80 0.10 0.15],'LineWidth',1.0);
    ylim(ax,yl); xlim(ax,[1 n-m+1]);
    ylabel(ax,sprintf('dsr = %d',L.dd));
    text(ax,0.99,0.90,[vn(sprintf('bsf = %.3f', L.bestAfter)) sprintf('  |  %s/%s điểm vào vòng', thousands(L.nw), thousands(n))], ...
        'Units','normalized','HorizontalAlignment','right','FontSize',8.5);
    if q < numel(lev), ax.XTickLabel = []; end
end
xlabel(ax,'Vị trí i (chỉ số gốc)');
saveFig(f, figDir, "ch4_illus_rounds");
end

function shadeMask(ax, mask, yl, c)
d = diff([0; mask(:); 0]); a = find(d==1); b = find(d==-1)-1;
for k = 1:numel(a)
    patch(ax,[a(k) b(k) b(k) a(k)],[yl(1) yl(1) yl(2) yl(2)],c,'EdgeColor','none','HandleVisibility','off');
end
end

%% ======================= Chương 5 =======================
function figTimeN(resDir, figDir)
S = readT(resDir,'summary_exp2_n.csv');
f = newFig(15, 11); ax = axes(f); hold(ax,'on'); styleAx(ax);
set(ax,'XScale','log','YScale','log');
for a = ["stamp","stomp","mpx_full","momp_v9"]
    st = algoStyle(a); s = sortrows(S(S.algorithm==a,:),'n');
    meas = s(s.extrapolated==0,:); ex = s(s.extrapolated==1,:);
    errorbar(ax,meas.n,meas.median_s,meas.median_s-meas.min_s,meas.max_s-meas.median_s,'LineStyle',st.line, ...
        'Marker',st.marker,'Color',st.color,'MarkerFaceColor',st.color,'LineWidth',1.1,'MarkerSize',5,'DisplayName',st.name);
    if ~isempty(ex)
        e2 = [meas(end,:); ex];
        plot(ax,e2.n,e2.median_s,'LineStyle',':','Marker',st.marker,'Color',st.color,'MarkerSize',5,'LineWidth',0.9, ...
            'DisplayName',[char(upper(erase(a,"_full"))) ' – ngoại suy (*)']);
    end
end
n0 = 2^14; t0 = S.median_s(S.algorithm=="stomp" & S.n==n0);
plot(ax,[2^14 2^20],t0*[1 4^6]*0.5,'k-','LineWidth',0.5,'DisplayName','Đường tham chiếu ∝ n^2');
xticks(ax,2.^(14:20)); xticklabels(ax,compose('2^{%d}',14:20));
xlabel(ax,'Độ dài chuỗi n (điểm, thang log)'); ylabel(ax,'Thời gian thực thi (giây, thang log)');
ylim(ax,[0.3 3e5]);
legend(ax,'Location','northoutside','NumColumns',2,'Box','off','FontSize',8.5);
saveFig(f, figDir, "ch5_time_n");
end

function figPruneN(resDir, figDir)
S = readT(resDir,'summary_exp2_n.csv'); mo = sortrows(S(S.algorithm=="momp_v9",:),'n');
f = newFig(15, 9);
ax1 = subplot(1,2,1); hold(ax1,'on'); styleAx(ax1); set(ax1,'XScale','log');
st = algoStyle("momp_v9");
plot(ax1,mo.n,100*mo.prune_rate,'Color',st.color,'LineStyle',st.line,'Marker',st.marker,'MarkerFaceColor',st.color,'LineWidth',1.1);
xticks(ax1,2.^(14:2:20)); xticklabels(ax1,compose('2^{%d}',14:2:20));
xlabel(ax1,'Độ dài chuỗi n'); ylabel(ax1,'Tỷ lệ cắt tỉa tại mức 2-to-1 (%)'); ylim(ax1,[0 100]);
title(ax1,'(a) Tỷ lệ cắt tỉa của MOMP','FontWeight','normal');
ax2 = subplot(1,2,2); hold(ax2,'on'); styleAx(ax2); set(ax2,'XScale','log','YScale','log');
for a = ["mpx_full","stomp","stamp"]
    s = algoStyle(a); nm = erase(a,"_full");
    y = mo.("speedup_vs_" + nm); e = mo.(nm + "_extrapolated");
    plot(ax2,mo.n(e==0),y(e==0),'Color',s.color,'LineStyle',s.line,'Marker',s.marker,'MarkerFaceColor',s.color, ...
        'LineWidth',1.1,'DisplayName',"so với " + upper(nm));
    if any(e==1)
        k = find(e==0,1,'last'); idx = [k; find(e==1)];
        plot(ax2,mo.n(idx),y(idx),'Color',s.color,'LineStyle',':','Marker',s.marker,'LineWidth',0.9,'HandleVisibility','off');
    end
end
yline(ax2,1,'k-','LineWidth',0.6,'HandleVisibility','off');
xticks(ax2,2.^(14:2:20)); xticklabels(ax2,compose('2^{%d}',14:2:20));
xlabel(ax2,'Độ dài chuỗi n'); ylabel(ax2,'Speedup của MOMP (lần, thang log)');
ylim(ax2,[0.5 300]);
title(ax2,'(b) Speedup của MOMP','FontWeight','normal');
legend(ax2,'Location','northwest','Box','off','FontSize',8.5);
saveFig(f, figDir, "ch5_prune_n");
end

function figTimeM(resDir, figDir)
S = readT(resDir,'summary_exp3_m.csv');
A = readT(resDir,'exp3_dsr_ablation.csv');
f = newFig(15, 9);
ax1 = subplot(1,2,1); hold(ax1,'on'); styleAx(ax1); set(ax1,'XScale','log','YScale','log');
for a = ["stomp","mpx_full","momp_v9"]
    st = algoStyle(a); s = sortrows(S(S.algorithm==a,:),'m');
    errorbar(ax1,s.m,s.median_s,s.median_s-s.min_s,s.max_s-s.median_s,'Color',st.color,'LineStyle',st.line, ...
        'Marker',st.marker,'MarkerFaceColor',st.color,'LineWidth',1.1,'MarkerSize',5,'DisplayName',st.name);
end
st = S(S.algorithm=="stamp",:);
if ~isempty(st)
    s = algoStyle("stamp");
    plot(ax1,st.m,st.median_s,'Marker',s.marker,'Color',s.color,'MarkerFaceColor',s.color,'LineStyle','none', ...
        'DisplayName','STAMP (chỉ đo ở m = 1024)');
end
xticks(ax1,2.^(7:11)); xticklabels(ax1,compose('2^{%d}',7:11));
xlabel(ax1,'Độ dài motif m'); ylabel(ax1,'Thời gian (giây, thang log)'); ylim(ax1,[5 2000]);
title(ax1,'(a) Thời gian, n = 65.536','FontWeight','normal');
legend(ax1,'Location','north','Box','off','FontSize',8.5);
ax2 = subplot(1,2,2); hold(ax2,'on'); styleAx(ax2); set(ax2,'XScale','log');
mo = sortrows(S(S.algorithm=="momp_v9",:),'m');
s = algoStyle("momp_v9");
plot(ax2,mo.m,100*mo.prune_rate,'Color',s.color,'LineStyle',s.line,'Marker',s.marker,'MarkerFaceColor',s.color, ...
    'LineWidth',1.1,'DisplayName','MOMP (mã v9: dsr khởi đầu 64)');
b = sortrows(A(A.schedule=="m_chia_32",:),'m');
plot(ax2,b.m,100*b.prune_rate_final,'Color',[0.55 0.10 0.55],'LineStyle','--','Marker','v','LineWidth',1.0, ...
    'DisplayName','dsr khởi đầu m/32 (theo bài báo)');
xticks(ax2,2.^(7:11)); xticklabels(ax2,compose('2^{%d}',7:11)); ylim(ax2,[0 100]);
xlabel(ax2,'Độ dài motif m'); ylabel(ax2,'Tỷ lệ cắt tỉa tại mức 2-to-1 (%)');
title(ax2,'(b) Tỷ lệ cắt tỉa','FontWeight','normal');
legend(ax2,'Location','northwest','Box','off','FontSize',8.5);
saveFig(f, figDir, "ch5_time_m");
end

function figNoise(resDir, figDir)
S = readT(resDir,'summary_exp4_noise.csv');
sig = [0 0.1 0.25 0.5 1 2];
f = newFig(15, 9);
ax1 = subplot(1,2,1); hold(ax1,'on'); styleAx(ax1);
for q = 1:numel(sig)
    T = make_dataset("RWN", 2^16, 1, sig(q)); x = T(1:256); x = (x-mean(x))/std(x);
    plot(ax1,1:256,x - 5*(q-1),'Color',[0.2 0.2 0.2]+0.1*q,'LineWidth',0.7);
    text(ax1,258,-5*(q-1),vn(sprintf('σ = %g',sig(q))),'FontSize',9);
end
xlim(ax1,[1 300]); ax1.YTick = []; xlabel(ax1,'256 điểm đầu (chuẩn hóa Z)');
title(ax1,'(a) Random walk + nhiễu Gauss','FontWeight','normal');
ax2 = subplot(1,2,2); hold(ax2,'on'); styleAx(ax2); set(ax2,'YScale','log');
for a = ["stomp","mpx_full","momp_v9"]
    st = algoStyle(a); s = S(S.dataset=="RWN" & S.algorithm==a,:); s = sortrows(s,'param');
    plot(ax2,s.param,s.median_s,'Color',st.color,'LineStyle',st.line,'Marker',st.marker,'MarkerFaceColor',st.color, ...
        'LineWidth',1.1,'DisplayName',st.name);
end
xlabel(ax2,'Độ lệch chuẩn nhiễu σ'); ylabel(ax2,'Thời gian (giây, thang log)');
title(ax2,'(b) n = 65.536, m = 1.024','FontWeight','normal');
legend(ax2,'Location','best','Box','off','FontSize',8.5);
commaTicks(ax1); commaTicks(ax2);
saveFig(f, figDir, "ch5_noise");
end

function figDistributions(resDir, figDir)
D = load(fullfile(resDir,'logs','exp4','distributions.mat')); D = D.dist;
pick = {"NOISE",NaN,'(a) NOISE: "không gì là motif"'; "SINE",300,'(b) SINE: "mọi thứ đều là motif"'; "RWN",0,'(c) Random walk (σ = 0)'};
f = newFig(15, 10.5);
for q = 1:3
    k = find([D.name]==pick{q,1} & arrayfun(@(d) isequaln(d.param,pick{q,2}), D), 1);
    d = D(k); ax = subplot(3,1,q); hold(ax,'on'); styleAx(ax);
    MP = d.MP(isfinite(d.MP)); lb = max(0,d.lb2(isfinite(d.lb2)));
    edges = linspace(0, max([MP; lb])*1.02, 80);
    histogram(ax,MP,edges,'FaceColor',[0.6 0.6 0.6],'EdgeColor','none','Normalization','probability','DisplayName','MP chính xác');
    histogram(ax,lb,edges,'FaceColor',[0.12 0.35 0.75],'EdgeColor','none','FaceAlpha',0.6,'Normalization','probability','DisplayName','lbMP 2-to-1');
    xline(ax,d.bsf,'-','Color',[0.80 0.10 0.15],'LineWidth',1.4,'DisplayName','bsf cuối = min(MP)');
    frac = mean(lb > d.bsf);
    title(ax,sprintf('%s – lbMP > bsf tại %s vị trí', pick{q,3}, pct(frac)),'FontWeight','normal','FontSize',9.5);
    ylabel(ax,'Tỷ lệ vị trí');
    if q == 3, legend(ax,'Location','northeast','Box','off','FontSize',8.5); end
    commaTicks(ax);
end
xlabel(ax,'Khoảng cách ED_{z}');
saveFig(f, figDir, "ch5_distributions");
end

function figCostModel(resDir, figDir)
K = readT(resDir,'exp5_cost_model.csv');
f = newFig(15, 9.5); ax = axes(f); hold(ax,'on'); styleAx(ax); set(ax,'YScale','log');
p = linspace(0,0.995,400);
plot(ax,100*p,1./(1-p).^2,'k--','LineWidth',0.9,'DisplayName','Speedup ≈ 1/(1 − p)^2');
plot(ax,100*p,0.5./(1-p).^2,'k-','LineWidth',0.9,'DisplayName','Speedup = ½·1/(1 − p)^2');
yline(ax,1,'-','Color',[0.5 0.5 0.5],'LineWidth',0.6,'HandleVisibility','off');
mk = containers.Map({'exp2','exp3','exp4','exp7'},{'o','s','^','d'});
nm = containers.Map({'exp2','exp3','exp4','exp7'},{'RW theo n (5.3)','RW theo m (5.4)','Nhiễu, NOISE, SINE (5.5)','Dữ liệu ★ (5.8)'});
cl = containers.Map({'exp2','exp3','exp4','exp7'},{[0.80 0.10 0.15],[0.85 0.45 0.10],[0.45 0.25 0.65],[0.10 0.45 0.70]});
for e = ["exp2","exp3","exp4","exp7"]
    s = K(K.experiment==e & K.mpx_extrapolated==0,:);
    if isempty(s), continue; end
    scatter(ax,100*s.prune_rate_2to1,s.speedup_vs_mpx,28,cl(char(e)),mk(char(e)),'filled','MarkerFaceAlpha',0.8, ...
        'DisplayName',nm(char(e)));
end
xlim(ax,[0 100]); ylim(ax,[0.2 200]);
xlabel(ax,'Tỷ lệ cắt tỉa p tại mức 2-to-1 (%)'); ylabel(ax,'Speedup đo được so với MPX (lần, thang log)');
legend(ax,'Location','northwest','Box','off','FontSize',8.5);
saveFig(f, figDir, "ch5_cost_model");
end

function figAnytime(resDir, figDir)
f = newFig(15, 9.5); ax = axes(f); hold(ax,'on'); styleAx(ax); set(ax,'XScale','log');
n = 2^16; final = NaN;
for a = ["stamp","stomp","mpx_full","momp_v9"]
    fl = fullfile(resDir,'logs','exp2',sprintf('RW_s1_pNaN_n%d_m1024_%s_run1.mat',n,a));
    if ~isfile(fl), continue; end
    S = load(fl); st = algoStyle(a); final = S.algorithmDistance;
    if a == "momp_v9"
        h = S.history; t = h(:,4); d = h(:,3); ok = isfinite(d);
        stairs(ax,[t(ok); S.runtime],[d(ok); d(find(ok,1,'last'))],'Color',st.color,'LineStyle',st.line,'LineWidth',1.4,'DisplayName',st.name);
        plot(ax,t(ok),d(ok),st.marker,'Color',st.color,'MarkerFaceColor',st.color,'MarkerSize',4,'HandleVisibility','off');
    elseif a == "stamp" || a == "stomp"
        % STAMP (thứ tự ngẫu nhiên) và STOMP (thứ tự tuần tự) đều ghi bsf tạm thời qua checkpoint
        t = cellfun(@(e) e.elapsed, S.trace); d = cellfun(@(e) firstOr(e.distance), S.trace); ok = isfinite(d);
        stairs(ax,[t(ok) S.runtime],[d(ok) d(find(ok,1,'last'))],'Color',st.color,'LineStyle',st.line,'LineWidth',1.2,'DisplayName',st.name);
    else
        plot(ax,S.runtime,S.algorithmDistance,st.marker,'Color',st.color,'MarkerFaceColor',st.color,'MarkerSize',7, ...
            'DisplayName','MPX (chỉ có kết quả khi chạy xong)');
    end
end
yline(ax,final,':','Color',[0 0 0],'LineWidth',0.6,'DisplayName','Khoảng cách motif Top-1 cuối cùng');
xlabel(ax,'Thời gian từ lúc bắt đầu (giây, thang log)'); ylabel(ax,'bsf (khoảng cách ED_{z})');
legend(ax,'Location','northeast','Box','off','FontSize',8.5);
title(ax,'Random walk, n = 65.536, m = 1.024','FontWeight','normal');
saveFig(f, figDir, "ch5_anytime");
end

function v = firstOr(x)
if isempty(x), v = NaN; else, v = x(1); end
end

function figReal(resDir, figDir)
S = readT(resDir,'summary_exp7_real.csv');
D = readT(resDir,'exp7_datasets.csv');
mo = S(S.algorithm=="momp_v9",:);
[~,ord] = ismember(D.key, mo.dataset); mo = mo(ord(ord>0),:);
f = newFig(15, 12);
ax1 = subplot(2,1,1); hold(ax1,'on'); styleAx(ax1); set(ax1,'YScale','log');
x = 1:height(mo);
b = bar(ax1,x,[mo.speedup_vs_mpx mo.speedup_vs_stomp mo.speedup_vs_stamp],'grouped','EdgeColor','none');
b(1).FaceColor = algoStyle("mpx_full").color; b(2).FaceColor = algoStyle("stomp").color; b(3).FaceColor = algoStyle("stamp").color;
b(1).DisplayName = 'so với MPX'; b(2).DisplayName = 'so với STOMP'; b(3).DisplayName = 'so với STAMP';
yline(ax1,1,'k-','LineWidth',0.6,'HandleVisibility','off');
xticks(ax1,x); xticklabels(ax1,[]); ylabel(ax1,'Speedup của MOMP (lần)'); xlim(ax1,[0.5 numel(x)+0.5]);
ylim(ax1,[0.3 300]); yticks(ax1,[0.5 1 2 5 10 20 50 100 200]);
ax1.YTickLabel = cellfun(@vn, ax1.YTickLabel, 'UniformOutput', false);
legend(ax1,'Location','northoutside','Orientation','horizontal','Box','off','FontSize',8.5);
ax2 = subplot(2,1,2); hold(ax2,'on'); styleAx(ax2);
bar(ax2,x,100*mo.prune_rate,'FaceColor',algoStyle("momp_v9").color,'EdgeColor','none');
xticks(ax2,x); xticklabels(ax2,mo.dataset); xtickangle(ax2,35); ylim(ax2,[0 100]); xlim(ax2,[0.5 numel(x)+0.5]);
ylabel(ax2,'Tỷ lệ cắt tỉa (%)');
ax1.Position = [0.11 0.56 0.86 0.35]; ax2.Position = [0.11 0.17 0.86 0.30];
saveFig(f, figDir, "ch5_real");
end

function figRealMotifs(resDir, figDir)
% Cặp motif MOMP tìm được trên hai bộ ★: ECG MIT-BIH bản ghi 100 và Stator Winding.
S = readT(resDir,'summary_exp7_real.csv');
keys = ["MITDB100","STATOR"]; m = 512;
f = newFig(15, 10);
for q = 1:2
    r = S(S.dataset==keys(q) & S.algorithm=="momp_v9",:);
    [T, info] = load_star_dataset(keys(q), 2^16, 1);
    i = r.motif_i; j = r.motif_j;
    ax = subplot(2,2,2*q-1); hold(ax,'on'); styleAx(ax);
    lo = max(1,min(i,j)-2*m); hi = min(numel(T), max(i,j)+3*m);
    if hi - lo > 12*m, lo2 = max(1,i-m); hi2 = min(numel(T),i+2*m); else, lo2 = lo; hi2 = hi; end
    plot(ax,1:numel(T),T,'Color',[0.35 0.35 0.35],'LineWidth',0.4);
    plot(ax,i:i+m-1,T(i:i+m-1),'Color',[0.80 0.10 0.15],'LineWidth',1.1);
    plot(ax,j:j+m-1,T(j:j+m-1),'Color',[0.12 0.35 0.75],'LineWidth',1.1);
    xlim(ax,[1 numel(T)]); xlabel(ax,'Chỉ số mẫu'); title(ax,sprintf('(%c) %s', char('a'+2*q-2), info.label),'FontWeight','normal','FontSize',9);
    ax = subplot(2,2,2*q); hold(ax,'on'); styleAx(ax);
    plot(ax,0:m-1,motifdemo.normalize(T(i:i+m-1)),'Color',[0.80 0.10 0.15],'LineWidth',1.0,'DisplayName',sprintf('A = %d',i));
    plot(ax,0:m-1,motifdemo.normalize(T(j:j+m-1)),'Color',[0.12 0.35 0.75],'LineWidth',1.0,'DisplayName',sprintf('B = %d',j));
    xlim(ax,[0 m-1]); title(ax,vn(sprintf('(%c) chuẩn hóa Z, d = %.3f', char('a'+2*q-1), r.motif_dist)),'FontWeight','normal','FontSize',9);
    legend(ax,'Location','best','Box','off','FontSize',8);
    if ~isnan(info.fs), xlabel(ax,vn(sprintf('Vị trí trong đoạn (m = %d mẫu ≈ %.2f s)', m, m/info.fs))); else, xlabel(ax,'Vị trí trong đoạn'); end
    clear lo2 hi2
end
saveFig(f, figDir, "ch5_real_motifs");
end

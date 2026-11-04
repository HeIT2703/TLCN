function mp_distribution()
%MP_DISTRIBUTION Phân bố Matrix Profile so với khoảng cách motif (bsf) trên 10 bộ dữ liệu.
% Giải thích vì sao MOMP cắt tỉa được nhiều/ít: nếu phần lớn các vị trí có khoảng cách
% láng giềng gần nhất xa hơn hẳn bsf thì cận dưới dễ vượt bsf và cắt tỉa được.
here = fileparts(mfilename('fullpath'));
addpath(here); addpath('D:/Learning/KLCN/Code/ui'); addpath('D:/Learning/KLCN/Code/ui/integrations/MOMP');
cases = {"randomwalk",1024; "ECG",256; "EOG50",1024; "Penguin",256; "Insect",512; ...
         "Wind",512; "CinC",1024; "Stator",512; "Resp",1024; "Water",1024};
E1 = load(fullfile(here,'results','E1.mat')); E1 = E1.R;
out = struct('dataset',{},'m',{},'bsf',{},'medianRatio',{},'q10Ratio',{},'within2',{},'pruneRate',{},'P',{});
for k = 1:size(cases,1)
    ds = cases{k,1}; m = cases{k,2};
    T = load_series(ds, 1, 32768);
    [T, valid] = motifdemo.validateInput(T, m);
    T = T - T(1); a = max(abs(T)); if a > 0, T = T/a; end
    c = struct('cancelFile',"",'sink',[],'clock',tic,'last',-inf,'phase',"",'trace',{{}},'traceCompactions',0);
    motifdemo.context("set", c);
    P = mpx_v2(T, floor(m/2)+1, m, (1:numel(T))');
    P = P(valid & isfinite(P));
    bsf = min(P);
    r = E1([E1.dataset]==ds & [E1.id]=="momp_v9");
    ratio = P / max(bsf, eps);
    out(end+1) = struct('dataset',ds,'m',m,'bsf',bsf,'medianRatio',median(ratio), ...
        'q10Ratio',prctile(ratio,10),'within2',mean(ratio <= 2),'pruneRate',r.pruneRate,'P',P); %#ok<AGROW>
    fprintf('%-10s bsf=%.4f median(MP)/bsf=%.2f  P10=%.2f  frac(MP<=2bsf)=%.3f  prune=%.3f\n', ds, bsf, ...
        median(ratio), prctile(ratio,10), mean(ratio<=2), r.pruneRate);
end
save(fullfile(here,'results','MPDIST.mat'),'out');
% Hình: phân bố MP (chuẩn hóa theo bsf) cho bốn bộ dữ liệu tiêu biểu
show = ["ECG","Insect","CinC","Stator"];
f = figure('Visible','off','Color','w','Units','centimeters','Position',[1 1 16 9]);
set(f,'DefaultAxesFontName','Times New Roman','DefaultTextFontName','Times New Roman','DefaultAxesFontSize',10);
tl = tiledlayout(f,2,2,'TileSpacing','compact','Padding','compact');
names = containers.Map({'ECG','Insect','CinC','Stator'},{'ECG (MIT-BIH 100)','Insect EPG','EEG (CinC)','Stator Winding'});
for s = show
    o = out([out.dataset]==s); ax = nexttile(tl); hold(ax,'on');
    edges = linspace(0.8, 6, 53);
    histogram(ax, min(o.P/o.bsf, 6), edges, 'FaceColor', [0.165 0.471 0.839], 'EdgeColor', 'w', 'FaceAlpha', 1);
    xline(ax, 1, '-', 'bsf', 'Color', [0.92 0.41 0.20], 'LineWidth', 1.6, 'LabelVerticalAlignment','top');
    set(ax,'Box','off','TickDir','out','XColor',[0.32 0.32 0.31],'YColor',[0.32 0.32 0.31]);
    xlim(ax,[0.8 6]); ax.YTick = [];
    title(ax, sprintf('%s: cắt tỉa %.0f%%', names(char(s)), 100*o.pruneRate), 'FontWeight','normal','FontSize',9);
    if ax.Layout.Tile > 2, xlabel(ax,'Matrix Profile / khoảng cách motif (bsf)'); end
end
exportgraphics(f, fullfile(here,'figures','fig_mp_distribution.png'), 'Resolution', 220); close(f);
disp('MPDIST_DONE');
end

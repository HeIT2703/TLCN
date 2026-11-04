function plotPair(axA,axB,a,b,overlay,normalized,callback)
%PLOTPAIR Aligned comparison, with a shared scale when separating A and B.
if nargin<7,callback=[];end
if normalized,a=motifdemo.normalize(a);b=motifdemo.normalize(b);unit='z-score';else,unit='Biên độ';end
m=numel(a);values=[a(:);b(:)];limits=[min(values),max(values)];
limits=limits+[-1,1]*max(.01,.1*diff(limits));
% Keep lines and legend alive across checkpoints. Recreating these objects
% forces uiaxes to rebuild layout and can stall the realtime event pump.
saved=getappdata(axA,'motifdemoPair');
fresh=isempty(saved) || ~isgraphics(saved.a) || ~isgraphics(saved.b);
if fresh
    cla(axA);cla(axB);
    colors=motifdemo.palette();
    saved.a=line(axA,'XData',1:m,'YData',a,'Color',colors.A, ...
        'LineWidth',1.8,'DisplayName','A');
    saved.b=line(axA,'XData',1:m,'YData',b,'LineStyle','--', ...
        'Color',colors.B,'LineWidth',1.6,'DisplayName','B');
    saved.overlay=[];
end
lineA=saved.a;lineB=saved.b;
set(lineA,'XData',1:m,'YData',a);set(lineB,'XData',1:m,'YData',b);
if fresh || ~isequal(saved.overlay,overlay)
    legend(axA,'off');legend(axB,'off');
    if overlay
        lineB.Parent=axA;title(axA,'');title(axB,'');
        legend(axA,[lineA lineB],{'A','B'},'Box','off','Location','northeast','AutoUpdate','off');
    else
        lineB.Parent=axB;title(axA,'A');title(axB,'B');
    end
    saved.overlay=overlay;
end
setappdata(axA,'motifdemoPair',saved);
for ax=[axA axB]
    xlim(ax,[1 m]);ylim(ax,limits);xlabel(ax,'Vị trí trong motif');ylabel(ax,unit);
    if ~isempty(callback),ax.ButtonDownFcn=callback;end
end
if ~isempty(callback),lineA.ButtonDownFcn=callback;lineB.ButtonDownFcn=callback;end
end

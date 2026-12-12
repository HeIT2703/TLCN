function plotRaw(ax,x,y,color,style,limits,heading,callback)
%PLOTRAW One raw-amplitude motif segment against file indices.
% The line object is reused so repeated renders do not rebuild the axes.
if nargin<8,callback=[];end
saved=getappdata(ax,'motifdemoRaw');
if isempty(saved) || ~isgraphics(saved)
    cla(ax);
    saved=line(ax,'XData',x,'YData',y,'LineWidth',1.6,'Tag','card-raw');
    setappdata(ax,'motifdemoRaw',saved);
end
set(saved,'XData',x,'YData',y,'Color',color,'LineStyle',style);
xlim(ax,[x(1) max(x(1)+1,x(end))]);ylim(ax,limits);ax.XAxis.Exponent=0;
title(ax,heading,'FontWeight','normal','FontSize',10);
xlabel(ax,'Chỉ số mẫu theo file');ylabel(ax,'Biên độ gốc');
if ~isempty(callback),ax.ButtonDownFcn=callback;saved.ButtonDownFcn=callback;end
end

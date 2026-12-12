function window=algorithmHelp(root,id,visible)
%ALGORITHMHELP A readable, version-specific dialog available before a run.
if nargin<3,visible="on";end
info=motifdemo.algorithmInfo(id);
window=uifigure('Name',char("Giải thích · "+info.title), ...
    'Position',[150 90 950 720],'Color','white','Visible',visible, ...
    'Tag',char("algorithm-help-"+info.id),'UserData',info);
grid=uigridlayout(window,[3 1],'RowHeight',{62,'1x',36}, ...
    'Padding',[18 14 18 14],'RowSpacing',12,'BackgroundColor','white');
uilabel(grid,'Text',char(info.summary),'FontName','Segoe UI','FontSize',16, ...
    'FontWeight','bold','WordWrap','on');
tabs=uitabgroup(grid);
addPage(tabs,'Ý tưởng & các bước',info.steps);
addPage(tabs,'Khác biệt & tham số',[info.differences;"";"THAM SỐ VÀ HỢP ĐỒNG";info.parameters]);
addPage(tabs,'Mã gốc, chỗ sửa & giới hạn',[info.integration;"";"GIỚI HẠN KHI DIỄN GIẢI";info.limitations]);
addPage(tabs,'Tác giả & nguồn',["Tác giả bài nghiên cứu / credit nguồn:";info.author;""; ...
    "Mã nguồn: "+info.sourceFile;info.source;"";"Bài nghiên cứu:";info.paperUrl;""; ...
    "Tác giả bài báo, người duy trì kho và người viết từng helper có thể khác nhau. Xem Nguồn & tác giả để đọc credit từng file."]);
buttons=uigridlayout(grid,[1 4],'ColumnWidth',{'1x',155,155,155}, ...
    'Padding',[0 0 0 0],'BackgroundColor','white');
uilabel(buttons,'Text','Có thể đọc trước khi chạy và trong lúc tính.','FontColor',[.39 .42 .46]);
uibutton(buttons,'Text','Mở mã nguồn gốc','ButtonPushedFcn',@(~,~)open(fullfile(root,info.sourceFile)));
uibutton(buttons,'Text','Trang nguồn','ButtonPushedFcn',@(~,~)web(char(info.source),'-browser'));
uibutton(buttons,'Text','Bài nghiên cứu','ButtonPushedFcn',@(~,~)web(char(info.paperUrl),'-browser'));
end

function addPage(tabs,title,lines)
tab=uitab(tabs,'Title',title);layout=uigridlayout(tab,[1 1],'Padding',[12 12 12 12]);
% TextArea has native scrolling and selectable text without external assets.
values=strings(0,1);
for k=1:numel(lines),values=[values;string(lines(k));""];end %#ok<AGROW>
uitextarea(layout,'Editable','off','FontName','Segoe UI','FontSize',13, ...
    'Value',cellstr(values),'Tag','algorithm-help-text');
end

function fig=sourceBrowser(root,currentInfo,visible)
%SOURCEBROWSER Inspect downloaded variants without confusing them with releases.
% The caller owns the returned window: it reuses it and closes it with the app.
if nargin<3,visible="on";end
fig=uifigure('Name','Nguồn & tác giả','Position',[150 130 1120 640],'Color','white', ...
    'Visible',visible,'Tag','source-browser');
grid=uigridlayout(fig,[1 1],'Padding',[12 12 12 12],'BackgroundColor','white');
tabs=uitabgroup(grid);
current=uitab(tabs,'Title','Kết quả đang xem');
infoGrid=uigridlayout(current,[1 1]);uitextarea(infoGrid,'Value',cellstr(currentInfo), ...
    'Editable','off','FontName','Segoe UI','FontSize',13,'Tag','source-current');
library=uitab(tabs,'Title','Kho mã MATLAB');
layout=uigridlayout(library,[3 1],'RowHeight',{32,'1x',145},'BackgroundColor','white');
head=uigridlayout(layout,[1 2],'ColumnWidth',{'1x',160},'Padding',[0 0 0 0]);
uilabel(head,'Text','Ưu tiên bản mặc định → phiên bản → helper. Mã nguồn chưa tích hợp có ghi trạng thái.');
openButton=uibutton(head,'Text','Mở file đã chọn','Enable','off');
catalog=jsondecode(fileread(fullfile(root,'SOURCE_CATALOG.json')));rows=catalog.sources;
if iscell(rows),rows=[rows{:}];end
data=cell(numel(rows),5);
for k=1:numel(rows)
    data(k,:)={rows(k).family,rows(k).version,char(strjoin(string(rows(k).authors),', ')),rows(k).category,rows(k).status};
end
table=uitable(layout,'Data',data,'ColumnName',{'Nhóm','Bản mã','Nhóm tác giả / bài báo','Vai trò','Trạng thái'}, ...
    'RowName',{},'ColumnWidth',{80,200,200,100,'auto'},'Tag','source-catalog');
details=uitextarea(layout,'Editable','off','Value',{'Chọn một hàng để xem file và URL nguồn.'});
table.CellSelectionCallback=@selectSource;

datasets=uitab(tabs,'Title','Bộ dữ liệu mới');
dataGrid=uigridlayout(datasets,[1 1]);
manifest=jsondecode(fileread(fullfile(root,'SOURCES.json')));collections=manifest.dataset_collections;
values=cell(numel(collections),4);
for k=1:numel(collections)
    if iscell(collections),c=collections{k};else,c=collections(k);end
    values(k,:)={c.name,char(strjoin(string(c.creators),', ')),c.publisher,char("https://doi.org/"+string(c.doi))};
end
uitable(dataGrid,'Data',values,'ColumnName',{'Dataset','Tác giả dữ liệu','Nơi công bố','DOI'}, ...
    'ColumnWidth',{250,220,210,'auto'},'RowName',{},'Tag','dataset-credits');

    function selectSource(~,event)
        if isempty(event.Indices),return;end
        row=rows(event.Indices(1,1));
        credit=strjoin(string(row.code_authors),', ');
        if strlength(credit)==0,credit="Chưa ghi người viết riêng trong file";end
        lines=[string(row.path);"Nhóm tác giả / bài báo: "+strjoin(string(row.authors),', '); ...
            "Nguồn: "+string(row.source);"URL tải: "+string(row.download_url); ...
            "Credit mã: "+credit;string(row.code_author_note)];
        if ~isempty(row.maintainer),lines(end+1)="Người duy trì kho: "+string(row.maintainer);end
        if ~isempty(row.commit),lines(end+1)="Commit: "+string(row.commit);end
        if ~isempty(row.retrieval_note),lines(end+1)=string(row.retrieval_note);end
        details.Value=cellstr([lines;string(row.status)]);
        openButton.Enable='on';openButton.ButtonPushedFcn=@(~,~)open(fullfile(root,row.path));
    end
end

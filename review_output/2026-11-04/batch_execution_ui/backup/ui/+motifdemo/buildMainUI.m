function controls=buildMainUI(app,visible)
%BUILDMAINUI White chart-led layout; one comparison card per selected job.
app.Figure=uifigure('Name','MOMP Lab · Motif discovery', ...
    'Position',[70 70 1460 900],'Color','white','Visible',visible);
app.Figure.CloseRequestFcn=@(~,~)app.close();
app.MainGrid=uigridlayout(app.Figure,[7 1], ...
    'RowHeight',{45,62,44,0,'1x','1x',28}, ...
    'Padding',[25 14 25 12],'RowSpacing',12,'BackgroundColor','white');
header=uigridlayout(app.MainGrid,[1 4],'ColumnWidth',{'1x',180,130,110}, ...
    'Padding',[0 0 0 0],'BackgroundColor','white');
brand=uilabel(header,'Text','MOMP  Lab','FontSize',25,'FontWeight','bold','FontColor',app.Ink);
brand.Tooltip='MOMP · STAMP (MASS) · STOMP';
uilabel(header,'Text','FIXED-LENGTH MOTIF','FontSize',11,'FontColor',app.Muted);
uibutton(header,'Text','Nguồn & tác giả','ButtonPushedFcn',@(~,~)app.showSource());
app.ExportButton=uibutton(header,'Text','Xuất CSV','Enable','off','ButtonPushedFcn',@(~,~)app.exportResults());
fields=uigridlayout(app.MainGrid,[2 7], ...
    'RowHeight',{18,34},'ColumnWidth',{'1.5x',70,175,125,'1.4x',112,105}, ...
    'ColumnSpacing',12,'RowSpacing',4,'Padding',[0 0 0 0],'BackgroundColor','white');
names={'Dataset','Độ dài m','Chế độ','Thuật toán','Bản mã','',''};
for k=1:7
    label=uilabel(fields,'Text',names{k},'FontSize',11,'FontColor',app.Muted);
    label.Layout.Row=1;label.Layout.Column=k;
end
app.Dataset=uidropdown(fields,'Items',cellstr([app.DatasetCatalog.label]), ...
    'ItemsData',cellstr([app.DatasetCatalog.path]),'ValueChangedFcn',@(~,~)app.onDataset());
app.Dataset.Layout.Row=2;app.Dataset.Layout.Column=1;
app.M=uieditfield(fields,'numeric','Value',128,'Limits',[4 Inf], ...
    'RoundFractionalValues','on','ValueChangedFcn',@(~,~)app.clearResults());
app.M.Layout.Row=2;app.M.Layout.Column=2;
app.Mode=uidropdown(fields,'Items',{'Chạy đơn','Batch thuật toán','Batch phiên bản'}, ...
    'ItemsData',{'single','families','versions'},'ValueChangedFcn',@(~,~)app.onMode());
app.Mode.Layout.Row=2;app.Mode.Layout.Column=3;
app.Family=uidropdown(fields,'Items',{'MOMP','STAMP','STOMP'},'ValueChangedFcn',@(~,~)app.onFamily());
app.Family.Layout.Row=2;app.Family.Layout.Column=4;
versionBox=uigridlayout(fields,[1 2],'ColumnWidth',{'1x',28}, ...
    'Padding',[0 0 0 0],'ColumnSpacing',5,'BackgroundColor','white');
versionBox.Layout.Row=2;versionBox.Layout.Column=5;
app.Version=uidropdown(versionBox,'ValueChangedFcn',@(~,~)app.onVersion());
app.VersionHelp=uibutton(versionBox,'Text','?','FontWeight','bold', ...
    'Tag','version-help','Tooltip','Giải thích chi tiết phiên bản đang chọn', ...
    'ButtonPushedFcn',@(~,~)app.showAlgorithmHelp());
app.RunButton=uibutton(fields,'Text','▶  Chạy','BackgroundColor',app.Ink, ...
    'FontColor','white','ButtonPushedFcn',@(~,~)app.startRun());
app.RunButton.Layout.Row=2;app.RunButton.Layout.Column=6;
app.StopButton=uibutton(fields,'Text','Dừng tính','Enable','off','ButtonPushedFcn',@(~,~)app.stopRun());
app.StopButton.Layout.Row=2;app.StopButton.Layout.Column=7;
dataControls=uigridlayout(app.MainGrid,[1 14], ...
    'ColumnWidth',{30,125,25,45,25,75,95,75,40,65,35,45,70,'1x'}, ...
    'ColumnSpacing',7,'Padding',[0 5 0 5],'BackgroundColor','white');
uilabel(dataControls,'Text','Biến','FontColor',app.Muted);
app.Variable=uidropdown(dataControls,'Items',{'T'},'ValueChangedFcn',@(~,~)app.markDataDirty());
uilabel(dataControls,'Text','Cột','FontColor',app.Muted);
app.Column=uieditfield(dataControls,'numeric','Value',1,'Limits',[1 Inf], ...
    'RoundFractionalValues','on','ValueChangedFcn',@(~,~)app.markDataDirty());
uilabel(dataControls,'Text','Từ','FontColor',app.Muted);
app.First=uieditfield(dataControls,'numeric','Value',1,'Limits',[1 Inf], ...
    'RoundFractionalValues','on','ValueChangedFcn',@(~,~)app.markDataDirty());
uilabel(dataControls,'Text','n (0 = tất cả)','FontColor',app.Muted,'FontSize',11);
app.Count=uieditfield(dataControls,'numeric','Value',4096,'Limits',[0 Inf], ...
    'RoundFractionalValues','on','ValueChangedFcn',@(~,~)app.markDataDirty());
uilabel(dataControls,'Text','Seed','FontColor',app.Muted,'FontSize',11);
app.Seed=uieditfield(dataControls,'numeric','Value',21,'Limits',[0 2^32-1],'RoundFractionalValues','on');
uilabel(dataControls,'Text','Lặp','FontColor',app.Muted,'FontSize',11);
app.Repeats=uieditfield(dataControls,'numeric','Value',1,'Limits',[1 20],'RoundFractionalValues','on');
app.LoadButton=uibutton(dataControls,'Text','Nạp','ButtonPushedFcn',@(~,~)app.loadData());
app.DataInfo=uilabel(dataControls,'Text','','FontSize',11,'FontColor',app.Muted);
app.BatchGrid=uigridlayout(app.MainGrid,[1 2],'ColumnWidth',{200,'1x'}, ...
    'Padding',[0 0 0 0],'BackgroundColor','white','Visible','off');
app.BatchLabel=uilabel(app.BatchGrid,'Text','Các bản sẽ chạy','FontSize',12,'FontColor',app.Muted);
app.Plan=uigridlayout(app.BatchGrid,[2 4],'RowHeight',{19,31}, ...
    'ColumnWidth',{'1x','1x','1x','1x'},'Padding',[0 0 0 0], ...
    'RowSpacing',4,'ColumnSpacing',14,'BackgroundColor','white');

overview=uigridlayout(app.MainGrid,[4 1],'RowHeight',{30,'1x',18,18}, ...
    'Padding',[0 0 0 0],'RowSpacing',4,'BackgroundColor','white');overview.Layout.Row=5;
bar=uigridlayout(overview,[1 10], ...
    'ColumnWidth',{'1x',100,60,75,48,85,100,95,60,60}, ...
    'ColumnSpacing',8,'Padding',[0 0 0 0],'BackgroundColor','white');
uilabel(bar,'Text','Chuỗi thời gian','FontSize',16,'FontWeight','bold','FontColor',app.Ink);
app.StreamToggle=uicheckbox(bar,'Text','Streaming','Value',false, ...
    'ValueChangedFcn',@(~,~)app.onStreamToggle());
app.StreamToggle.Tooltip='Chỉ Chạy đơn. Phát lần lượt từng mẫu và tìm motif trên toàn bộ dữ liệu đã nhận.';
uilabel(bar,'Text','Nhịp (s)','FontSize',11,'FontColor',app.Muted);
app.StreamInterval=uieditfield(bar,'numeric','Value',.5,'Limits',[.01 Inf],'Enable','off');
app.StreamInterval.Tooltip='Thời gian giữa hai phần tử dataset; mặc định 0,5 s/mẫu. Chỉnh trước khi Chạy, không đổi sampling rate gốc.';
uilabel(bar,'Text','Cửa sổ','FontSize',11,'FontColor',app.Muted);
app.WindowSize=uieditfield(bar,'numeric','Value',1024,'Limits',[4 Inf], ...
    'RoundFractionalValues','on','ValueChangedFcn',@(~,~)app.changeWindow());
app.WindowSize.Tooltip='Số mẫu hiển thị; không thay đổi dataset dùng để tìm motif.';
app.OverviewName=uilabel(bar,'Text','Chưa chạy','FontSize',11,'FontColor',app.Muted);
app.ViewState=uilabel(bar,'Text','Xem trước','FontSize',11,'FontColor',app.Muted);
app.ToA=uibutton(bar,'Text','Tới A','Enable','off','ButtonPushedFcn',@(~,~)app.goToMotif(1));
app.ToB=uibutton(bar,'Text','Tới B','Enable','off','ButtonPushedFcn',@(~,~)app.goToMotif(2));
app.OverviewAxes=uiaxes(overview);app.styleAxes(app.OverviewAxes);
xlabel(app.OverviewAxes,'Chỉ số mẫu theo file');ylabel(app.OverviewAxes,'Biên độ');
disableDefaultInteractivity(app.OverviewAxes);app.OverviewAxes.Toolbar.Visible='off';
app.ViewSlider=uislider(overview,'Limits',[1 2],'Value',1,'MajorTicks',[], ...
    'MinorTicks',[],'Enable','off','ValueChangingFcn',@(~,e)app.moveView(e.Value), ...
    'ValueChangedFcn',@(~,e)app.moveView(e.Value));
app.ViewSlider.Tooltip='Kéo xem lại dữ liệu đã nhận sau khi phiên tính kết thúc hoặc đã dừng.';
app.ViewRange=uilabel(overview,'Text','','FontSize',11,'FontColor',app.Muted);

comparisons=uigridlayout(app.MainGrid,[2 1],'RowHeight',{28,'1x'}, ...
    'Padding',[0 0 0 0],'RowSpacing',6,'BackgroundColor','white');comparisons.Layout.Row=6;
toggles=uigridlayout(comparisons,[1 3],'ColumnWidth',{'1x',120,115}, ...
    'Padding',[0 0 0 0],'BackgroundColor','white');
uilabel(toggles,'Text','So sánh motif · bấm biểu đồ để xem các bước', ...
    'FontSize',14,'FontWeight','bold','FontColor',app.Ink);
app.Overlay=uicheckbox(toggles,'Text','Chồng A/B','Value',true,'ValueChangedFcn',@(~,~)app.plotMotifs());
app.Normalized=uicheckbox(toggles,'Text','Z-normalize','Value',true,'ValueChangedFcn',@(~,~)app.plotMotifs());
app.Normalized.Tooltip='Đổi cách vẽ so sánh; phép tìm motif luôn dùng z-normalize.';
app.Cards=uigridlayout(comparisons,[1 1],'Padding',[0 0 0 0], ...
    'ColumnSpacing',15,'BackgroundColor','white');
app.Status=uilabel(app.MainGrid,'Text','Sẵn sàng','FontSize',12,'FontColor',app.Muted);app.Status.Layout.Row=7;
controls={app.Dataset,app.Variable,app.Column,app.First,app.Count,app.M, ...
    app.Seed,app.Repeats,app.Mode,app.Family,app.Version,app.LoadButton,app.StreamToggle,app.StreamInterval,app.WindowSize};
end

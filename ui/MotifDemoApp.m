classdef MotifDemoApp < handle
    %MOTIFDEMOAPP Native MATLAB fixed-length motif research demonstration.
    % A separate MATLAB process computes each sequential batch. The UI timer
    % consumes actual progress events and remains responsive during computation.
    properties
        Root
        Figure
        Dataset
        Variable
        Column
        First
        Count
        M
        Seed
        Repeats
        Mode
        Family
        Version
        VersionHelp
        HelpWindows = {}
        Plan
        PlanChecks = {}
        PlanVersions = {}
        PlanIds = strings(0)
        BatchLabel
        RunButton
        StopButton
        LoadButton
        ExportButton
        Overlay
        Normalized
        OverviewAxes
        OverviewName
        OverviewPair = []
        SelectionBoxes = gobjects(0)
        StreamToggle
        StreamInterval
        StreamTimer = []
        Streaming = false
        RealtimeMode = false
        StreamEpoch = NaN
        ReceivedCount = 0
        PlaybackInterval = .5
        RunSource = []
        StreamErrors = {}
        WindowSize
        ViewSlider
        ViewStart = 1
        ViewState
        ViewRange
        CanBrowse = false
        ToA
        ToB
        Cards
        CardAxesA = {}
        CardAxesB = {}
        CardPlots = {}
        CardTitles = {}
        CardButtons = {}
        CardHelpButtons = {}
        CardPairs = {}
        CardMetrics = {}
        CardStatuses = {}
        LiveResults = {}
        Details = {}
        Status
        DataInfo
        MainGrid
        BatchGrid
        Catalog
        DatasetCatalog
        T = []
        Metadata = struct
        CurrentResult = struct
        Results = {}
        JobIds = strings(0)
        RunFolder = ""
        Process = []
        PollTimer = []
        EventCount = 0
        Running = false
        RunClock
        RunData = []
        RunMetadata = struct
        LastProgress = struct
        Closing = false
    end
    properties (Constant)
        Ink = [.13 .15 .18]
        Muted = [.39 .42 .46]
        Red = [.85 .16 .24]
        RedB = [.59 .12 .23]
    end
    properties (Access=private)
        Controls = {}
        RunLength = 128
        Updating = false
        PendingStops = 0
        PendingRefresh = false
        PendingOverview = false
        PendingDetail = NaN
        PendingClose = false
        OverviewLine = gobjects(0)
        OverviewMotifs = gobjects(0)
        OverviewLabels = gobjects(0)
        StreamTip = gobjects(0)
        CardRenderKeys = {}
        ViewRangeNow = [1 1]
        PreviewWindow = 1024
        PendingFinish = ""
        StreamYLimits = []
        LastEventPoll = -Inf
    end
    methods
        function app=MotifDemoApp(root,options)
            arguments
                root
                options.Visible (1,1) string = "on"
            end
            app.Root=char(root);app.Catalog=motifdemo.catalog();
            app.DatasetCatalog=motifdemo.datasets(root);
            app.buildUI(options.Visible);
            app.onFamily();app.onDataset();
            app.loadData();
        end

        function buildUI(app,visible)
            app.Controls=motifdemo.buildMainUI(app,visible);
        end

        function styleAxes(app,ax)
            ax.Color=[1 1 1];ax.FontName='Segoe UI';ax.FontSize=11;
            ax.XColor=app.Muted;ax.YColor=app.Muted;
            ax.Box='off';ax.XGrid='off';ax.YGrid='on';ax.GridAlpha=.09;
            ax.TickDir='out';ax.TitleFontWeight='normal';
        end

        function onDataset(app)
            if app.Running,return;end
            entry=app.DatasetCatalog([app.DatasetCatalog.path]==string(app.Dataset.Value));
            if entry.path=="synthetic"
                app.Variable.Items={'T'};app.Variable.Value='T';app.Variable.Enable='off';
            else
                [~,~,ext]=fileparts(entry.path);
                if strcmpi(ext,'.mat')
                    info=whos('-file',fullfile(app.Root,entry.path));
                    % WHOS returns a column struct for multi-variable v7.3 files.
                    % Keep both masks as rows to avoid implicit NxN expansion.
                    info=reshape(info,1,[]);
                    valid=ismember({info.class},{'double','single','int32','int16','uint8','uint16','uint32','int64','uint64','int8'}) & ...
                        arrayfun(@(s)numel(s.size)==2 && prod(s.size)>1,info);
                    names={info(valid).name};
                    if ~isempty(entry.allowedVariables)
                        names=names(ismember(string(names),entry.allowedVariables));
                    end
                    if isempty(names),names={'(không có mảng số)'};end
                    app.Variable.Items=names;app.Variable.Value=names{1};app.Variable.Enable='on';
                    if ismember(entry.defaultVariable,string(names)),app.Variable.Value=char(entry.defaultVariable);end
                else
                    app.Variable.Items={'(text)'};app.Variable.Value='(text)';app.Variable.Enable='off';
                end
            end
            app.First.Value=entry.suggestedFirst;app.Column.Value=entry.defaultColumn;
            app.Column.Tooltip='Chọn một kênh tín hiệu';
            if ~isempty(entry.channels)
                labels=compose('%d: %s (%s)',(1:numel(entry.channels))',entry.channels(:),entry.units(:));
                app.Column.Tooltip=char(strjoin(labels,newline));
            end
            app.M.Tooltip='Độ dài motif do người dùng chọn';
            if ~isempty(entry.suggestedM)
                app.M.Tooltip=char("Gợi ý theo sampling của bộ dữ liệu: "+strjoin(string(entry.suggestedM),", ")+". Không phải nhãn motif có sẵn.");
            end
            app.Dataset.Tooltip=char(entry.source);app.markDataDirty();
        end

        function markDataDirty(app)
            app.T=[];app.Metadata=struct;app.clearResults();
            app.DataInfo.Text='Nhấn Nạp hoặc Chạy để đọc đoạn đã chọn';
            cla(app.OverviewAxes);app.Status.Text='Lựa chọn dữ liệu đã thay đổi';
        end

        function ok=loadData(app)
            ok=false;
            try
                app.Status.Text='Đang nạp dữ liệu…';drawnow;
                entry=app.DatasetCatalog([app.DatasetCatalog.path]==string(app.Dataset.Value));
                [app.T,app.Metadata]=motifdemo.loadDataset(app.Root,entry,string(app.Variable.Value), ...
                    app.Column.Value,app.First.Value,app.Count.Value);
                app.clearResults();
                if app.StreamToggle.Value,app.WindowSize.Value=min(64,numel(app.T));
                else,app.WindowSize.Value=min(numel(app.T),max(2*app.M.Value,min(1024,ceil(numel(app.T)/3))));end
                app.drawOverview([]);
                app.DataInfo.Text=sprintf('%d:%d / %d mẫu',app.Metadata.first,app.Metadata.last,app.Metadata.originalN);
                if isfield(app.Metadata,'channelName')
                    app.DataInfo.Text=app.DataInfo.Text+" · "+app.Metadata.channelName;
                end
                app.DataInfo.Tooltip=char(entry.path);
                app.Status.Text='Sẵn sàng · z-normalize từng đoạn · exclusion = floor(m/2)';
                missing=sum(~isfinite(app.T));
                if missing>0
                    app.Status.Text=sprintf('Đoạn đã chọn có %d mẫu NaN/Inf · chọn đoạn hữu hạn trước khi Chạy; dữ liệu được giữ nguyên.',missing);
                end
                ok=true;
            catch exception
                app.T=[];app.Status.Text=exception.message;
                uialert(app.Figure,exception.message,'Không nạp được dữ liệu');
            end
        end

        function onFamily(app)
            entries=app.Catalog([app.Catalog.family]==string(app.Family.Value) & [app.Catalog.enabled]);
            app.Version.Items=cellstr([entries.version]);app.Version.ItemsData=cellstr([entries.id]);
            preferred=find([entries.default],1);if isempty(preferred),preferred=1;end
            app.Version.Value=char(entries(preferred).id);app.onMode();
        end

        function onVersion(app)
            app.clearResults();
            entry=app.Catalog([app.Catalog.id]==string(app.Version.Value));
            app.Version.Tooltip=char(entry.note);
        end

        function onMode(app)
            mode=string(app.Mode.Value);
            if mode=="single"
                app.MainGrid.RowHeight{4}=0;app.BatchGrid.Visible='off';app.Version.Enable='on';app.Family.Enable='on';
                app.StreamToggle.Enable='on';
            else
                if app.StreamToggle.Value
                    app.StreamToggle.Value=false;app.WindowSize.Value=app.PreviewWindow;
                end
                app.StreamToggle.Enable='off';
                app.MainGrid.RowHeight{4}=56;app.BatchGrid.Visible='on';app.Version.Enable='off';
                delete(app.Plan.Children);app.PlanChecks={};app.PlanVersions={};
                if mode=="versions"
                    entries=app.Catalog([app.Catalog.enabled] & [app.Catalog.family]==string(app.Family.Value));
                    columns=min(4,numel(entries));rows=ceil(numel(entries)/columns);
                    app.Plan.ColumnWidth=repmat({'1x'},1,columns);
                    app.Plan.RowHeight=repmat({30},1,rows);
                    % Keep the execution label/help visible for a one-row batch.
                    app.MainGrid.RowHeight{4}=max(56,rows*34+4);
                    app.PlanIds=[entries.id];app.Family.Enable='on';
                    app.BatchLabel.Text='Các phiên bản sẽ chạy';
                    for k=1:numel(entries)
                        choice=uigridlayout(app.Plan,[1 2],'ColumnWidth',{'1x',26}, ...
                            'Padding',[0 0 0 0],'ColumnSpacing',4,'BackgroundColor','white');
                        choice.Layout.Row=ceil(k/columns);choice.Layout.Column=mod(k-1,columns)+1;
                        box=uicheckbox(choice,'Text',char(entries(k).version),'Value',true, ...
                            'ValueChangedFcn',@(~,~)app.clearResults());
                        app.PlanChecks{k}=box;id=entries(k).id;
                        uibutton(choice,'Text','?','FontWeight','bold', ...
                            'Tag',char("variant-help-"+id),'Tooltip','Giải thích bản mã này', ...
                            'ButtonPushedFcn',@(~,~)app.showAlgorithmHelp(id));
                    end
                else
                    families=["MOMP","STAMP","STOMP"];app.Family.Enable='off';
                    app.Plan.ColumnWidth=repmat({'1x'},1,numel(families));
                    app.Plan.RowHeight={19,31};
                    app.BatchLabel.Text='Các thuật toán sẽ chạy';
                    for k=1:numel(families)
                        entries=app.Catalog([app.Catalog.enabled] & [app.Catalog.family]==families(k));
                        box=uicheckbox(app.Plan,'Text',char(families(k)),'Value',true, ...
                            'ValueChangedFcn',@(~,~)app.clearResults());
                        box.Layout.Row=1;box.Layout.Column=k;app.PlanChecks{k}=box;
                        choice=uigridlayout(app.Plan,[1 2],'ColumnWidth',{'1x',26}, ...
                            'Padding',[0 0 0 0],'ColumnSpacing',4,'BackgroundColor','white');
                        choice.Layout.Row=2;choice.Layout.Column=k;
                        picker=uidropdown(choice,'Items',cellstr([entries.version]), ...
                            'ItemsData',cellstr([entries.id]),'Value',char(entries(find([entries.default],1)).id), ...
                            'ValueChangedFcn',@(~,~)app.clearResults());
                        app.PlanVersions{k}=picker;
                        uibutton(choice,'Text','?','FontWeight','bold', ...
                            'Tag',char("family-help-"+families(k)),'Tooltip','Giải thích bản đang chọn của nhóm', ...
                            'ButtonPushedFcn',@(~,~)app.showAlgorithmHelp(string(picker.Value)));
                    end
                end
            end
            app.StreamInterval.Enable='off';
            if mode=="single" && app.StreamToggle.Value,app.StreamInterval.Enable='on';end
            entry=app.Catalog([app.Catalog.id]==string(app.Version.Value));
            app.Version.Tooltip=char(entry.note);
            app.clearResults();
        end

        function onStreamToggle(app)
            if app.Running,return;end
            if string(app.Mode.Value)~="single",app.StreamToggle.Value=false;end
            if app.StreamToggle.Value
                app.PreviewWindow=app.WindowSize.Value;app.WindowSize.Value=64;
                app.StreamInterval.Enable='on';
            else
                app.WindowSize.Value=app.PreviewWindow;app.StreamInterval.Enable='off';
            end
            app.clearResults();
        end

        function clearResults(app)
            if app.Running,return;end
            app.stopStream();app.closeDetails();app.CanBrowse=false;app.ViewStart=1;
            app.RealtimeMode=false;app.StreamEpoch=NaN;app.ReceivedCount=0;
            app.StreamYLimits=[];app.ViewRangeNow=[1 1];app.PendingFinish="";
            app.PendingOverview=false;
            app.RunSource=[];app.StreamErrors={};
            app.Results={};app.LiveResults={};app.CurrentResult=struct;app.JobIds=strings(0);
            app.LastProgress=struct;app.RunData=[];app.RunMetadata=struct;app.OverviewPair=[];
            app.ExportButton.Enable='off';app.OverviewName.Text='Chưa chạy';
            % Completion/export messages belong to the results being cleared.
            app.Status.Text='Chưa chạy · lựa chọn hiện tại chưa có kết quả';
            app.createCards();app.updateNavigation();
            if ~isempty(app.T),app.drawOverview([]);end
        end

        function ids=selectedJobs(app)
            mode=string(app.Mode.Value);
            if mode=="single",ids=string(app.Version.Value);
            else
                selected=cellfun(@(c)c.Value,app.PlanChecks);
                if mode=="families"
                    values=cellfun(@(c)string(c.Value),app.PlanVersions);ids=values(selected);
                else,ids=app.PlanIds(selected);end
            end
            if isempty(ids),error('motifdemo:Selection','Chọn ít nhất một bản mã.');end
            if string(app.Mode.Value)=="families"
                entries=app.Catalog(ismember([app.Catalog.id],ids));
                if numel(unique([entries.family]))~=numel(entries)
                    error('motifdemo:Selection','Batch thuật toán: chọn một bản cho mỗi nhóm. Dùng Batch phiên bản để so các bản cùng nhóm.');
                end
            end
        end

        function startRun(app)
            if app.Running,return;end
            try
                ids=app.selectedJobs();
                if app.StreamToggle.Value && (string(app.Mode.Value)~="single" || numel(ids)~=1)
                    error('motifdemo:StreamSingle','Streaming chỉ hỗ trợ chế độ Chạy đơn với một bản mã.');
                end
                if isempty(app.T) && ~app.loadData(),return;end
                motifdemo.validateInput(app.T,app.M.Value);
                app.clearResults();app.JobIds=ids;app.Results=cell(1,numel(ids));
                app.RunData=app.T;app.RunMetadata=app.Metadata;app.RunLength=app.M.Value;
                app.RealtimeMode=app.StreamToggle.Value;app.RunSource=app.T;
                app.PlaybackInterval=app.StreamInterval.Value;app.StreamErrors=cell(1,numel(ids));
                if app.RealtimeMode
                    app.RunData=app.RunSource(1:0);app.RunMetadata.n=0;app.RunMetadata.last=app.RunMetadata.first-1;
                end
                runRoot=fullfile(app.Root,'results');if ~isfolder(runRoot),mkdir(runRoot);end
                app.RunFolder=string(tempname(runRoot));mkdir(app.RunFolder);
                T=app.RunSource;meta=app.Metadata; %#ok<NASGU>
                save(fullfile(app.RunFolder,'input.mat'),'T','meta','-v7.3');
                config=struct('root',app.Root,'ids',ids,'m',app.RunLength,'seed',app.Seed.Value,'repeats',app.Repeats.Value);
                config.executionMode="batch";config.streamInterval=app.PlaybackInterval;
                if app.RealtimeMode,config.executionMode="realtime";end
                configPath=fullfile(app.RunFolder,'run.json');
                fid=fopen(configPath,'w','n','UTF-8');
                if fid<0,error('motifdemo:IO','Không ghi được cấu hình.');end
                fprintf(fid,'%s',jsonencode(config));fclose(fid);
                command=sprintf("addpath('%s'); motifdemo.batchWorker('%s');", ...
                    strrep(fullfile(app.Root,'ui'),"'","''"),strrep(configPath,"'","''"));
                app.Process=motifdemo.WorkerProcess(command,fullfile(app.RunFolder,'matlab.log'));
                app.Running=true;app.RunClock=tic;app.EventCount=0;
                app.LastProgress=struct;app.setBusy(true);
                app.LastEventPoll=-Inf;
                app.Status.Text='Khởi động phiên MATLAB tính toán · thời gian này không tính vào runtime';
                app.refreshResults();
                app.drawOverview([]);
                period=.3;if app.RealtimeMode,period=.05;end
                app.PollTimer=timer('ExecutionMode','fixedRate','Period',period,'BusyMode','drop', ...
                    'TimerFcn',@(~,~)app.poll(false),'ErrorFcn',@(~,event)app.timerFailed(event));
                start(app.PollTimer);
            catch exception
                app.terminateWorker();
                app.stopStream();app.Running=false;app.setBusy(false);app.Status.Text=exception.message;
                uialert(app.Figure,exception.message,'Không bắt đầu được');
            end
        end

        function setBusy(app,busy)
            value='on';if busy,value='off';end
            for k=1:numel(app.Controls),app.Controls{k}.Enable=value;end
            for k=1:numel(app.PlanChecks),app.PlanChecks{k}.Enable=value;end
            for k=1:numel(app.PlanVersions),app.PlanVersions{k}.Enable=value;end
            app.RunButton.Enable=value;
            if busy
                app.StopButton.Enable='on';app.StopButton.Text='Dừng tính';app.ExportButton.Enable='off';
                if app.RealtimeMode,app.StopButton.Text='Dừng stream';end
            else
                app.StopButton.Enable='off';
                if string(app.Mode.Value)~="single",app.Version.Enable='off';end
                app.StreamToggle.Enable='off';app.StreamInterval.Enable='off';
                if string(app.Mode.Value)=="single"
                    app.StreamToggle.Enable='on';
                    if app.StreamToggle.Value,app.StreamInterval.Enable='on';end
                end
                if string(app.Mode.Value)=="families",app.Family.Enable='off';end
                [~,~,ext]=fileparts(app.Dataset.Value);
                if string(app.Dataset.Value)=="synthetic" || ~strcmpi(ext,'.mat'),app.Variable.Enable='off';end
                if any(cellfun(@(r)~isempty(r) && string(r.status)=="completed",app.Results)),app.ExportButton.Enable='on';end
            end
            app.updateNavigation();
        end

        function stopRun(app)
            if ~app.Running,return;end
            if app.Updating,app.PendingStops=app.PendingStops+1;return;end
            app.Updating=true;cleanup=onCleanup(@()app.endUpdate());
            file=fullfile(app.RunFolder,'cancel');
            if ~isfile(file)
                fclose(fopen(file,'w'));
                % Publish cancellation before rendering the frozen prefix;
                % otherwise the worker could begin another streaming round
                % while those graphics calls are still yielding callbacks.
                if app.RealtimeMode && app.Streaming,app.streamTick();app.stopStream();end
                if strlength(app.PendingFinish)>0
                    app.finishRun('Đã dừng streaming · giữ kết quả hoàn tất gần nhất');return;
                end
                app.StopButton.Text='Buộc dừng';
                app.Status.Text='Đã yêu cầu dừng · chờ điểm kiểm tra tiếp theo';
            else
                app.terminateWorker();
                app.finishRun('Đã buộc dừng phiên tính toán; kết quả chưa xong không được ghi exact.');
            end
        end

        function poll(app,force)
            if nargin<2,force=true;end
            if app.Closing || ~app.Running || app.Updating,return;end
            app.Updating=true;cleanup=onCleanup(@()app.endUpdate());
            now=motifdemo.utcSeconds();
            if app.Streaming
                app.streamTick();
                [app.ViewRangeNow,~]=motifdemo.streamViewport(app.ReceivedCount, ...
                    round(app.WindowSize.Value),now-app.StreamEpoch,app.PlaybackInterval);
                app.ViewStart=app.ViewRangeNow(1);
                app.PendingOverview=true;
                if strlength(app.PendingFinish)>0 && app.ViewRangeNow(2)>=numel(app.RunSource)
                    app.finishRun(app.PendingFinish);return;
                end
            end
            % Animation and ingestion share one timer. Disk/process polling
            % stays at 4 Hz instead of being repeated at every visual frame.
            if ~force && now-app.LastEventPoll<.25,return;end
            app.LastEventPoll=now;
            % Observe exit before reading the log. If the worker exits while
            % plots render, its final records belong to the next poll, not an
            % early finish based on the older snapshot we just consumed.
            exited=~app.Process.isAlive();
            file=fullfile(app.RunFolder,'progress.jsonl');
            if isfile(file)
                raw=fileread(file);lines=regexp(raw,'\n','split');
                % A writer may be mid-line. Only complete newline-terminated records count.
                count=numel(lines)-1;
                for k=app.EventCount+1:count
                    event=jsondecode(lines{k});app.consumeEvent(event);
                    if ~app.Running,break;end
                end
                app.EventCount=count;
            end
            if app.Running && exited && strlength(app.PendingFinish)==0
                code=app.Process.exitValue();
                app.finishRun(sprintf('Phiên tính toán đã kết thúc (exit %d). Xem matlab.log nếu chưa có kết quả.',code));
            elseif app.Running && isempty(fieldnames(app.LastProgress)) && ~isfinite(app.StreamEpoch)
                app.Status.Text=sprintf('Khởi động MATLAB · %.0f s · tách khỏi runtime thuật toán',toc(app.RunClock));
            end
        end

        function consumeEvent(app,event)
            switch string(event.kind)
                case "ready"
                    app.Status.Text='Dữ liệu sẵn sàng · bắt đầu batch tuần tự';
                    if app.RealtimeMode,app.Status.Text='Dữ liệu sẵn sàng · khởi động streaming';end
                case "stream_start"
                    app.StreamEpoch=event.epoch;app.startStream();
                    app.Status.Text=sprintf('Streaming · 1 mẫu mỗi %g s · tìm motif trên toàn bộ dữ liệu đã nhận',app.PlaybackInterval);
                case "stream_waiting"
                    if app.Streaming,app.receiveThrough(event.n);end
                    app.Status.Text=char(event.message);
                    for k=1:numel(app.CardStatuses),app.CardStatuses{k}.Text='Đang thu thập dữ liệu';end
                case "started"
                    app.CardStatuses{event.job}.Text='Đang tính…';
                    app.Status.Text=sprintf('Đang chạy %s · job %d/%d',event.id,event.job,numel(app.JobIds));
                    if app.RealtimeMode
                        if app.Streaming,app.receiveThrough(event.n);end
                        app.StreamErrors{event.job}=[];
                        app.CardStatuses{event.job}.Text=sprintf('Đang tính trên %d mẫu · nhịp %d',event.n,event.streamTick);
                        app.CardStatuses{event.job}.Tooltip=app.CardStatuses{event.job}.Text;
                    end
                case "progress"
                    app.LastProgress=event;
                    app.Status.Text=sprintf('%s · %d/%d · %.2f s · lần %d',event.phase,event.done,event.total,event.elapsed,event.repeat);
                    if numel(event.pair)==2 && isfinite(event.distance) && all(event.pair>=1) && ...
                            all(event.pair<=numel(app.RunData)-app.RunLength+1) && diff(sort(event.pair))>floor(app.RunLength/2)
                        r=struct('id',app.JobIds(event.job),'pair',event.pair(:)','m',app.RunLength, ...
                            'status',"partial",'distance',event.distance);
                        entry=app.Catalog([app.Catalog.id]==r.id);
                        r.family=entry.family;r.version=entry.version;r.elapsed=event.elapsed;
                        if app.RealtimeMode
                            r.n=event.n;r.streamTick=event.streamTick;
                            r.streamSnapshotAt=event.streamSnapshotAt;r.executionMode="realtime";
                        end
                        app.LiveResults{event.job}=r;app.CurrentResult=r;
                        if app.RealtimeMode
                            app.OverviewPair=r.pair;app.PendingRefresh=true;
                        else
                            app.drawOverview(r.pair);app.renderCard(event.job,r);
                        end
                        app.OverviewName.Text=char(entry.family+" · tạm thời");
                    end
                case "result"
                    file=fullfile(app.RunFolder,sprintf('job_%03d.mat',event.job));
                    if isfield(event,'file'),file=fullfile(app.RunFolder,event.file);end
                    saved=load(file,'result');app.Results{event.job}=saved.result;
                    app.LiveResults{event.job}=[];
                    if app.RealtimeMode,app.PendingRefresh=true;else,app.refreshResults();end
                    if string(saved.result.status)=="completed",app.showResult(event.job);end
                case "frame_error"
                    app.StreamErrors{event.job}=string(event.message);app.LiveResults{event.job}=[];
                    if isempty(app.Results{event.job})
                        entry=app.Catalog([app.Catalog.id]==app.JobIds(event.job));
                        app.Results{event.job}=struct('id',entry.id,'family',entry.family,'version',entry.version, ...
                            'status',string(event.status),'exact',false,'runtime',NaN,'message',string(event.message));
                    end
                    if app.RealtimeMode,app.PendingRefresh=true;else,app.refreshResults();end
                    app.CardStatuses{event.job}.Tooltip=char(event.message);
                    app.Status.Text=sprintf('%s · nhịp %d · %s',app.JobIds(event.job),event.streamTick,event.message);
                case "finished"
                    if event.cancelled
                        app.finishRun('Đã dừng · chỉ các job hoàn tất được so sánh');
                    elseif app.RealtimeMode
                        app.receiveThrough(event.n);
                        message=sprintf('Hoàn tất streaming · %d/%d mẫu · runtime là phần tính từng lượt',app.ReceivedCount,numel(app.RunSource));
                        if app.Streaming && app.ViewRangeNow(2)<numel(app.RunSource)
                            app.PendingFinish=string(message);
                        else
                            app.finishRun(message);
                        end
                    else
                        app.finishRun('Hoàn tất · runtime là phần tính thuật toán · kết quả đã lưu');
                    end
                case "fatal"
                    app.finishRun("Lỗi worker: "+string(event.message));
            end
        end

        function timerFailed(app,event)
            message="Lỗi đọc tiến trình";
            if isfield(event.Data,'message'),message=string(event.Data.message);end
            app.terminateWorker();
            app.finishRun(message);
        end

        function finishRun(app,message)
            app.stopStream();
            app.PendingFinish="";
            app.Running=false;app.CanBrowse=true;
            if ~isempty(app.PollTimer) && isvalid(app.PollTimer),stop(app.PollTimer);delete(app.PollTimer);end
            app.PollTimer=[];app.setBusy(false);app.Status.Text=char(message);
            for k=1:numel(app.Results)
                if isempty(app.Results{k})
                    entry=app.Catalog([app.Catalog.id]==app.JobIds(k));
                    app.Results{k}=struct('id',entry.id,'family',entry.family,'version',entry.version, ...
                        'status',"not_completed",'runtime',NaN,'exact',false,'message',string(message));
                end
            end
            app.refreshResults();
            complete=find(cellfun(@(r)string(r.status)=="completed",app.Results));
            if ~isempty(complete)
                app.ExportButton.Enable='on';app.showResult(complete(1));
            else
                app.CurrentResult=struct;app.OverviewName.Text='Chưa có kết quả';app.drawOverview([]);
            end
            app.updateNavigation();
        end

        function createCards(app)
            delete(app.Cards.Children);
            app.CardAxesA={};app.CardAxesB={};app.CardPlots={};app.CardTitles={};
            app.CardButtons={};app.CardPairs={};app.CardMetrics={};app.CardStatuses={};
            app.CardHelpButtons={};app.Cards.RowHeight={'1x'};app.Cards.Scrollable='off';
            app.CardRenderKeys={};
            if isempty(app.JobIds)
                app.Cards.ColumnWidth={'1x'};
                uilabel(app.Cards,'Text','Chọn thuật toán rồi Chạy để xem cặp motif', ...
                    'HorizontalAlignment','center','FontColor',app.Muted);return;
            end
            columns=min(3,numel(app.JobIds));rows=ceil(numel(app.JobIds)/columns);
            app.Cards.ColumnWidth=repmat({'1x'},1,columns);
            if rows>1
                app.Cards.RowHeight=repmat({240},1,rows);app.Cards.Scrollable='on';
            end
            for k=1:numel(app.JobIds)
                entry=app.Catalog([app.Catalog.id]==app.JobIds(k));
                panel=uipanel(app.Cards,'BackgroundColor','white','BorderType','line', ...
                    'HighlightColor',[.87 .89 .91]);
                panel.Layout.Row=ceil(k/columns);panel.Layout.Column=mod(k-1,columns)+1;
                grid=uigridlayout(panel,[5 1],'RowHeight',{27,18,'1x',20,18}, ...
                    'Padding',[10 6 10 6],'RowSpacing',2,'BackgroundColor','white');
                head=uigridlayout(grid,[1 3],'ColumnWidth',{'1x',25,62}, ...
                    'Padding',[0 0 0 0],'BackgroundColor','white');
                app.CardTitles{k}=uilabel(head,'Text',char(entry.family+" · "+erase(entry.version," · tích hợp")), ...
                    'FontSize',13,'FontWeight','bold','FontColor',app.Ink);
                app.CardTitles{k}.Tooltip=char(entry.version);
                id=entry.id;
                app.CardHelpButtons{k}=uibutton(head,'Text','?','FontWeight','bold', ...
                    'Tag',char("card-help-"+id),'Tooltip','Giải thích phiên bản của kết quả này', ...
                    'ButtonPushedFcn',@(~,~)app.showAlgorithmHelp(id));
                app.CardButtons{k}=uibutton(head,'Text','Chi tiết','Enable','off', ...
                    'ButtonPushedFcn',@(~,~)app.inspectResult(k));
                app.CardPairs{k}=uilabel(grid,'Text','A —     B —','FontSize',10,'FontColor',app.Muted);
                plots=uigridlayout(grid,[1 2],'ColumnWidth',{'1x',0}, ...
                    'Padding',[0 0 0 0],'ColumnSpacing',6,'BackgroundColor','white');
                app.CardPlots{k}=plots;
                app.CardAxesA{k}=uiaxes(plots);app.CardAxesB{k}=uiaxes(plots);
                for ax=[app.CardAxesA{k},app.CardAxesB{k}]
                    app.styleAxes(ax);ax.FontSize=10;ax.Toolbar.Visible='off';
                    disableDefaultInteractivity(ax);
                end
                app.CardAxesB{k}.Visible='off';
                app.CardMetrics{k}=uilabel(grid,'Text','d_z —     r —     — s','FontSize',11,'FontColor',app.Muted);
                app.CardStatuses{k}=uilabel(grid,'Text','Chờ chạy','FontSize',10,'FontColor',app.Muted);
            end
        end

        function refreshResults(app)
            if numel(app.CardAxesA)~=numel(app.JobIds),app.createCards();end
            for k=1:numel(app.JobIds)
                if app.RealtimeMode && app.Running && k<=numel(app.LiveResults) && ~isempty(app.LiveResults{k})
                    app.renderCard(k,app.LiveResults{k});
                elseif k<=numel(app.Results) && ~isempty(app.Results{k})
                    app.renderCard(k,app.Results{k});
                elseif k<=numel(app.LiveResults) && ~isempty(app.LiveResults{k})
                    app.renderCard(k,app.LiveResults{k});
                end
            end
        end

        function renderCard(app,k,r)
            if k>numel(app.CardAxesA),return;end
            axA=app.CardAxesA{k};axB=app.CardAxesB{k};
            completed=string(r.status)=="completed";
            app.CardButtons{k}.Enable='off';
            if ~completed && string(r.status)~="partial"
                cla(axA);cla(axB);legend(axA,'off');legend(axB,'off');
                app.CardStatuses{k}.Text='Chưa hoàn tất';
                if string(r.status)=="error",app.CardStatuses{k}.Text='Lỗi · xem thông tin';end
                if isfield(r,'message')
                    app.CardStatuses{k}.Tooltip=char(r.message);
                    app.CardButtons{k}.Enable='on';app.CardButtons{k}.Text='Lý do';
                end
                app.CardRenderKeys{k}=[];
                app.CardPairs{k}.Text='A —     B —';app.CardMetrics{k}.Text='Không có kết quả exact';return;
            end
            pair=r.pair;m=r.m;g=pair+app.RunMetadata.first-1;
            % The input prefix only grows during a run. A fixed pair and m
            % therefore have identical samples even when timing/status changes.
            key=[pair(:)' m app.Overlay.Value app.Normalized.Value];
            if k>numel(app.CardRenderKeys) || ~isequal(app.CardRenderKeys{k},key)
                a=app.RunData(pair(1):pair(1)+m-1);b=app.RunData(pair(2):pair(2)+m-1);
                if app.Overlay.Value
                    app.CardPlots{k}.ColumnWidth={'1x',0};axB.Visible='off';
                else
                    app.CardPlots{k}.ColumnWidth={'1x','1x'};axB.Visible='on';
                end
                callback=@(~,~)app.inspectResult(k);
                motifdemo.plotPair(axA,axB,a,b,app.Overlay.Value,app.Normalized.Value,callback);
                app.CardRenderKeys{k}=key;
            end
            app.CardPairs{k}.Text=sprintf('A %d:%d    B %d:%d',g(1),g(1)+m-1,g(2),g(2)+m-1);
            if completed
                app.CardButtons{k}.Enable='on';app.CardButtons{k}.Text='Chi tiết';
                app.CardMetrics{k}.Text=sprintf('d_z %.5g  ·  r %.5f  ·  %.4f s',r.distance,r.correlation,r.runtime);
                app.CardStatuses{k}.Text='Exact · bấm biểu đồ để xem các bước';
                if isfield(r,'runtimes') && numel(r.runtimes)>1
                    app.CardStatuses{k}.Text=sprintf('Exact · median của %d lần · bấm để xem',numel(r.runtimes));
                end
                if isfield(r,'streamTick')
                    age=r.streamLatency;
                    if app.Running,age=max(0,motifdemo.utcSeconds()-r.streamSnapshotAt);end
                    app.CardStatuses{k}.Text=sprintf('Exact trên %d mẫu · nhịp %d · trễ %.1f s',r.n,r.streamTick,age);
                    app.CardStatuses{k}.Tooltip=sprintf('Đã tính tới mẫu %d; đang có %d mẫu. Độ trễ từ lúc prefix này đến: %.2f s.', ...
                        app.RunMetadata.first+r.n-1,app.ReceivedCount,age);
                    if k<=numel(app.StreamErrors) && ~isempty(app.StreamErrors{k})
                        app.CardStatuses{k}.Text=sprintf('Lượt mới lỗi/hủy · giữ exact trên %d mẫu',r.n);
                        app.CardStatuses{k}.Tooltip=char(app.StreamErrors{k});
                    end
                end
            else
                app.CardMetrics{k}.Text=sprintf('Tạm thời · d_z %.5g · %.2f s',r.distance,r.elapsed);
                app.CardStatuses{k}.Text='Đang tính · cặp hiện tại chưa xác nhận exact';
                if isfield(r,'streamTick')
                    app.CardStatuses{k}.Text=sprintf('Tạm thời trên %d mẫu · nhịp %d',r.n,r.streamTick);
                end
            end
        end

        function plotMotifs(app)
            if app.Updating,app.PendingRefresh=true;return;end
            app.Updating=true;cleanup=onCleanup(@()app.endUpdate());
            app.PendingOverview=false;
            if app.RealtimeMode,app.drawOverview(app.OverviewPair);end
            app.refreshResults();
        end

        function showResult(app,k)
            if k>numel(app.Results) || isempty(app.Results{k}) || string(app.Results{k}.status)~="completed",return;end
            r=app.Results{k};app.CurrentResult=r;
            app.OverviewName.Text=char(r.family);
            app.OverviewName.Tooltip=char(r.family+" · "+r.version);
            if app.RealtimeMode && app.Updating
                app.OverviewPair=r.pair;app.PendingRefresh=true;return;
            end
            app.drawOverview(r.pair);app.plotMotifs();app.updateNavigation();
        end

        function detail=inspectResult(app,k)
            detail=[];
            if app.Updating,app.PendingDetail=k;return;end
            app.Updating=true;cleanup=onCleanup(@()app.endUpdate());
            if k>numel(app.Results) || isempty(app.Results{k}),return;end
            r=app.Results{k};
            if string(r.status)~="completed"
                if isfield(r,'message'),uialert(app.Figure,char(r.message),'Thông tin lần chạy');end
                return;
            end
            app.showResult(k);
            for j=1:numel(app.Details)
                if isgraphics(app.Details{j}.Figure) && app.Details{j}.Result.id==r.id
                    if ~isfield(r,'streamTick') || app.Details{j}.Result.streamTick==r.streamTick
                        detail=app.Details{j};detail.Figure.Visible=app.Figure.Visible;return;
                    end
                    app.Details{j}.close();
                end
            end
            % Popup keeps the exact input snapshot, never the current controls.
            data=app.RunData;meta=app.RunMetadata;
            if isfield(r,'streamTick'),data=data(1:r.n);meta=r.dataset;end
            detail=motifdemo.MotifDetailApp(r,data,meta,Visible=string(app.Figure.Visible));
            app.Details{end+1}=detail;
        end

        function closeDetails(app)
            for k=1:numel(app.Details),app.Details{k}.close();end
            app.Details={};
        end

        function [data,meta,m]=overviewData(app)
            data=app.T;meta=app.Metadata;m=app.M.Value;
            if ~isempty(app.RunData) || app.RealtimeMode
                data=app.RunData;meta=app.RunMetadata;m=app.RunLength;
                if isfield(app.CurrentResult,'m'),m=app.CurrentResult.m;end
            end
        end

        function drawOverview(app,pair)
            app.OverviewPair=pair;
            [data,meta,m]=app.overviewData();
            app.ensureOverviewGraphics();
            live=app.RealtimeMode && app.Streaming;
            if ~live,app.StreamTip.Visible='off';end
            if isempty(data)
                app.OverviewLine.Visible='off';
                app.StreamTip.Visible='off';
                set([app.OverviewMotifs app.SelectionBoxes app.OverviewLabels],'Visible','off');
                if live
                    app.OverviewAxes.XLim=[0 round(app.WindowSize.Value)-1]*app.PlaybackInterval;
                    xlabel(app.OverviewAxes,'Thời gian trong cửa sổ (s)');
                end
                app.ViewRange.Text=sprintf('Đã nhận 0/%d mẫu · 1 mẫu mỗi %g s',numel(app.RunSource),app.PlaybackInterval);
                app.updateNavigation();return;
            end
            n=numel(data);w=min(n,max(4,round(app.WindowSize.Value)));
            if live
                range=app.ViewRangeNow;
                app.ViewStart=range(1);
            else
                app.ViewStart=max(1,min(n-w+1,round(app.ViewStart)));
                range=[app.ViewStart app.ViewStart+w-1];app.ViewRangeNow=range;
            end
            local=max(1,floor(range(1))):min(n,ceil(range(2)));
            [indices,y]=motifdemo.envelope(data(local),6000,local(1)-1);
            x=app.overviewX(indices,meta);
            set(app.OverviewLine,'XData',x,'YData',y,'UserData',indices,'Visible','on');
            xlim(app.OverviewAxes,app.overviewX([range(1),max(range(1)+1,range(2))],meta));
            if app.RealtimeMode
                if live
                    xlabel(app.OverviewAxes,'Thời gian trong cửa sổ (s)');
                else
                    xlabel(app.OverviewAxes,'Thời gian phát (s)');
                end
            else
                xlabel(app.OverviewAxes,'Chỉ số mẫu theo file');
            end
            if live
                set(app.OverviewLine,'Color',[.12 .39 .37],'LineWidth',1.3);
                app.OverviewAxes.XGrid='on';
                head=range(2);i=floor(head);j=min(n,i+1);
                tip=data(i)+(head-i)*(data(j)-data(i));
                set(app.StreamTip,'XData',app.overviewX(head,meta),'YData',tip,'Visible','on');
            else
                set(app.OverviewLine,'Color',[.61 .65 .70],'LineWidth',.9);
                app.OverviewAxes.XGrid='off';
            end
            limits=app.motifLimits(data(local));
            % Retain the received-prefix scale during streaming so a peak
            % leaving the view does not repeatedly stretch the waveform.
            if app.RealtimeMode && app.Running && ~isempty(app.StreamYLimits),limits=app.StreamYLimits;end
            ylim(app.OverviewAxes,limits);
            for k=1:2
                if k>numel(pair)
                    set([app.OverviewMotifs(k) app.SelectionBoxes(k) app.OverviewLabels(k)],'Visible','off');continue;
                end
                idx=pair(k):pair(k)+m-1;
                visible=idx(idx>=local(1) & idx<=local(end));
                if isempty(visible)
                    set([app.OverviewMotifs(k) app.SelectionBoxes(k) app.OverviewLabels(k)],'Visible','off');continue;
                end
                set(app.OverviewMotifs(k),'XData',app.overviewX(visible,meta),'YData',data(visible),'Visible','on');
                bounds=app.overviewX([visible(1),visible(end)],meta);
                set(app.SelectionBoxes(k),'Position', ...
                    [bounds(1),limits(1),max(eps,bounds(2)-bounds(1)),diff(limits)],'Visible','on');
                set(app.OverviewLabels(k),'Position',[mean(bounds) limits(2) 0],'Visible','on');
            end
            app.ViewSlider.Limits=[1,max(2,n-w+1)];
            app.ViewSlider.Value=max(1,min(app.ViewSlider.Limits(2),app.ViewStart));
            app.ViewRange.Text=sprintf('Đang xem %d:%d  ·  %d mẫu / %d mẫu đã chọn', ...
                meta.first+local(1)-1,meta.first+local(end)-1,w,n);
            if app.RealtimeMode
                app.ViewRange.Text=sprintf('Đã nhận %d/%d mẫu · 1 mẫu mỗi %g s · đang xem mẫu %d:%d', ...
                    n,numel(app.RunSource),app.PlaybackInterval,meta.first+local(1)-1,meta.first+local(end)-1);
            end
            app.updateNavigation();
        end

        function x=overviewX(app,indices,meta)
            if app.RealtimeMode && app.Streaming
                x=(indices-app.ViewRangeNow(1))*app.PlaybackInterval;
            elseif app.RealtimeMode
                x=indices*app.PlaybackInterval;
            else
                x=indices+meta.first-1;
            end
        end

        function ensureOverviewGraphics(app)
            if ~isempty(app.OverviewLine) && isgraphics(app.OverviewLine),return;end
            ax=app.OverviewAxes;cla(ax);
            app.OverviewLine=line(ax,'XData',NaN,'YData',NaN, ...
                'Color',[.61 .65 .70],'LineWidth',.9,'Tag','overview-series');
            app.StreamTip=line(ax,'XData',NaN,'YData',NaN,'LineStyle','none', ...
                'Marker','o','MarkerSize',5,'Color',[.12 .55 .43], ...
                'MarkerFaceColor',[.12 .55 .43],'HitTest','off','Tag','stream-tip','Visible','off');
            app.OverviewMotifs=gobjects(1,2);app.OverviewLabels=gobjects(1,2);
            app.SelectionBoxes=gobjects(1,2);
            for k=1:2
                color=app.Red;style='-';if k==2,color=app.RedB;style='--';end
                app.OverviewMotifs(k)=line(ax,'XData',NaN,'YData',NaN,'Color',color, ...
                    'LineStyle',style,'LineWidth',2,'Tag',sprintf('overview-motif-%c',char('A'+k-1)));
                app.SelectionBoxes(k)=rectangle(ax,'Position',[1 0 1 1], ...
                    'EdgeColor',color,'LineStyle',style,'LineWidth',.9,'HitTest','off');
                app.OverviewLabels(k)=text(ax,1,0,char('A'+k-1), ...
                    'Color',color,'FontWeight','bold','VerticalAlignment','top','HorizontalAlignment','center');
            end
            ax.XAxis.Exponent=0;
        end

        function refreshOverview(app)
            if app.Updating,app.PendingOverview=true;return;end
            app.Updating=true;cleanup=onCleanup(@()app.endUpdate());
            app.PendingOverview=false;app.drawOverview(app.OverviewPair);
        end

        function limits=motifLimits(~,values)
            values=values(isfinite(values));
            if isempty(values),limits=[-1 1];return;end
            limits=[min(values(:)),max(values(:))];
            padding=max(.01,.1*diff(limits));limits=limits+[-padding padding];
        end

        function changeWindow(app)
            if app.Running,return;end
            app.stopStream();app.drawOverview(app.OverviewPair);
        end

        function moveView(app,value)
            if app.Running || app.Streaming || ~app.CanBrowse,return;end
            app.ViewStart=round(value);app.drawOverview(app.OverviewPair);
        end

        function goToMotif(app,k)
            if app.Running || app.Streaming || ~app.CanBrowse || ~isfield(app.CurrentResult,'pair'),return;end
            app.ViewStart=max(1,app.CurrentResult.pair(k)-floor((app.WindowSize.Value-app.CurrentResult.m)/2));
            app.drawOverview(app.CurrentResult.pair);
        end

        function updateNavigation(app)
            browse=app.CanBrowse && ~app.Running && ~app.Streaming;
            app.ViewSlider.Enable='off';app.ToA.Enable='off';app.ToB.Enable='off';
            if browse
                if numel(app.RunData)>round(app.WindowSize.Value),app.ViewSlider.Enable='on';end
                if isfield(app.CurrentResult,'pair') && string(app.CurrentResult.status)=="completed"
                    app.ToA.Enable='on';app.ToB.Enable='on';
                end
            end
            if app.Streaming
                app.ViewState.Text=sprintf('1 mẫu / %g s',app.PlaybackInterval);
            elseif app.Running
                app.ViewState.Text='Đang tính';
            elseif app.CanBrowse
                app.ViewState.Text='Kéo để xem';
            else
                app.ViewState.Text='Xem trước';
            end
        end

        function startStream(app)
            if ~app.Running || ~app.RealtimeMode || ~isfinite(app.StreamEpoch),return;end
            if isfile(fullfile(app.RunFolder,'cancel')),return;end
            app.stopStream();app.ViewStart=1;app.Streaming=true;
            [app.ViewRangeNow,~]=motifdemo.streamViewport(0,round(app.WindowSize.Value),0,app.PlaybackInterval);
            app.drawOverview(app.OverviewPair);
            % The single UI event pump receives data and consumes worker
            % events. Separate graphics timers can interrupt each other's
            % plot/cla calls and delete a line before its callbacks are set.
            app.updateNavigation();
        end

        function streamTick(app)
            if app.Closing || ~app.Streaming,return;end
            count=motifdemo.streamPosition(numel(app.RunSource),app.PlaybackInterval,motifdemo.utcSeconds()-app.StreamEpoch);
            app.receiveThrough(count);
        end

        function receiveThrough(app,count)
            if ~app.RealtimeMode || count<=app.ReceivedCount,return;end
            count=min(numel(app.RunSource),count);
            previous=app.ReceivedCount;
            newLimits=app.motifLimits(app.RunSource(previous+1:count));
            if isempty(app.StreamYLimits),app.StreamYLimits=newLimits;
            else,app.StreamYLimits=[min(app.StreamYLimits(1),newLimits(1)) max(app.StreamYLimits(2),newLimits(2))];end
            app.ReceivedCount=count;app.RunData=app.RunSource(1:count);
            app.RunMetadata.n=count;app.RunMetadata.last=app.RunMetadata.first+count-1;
            if ~app.Streaming,app.ViewStart=max(1,count-round(app.WindowSize.Value)+1);end
            % Age and processed-prefix labels must follow data arrival even
            % while a slower algorithm is still working on an older prefix.
            if app.Updating,app.PendingRefresh=true;else,app.plotMotifs();end
        end

        function streamFailed(app,event)
            app.stopStream();message='Lỗi nhận dữ liệu realtime';
            if isfield(event.Data,'message'),message=event.Data.message;end
            app.terminateWorker();app.finishRun(message);
        end

        function stopStream(app)
            wasMoving=app.Streaming;
            app.Streaming=false;
            if wasMoving && app.RealtimeMode && app.ReceivedCount>0
                app.ViewStart=max(1,app.ReceivedCount-round(app.WindowSize.Value)+1);
                app.PendingOverview=true;
            end
            if ~isempty(app.StreamTimer) && isvalid(app.StreamTimer)
                stop(app.StreamTimer);delete(app.StreamTimer);
            end
            app.StreamTimer=[];
            if ~app.Closing && ~isempty(app.ViewSlider),app.updateNavigation();end
        end

        function window=showAlgorithmHelp(app,id)
            if nargin<2,id=string(app.Version.Value);end
            id=string(id);
            app.HelpWindows=app.HelpWindows(cellfun(@(w)isgraphics(w),app.HelpWindows));
            for k=1:numel(app.HelpWindows)
                if string(app.HelpWindows{k}.UserData.id)==id
                    window=app.HelpWindows{k};window.Visible=app.Figure.Visible;return;
                end
            end
            window=motifdemo.algorithmHelp(app.Root,id,app.Figure.Visible);
            app.HelpWindows{end+1}=window;
        end

        function window=showSource(app)
            entry=app.Catalog([app.Catalog.id]==string(app.Version.Value));
            if isfield(app.CurrentResult,'id'),entry=app.Catalog([app.Catalog.id]==app.CurrentResult.id);end
            lines=[entry.family+" · "+entry.version;"";entry.author;entry.source; ...
                "Nguồn gốc: "+entry.file;"";"Bản tích hợp của MOMP Lab · xem ui/INTEGRATIONS.md"; ...
                "MASS V2/V3/V4 nằm trong nhóm STAMP; baseline exhaustive của dự án."];
            if ~isempty(fieldnames(app.Metadata)),lines=[lines;"";"Dataset: "+app.Metadata.path;app.Metadata.source];end
            window=motifdemo.sourceBrowser(app.Root,lines);
        end

        function exportResults(app,targetPath)
            if isempty(app.Results),return;end
            if nargin<2
                [file,folder]=uiputfile('*.csv','Xuất kết quả',fullfile(app.RunFolder,'summary.csv'));
                if isequal(file,0),return;end
            else
                [folder,name,ext]=fileparts(targetPath);file=string(name)+string(ext);
            end
            rows=cell(numel(app.Results),10);
            for k=1:numel(app.Results)
                r=app.Results{k};
                rows(k,:)={char(r.family),char(r.version),char(r.status),NaN,NaN,NaN,NaN,app.RunLength, ...
                    char(app.RunMetadata.path),app.RunMetadata.first};
                if string(r.status)=="completed"
                    rows(k,4:7)={r.globalPair(1),r.globalPair(2),r.distance,r.runtime};
                end
            end
            table=cell2table(rows,'VariableNames',{'Algorithm','Version','Status','Index1','Index2','Distance','RuntimeSeconds','m','Dataset','SegmentStart'});
            if app.RealtimeMode
                table.ReceivedSamples=nan(numel(app.Results),1);table.StreamTick=table.ReceivedSamples;
                table.LatencySeconds=table.ReceivedSamples;
                for k=1:numel(app.Results)
                    r=app.Results{k};
                    if isfield(r,'streamTick')
                        table.ReceivedSamples(k)=r.n;table.StreamTick(k)=r.streamTick;
                        table.LatencySeconds(k)=r.streamLatency;
                        table.PlaybackIntervalSeconds(k)=r.streamInterval;
                    end
                end
            end
            writetable(table,fullfile(folder,file));
            app.Status.Text=char("Đã xuất: "+string(fullfile(folder,file)));
        end

        function close(app)
            if app.Updating,app.PendingClose=true;return;end
            app.Closing=true;app.stopStream();app.closeDetails();
            for k=1:numel(app.HelpWindows)
                if isgraphics(app.HelpWindows{k}),delete(app.HelpWindows{k});end
            end
            app.HelpWindows={};
            if app.Running
                fclose(fopen(fullfile(app.RunFolder,'cancel'),'w'));
                app.terminateWorker();
            end
            if ~isempty(app.PollTimer) && isvalid(app.PollTimer),stop(app.PollTimer);delete(app.PollTimer);end
            if isgraphics(app.Figure),delete(app.Figure);end
        end

        function terminateWorker(app)
            % matlab.exe is a launcher on Windows. Terminate only this owned
            % process tree, including its MATLAB engine, never another session.
            if isempty(app.Process) || ~app.Process.isAlive(),return;end
            app.Process.destroyTree();
        end

        function endUpdate(app)
            % Graphics functions can yield to UI callbacks. Defer those
            % actions until the current render transaction has completed.
            app.Updating=false;
            if app.PendingClose,app.PendingClose=false;app.close();return;end
            stops=app.PendingStops;app.PendingStops=0;
            for k=1:stops,app.stopRun();end
            if app.Closing,return;end
            if app.PendingRefresh,app.PendingRefresh=false;app.plotMotifs();
            elseif app.PendingOverview,app.refreshOverview();end
            if isfinite(app.PendingDetail)
                k=app.PendingDetail;app.PendingDetail=NaN;app.inspectResult(k);
            end
        end
    end
end

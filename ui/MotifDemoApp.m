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
        StreamEngine
        StreamLimit
        Engine = []
        IncrementalMode = false
        EngineCost = zeros(1,3)   % [mẫu đã xử lý, tổng giây, giây của lần gần nhất]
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
        FitButton
        MiniAxes
        BatchSummary
        ResultView
        ResultTable
        CardPanels = {}
        CardRawA = {}
        CardRawB = {}
        CardWaits = {}
        SourceWindow = []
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
        Red = [.851 .161 .239]
        BlueB = [.110 .361 .671]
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
        OverviewBands = gobjects(0)
        OverviewArrows = gobjects(0)
        MiniLine = gobjects(0)
        MiniView = gobjects(0)
        MiniBands = gobjects(0)
        MiniLabels = gobjects(0)
        MiniNote = gobjects(0)
        MiniKey = []
        MiniDataKey = []
        MiniLimits = [-1 1]
        MiniDrawnAt = -Inf
        TableData = {}
        TrackedCard = 0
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
            cla(app.OverviewAxes);cla(app.MiniAxes);app.MiniKey=[];app.MiniDataKey=[];
            app.Status.Text='Lựa chọn dữ liệu đã thay đổi';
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
                info=string(sprintf('%d:%d / %d mẫu',app.Metadata.first,app.Metadata.last,app.Metadata.originalN));
                if isfield(app.Metadata,'channelName')
                    info=info+" · "+app.Metadata.channelName;
                    if isfield(app.Metadata,'channelUnit') && strlength(app.Metadata.channelUnit)>0
                        info=info+" ("+app.Metadata.channelUnit+")";
                    end
                end
                info=info+app.samplingText(app.Metadata,entry);
                app.DataInfo.Text=char(info);
                app.DataInfo.Tooltip=char(entry.path+newline+info);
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
                    app.BatchLabel.Text='Các phiên bản sẽ chạy';app.BatchLabel.Tooltip='';
                    if string(app.Family.Value)~="BRUTEFORCE"
                        app.BatchLabel.Text='Các phiên bản + Brute Force';app.BatchLabel.Tooltip='Brute Force chạy trước để làm chuẩn đối chiếu.';
                    end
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
                    % Brute Force (theo định nghĩa) luôn được chọn và chạy đầu tiên làm chuẩn đối chiếu.
                    families=["BRUTEFORCE","MOMP","STAMP","STOMP"];app.Family.Enable='off';
                    app.Plan.ColumnWidth=repmat({'1x'},1,numel(families));
                    app.Plan.RowHeight={19,31};
                    app.BatchLabel.Text='Các thuật toán sẽ chạy';app.BatchLabel.Tooltip='Brute Force luôn chạy đầu: chuẩn đối chiếu độ chính xác và mốc speedup.';
                    for k=1:numel(families)
                        entries=app.Catalog([app.Catalog.enabled] & [app.Catalog.family]==families(k));
                        box=uicheckbox(app.Plan,'Text',char(families(k)),'Value',true, ...
                            'ValueChangedFcn',@(~,~)app.clearResults());
                        if families(k)=="BRUTEFORCE"
                            box.Text='Brute Force (chạy đầu)';box.Enable='off';
                            box.Tooltip='Brute Force theo định nghĩa: chuẩn đối chiếu độ chính xác và mốc speedup, luôn chạy trước.';
                        end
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
            app.StreamInterval.Enable='off';app.StreamEngine.Enable='off';app.StreamLimit.Enable='off';
            if mode=="single" && app.StreamToggle.Value,app.StreamInterval.Enable='on';app.StreamEngine.Enable='on';app.StreamLimit.Enable='on';end
            entry=app.Catalog([app.Catalog.id]==string(app.Version.Value));
            app.Version.Tooltip=char(entry.note);
            % In Batch thuật toán the main version picker is locked; each group
            % has its own "?" in the plan, so the stale main "?" is locked too.
            app.VersionHelp.Enable='on';if mode=="families",app.VersionHelp.Enable='off';end
            app.clearResults();
        end

        function onStreamToggle(app)
            if app.Running,return;end
            if string(app.Mode.Value)~="single",app.StreamToggle.Value=false;end
            if app.StreamToggle.Value
                app.PreviewWindow=app.WindowSize.Value;app.WindowSize.Value=64;
                app.StreamInterval.Enable='on';app.StreamEngine.Enable='on';app.StreamLimit.Enable='on';
            else
                app.WindowSize.Value=app.PreviewWindow;app.StreamInterval.Enable='off';app.StreamEngine.Enable='off';app.StreamLimit.Enable='off';
            end
            app.clearResults();
        end

        function clearResults(app)
            if app.Running,return;end
            app.stopStream();app.closeDetails();app.CanBrowse=false;app.ViewStart=1;
            app.RealtimeMode=false;app.StreamEpoch=NaN;app.ReceivedCount=0;
            app.IncrementalMode=false;app.Engine=[];app.EngineCost=zeros(1,3);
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
            if mode~="single"
                % Brute Force luôn đứng đầu Batch để làm chuẩn đối chiếu; Batch phiên bản của
                % nhóm khác cũng được thêm Brute Force ở đầu.
                isBase=ids=="brute_force";
                base=ids(isBase);
                if isempty(base),base="brute_force";end
                if mode=="versions" && string(app.Family.Value)=="BRUTEFORCE",base=ids(isBase);end
                ids=[reshape(base,1,[]),reshape(ids(~isBase),1,[])];
            end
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
                incremental=app.StreamToggle.Value && string(app.StreamEngine.Value)=="incremental";
                if incremental,ids="stream_incr";end
                if isempty(app.T) && ~app.loadData(),return;end
                motifdemo.validateInput(app.T,app.M.Value);
                app.clearResults();app.JobIds=ids;app.Results=cell(1,numel(ids));
                app.RunData=app.T;app.RunMetadata=app.Metadata;app.RunLength=app.M.Value;
                app.RealtimeMode=app.StreamToggle.Value;app.RunSource=app.T;
                app.PlaybackInterval=app.StreamInterval.Value;app.StreamErrors=cell(1,numel(ids));
                if app.RealtimeMode
                    app.RunData=app.RunSource(1:0);app.RunMetadata.n=0;app.RunMetadata.last=app.RunMetadata.first-1;
                end
                if incremental,app.startIncremental();return;end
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

        function limit=streamLimit(app)
            % Giới hạn mẫu của cửa sổ trượt: Inf khi "Không giới hạn", ngược lại số nguyên N.
            text=strtrim(string(app.StreamLimit.Value));
            if text=="Không giới hạn" || text=="" ,limit=Inf;return;end
            limit=str2double(erase(text,[".",","," "]));
            minimum=app.M.Value+floor(app.M.Value/2)+2;
            if ~isfinite(limit) || limit~=floor(limit) || limit<minimum
                error('motifdemo:Window','Giới hạn mẫu phải là số nguyên ≥ %d (m + m/2 + 2) hoặc Không giới hạn.',minimum);
            end
        end

        function startIncremental(app)
            % Exact incremental streaming inside the UI process: no worker,
            % no files. Every received sample updates the Top-1 motif in O(n).
            app.IncrementalMode=true;app.RunFolder="";app.Process=[];
            limit=app.streamLimit();
            app.Engine=motifdemo.IncrementalMotif(app.RunLength,numel(app.RunSource),Window=limit);
            app.EngineCost=zeros(1,3);
            app.Running=true;app.RunClock=tic;app.EventCount=0;
            app.LastProgress=struct;app.setBusy(true);app.LastEventPoll=-Inf;
            app.StreamEpoch=motifdemo.utcSeconds();
            app.Status.Text=sprintf(['Streaming gia tăng · 1 mẫu mỗi %g s · mỗi mẫu mới chỉ tính khoảng cách ' ...
                'của đoạn mới tới các đoạn cũ · motif exact trên phần đã nhận'],app.PlaybackInterval);
            if isfinite(limit)
                app.Status.Text=sprintf(['Streaming gia tăng · cửa sổ trượt %d mẫu mới nhất · 1 mẫu mỗi %g s · ' ...
                    'motif exact trong cửa sổ, mẫu cũ hơn bị loại'],limit,app.PlaybackInterval);
            end
            app.refreshResults();
            for k=1:numel(app.CardStatuses)
                app.CardStatuses{k}.Text='Đang thu thập dữ liệu';
                app.setCardWait(k,sprintf('Đang thu thập · cần ít nhất %d mẫu cho cặp đầu tiên', ...
                    app.RunLength+floor(app.RunLength/2)+1));
            end
            app.startStream();
            app.PollTimer=timer('ExecutionMode','fixedRate','Period',.05,'BusyMode','drop', ...
                'TimerFcn',@(~,~)app.poll(false),'ErrorFcn',@(~,event)app.timerFailed(event));
            start(app.PollTimer);
        end

        function ingestIncremental(app,previous,count)
            % Feed the newly arrived samples to the engine and publish the
            % exact result for the received prefix.
            started=tic;app.Engine.append(app.RunSource(previous+1:count));cost=toc(started);
            app.EngineCost=[app.EngineCost(1)+count-previous,app.EngineCost(2)+cost,cost];
            if ~app.Engine.hasPair(),return;end
            m=app.RunLength;pair=sort(app.Engine.Pair);
            za=motifdemo.normalize(app.RunSource(pair(1):pair(1)+m-1));
            zb=motifdemo.normalize(app.RunSource(pair(2):pair(2)+m-1));
            entry=app.Catalog([app.Catalog.id]=="stream_incr");
            snapshot=app.StreamEpoch+count*app.PlaybackInterval;
            perSample=app.EngineCost(2)/max(1,app.EngineCost(1));
            r=struct('id',entry.id,'family',entry.family,'version',entry.version, ...
                'author',entry.author,'source',entry.source,'sourceFile',entry.file, ...
                'status',"completed",'exact',true,'pair',pair,'distance',norm(za-zb), ...
                'algorithmDistance',app.Engine.Best,'correlation',dot(za,zb)/m,'runtime',cost, ...
                'n',count,'m',m,'exclusionZone',floor(m/2),'seed',NaN, ...
                'detail',struct('updates',app.Engine.Updates,'resyncs',app.Engine.Resyncs, ...
                'maxDrift',app.Engine.MaxDrift,'costPerSample',perSample,'window',app.Engine.Window, ...
                'windowRange',app.Engine.windowRange(),'compactions',app.Engine.Compactions, ...
                'memoryBytes',app.Engine.memoryBytes()),'trace',{{}}, ...
                'streamTick',count,'streamStartedAt',app.StreamEpoch,'streamSnapshotAt',snapshot, ...
                'streamSourceN',numel(app.RunSource),'streamSamplesPerTick',1, ...
                'streamInterval',app.PlaybackInterval,'executionMode',"incremental", ...
                'streamComputedAt',motifdemo.utcSeconds(),'streamLatency',cost, ...
                'globalPair',pair+app.RunMetadata.first-1);
            r.dataset=app.RunMetadata;
            app.Results{1}=r;app.CurrentResult=r;
            app.OverviewPair=pair;app.OverviewName.Text=char(motifdemo.familyName(entry.family)+" · "+entry.version);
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
                app.StreamToggle.Enable='off';app.StreamInterval.Enable='off';app.StreamEngine.Enable='off';app.StreamLimit.Enable='off';
                if string(app.Mode.Value)=="single"
                    app.StreamToggle.Enable='on';
                    if app.StreamToggle.Value,app.StreamInterval.Enable='on';app.StreamEngine.Enable='on';app.StreamLimit.Enable='on';end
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
            if app.IncrementalMode
                if app.Streaming,app.streamTick();app.stopStream();end
                message='Đã dừng streaming gia tăng · chưa nhận mẫu nào có cặp hợp lệ';
                if ~isempty(app.Results) && ~isempty(app.Results{1})
                    message=sprintf('Đã dừng streaming gia tăng · giữ motif exact trên %d mẫu đã nhận',app.Results{1}.n);
                end
                app.finishRun(message);return;
            end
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
            % The incremental engine runs in this process: no worker, no log.
            if app.IncrementalMode,return;end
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
                    for k=1:numel(app.CardStatuses)
                        app.CardStatuses{k}.Text='Đang thu thập dữ liệu';
                        app.setCardWait(k,'Đang thu thập dữ liệu · cần ít nhất 2·m mẫu');
                    end
                case "started"
                    app.CardStatuses{event.job}.Text='Đang tính…';
                    app.setCardWait(event.job,sprintf('Đang tính… · job %d/%d',event.job,numel(app.JobIds)));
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
                        app.LiveResults{event.job}=r;app.CurrentResult=r;app.updateCardHighlight();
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
            app.CardPanels={};app.CardRawA={};app.CardRawB={};app.CardWaits={};
            app.CardRenderKeys={};app.TrackedCard=0;
            if isempty(app.JobIds)
                % Before a run, show the planned jobs instead of an empty block.
                app.createPlanPreview();app.refreshTable();return;
            end
            total=numel(app.JobIds);single=total==1;
            columns=min(3,total);rows=ceil(total/columns);
            app.Cards.ColumnWidth=repmat({'1x'},1,columns);
            if rows>1
                app.Cards.RowHeight=repmat({240},1,rows);app.Cards.Scrollable='on';
            end
            colors=motifdemo.palette();
            for k=1:total
                entry=app.Catalog([app.Catalog.id]==app.JobIds(k));
                panel=uipanel(app.Cards,'BackgroundColor','white','BorderType','line', ...
                    'HighlightColor',colors.border);
                panel.Layout.Row=ceil(k/columns);panel.Layout.Column=mod(k-1,columns)+1;
                app.CardPanels{k}=panel;
                grid=uigridlayout(panel,[5 1],'RowHeight',{27,18,'1x',20,18}, ...
                    'Padding',[10 6 10 6],'RowSpacing',2,'BackgroundColor','white');
                head=uigridlayout(grid,[1 3],'ColumnWidth',{'1x',25,62}, ...
                    'Padding',[0 0 0 0],'BackgroundColor','white');
                head.Layout.Row=1;
                app.CardTitles{k}=uilabel(head,'Text',char(motifdemo.familyName(entry.family)+" · "+erase(entry.version," · tích hợp")), ...
                    'FontSize',13,'FontWeight','bold','FontColor',app.Ink);
                app.CardTitles{k}.Tooltip=char(entry.version);
                id=entry.id;
                app.CardHelpButtons{k}=uibutton(head,'Text','?','FontWeight','bold', ...
                    'Tag',char("card-help-"+id),'Tooltip','Giải thích phiên bản của kết quả này', ...
                    'ButtonPushedFcn',@(~,~)app.showAlgorithmHelp(id));
                app.CardButtons{k}=uibutton(head,'Text','Chi tiết','Enable','off', ...
                    'ButtonPushedFcn',@(~,~)app.inspectResult(k));
                app.CardPairs{k}=uilabel(grid,'Text','A —     B —','FontSize',11,'FontColor',app.Ink);
                app.CardPairs{k}.Layout.Row=2;
                if single
                    % One job: raw A, raw B and the aligned overlay side by side.
                    plots=uigridlayout(grid,[1 4],'ColumnWidth',{'1x','1x','1.2x',0}, ...
                        'Padding',[0 0 0 0],'ColumnSpacing',14,'BackgroundColor','white');
                    app.CardRawA{k}=uiaxes(plots);app.CardRawB{k}=uiaxes(plots);
                    extra=[app.CardRawA{k},app.CardRawB{k}];
                else
                    plots=uigridlayout(grid,[1 2],'ColumnWidth',{'1x',0}, ...
                        'Padding',[0 0 0 0],'ColumnSpacing',6,'BackgroundColor','white');
                    extra=[];
                end
                plots.Layout.Row=3;app.CardPlots{k}=plots;
                app.CardAxesA{k}=uiaxes(plots);app.CardAxesB{k}=uiaxes(plots);
                for ax=[extra,app.CardAxesA{k},app.CardAxesB{k}]
                    app.styleAxes(ax);ax.FontSize=10;ax.Toolbar.Visible='off';
                    disableDefaultInteractivity(ax);ax.Visible='off';
                end
                app.CardWaits{k}=uilabel(grid,'Text',sprintf('Chờ chạy · job %d/%d · chạy tuần tự',k,total), ...
                    'HorizontalAlignment','center','FontSize',12,'FontColor',app.Muted,'Tag','card-wait');
                app.CardWaits{k}.Layout.Row=3;
                app.CardMetrics{k}=uilabel(grid,'Text','d_z —     r —     — s','FontSize',11,'FontColor',app.Muted);
                app.CardMetrics{k}.Layout.Row=4;
                app.CardStatuses{k}=uilabel(grid,'Text','Chờ chạy','FontSize',10,'FontColor',app.Muted);
                app.CardStatuses{k}.Layout.Row=5;
            end
            app.refreshTable();
        end

        function createPlanPreview(app)
            try
                ids=app.selectedJobs();
            catch exception
                app.Cards.ColumnWidth={'1x'};
                uilabel(app.Cards,'Text',exception.message,'HorizontalAlignment','center','FontColor',app.Muted);
                return;
            end
            total=numel(ids);columns=min(4,total);rows=ceil(total/columns);
            app.Cards.ColumnWidth=repmat({'1x'},1,columns);
            if rows==1
                app.Cards.RowHeight={22,'1x'};
            else
                app.Cards.RowHeight=[{22},repmat({84},1,rows)];app.Cards.Scrollable='on';
            end
            guide=sprintf(['Kế hoạch: %d job, chạy tuần tự (trái → phải, trên → dưới)   ·   ' ...
                '① chọn dữ liệu và m  →  ② Nạp để xem dữ liệu  →  ③ ▶ Chạy  →  ④ đọc vị trí A/B trên biểu đồ, thẻ và bảng'],total);
            header=uilabel(app.Cards,'Text',guide,'FontSize',11,'FontColor',app.Ink,'Tag','plan-guide');
            header.Layout.Row=1;if columns>1,header.Layout.Column=[1 columns];end
            colors=motifdemo.palette();background=[.985 .986 .99];
            for k=1:total
                entry=app.Catalog([app.Catalog.id]==ids(k));
                panel=uipanel(app.Cards,'BackgroundColor',background,'BorderType','line', ...
                    'HighlightColor',colors.border,'Tag','plan-preview');
                panel.Layout.Row=1+ceil(k/columns);panel.Layout.Column=mod(k-1,columns)+1;
                grid=uigridlayout(panel,[2 2],'RowHeight',{22,'1x'},'ColumnWidth',{'1x',26}, ...
                    'Padding',[10 6 10 6],'RowSpacing',2,'BackgroundColor',background);
                uilabel(grid,'Text',sprintf('%d/%d · %s · %s · Chờ chạy',k,total,entry.family, ...
                    erase(entry.version," · tích hợp")),'FontWeight','bold','FontColor',app.Ink);
                id=entry.id;
                uibutton(grid,'Text','?','FontWeight','bold','Tag',char("plan-help-"+id), ...
                    'Tooltip','Giải thích bản mã này','ButtonPushedFcn',@(~,~)app.showAlgorithmHelp(id));
                note=string(entry.note);
                if total==1
                    note=note+newline+newline+"Sau khi chạy, thẻ này hiện A gốc, B gốc và A/B chồng lên nhau. " + ...
                        "Vị trí A/B được tô trên biểu đồ phía trên; vị trí và thời gian (nếu có fs) nằm trên thẻ và trong bảng.";
                end
                text=uilabel(grid,'Text',char(note),'WordWrap','on','FontSize',11, ...
                    'FontColor',app.Muted,'VerticalAlignment','top');
                text.Layout.Row=2;text.Layout.Column=[1 2];
            end
        end

        function setCardWait(app,k,text)
            % A placeholder never covers a pair that is already drawn.
            if k>numel(app.CardWaits) || ~isgraphics(app.CardWaits{k}),return;end
            drawn=k<=numel(app.CardRenderKeys) && ~isempty(app.CardRenderKeys{k});
            if isempty(text) || (drawn && ~startsWith(string(text),"Không có"))
                app.CardWaits{k}.Visible='off';
            else
                app.CardWaits{k}.Text=char(text);app.CardWaits{k}.Visible='on';
            end
        end

        function raw=cardRawAxes(app,k)
            raw=[];
            if k<=numel(app.CardRawA) && ~isempty(app.CardRawA{k}) && isgraphics(app.CardRawA{k})
                raw=[app.CardRawA{k},app.CardRawB{k}];
            end
        end

        function text=pairText(app,g,m)
            fs=app.samplingHz();tA=motifdemo.sampleTime(g(1),fs);tB=motifdemo.sampleTime(g(2),fs);
            if isscalar(app.JobIds)
                text=string(sprintf('A %d–%d   ·   B %d–%d   ·   cách %d mẫu',g(1),g(1)+m-1,g(2),g(2)+m-1,g(2)-g(1)));
                if strlength(tA)>0,text=text+"   ·   t_A "+tA+"   ·   t_B "+tB+" (từ đầu file)";end
            elseif strlength(tA)>0
                text=string(sprintf('A %d–%d · %s    B %d–%d · %s',g(1),g(1)+m-1,tA,g(2),g(2)+m-1,tB));
            else
                text=string(sprintf('A %d–%d    B %d–%d    cách %d mẫu',g(1),g(1)+m-1,g(2),g(2)+m-1,g(2)-g(1)));
            end
            text=char(text);
        end

        function fs=samplingHz(app)
            fs=NaN;meta=app.RunMetadata;
            if isempty(fieldnames(meta)),meta=app.Metadata;end
            if isfield(meta,'samplingHz'),fs=meta.samplingHz;end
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
            app.refreshTable();app.updateCardHighlight();
        end

        function renderCard(app,k,r)
            if k>numel(app.CardAxesA),return;end
            axA=app.CardAxesA{k};axB=app.CardAxesB{k};raw=app.cardRawAxes(k);
            completed=string(r.status)=="completed";
            app.CardButtons{k}.Enable='off';
            if ~completed && string(r.status)~="partial"
                for ax=[axA axB raw],cla(ax);legend(ax,'off');ax.Visible='off';end
                app.CardStatuses{k}.Text='Chưa hoàn tất';
                if string(r.status)=="error",app.CardStatuses{k}.Text='Lỗi · xem thông tin';end
                if isfield(r,'message')
                    app.CardStatuses{k}.Tooltip=char(r.message);
                    app.CardButtons{k}.Enable='on';app.CardButtons{k}.Text='Lý do';
                end
                app.CardRenderKeys{k}=[];
                app.setCardWait(k,'Không có kết quả exact cho job này');
                app.CardPairs{k}.Text='A —     B —';app.CardMetrics{k}.Text='Không có kết quả exact';return;
            end
            pair=r.pair;m=r.m;g=pair+app.RunMetadata.first-1;
            % The input prefix only grows during a run. A fixed pair and m
            % therefore have identical samples even when timing/status changes.
            key=[pair(:)' m app.Overlay.Value app.Normalized.Value];
            if k>numel(app.CardRenderKeys) || ~isequal(app.CardRenderKeys{k},key)
                a=app.RunData(pair(1):pair(1)+m-1);b=app.RunData(pair(2):pair(2)+m-1);
                single=~isempty(raw);
                if app.Overlay.Value
                    widths={'1x',0};if single,widths={'1x','1x','1.2x',0};end
                    axB.Visible='off';
                else
                    widths={'1x','1x'};if single,widths={'1x','1x','1x','1x'};end
                    axB.Visible='on';
                end
                app.CardPlots{k}.ColumnWidth=widths;axA.Visible='on';
                callback=@(~,~)app.inspectResult(k);
                motifdemo.plotPair(axA,axB,a,b,app.Overlay.Value,app.Normalized.Value,callback);
                if single
                    colors=motifdemo.palette();fs=app.samplingHz();
                    limits=app.motifLimits([a(:);b(:)]);heads=strings(1,2);
                    for j=1:2
                        heads(j)=sprintf('%c gốc · %d–%d',char('A'+j-1),g(j),g(j)+m-1);
                        when=motifdemo.sampleTime(g(j),fs);
                        if strlength(when)>0,heads(j)=heads(j)+" · "+when;end
                    end
                    raw(1).Visible='on';raw(2).Visible='on';
                    motifdemo.plotRaw(raw(1),g(1):g(1)+m-1,a,colors.A,'-',limits,heads(1),callback);
                    motifdemo.plotRaw(raw(2),g(2):g(2)+m-1,b,colors.B,'--',limits,heads(2),callback);
                    if app.Overlay.Value
                        title(axA,'Chồng A/B · căn theo vị trí 1:m','FontWeight','normal','FontSize',10);
                    else
                        title(axA,'A · so sánh','FontWeight','normal','FontSize',10);
                        title(axB,'B · so sánh','FontWeight','normal','FontSize',10);
                    end
                end
                app.CardRenderKeys{k}=key;app.setCardWait(k,'');
            end
            app.CardPairs{k}.Text=app.pairText(g,m);
            if completed
                app.CardButtons{k}.Enable='on';app.CardButtons{k}.Text='Chi tiết';
                app.CardMetrics{k}.Text=sprintf('d_z %.5g  ·  r %.5f  ·  %.4f s',r.distance,r.correlation,r.runtime);
                app.CardStatuses{k}.Text='Exact · bấm biểu đồ để xem các bước';
                if isfield(r,'runtimes') && numel(r.runtimes)>1
                    app.CardStatuses{k}.Text=sprintf('Exact · median của %d lần · bấm để xem',numel(r.runtimes));
                end
                if isfield(r,'executionMode') && string(r.executionMode)=="incremental"
                    app.CardMetrics{k}.Text=sprintf('d_z %.5g  ·  r %.5f  ·  %.3f ms/mẫu',r.distance,r.correlation, ...
                        1000*r.detail.costPerSample);
                    app.CardStatuses{k}.Text=sprintf('Exact trên %d mẫu · cập nhật gia tăng',r.n);
                    app.CardStatuses{k}.Tooltip=sprintf(['Motif chính xác trên %d mẫu đã nhận (tới mẫu %d của file). ' ...
                        'Lần cập nhật gần nhất %.3f ms; %d lần tính lại chống trôi, độ trôi lớn nhất %.2g.'], ...
                        r.n,app.RunMetadata.first+r.n-1,1000*r.runtime,r.detail.resyncs,r.detail.maxDrift);
                elseif isfield(r,'streamTick')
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
            app.OverviewName.Text=char(motifdemo.familyName(r.family));
            app.OverviewName.Tooltip=char(motifdemo.familyName(r.family)+" · "+r.version);
            app.updateCardHighlight();
            if app.RealtimeMode && app.Updating
                app.OverviewPair=r.pair;app.PendingRefresh=true;return;
            end
            % Bring the motif into view; the live strip chart keeps following data.
            if ~app.Streaming,app.focusPair(r.pair,r.m);end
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
                set([app.OverviewMotifs app.SelectionBoxes app.OverviewLabels app.OverviewBands app.OverviewArrows],'Visible','off');
                if live
                    app.OverviewAxes.XLim=[0 round(app.WindowSize.Value)-1]*app.PlaybackInterval;
                    xlabel(app.OverviewAxes,'Thời gian trong cửa sổ (s)');
                end
                app.ViewRange.Text=sprintf('Đã nhận 0/%d mẫu · 1 mẫu mỗi %g s',numel(app.RunSource),app.PlaybackInterval);
                app.drawMinimap(data,[],m,[1 1]);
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
            fs=NaN;if isfield(meta,'samplingHz'),fs=meta.samplingHz;end
            if app.RealtimeMode
                if live
                    xlabel(app.OverviewAxes,'Thời gian trong cửa sổ (s)');
                else
                    xlabel(app.OverviewAxes,'Thời gian phát (s)');
                end
            else
                xlabel(app.OverviewAxes,app.indexAxisLabel(fs));
            end
            colors=motifdemo.palette();
            if live
                set(app.OverviewLine,'Color',colors.stream,'LineWidth',1.3);
                app.OverviewAxes.XGrid='on';
                head=range(2);i=floor(head);j=min(n,i+1);
                tip=data(i)+(head-i)*(data(j)-data(i));
                set(app.StreamTip,'XData',app.overviewX(head,meta),'YData',tip,'Visible','on');
            else
                set(app.OverviewLine,'Color',colors.series,'LineWidth',.9);
                app.OverviewAxes.XGrid='off';
            end
            limits=app.motifLimits(data(local));
            % Retain the received-prefix scale during streaming so a peak
            % leaving the view does not repeatedly stretch the waveform.
            if app.RealtimeMode && app.Running && ~isempty(app.StreamYLimits),limits=app.StreamYLimits;end
            ylim(app.OverviewAxes,limits);
            xl=app.OverviewAxes.XLim;span=diff(xl);stacked=[0 0];
            for k=1:2
                handles=[app.OverviewMotifs(k) app.SelectionBoxes(k) app.OverviewLabels(k) app.OverviewBands(k)];
                app.OverviewArrows(k).Visible='off';
                if k>numel(pair)
                    set(handles,'Visible','off');continue;
                end
                idx=pair(k):pair(k)+m-1;g=pair(k)+meta.first-1;letter=char('A'+k-1);
                visible=idx(idx>=local(1) & idx<=local(end));
                if isempty(visible)
                    % Outside the view: point to the side where the motif lies.
                    set(handles,'Visible','off');
                    side=1+(idx(1)>local(end));row=stacked(side);stacked(side)=row+1;
                    y=limits(2)-row*.14*diff(limits);
                    if side==1
                        set(app.OverviewArrows(k),'Position',[xl(1) y 0],'HorizontalAlignment','left', ...
                            'String',sprintf('← %c %d',letter,g),'Visible','on');
                    else
                        set(app.OverviewArrows(k),'Position',[xl(2) y 0],'HorizontalAlignment','right', ...
                            'String',sprintf('%c %d →',letter,g),'Visible','on');
                    end
                    continue;
                end
                set(app.OverviewMotifs(k),'XData',app.overviewX(visible,meta),'YData',data(visible),'Visible','on');
                bounds=app.overviewX([visible(1),visible(end)],meta);
                set(app.SelectionBoxes(k),'Position', ...
                    [bounds(1),limits(1),max(eps,bounds(2)-bounds(1)),diff(limits)],'Visible','on');
                set(app.OverviewBands(k),'XData',[bounds(1) bounds(2) bounds(2) bounds(1)], ...
                    'YData',[limits(1) limits(1) limits(2) limits(2)],'Visible','on');
                label=string(sprintf('%c · %d–%d',letter,g,g+m-1));
                if ~app.RealtimeMode
                    when=motifdemo.sampleTime(g,fs);if strlength(when)>0,label=label+" · "+when;end
                end
                % Keep each label inside the plot near either edge.
                centre=mean(bounds);align='center';xPos=centre;
                if centre<xl(1)+.15*span,align='left';xPos=max(xl(1),bounds(1));
                elseif centre>xl(2)-.15*span,align='right';xPos=min(xl(2),bounds(2));end
                yPos=limits(2);
                if k==2 && strcmp(app.OverviewLabels(1).Visible,'on') && ...
                        abs(app.OverviewLabels(1).Position(1)-xPos)<.3*span
                    yPos=limits(2)-.14*diff(limits);
                end
                set(app.OverviewLabels(k),'Position',[xPos yPos 0],'HorizontalAlignment',align, ...
                    'String',label,'Visible','on');
            end
            app.ViewSlider.Limits=[1,max(2,n-w+1)];
            app.ViewSlider.Value=max(1,min(app.ViewSlider.Limits(2),app.ViewStart));
            first=meta.first+local(1)-1;last=meta.first+local(end)-1;
            app.ViewRange.Text=sprintf('Đang xem %d:%d  ·  %d / %d mẫu đã chọn',first,last,w,n);
            tFirst=motifdemo.sampleTime(first,fs);
            if strlength(tFirst)>0
                app.ViewRange.Text=char(string(app.ViewRange.Text)+"  ·  "+tFirst+" → "+motifdemo.sampleTime(last,fs));
            end
            if app.RealtimeMode
                app.ViewRange.Text=sprintf('Đã nhận %d/%d mẫu · 1 mẫu mỗi %g s · đang xem mẫu %d:%d', ...
                    n,numel(app.RunSource),app.PlaybackInterval,first,last);
            end
            app.drawMinimap(data,pair,m,range);
            app.updateNavigation();
        end

        function text=indexAxisLabel(~,fs)
            text='Chỉ số mẫu theo file';
            if isfinite(fs) && fs>0
                if fs>=1
                    text=sprintf('Chỉ số mẫu theo file  ·  fs = %g Hz, t = (i − 1)/fs',fs);
                else
                    text=char("Chỉ số mẫu theo file  ·  1 mẫu / "+motifdemo.sampleTime(1,fs,"count")+", t = (i − 1)/fs");
                end
            end
        end

        function text=samplingText(~,meta,entry)
            text="";fs=NaN;if isfield(meta,'samplingHz'),fs=meta.samplingHz;end
            if isfinite(fs) && fs>0
                if fs>=1,rate=string(sprintf('%g Hz',fs));else,rate="1 mẫu / "+motifdemo.sampleTime(1,fs,"count");end
                text=" · "+rate+" · đoạn dài "+motifdemo.sampleTime(meta.n,fs,"count");
            elseif string(entry.path)~="synthetic"
                text=" · fs chưa có trong manifest (chỉ hiện chỉ số)";
            end
        end

        function drawMinimap(app,data,pair,m,range)
            app.ensureMiniGraphics();
            live=app.RealtimeMode && app.Streaming;now=motifdemo.utcSeconds();
            key=[reshape(pair,1,[]) m];
            % Live streaming redraws at most once per second unless the pair moves;
            % the map may lag the received data but never runs ahead of it.
            if live && now-app.MiniDrawnAt<1 && isequal(key,app.MiniKey),return;end
            app.MiniKey=key;app.MiniDrawnAt=now;
            items=[app.MiniLine app.MiniView app.MiniBands app.MiniLabels];
            if ~app.RealtimeMode && app.StreamToggle.Value
                set(items,'Visible','off');app.MiniDataKey=[];
                set(app.MiniLine,'XData',NaN,'YData',NaN);
                set(app.MiniNote,'String','Streaming: bản đồ chỉ vẽ phần dữ liệu đã nhận sau khi bắt đầu phát','Visible','on');
                return;
            end
            if isempty(data)
                % Drop the drawn samples too, so a hidden map never holds data
                % that a later state could reveal before it is redrawn.
                set(items,'Visible','off');set(app.MiniNote,'String','','Visible','off');
                set(app.MiniLine,'XData',NaN,'YData',NaN);app.MiniDataKey=[];return;
            end
            app.MiniNote.Visible='off';if ~live,app.fitMinimap();end
            % Only received/selected data is drawn. In streaming the x range is
            % the source length, so the drawn part grows from left to right.
            n=numel(data);total=n;if app.RealtimeMode,total=max(n,numel(app.RunSource));end
            dataKey=[n data(1) data(end) total];
            if ~isequaln(dataKey,app.MiniDataKey)
                [x,y]=motifdemo.envelope(data,1500);
                set(app.MiniLine,'XData',x,'YData',y,'Visible','on');
                app.MiniDataKey=dataKey;app.MiniLimits=app.motifLimits(y);
                xlim(app.MiniAxes,[1 max(2,total)]);ylim(app.MiniAxes,app.MiniLimits);
            end
            lo=app.MiniLimits(1);hi=app.MiniLimits(2);
            v=[max(1,range(1)) min(n,range(2))];
            set(app.MiniView,'XData',[v(1) v(2) v(2) v(1)],'YData',[lo lo hi hi],'Visible','on');
            width=max(m,.004*total);
            for k=1:2
                if k>numel(pair),set([app.MiniBands(k) app.MiniLabels(k)],'Visible','off');continue;end
                x0=pair(k);x1=pair(k)+width-1;
                set(app.MiniBands(k),'XData',[x0 x1 x1 x0],'YData',[lo lo hi hi],'Visible','on');
                set(app.MiniLabels(k),'Position',[x1+.004*total hi 0],'Visible','on');
            end
        end

        function fitMinimap(app)
            % Align the map's plot box with the main chart's plot box.
            if isempty(app.MiniAxes) || ~isgraphics(app.MiniAxes),return;end
            holder=app.MiniAxes.Parent;p=holder.Position;inner=app.OverviewAxes.InnerPosition;
            if p(3)<20 || p(4)<6,return;end
            x=inner(1)-p(1);w=inner(3);
            if w<20 || x<0 || x+w>p(3)+1,x=2;w=p(3)-4;end
            % Normalized units: the box keeps filling the panel when it resizes.
            target=[x/p(3) 2/p(4) w/p(3) (p(4)-4)/p(4)];
            if any(abs(app.MiniAxes.InnerPosition-target)>.003),app.MiniAxes.InnerPosition=target;end
        end

        function ensureMiniGraphics(app)
            if ~isempty(app.MiniLine) && isgraphics(app.MiniLine),return;end
            ax=app.MiniAxes;cla(ax);colors=motifdemo.palette();
            app.MiniView=patch(ax,'XData',[0 0 0 0],'YData',[0 0 0 0],'FaceColor',colors.view, ...
                'FaceAlpha',.6,'EdgeColor',colors.muted,'LineWidth',.75,'HitTest','off', ...
                'Visible','off','Tag','minimap-view');
            app.MiniLine=line(ax,'XData',NaN,'YData',NaN,'Color',colors.series,'LineWidth',.75, ...
                'HitTest','off','Tag','minimap-series');
            app.MiniBands=gobjects(1,2);app.MiniLabels=gobjects(1,2);
            for k=1:2
                color=colors.A;if k==2,color=colors.B;end
                app.MiniBands(k)=patch(ax,'XData',[0 0 0 0],'YData',[0 0 0 0],'FaceColor',color, ...
                    'FaceAlpha',.85,'EdgeColor','none','HitTest','off','Visible','off', ...
                    'Tag',sprintf('minimap-band-%c',char('A'+k-1)));
                app.MiniLabels(k)=text(ax,0,0,char('A'+k-1),'FontSize',9,'FontWeight','bold', ...
                    'Color',colors.ink,'VerticalAlignment','top','HitTest','off','Clipping','on', ...
                    'Visible','off');
            end
            app.MiniNote=text(ax,.5,.5,'','Units','normalized','HorizontalAlignment','center', ...
                'FontSize',10,'Color',colors.muted,'HitTest','off','Visible','off');
            app.MiniDataKey=[];app.MiniKey=[];
        end

        function onMiniClick(app,event)
            if ~app.canBrowseNow(),return;end
            data=app.overviewData();n=numel(data);if n==0,return;end
            w=min(n,max(4,round(app.WindowSize.Value)));
            app.ViewStart=max(1,min(n-w+1,round(event.IntersectionPoint(1)-w/2)));
            app.drawOverview(app.OverviewPair);
        end

        function focusPair(app,pair,m)
            % Both motifs when they fit in the current window, otherwise A;
            % the window size itself is never changed automatically.
            data=app.overviewData();n=numel(data);
            if n==0 || numel(pair)~=2,return;end
            w=min(n,max(4,round(app.WindowSize.Value)));
            s=min(pair);e=max(pair)+m-1;
            if e-s+1<=w,start=round((s+e)/2-w/2);else,start=pair(1)-floor((w-m)/2);end
            app.ViewStart=max(1,min(n-w+1,start));
        end

        function fitPair(app)
            if ~app.canBrowseNow() || ~isfield(app.CurrentResult,'pair'),return;end
            data=app.overviewData();n=numel(data);m=app.CurrentResult.m;p=app.CurrentResult.pair;
            s=min(p);e=max(p)+m-1;margin=max(m,round(.05*(e-s+1)));
            w=min(n,e-s+1+2*margin);app.WindowSize.Value=max(4,w);
            app.ViewStart=max(1,min(n-w+1,s-margin));app.drawOverview(app.CurrentResult.pair);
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
            ax=app.OverviewAxes;cla(ax);colors=motifdemo.palette();
            app.OverviewBands=gobjects(1,2);
            for k=1:2
                color=colors.A;if k==2,color=colors.B;end
                app.OverviewBands(k)=patch(ax,'XData',[0 0 0 0],'YData',[0 0 0 0],'FaceColor',color, ...
                    'FaceAlpha',.10,'EdgeColor','none','HitTest','off','Visible','off', ...
                    'Tag',sprintf('overview-band-%c',char('A'+k-1)));
            end
            app.OverviewLine=line(ax,'XData',NaN,'YData',NaN, ...
                'Color',colors.series,'LineWidth',.9,'Tag','overview-series');
            app.StreamTip=line(ax,'XData',NaN,'YData',NaN,'LineStyle','none', ...
                'Marker','o','MarkerSize',5,'Color',colors.streamTip, ...
                'MarkerFaceColor',colors.streamTip,'HitTest','off','Tag','stream-tip','Visible','off');
            app.OverviewMotifs=gobjects(1,2);app.OverviewLabels=gobjects(1,2);
            app.SelectionBoxes=gobjects(1,2);app.OverviewArrows=gobjects(1,2);
            for k=1:2
                color=colors.A;style='-';if k==2,color=colors.B;style='--';end
                letter=char('A'+k-1);
                app.OverviewMotifs(k)=line(ax,'XData',NaN,'YData',NaN,'Color',color, ...
                    'LineStyle',style,'LineWidth',2,'Tag',sprintf('overview-motif-%c',letter));
                app.SelectionBoxes(k)=rectangle(ax,'Position',[1 0 1 1], ...
                    'EdgeColor',color,'LineStyle',style,'LineWidth',.9,'HitTest','off');
                app.OverviewLabels(k)=text(ax,1,0,letter,'Color',colors.ink,'FontWeight','bold', ...
                    'FontSize',10,'VerticalAlignment','top','HorizontalAlignment','center', ...
                    'Tag',sprintf('overview-label-%c',letter));
                app.OverviewArrows(k)=text(ax,1,0,'','Color',colors.ink,'FontWeight','bold', ...
                    'FontSize',10,'VerticalAlignment','top','Visible','off','HitTest','off', ...
                    'Tag',sprintf('overview-arrow-%c',letter));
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
            if ~app.canBrowseNow(),return;end
            app.ViewStart=round(value);app.drawOverview(app.OverviewPair);
        end

        function goToMotif(app,k)
            if ~app.canBrowseNow() || ~isfield(app.CurrentResult,'pair'),return;end
            app.ViewStart=max(1,app.CurrentResult.pair(k)-floor((app.WindowSize.Value-app.CurrentResult.m)/2));
            app.drawOverview(app.CurrentResult.pair);
        end

        function ok=canBrowseNow(app)
            % Offline data can be browsed right after Nạp; streaming data only
            % after its session ends, so the future is never shown early.
            ok=~app.Running && ~app.Streaming && (app.CanBrowse || app.previewBrowse());
        end

        function ok=previewBrowse(app)
            ok=~app.RealtimeMode && ~app.StreamToggle.Value && ~isempty(app.T);
        end

        function updateNavigation(app)
            browse=app.canBrowseNow();
            app.ViewSlider.Enable='off';app.ToA.Enable='off';app.ToB.Enable='off';app.FitButton.Enable='off';
            if browse
                data=app.overviewData();
                if numel(data)>round(app.WindowSize.Value),app.ViewSlider.Enable='on';end
                if isfield(app.CurrentResult,'pair') && string(app.CurrentResult.status)=="completed"
                    app.ToA.Enable='on';app.ToB.Enable='on';app.FitButton.Enable='on';
                end
            end
            if app.Streaming
                app.ViewState.Text=sprintf('1 mẫu / %g s',app.PlaybackInterval);
            elseif app.Running
                app.ViewState.Text='Đang tính';
            elseif browse
                app.ViewState.Text='Kéo để xem';
            else
                app.ViewState.Text='Xem trước';
            end
        end

        function updateCardHighlight(app)
            tracked=0;
            if isfield(app.CurrentResult,'id') && ~isempty(app.JobIds)
                hit=find(app.JobIds==string(app.CurrentResult.id),1);if ~isempty(hit),tracked=hit;end
            end
            if tracked==app.TrackedCard,return;end
            app.TrackedCard=tracked;colors=motifdemo.palette();
            for k=1:numel(app.CardPanels)
                if ~isgraphics(app.CardPanels{k}),continue;end
                if k==tracked && numel(app.CardPanels)>1
                    app.CardPanels{k}.HighlightColor=colors.ink;app.CardPanels{k}.BorderWidth=2;
                else
                    app.CardPanels{k}.HighlightColor=colors.border;app.CardPanels{k}.BorderWidth=1;
                end
            end
        end

        function refreshTable(app)
            if isempty(app.ResultTable) || ~isgraphics(app.ResultTable),return;end
            if isempty(app.JobIds)
                try
                    ids=app.selectedJobs();
                catch
                    ids=strings(0);
                end
                entries=cell(1,numel(ids));meta=app.Metadata;m=app.M.Value;
                for k=1:numel(ids),entries{k}=app.waitingEntry(ids(k));end
            else
                entries=cell(1,numel(app.JobIds));meta=app.RunMetadata;m=app.RunLength;
                for k=1:numel(app.JobIds)
                    live=k<=numel(app.LiveResults) && ~isempty(app.LiveResults{k});
                    done=k<=numel(app.Results) && ~isempty(app.Results{k});
                    if live && ((app.RealtimeMode && app.Running) || ~done)
                        entries{k}=app.LiveResults{k};
                    elseif done
                        entries{k}=app.Results{k};
                    else
                        entries{k}=app.waitingEntry(app.JobIds(k));
                    end
                end
            end
            [rows,summary,tip]=motifdemo.resultRows(entries,meta,m);
            if ~isequal(rows,app.TableData),app.ResultTable.Data=rows;app.TableData=rows;end
            app.BatchSummary.Text=char(summary);app.BatchSummary.Tooltip=char(tip);
        end

        function entry=waitingEntry(app,id)
            row=app.Catalog([app.Catalog.id]==string(id));
            entry=struct('id',row.id,'family',row.family,'version',row.version,'status',"waiting");
        end

        function onResultView(app)
            table=string(app.ResultView.Value)=="table";
            app.ResultTable.Visible=matlab.lang.OnOffSwitchState(table);
            app.Cards.Visible=matlab.lang.OnOffSwitchState(~table);
            app.refreshTable();
        end

        function onTableSelect(app,event)
            if app.Updating || isempty(event.Indices),return;end
            k=event.Indices(1,1);
            if k<=numel(app.Results) && ~isempty(app.Results{k}) && string(app.Results{k}.status)=="completed"
                app.showResult(k);
            end
        end

        function topic=compareTopic(app)
            topic="compare";if string(app.ResultView.Value)=="table",topic="table";end
        end

        function window=showConceptHelp(app,topic)
            id="concept-"+string(topic);
            app.HelpWindows=app.HelpWindows(cellfun(@(w)isgraphics(w),app.HelpWindows));
            for k=1:numel(app.HelpWindows)
                data=app.HelpWindows{k}.UserData;
                if isstruct(data) && isfield(data,'id') && string(data.id)==id
                    window=app.HelpWindows{k};window.Visible=app.Figure.Visible;return;
                end
            end
            window=motifdemo.conceptHelp(string(topic),string(app.Figure.Visible));
            app.HelpWindows{end+1}=window;
        end

        function startStream(app)
            if ~app.Running || ~app.RealtimeMode || ~isfinite(app.StreamEpoch),return;end
            if strlength(string(app.RunFolder))>0 && isfile(fullfile(app.RunFolder,'cancel')),return;end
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
            if app.IncrementalMode && ~isempty(app.Engine)
                app.ingestIncremental(previous,count);
                if count==numel(app.RunSource) && strlength(app.PendingFinish)==0
                    app.PendingFinish=string(sprintf(['Hoàn tất streaming gia tăng · %d mẫu · trung bình %.3f ms/mẫu ' ...
                        '· motif exact trên toàn bộ dữ liệu đã nhận'],count, ...
                        1000*app.EngineCost(2)/max(1,app.EngineCost(1))));
                    if ~app.Streaming,app.finishRun(app.PendingFinish);return;end
                end
            end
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
            lines=[motifdemo.familyName(entry.family)+" · "+entry.version;"";entry.author;entry.source; ...
                "Nguồn gốc: "+entry.file;"";"Bản tích hợp của MOMP Lab · xem ui/INTEGRATIONS.md"; ...
                "MASS V2/V3/V4 nằm trong nhóm STAMP: cùng vòng lặp STAMP, chỉ thay chương trình con MASS."];
            if ~isempty(fieldnames(app.Metadata)),lines=[lines;"";"Dataset: "+app.Metadata.path;app.Metadata.source];end
            % One owned window: reused, follows the app visibility, closed with the app.
            if ~isempty(app.SourceWindow) && isgraphics(app.SourceWindow)
                window=app.SourceWindow;
                current=findobj(window,'Tag','source-current');
                if ~isempty(current),current.Value=cellstr(lines);end
                window.Visible=app.Figure.Visible;
                if string(window.Visible)=="on",figure(window);end
                return;
            end
            window=motifdemo.sourceBrowser(app.Root,lines,string(app.Figure.Visible));
            app.SourceWindow=window;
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
            if ~isempty(app.SourceWindow) && isgraphics(app.SourceWindow),delete(app.SourceWindow);end
            app.SourceWindow=[];
            if app.Running && strlength(string(app.RunFolder))>0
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

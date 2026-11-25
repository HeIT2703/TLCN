classdef MotifDetailApp < handle
    %MOTIFDETAILAPP Snapshot-bound motifs and measured algorithm checkpoints.
    properties
        Figure
        Result
        Data
        Metadata
        AxesA
        AxesB
        OverlayAxes
        SpareAxes
        Normalized
        Steps
        StepText
        Descriptions
        ProgressAxes
        TraceSlider
        TraceInfo
        PairInfo
        Trace = {}
        TraceIndex = 1
    end
    methods
        function app=MotifDetailApp(result,T,meta,options)
            arguments
                result
                T
                meta
                options.Visible (1,1) string = "on"
            end
            app.Result=result;app.Data=T;app.Metadata=meta;
            if isfield(result,'trace'),app.Trace=result.trace;end
            app.Figure=uifigure('Name',char(result.family+" · Motif & các bước"), ...
                'Color','white','Position',[120 90 1280 810],'Visible',options.Visible);
            app.Figure.CloseRequestFcn=@(~,~)app.close();
            grid=uigridlayout(app.Figure,[6 1],'RowHeight',{38,24,'1.1x',30,'1x',26}, ...
                'Padding',[22 15 22 12],'RowSpacing',10,'BackgroundColor','white');
            head=uigridlayout(grid,[1 2],'ColumnWidth',{'1x',380},'Padding',[0 0 0 0],'BackgroundColor','white');
            name=uilabel(head,'Text',char(motifdemo.familyName(result.family)+" · "+result.version), ...
                'FontSize',21,'FontWeight','bold','FontColor',[.13 .15 .18]);
            name.Tooltip=char(result.author+newline+result.source);
            runtime=sprintf('d_z %.6g  ·  r %.5f  ·  %.4f s',result.distance,result.correlation,result.runtime);
            label=uilabel(head,'Text',runtime,'HorizontalAlignment','right','FontSize',13);
            if isfield(result,'runtimes') && numel(result.runtimes)>1
                label.Tooltip=sprintf('Runtime median: %s s',mat2str(result.runtimes,5));
            end
            app.PairInfo=uilabel(grid,'Text','','FontColor',[.39 .42 .46],'FontSize',12);
            plots=uigridlayout(grid,[1 3],'ColumnWidth',{'1x','1x','1.15x'}, ...
                'Padding',[0 0 0 0],'ColumnSpacing',18,'BackgroundColor','white');
            app.AxesA=uiaxes(plots);app.AxesB=uiaxes(plots);app.OverlayAxes=uiaxes(plots);
            app.SpareAxes=uiaxes('Parent',app.Figure,'Visible','off','Position',[0 0 1 1]);
            for ax=[app.AxesA app.AxesB app.OverlayAxes],app.style(ax);end
            toggles=uigridlayout(grid,[1 2],'ColumnWidth',{'1x',280},'Padding',[0 0 0 0],'BackgroundColor','white');
            uilabel(toggles,'Text','A/B: biên độ gốc, cùng thang đo · Biểu đồ chồng: căn theo vị trí 1:m', ...
                'FontSize',11,'FontColor',[.39 .42 .46]);
            app.Normalized=uicheckbox(toggles,'Text','Z-normalize biểu đồ chồng','Value',true, ...
                'ValueChangedFcn',@(~,~)app.selectTrace(app.TraceIndex));
            bottom=uigridlayout(grid,[1 2],'ColumnWidth',{'1x','1x'},'ColumnSpacing',25, ...
                'Padding',[0 0 0 0],'BackgroundColor','white');
            teaching=uigridlayout(bottom,[2 1],'RowHeight',{25,'1x'},'Padding',[0 0 0 0],'BackgroundColor','white');
            uilabel(teaching,'Text','Cách thuật toán chạy · chọn bước để đọc','FontSize',14,'FontWeight','bold');
            explanation=uigridlayout(teaching,[1 2],'ColumnWidth',{215,'1x'},'Padding',[0 0 0 0], ...
                'ColumnSpacing',10,'BackgroundColor','white');
            [titles,app.Descriptions]=motifdemo.algorithmSteps(result);
            app.Steps=uilistbox(explanation,'Items',cellstr(titles),'ItemsData',1:numel(titles), ...
                'Value',1,'FontSize',12,'ValueChangedFcn',@(~,~)app.showStep());
            app.StepText=uitextarea(explanation,'Editable','off','FontSize',13,'FontName','Segoe UI', ...
                'Value',cellstr(app.Descriptions(1)));
            history=uigridlayout(bottom,[4 1],'RowHeight',{24,'1x',20,36}, ...
                'Padding',[0 0 0 0],'RowSpacing',4,'BackgroundColor','white');
            uilabel(history,'Text','Lịch sử đo · kéo mốc để xem cặp tạm thời','FontSize',14,'FontWeight','bold');
            app.ProgressAxes=uiaxes(history);app.style(app.ProgressAxes);
            xlabel(app.ProgressAxes,'Elapsed tại checkpoint (s)');ylabel(app.ProgressAxes,'Khoảng cách tốt nhất d_z');
            disableDefaultInteractivity(app.ProgressAxes);app.ProgressAxes.Toolbar.Visible='off';
            app.TraceSlider=uislider(history,'Limits',[1 max(2,numel(app.Trace))],'Value',max(1,numel(app.Trace)), ...
                'MajorTicks',[],'MinorTicks',[],'ValueChangingFcn',@(~,e)app.selectTrace(e.Value), ...
                'ValueChangedFcn',@(~,e)app.selectTrace(e.Value));
            app.TraceInfo=uilabel(history,'Text','','FontSize',11,'WordWrap','on','FontColor',[.39 .42 .46]);
            note="Các bước bên trái giải thích cách tính; các mốc bên phải là số đo thực, đã lấy mẫu giới hạn.";
            if isfield(result,'traceRepeat')
                note=note+sprintf(' Lịch sử lần %d (%.4f s); runtime phía trên là median nếu lặp.',result.traceRepeat,result.traceRuntime);
            end
            uilabel(grid,'Text',char(note),'FontSize',10,'WordWrap','on','FontColor',[.39 .42 .46]);
            if isempty(app.Trace),app.TraceSlider.Enable='off';end
            app.selectTrace(max(1,numel(app.Trace)));
        end

        function showStep(app)
            app.StepText.Value=cellstr(app.Descriptions(app.Steps.Value));
        end

        function selectTrace(app,value)
            if ~isgraphics(app.Figure),return;end
            app.TraceIndex=max(1,min(max(1,numel(app.Trace)),round(value)));
            pair=app.Result.pair;partial=false;
            if ~isempty(app.Trace)
                event=app.Trace{app.TraceIndex};pair=event.pair;
                partial=string(event.phase)~="Hoàn tất";
                app.TraceSlider.Value=app.TraceIndex;
                summary=string(sprintf('Mốc %d/%d · %s · %g/%g · %.3f s', ...
                    app.TraceIndex,numel(app.Trace),event.phase,event.done,event.total,event.elapsed));
                if isfield(event.extra,'remainingSamples')
                    summary=summary+sprintf(' · %d mẫu còn lại',event.extra.remainingSamples);
                end
                if isfield(event.extra,'queryIndex')
                    summary=summary+sprintf(' · query %d',event.extra.queryIndex);
                end
                app.TraceInfo.Text=summary;
            else
                app.TraceInfo.Text='Không có checkpoint lưu cho kết quả này · đang xem cặp cuối';
            end
            app.plotHistory();
            if numel(pair)~=2 || any(~isfinite(pair)) || any(pair<1) || ...
                    any(pair>numel(app.Data)-app.Result.m+1) || diff(sort(pair))<=floor(app.Result.m/2)
                for ax=[app.AxesA app.AxesB app.OverlayAxes],cla(ax);legend(ax,'off');end
                app.PairInfo.Text='Mốc này không lưu cặp motif hợp lệ · chọn mốc có cặp hoặc kết quả cuối';return;
            end
            pair=sort(pair);m=app.Result.m;g=pair+app.Metadata.first-1;
            a=app.Data(pair(1):pair(1)+m-1);b=app.Data(pair(2):pair(2)+m-1);
            bounds=[min([a(:);b(:)]),max([a(:);b(:)])];bounds=bounds+[-1 1]*max(.01,.1*diff(bounds));
            axes=[app.AxesA app.AxesB];values={a,b};colors=motifdemo.palette();
            fs=NaN;if isfield(app.Metadata,'samplingHz'),fs=app.Metadata.samplingHz;end
            for k=1:2
                ax=axes(k);style='-';color=colors.A;if k==2,style='--';color=colors.B;end
                plot(ax,g(k):g(k)+m-1,values{k},'Color',color,'LineStyle',style,'LineWidth',1.8,'Tag','detail-raw');
                app.style(ax);
                heading=sprintf('%c · %d:%d',char('A'+k-1),g(k),g(k)+m-1);
                when=motifdemo.sampleTime(g(k),fs);
                if strlength(when)>0,heading=heading+" · t = "+when;end
                title(ax,heading);
                xlim(ax,[g(k),g(k)+m-1]);ylim(ax,bounds);ax.XAxis.Exponent=0;
                xlabel(ax,'Chỉ số mẫu theo file');ylabel(ax,'Biên độ gốc');
            end
            motifdemo.plotPair(app.OverlayAxes,app.SpareAxes,a,b,true,app.Normalized.Value);
            app.style(app.OverlayAxes);
            title(app.OverlayAxes,'Chồng A/B');
            d=norm(motifdemo.normalize(a)-motifdemo.normalize(b));
            state='Kết quả cuối · exact';if partial,state='Cặp tạm thời tại checkpoint';end
            if isfield(app.Result,'streamTick')
                state=sprintf('Realtime · nhịp %d · %d mẫu · exact tại mốc này',app.Result.streamTick,app.Result.n);
                if partial,state=sprintf('Realtime · nhịp %d · cặp tạm thời trên %d mẫu',app.Result.streamTick,app.Result.n);end
            end
            app.PairInfo.Text=sprintf('%s · m=%d · A %d:%d · B %d:%d · d_z %.6g', ...
                state,m,g(1),g(1)+m-1,g(2),g(2)+m-1,d);
        end

        function plotHistory(app)
            cla(app.ProgressAxes);
            if isempty(app.Trace),return;end
            elapsed=cellfun(@(e)e.elapsed,app.Trace);
            values=nan(size(elapsed));
            for k=1:numel(app.Trace)
                e=app.Trace{k};
                if isscalar(e.distance) && isfinite(e.distance) && numel(e.pair)==2,values(k)=e.distance;end
            end
            % Checkpoints without a valid pair carry no distance. Plot only the
            % measured points so the convergence line is continuous.
            valid=isfinite(values);
            plot(app.ProgressAxes,elapsed(valid),values(valid),'-o','Color',motifdemo.palette().A, ...
                'MarkerSize',4,'LineWidth',1.4,'Tag','detail-history');
            app.style(app.ProgressAxes);app.ProgressAxes.Toolbar.Visible='off';
            disableDefaultInteractivity(app.ProgressAxes);
            xlabel(app.ProgressAxes,'Elapsed tại checkpoint (s)');ylabel(app.ProgressAxes,'Khoảng cách tốt nhất d_z');
            hold(app.ProgressAxes,'on');
            xline(app.ProgressAxes,elapsed(app.TraceIndex),':','Color',[.39 .42 .46]);hold(app.ProgressAxes,'off');
        end

        function style(~,ax)
            ax.Color=[1 1 1];ax.FontName='Segoe UI';ax.FontSize=11;ax.Box='off';
            ax.XColor=[.39 .42 .46];ax.YColor=[.39 .42 .46];ax.YGrid='on';ax.GridAlpha=.09;
            ax.TitleFontWeight='normal';ax.TickDir='out';
        end

        function close(app)
            if isgraphics(app.Figure),delete(app.Figure);end
        end
    end
end

% Diagnose "minimap ahead of received data" seen in verify_worker_runs W4.
here=fileparts(mfilename('fullpath'));
root='D:\Learning\KLCN\Code';cd(root);addpath(root,fullfile(root,'ui'));
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
rng(91);T=randn(48,1);q=randn(4,1);later=randn(4,1);
T(3:6)=q;T(9:12)=q+.05*randn(4,1);T(41:44)=later;T(45:48)=later;
app.Mode.Value='single';app.Family.Value='STOMP';app.onFamily();app.M.Value=4;
app.T=T;app.Metadata.first=5001;app.Metadata.last=5048;app.Metadata.n=48;app.Metadata.originalN=5048;
app.WindowSize.Value=12;app.StreamToggle.Value=true;app.StreamInterval.Value=.12;
app.startRun();started=tic;rows=strings(0,1);bad=0;
while app.Running && toc(started)<180
    drawnow;pause(.1);
    series=findobj(app.MiniAxes,'Tag','minimap-series');
    line=findobj(app.OverviewAxes,'Tag','overview-series');
    count=numel(app.RunData);
    drawn=series.XData(isfinite(series.XData));mx=max([-Inf drawn(:)']);lx=max([-Inf reshape(line.UserData,1,[])]);
    rows(end+1,1)=sprintf('t=%.2f epoch=%d streaming=%d realtime=%d count=%d received=%d miniMax=%g lineVisible=%s lineMax=%g view=%s', ...
        toc(started),isfinite(app.StreamEpoch),app.Streaming,app.RealtimeMode,count,app.ReceivedCount,mx, ...
        line.Visible,lx,mat2str(app.OverviewAxes.XLim,4)); %#ok<SAGROW>
    if mx>count || (strcmp(line.Visible,'on') && lx>count),bad=bad+1;rows(end)=rows(end)+"  <-- BAD";end
end
writelines(rows,fullfile(here,'diagnose_stream_minimap.txt'));
fprintf('BAD=%d ROWS=%d\n',bad,numel(rows));disp(rows(contains(rows,'BAD') | (1:numel(rows))'<=3));

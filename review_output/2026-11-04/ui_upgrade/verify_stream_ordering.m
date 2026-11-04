% Repeat the streaming display check three times. For every observation the
% drawn indices are compared with the received count read BEFORE and AFTER the
% graphics query. A display that is truly ahead fails both; a callback that
% delivers samples during the query only fails the "before" reading.
here=fileparts(mfilename('fullpath'));
root='D:\Learning\KLCN\Code';cd(root);addpath(root,fullfile(root,'ui'));
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
rng(91);T=randn(48,1);q=randn(4,1);later=randn(4,1);
T(3:6)=q;T(9:12)=q+.05*randn(4,1);T(41:44)=later;T(45:48)=later;
summary=struct('run',{},'observations',{},'aheadOfBefore',{},'aheadOfAfter',{});
for run=1:3
    app.Mode.Value='single';app.Family.Value='STOMP';app.onFamily();app.M.Value=4;
    app.T=T;app.Metadata.first=5001;app.Metadata.last=5048;app.Metadata.n=48;app.Metadata.originalN=5048;
    app.WindowSize.Value=12;app.StreamToggle.Value=true;app.StreamInterval.Value=.12;
    app.startRun();started=tic;obs=0;before=0;after=0;
    while app.Running && toc(started)<180
        drawnow;pause(.05);
        if ~isfinite(app.StreamEpoch),continue;end
        countBefore=numel(app.RunData);
        series=findobj(app.MiniAxes,'Tag','minimap-series');line=findobj(app.OverviewAxes,'Tag','overview-series');
        mini=series.XData(isfinite(series.XData));main=[];
        if strcmp(line.Visible,'on'),main=line.UserData;end
        drawn=max([-Inf;mini(:);main(:)]);
        countAfter=numel(app.RunData);
        obs=obs+1;before=before+(drawn>countBefore);after=after+(drawn>countAfter);
    end
    assert(~app.Running);
    summary(end+1)=struct('run',run,'observations',obs,'aheadOfBefore',before,'aheadOfAfter',after); %#ok<SAGROW>
    fprintf('RUN %d obs=%d aheadOfBefore=%d aheadOfAfter=%d\n',run,obs,before,after);
    app.StreamToggle.Value=false;app.onStreamToggle();
end
fid=fopen(fullfile(here,'stream_ordering.json'),'w','n','UTF-8');
fprintf(fid,'%s',jsonencode(summary,'PrettyPrint',true));fclose(fid);
assert(all([summary.aheadOfAfter]==0),'Display ahead of the received data.');
fprintf('STREAM_ORDERING_PASS\n');

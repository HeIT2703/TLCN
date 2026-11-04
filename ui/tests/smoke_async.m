function smoke_async
% End-to-end native UI -> child MATLAB -> events -> saved results.
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(root);
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
app.Count.Value=256;app.M.Value=16;assert(app.loadData());
for mode=["single","families","versions"]
    app.Mode.Value=char(mode);
    if mode=="versions",app.Family.Value='STAMP';app.onFamily();else,app.onMode();end
    app.Repeats.Value=2;
    app.StreamToggle.Value=false;
    app.startRun();assert(app.Running,'Worker did not start.');
    assert(~app.Streaming && strcmp(app.ViewSlider.Enable,'off'));
    waitFor(app,180);
    for k=1:numel(app.Results)
        r=app.Results{k};
        assert(string(r.status)=="completed",'%s: %s',mode,jsonencode(r));
        assert(numel(r.runtimes)==2 && r.runtime==median(r.runtimes));
        assert(r.traceRepeat==2 && numel(r.trace)>0 && numel(r.trace)<=400);
        assert(isfile(fullfile(app.RunFolder,sprintf('job_%03d.mat',k))));
    end
    distances=cellfun(@(r)r.distance,app.Results);
    assert(max(distances)-min(distances)<1e-6);
    assert(app.CanBrowse && numel(app.CardAxesA)==numel(app.Results));
    for k=1:numel(app.CardAxesA)
        lines=findobj(app.CardAxesA{k},'Type','line');
        assert(numel(lines)==2 && all(arrayfun(@(l)numel(l.XData)==app.M.Value,lines)));
    end
    fprintf('ASYNC_MODE_PASS=%s JOBS=%d\n',mode,numel(app.Results));
end
% Stop after real computation starts; do not manufacture a completed result.
app.Mode.Value='single';app.Family.Value='STAMP';app.onFamily();
app.Count.Value=4096;app.M.Value=64;app.loadData();app.Repeats.Value=20;
app.startRun();started=tic;
app.stopStream();
while isempty(fieldnames(app.LastProgress)) && app.Running && toc(started)<150
    drawnow;pause(.2);
end
assert(app.Running,'Expected an active job to cancel.');
app.stopRun();waitFor(app,30);
assert(~app.Results{1}.exact);
assert(ismember(string(app.Results{1}.status),["cancelled","not_completed"]));
fprintf('ASYNC_CANCELLATION_PASS=1\n');
end
function waitFor(app,seconds)
started=tic;reported=-inf;
while app.Running && toc(started)<seconds
    drawnow;pause(.2);
    if toc(started)-reported>15
        fprintf('ASYNC_STATUS=%s\n',app.Status.Text);reported=toc(started);
    end
end
assert(~app.Running,'Async test timeout: %s',app.Status.Text);
end

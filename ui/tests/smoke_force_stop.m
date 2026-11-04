function smoke_force_stop
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(root);
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
app.Family.Value='STAMP';app.onFamily();app.Repeats.Value=20;
app.startRun();assert(app.Running);
started=tic;
while isempty(fieldnames(app.LastProgress)) && app.Running && toc(started)<150
    drawnow;pause(.2);
end
assert(app.Running,'Expected active computation.');
workerPid=app.Process.Id;
app.stopRun();app.stopRun();
started=tic;
while app.Process.isAlive() && toc(started)<10
    pause(.1);
end
assert(~app.Process.isAlive());
assert(~app.Results{1}.exact);
fprintf('FORCE_STOP_PROCESS_TREE_PASS=1 ROOT_PID=%d\n',workerPid);
end

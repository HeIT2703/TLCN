function capture_demo
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(root);
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
app.Mode.Value='families';app.onMode();app.startRun();
assert(app.Running,'Worker did not start');
started=tic;reported=-inf;
while app.Running && toc(started)<180
    drawnow;pause(.2);
    if toc(started)-reported>15
        fprintf('CAPTURE_STATUS=%s\n',app.Status.Text);reported=toc(started);
    end
end
assert(~app.Running,'Demo worker timeout');
assert(all(cellfun(@(r)string(r.status)=="completed",app.Results)));
app.showResult(1);
distances=cellfun(@(r)r.distance,app.Results);
assert(max(distances)-min(distances)<1e-6);
drawnow;
out=fullfile(root,'results','smoke-images');if ~isfolder(out),mkdir(out);end
exportapp(app.Figure,fullfile(out,'momp-lab.png'));
fprintf('CAPTURE_DEMO_PASS=1 RESULTS=%s\n',app.RunFolder);
for k=1:numel(app.Results)
    r=app.Results{k};
    fprintf('CAPTURE_RESULT=%s pair=%s d_z=%.10g runtime=%.4f\n', ...
        r.id,mat2str(r.pair),r.distance,r.runtime);
end
end

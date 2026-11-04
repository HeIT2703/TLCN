% Existing smoke scripts after the UI upgrade, plus the one-row STOMP batch
% layout and a rerun of verify_worker_runs. Some smokes export into
% docs/images; that folder is restored from git afterwards (see COMPLETION.md).
here=fileparts(mfilename('fullpath'));
root='D:\Learning\KLCN\Code';cd(root);addpath(root,fullfile(root,'ui'),fullfile(root,'ui','tests'));
images=fullfile(here,'smoke_images');if ~isfolder(images),mkdir(images);end
names=["smoke_ui","smoke_async","smoke_force_stop","smoke_realtime","smoke_smoothing","smoke_imports"];
outcome=struct('name',{},'passed',{},'seconds',{},'message',{});
for name=names
    started=tic;message="";passed=true;
    try
        switch name
            case "smoke_ui",run(fullfile(root,'ui','tests','smoke_ui.m'));
            case "smoke_imports",smoke_imports(images);
            otherwise,feval(char(name));
        end
    catch exception
        passed=false;message=string(getReport(exception,'extended','hyperlinks','off'));
    end
    close(findall(groot,'Type','figure'));
    outcome(end+1)=struct('name',name,'passed',passed,'seconds',toc(started),'message',message); %#ok<SAGROW>
    fprintf('SMOKE %s passed=%d %.1fs\n',name,passed,toc(started));
    if ~passed,fprintf('%s\n',message);end
end
% One-row Batch phiên bản (STOMP) at 1180x780: "Chạy tuần tự" must stay readable.
app=run_motif_demo(Visible="off");
app.Mode.Value='versions';app.Family.Value='STOMP';app.onFamily();
app.Figure.Position=[40 40 1180 780];drawnow;pause(2.5);drawnow;pause(.5);drawnow;
label=findobj(app.Figure,'Tag','batch-execution-label');
exportapp(app.Figure,fullfile(here,'screens','14-stomp-one-row-batch-1180.png'));
row=struct('batchRowHeight',app.MainGrid.RowHeight{4},'labelPosition',label.Position);
app.close();
fid=fopen(fullfile(here,'smoke_results.json'),'w','n','UTF-8');
fprintf(fid,'%s',jsonencode(struct('smokes',outcome,'stompOneRow',row),'PrettyPrint',true));fclose(fid);
fprintf('SMOKES_DONE failed=%d\n',nnz(~[outcome.passed]));
run(fullfile(here,'verify_worker_runs.m'));

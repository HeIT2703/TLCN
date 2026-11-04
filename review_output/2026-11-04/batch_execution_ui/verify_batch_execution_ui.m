function evidence=verify_batch_execution_ui
% Verify actual native layout/callbacks; the scheduling code is untouched.
out=fileparts(mfilename('fullpath'));root=fileparts(fileparts(fileparts(out)));
addpath(root,fullfile(root,'ui'));
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
app.Mode.Value='families';app.onMode();
assert(isequal(app.selectedJobs(),["momp_v9","stamp","stomp"]));
render(app.Figure,fullfile(out,'families-1460.png'));
app.Figure.Position=[70 70 1180 780];
render(app.Figure,fullfile(out,'families-1180.png'));
cases=inspectCase(app,"families");
app.Mode.Value='versions';
families=["MOMP","STAMP","STOMP"];counts=[7 4 1];
for k=1:3
    app.Family.Value=char(families(k));app.onFamily();
    assert(numel(app.selectedJobs())==counts(k));
    render(app.Figure,fullfile(out,lower(families(k))+"-versions-1180.png"));
    cases(end+1)=inspectCase(app,"versions");
end
app.Mode.Value='single';app.onMode();
assert(strcmp(app.BatchGrid.Visible,'off') && app.MainGrid.RowHeight{4}==0);
assert(strcmp(app.StreamToggle.Enable,'on'));

app.Mode.Value='families';app.onMode();
app.Figure.Visible='on';
button=findobj(app.BatchGrid,'Tag','batch-execution-help');
callback=button.ButtonPushedFcn;callback(button,[]);drawnow;
render(app.Figure,fullfile(out,'execution-help.png'));
evidence=struct('cases',cases,'singleModeHidesBatch',true, ...
    'helpCallbackExecuted',true,'completed',true);
fid=fopen(fullfile(out,'native_verification.json'),'w','n','UTF-8');assert(fid>=0);
fileCleanup=onCleanup(@()fclose(fid));fprintf(fid,'%s',jsonencode(evidence));
fprintf('BATCH_EXECUTION_NATIVE_PASS=1 CASES=%d\n',numel(cases));
end

function entry=inspectCase(app,mode)
label=findobj(app.BatchGrid,'Tag','batch-execution-label');
help=findobj(app.BatchGrid,'Tag','batch-execution-help');
assert(isscalar(label) && isscalar(help) && strcmp(label.Text,'Chạy tuần tự'));
assert(contains(string(label.Tooltip),"trung vị"));
assert(contains(string(label.Tooltip),"một luồng CPU"));
assert(app.MainGrid.RowHeight{4}>=56);
assert(label.Position(3)>100 && label.Position(4)>=20);
assert(help.Position(3)>=24 && help.Position(4)>=24);
entry=struct('mode',mode,'family',string(app.Family.Value), ...
    'jobs',app.selectedJobs(),'batchHeight',app.MainGrid.RowHeight{4}, ...
    'labelBounds',label.Position,'helpBounds',help.Position);
end

function render(fig,path)
% Export flushes the hidden web-backed layout before the settled capture.
drawnow;exportapp(fig,path);drawnow;exportapp(fig,path);
end

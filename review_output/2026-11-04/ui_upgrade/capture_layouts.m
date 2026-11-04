% Settled screenshots and measured chart heights. No worker; results come from
% motifdemo.runAlgorithm directly (same contract as testUIState). Writes here only.
here=fileparts(mfilename('fullpath'));out=fullfile(here,'screens');if ~isfolder(out),mkdir(out);end
root='D:\Learning\KLCN\Code';cd(root);addpath(root,fullfile(root,'ui'));
measure=struct('name',{},'size',{},'overviewInnerHeight',{},'miniInnerHeight',{},'cardsHeight',{});
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());

% 1) Synthetic preview, single, before run
shoot(app,[1460 900],'01-single-preview-1460');
% 2) MIT-BIH record 100, m=360, single MOMP v9 after run
app.Dataset.Value='dataset/MIT_BIH_Arrhythmia/matlab/record_100.mat';app.onDataset();
app.M.Value=360;app.Count.Value=4096;assert(app.loadData());
complete(app);shoot(app,[1460 900],'02-single-ecg-after-run-1460');
shoot(app,[1180 780],'03-single-ecg-after-run-1180');
app.fitPair();shoot(app,[1460 900],'04-single-ecg-fit-AB-1460');
% 3) Families after run
app.Mode.Value='families';app.onMode();complete(app);
shoot(app,[1460 900],'05-families-ecg-1460');shoot(app,[1180 780],'06-families-ecg-1180');
app.ResultView.Value='table';app.onResultView();shoot(app,[1460 900],'07-families-table-1460');
app.ResultView.Value='cards';app.onResultView();
% 4) Versions MOMP (7) on synthetic: before and after run
app.Dataset.Value='synthetic';app.onDataset();app.M.Value=128;assert(app.loadData());
app.Mode.Value='versions';app.Family.Value='MOMP';app.onFamily();
shoot(app,[1180 780],'08-versions-plan-1180');shoot(app,[1460 900],'09-versions-plan-1460');
complete(app);shoot(app,[1180 780],'10-versions-after-run-1180');shoot(app,[1460 900],'11-versions-after-run-1460');
% 5) Popup, concept help and source window
app.Mode.Value='single';app.onMode();complete(app);
detail=app.inspectResult(1);settle();exportapp(detail.Figure,fullfile(out,'12-detail-popup.png'));
help=app.showConceptHelp("overview");help.Visible='on';settle();exportapp(help,fullfile(out,'13-concept-overview.png'));
help.Visible='off';
fid=fopen(fullfile(here,'layout_measurements.json'),'w','n','UTF-8');
fprintf(fid,'%s',jsonencode(measure,'PrettyPrint',true));fclose(fid);
disp(struct2table(measure));

function complete(app)
app.JobIds=app.selectedJobs();app.RunData=app.T;app.RunMetadata=app.Metadata;
app.Results=cell(1,numel(app.JobIds));
for k=1:numel(app.JobIds)
    r=motifdemo.runAlgorithm(app.T,app.M.Value,app.JobIds(k));
    r.dataset=app.Metadata;r.globalPair=r.pair+app.Metadata.first-1;app.Results{k}=r;
end
app.createCards();app.consumeEvent(struct('kind',"finished",'cancelled',false));
end

function settle()
drawnow;pause(2.5);drawnow;pause(.5);drawnow;
end

function shoot(app,sz,name)
app.Figure.Position=[40 40 sz];settle();
exportapp(app.Figure,fullfile(evalin('caller','out'),[name '.png']));
m=evalin('caller','measure');
cards=app.Cards.Parent;
m(end+1)=struct('name',name,'size',sz,'overviewInnerHeight',app.OverviewAxes.InnerPosition(4), ...
    'miniInnerHeight',app.MiniAxes.InnerPosition(4)*app.MiniAxes.Parent.Position(4),'cardsHeight',cards.Position(4)-34);
assignin('caller','measure',m);
end

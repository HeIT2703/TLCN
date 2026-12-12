function tests=testMainView
% Main-screen presentation: motif location, A/B zoom, positions/time,
% starred datasets, explanations and owned windows. No worker is launched.
tests=functiontests(localfunctions);
end

function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(root,fullfile(root,'ui'));testCase.TestData.root=root;
end

function testFeaturedDatasetsAreDisplayOnly(testCase)
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()closeFixture(app));
paths=[app.DatasetCatalog.path];labels=[app.DatasetCatalog.label];
[mask,files,collections]=motifdemo.featuredDatasets(paths);
verifyTrue(testCase,all(ismember(files,paths)),'Every starred file exists in the catalog.');
verifyEqual(testCase,nnz(ismember(paths,files)),9);
verifyEqual(testCase,nnz(startsWith(paths,collections(1))),48);
verifyEqual(testCase,nnz(startsWith(paths,collections(2))),7);
verifyEqual(testCase,nnz(mask),9+48+7);
items=string(app.Dataset.Items);
verifyEqual(testCase,startsWith(items,"★ "),mask);
verifyEqual(testCase,erase(items,"★ "),labels);
verifyEqual(testCase,string(app.Dataset.ItemsData),paths);
verifyEqual(testCase,paths(1:2),["synthetic","dataset/STOM/MIT_BIH_Arrhythmia/matlab/record_100.mat"]);
styles=app.Dataset.StyleConfigurations;
verifyEqual(testCase,height(styles),1);
verifyEqual(testCase,sort(styles.TargetIndex{1}(:)),find(mask(:)));
end

function testSourceWindowIsOwned(testCase)
app=run_motif_demo(Visible="off");
first=app.showSource();second=app.showSource();
verifyTrue(testCase,first==second);
verifyEqual(testCase,string(first.Visible),"off");
verifyNotEmpty(testCase,findobj(first,'Tag','source-current'));
app.close();
verifyFalse(testCase,isgraphics(first));
end

function testHistoryLineIsContinuous(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
completeSelection(app);
detail=app.inspectResult(1);
history=findobj(detail.ProgressAxes,'Tag','detail-history');
verifyNumElements(testCase,history,1);
verifyTrue(testCase,all(isfinite(history.XData)) && all(isfinite(history.YData)));
valid=cellfun(@(e)isscalar(e.distance) && isfinite(e.distance) && numel(e.pair)==2,detail.Trace);
verifyEqual(testCase,numel(history.XData),nnz(valid));
end

function testPreviewCanBeBrowsed(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
verifyEqual(testCase,string(app.ViewSlider.Enable),"on");
app.moveView(1500);verifyEqual(testCase,app.ViewStart,1500);
verifyEqual(testCase,app.OverviewAxes.XLim(1),1500);
app.StreamToggle.Value=true;invokeChange(app.StreamToggle);
verifyEqual(testCase,string(app.ViewSlider.Enable),"off");
note=findobj(app.MiniAxes,'Type','text','Visible','on');
verifyTrue(testCase,any(contains(string({note.String}),"Streaming")));
end

function testMotifLocationOnOverview(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
completeSelection(app);
pair=app.CurrentResult.pair;m=app.CurrentResult.m;
verifyEqual(testCase,pair,[701 2801]);
xl=app.OverviewAxes.XLim;
verifyTrue(testCase,xl(1)<=pair(1) && xl(2)>=pair(1)+m-1,'A is in view after the run.');
arrowB=findobj(app.OverviewAxes,'Tag','overview-arrow-B');
verifyEqual(testCase,string(arrowB.Visible),"on");
verifyEqual(testCase,string(arrowB.String),"B 2801 →");
labelA=findobj(app.OverviewAxes,'Tag','overview-label-A');
verifyEqual(testCase,string(labelA.String),"A · 701–828");
bands=findobj(app.MiniAxes,'Tag','minimap-band-B');
verifyEqual(testCase,string(bands.Visible),"on");
verifyEqual(testCase,min(bands.XData),pair(2));
app.fitPair();
xl=app.OverviewAxes.XLim;
verifyTrue(testCase,xl(1)<=pair(1) && xl(2)>=pair(2)+m-1,'A+B shows both motifs.');
verifyEqual(testCase,string(arrowB.Visible),"off");
verifyEqual(testCase,string(findobj(app.OverviewAxes,'Tag','overview-band-B').Visible),"on");
app.goToMotif(2);
xl=app.OverviewAxes.XLim;verifyTrue(testCase,xl(1)<=pair(2) && xl(2)>=pair(2)+m-1);
end

function testMinimapShowsOnlyReceivedData(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
app.RealtimeMode=true;app.RunSource=app.T;app.RunData=app.T(1:300);
app.RunMetadata=app.Metadata;app.RunMetadata.n=300;app.RunMetadata.last=300;
app.drawOverview([]);
series=findobj(app.MiniAxes,'Tag','minimap-series');
verifyLessThanOrEqual(testCase,max(series.XData),300);
verifyEqual(testCase,app.MiniAxes.XLim,[1 numel(app.T)]);
line=findobj(app.OverviewAxes,'Tag','overview-series');
verifyLessThanOrEqual(testCase,max(line.UserData),300);
app.RealtimeMode=false;
end

function testSingleCardShowsRawAandB(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
completeSelection(app);
g=app.CurrentResult.pair;m=app.CurrentResult.m;
rawA=findobj(app.CardRawA{1},'Tag','card-raw');rawB=findobj(app.CardRawB{1},'Tag','card-raw');
verifyEqual(testCase,rawA.XData,g(1):g(1)+m-1);verifyEqual(testCase,rawB.XData,g(2):g(2)+m-1);
verifyEqual(testCase,rawA.YData(:),app.T(g(1):g(1)+m-1));
verifyEqual(testCase,app.CardRawA{1}.YLim,app.CardRawB{1}.YLim);
verifyEqual(testCase,numel(findobj(app.CardAxesA{1},'Type','line')),2);
verifyEqual(testCase,string(app.CardWaits{1}.Visible),"off");
verifyTrue(testCase,contains(string(app.CardPairs{1}.Text),"cách 2100 mẫu"));
end

function testTimeUsesManifestRateFromFileStart(testCase)
verifyEqual(testCase,motifdemo.sampleTime(1,360),"0.000 s");
verifyEqual(testCase,motifdemo.sampleTime(361,360),"1.000 s");
verifyEqual(testCase,motifdemo.sampleTime(4096,360,"count"),"11.378 s");
verifyEqual(testCase,motifdemo.sampleTime(10,NaN),"");
verifyEqual(testCase,motifdemo.sampleTime(1,1/900,"count"),"15 phút");
meta=struct('first',1001,'samplingHz',360);
r=struct('id',"momp_v9",'family',"MOMP",'version',"v9 · tích hợp",'status',"completed", ...
    'pair',[1 401],'m',180,'distance',.5,'correlation',.99,'runtime',.1);
rows=motifdemo.resultRows({r},meta,180);
verifyEqual(testCase,rows(1,4:8),{'1001–1180','1401–1580','400','2.778 s','3.889 s'});
rows=motifdemo.resultRows({r},struct('first',1001,'samplingHz',NaN),180);
verifyEqual(testCase,rows(1,7:8),{'—','—'});
end

function testTableAndBatchSummary(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
app.Mode.Value='families';invokeChange(app.Mode);
verifyEqual(testCase,size(app.ResultTable.Data,1),5);   % Brute Force + MOMP + STAMP + STOMP + MPX
verifyEqual(testCase,string(app.ResultTable.Data(:,3))',repmat("Chờ chạy",1,5));
completeSelection(app);
data=app.ResultTable.Data;
verifyEqual(testCase,string(data(:,3))',repmat("Exact",1,5));
verifyEqual(testCase,string(data(:,4))',repmat("701–828",1,5));
verifyEqual(testCase,string(data(:,12))',["Mốc","Khớp","Khớp","Khớp","Khớp"]);
verifyTrue(testCase,startsWith(string(app.BatchSummary.Text),"5/5 exact · cùng cặp A 701 · B 2801"));
verifyTrue(testCase,endsWith(string(app.BatchSummary.Text),"khớp Brute Force 4/4"));
app.ResultView.Value='table';invokeChange(app.ResultView);
verifyEqual(testCase,string(app.ResultTable.Visible),"on");
verifyEqual(testCase,string(app.Cards.Visible),"off");
partial=struct('id',"momp_v9",'family',"MOMP",'version',"v9 · tích hợp",'status',"partial", ...
    'pair',[5 300],'m',128,'distance',2);
rows=motifdemo.resultRows({partial},app.Metadata,128);
verifyEqual(testCase,rows{1,3},'Tạm thời (chưa exact)');
verifyEqual(testCase,rows{1,10},'—');
end

function testPlanPreviewAndHelp(testCase)
app=newFixture();cleanup=onCleanup(@()closeFixture(app));
verifyNumElements(testCase,findobj(app.Cards,'Tag','plan-preview'),1);
app.Mode.Value='versions';invokeChange(app.Mode);
verifyNumElements(testCase,findobj(app.Cards,'Tag','plan-preview'),2);   % Brute Force + MOMP v9 (mã gốc)
app.Mode.Value='families';invokeChange(app.Mode);
verifyNumElements(testCase,findobj(app.Cards,'Tag','plan-preview'),5);   % Brute Force + 4 nhóm
verifyEqual(testCase,string(app.VersionHelp.Enable),"off");
app.Mode.Value='single';invokeChange(app.Mode);
verifyEqual(testCase,string(app.VersionHelp.Enable),"on");
windows={};
for topic=["problem","m","data","overview","compare","table","streaming"]
    button=findobj(app.Figure,'Tag',char("concept-help-"+topic));
    if topic=="table"
        app.ResultView.Value='table';button=findobj(app.Figure,'Tag','concept-help-compare');
    end
    verifyNotEmpty(testCase,button,char(topic));
    callback=button.ButtonPushedFcn;callback(button,[]);
    window=app.HelpWindows{end};windows{end+1}=window; %#ok<AGROW>
    verifyEqual(testCase,string(window.UserData.id),"concept-"+topic);
    verifyEqual(testCase,string(window.Visible),"off");
    callback(button,[]);verifyTrue(testCase,app.HelpWindows{end}==window);
end
app.close();
verifyTrue(testCase,all(cellfun(@(w)~isgraphics(w),windows)));
end

function app=newFixture()
app=run_motif_demo(Visible="off");
assert(app.loadData());
end

function completeSelection(app)
app.JobIds=app.selectedJobs();app.RunData=app.T;app.RunMetadata=app.Metadata;
app.Results=cell(1,numel(app.JobIds));
for k=1:numel(app.JobIds)
    result=motifdemo.runAlgorithm(app.T,app.M.Value,app.JobIds(k));
    result.dataset=app.Metadata;result.globalPair=result.pair+app.Metadata.first-1;
    app.Results{k}=result;
end
app.createCards();app.consumeEvent(struct('kind',"finished",'cancelled',false));
end

function invokeChange(control)
callback=control.ValueChangedFcn;callback(control,[]);
end

function closeFixture(app)
app.Running=false;
if isvalid(app),app.close();end
end

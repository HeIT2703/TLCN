function tests=testAlgorithmHelp
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(root,fullfile(root,'ui'));
testCase.TestData.root=root;
testCase.TestData.ids=["momp_v2","momp_v3","momp_v4","momp_v5","momp_v6","momp_v9"];
end
function testMompHelpCompleteness(testCase)
summaries=strings(1,6);
for k=1:6
    info=motifdemo.algorithmInfo(testCase.TestData.ids(k));
    verifyGreaterThanOrEqual(testCase,numel(info.steps),5);
    verifyGreaterThanOrEqual(testCase,numel(info.differences),2);
    verifyGreaterThanOrEqual(testCase,numel(info.integration),3);
    verifyTrue(testCase,isfile(fullfile(testCase.TestData.root,info.sourceFile)));
    verifyTrue(testCase,contains(info.author,'Maryam Shahcheraghi'));
    verifyTrue(testCase,contains(info.paperUrl,'10.1109/ICKG63256.2024.00049'));
    summaries(k)=info.summary;
end
verifyEqual(testCase,numel(unique(summaries)),6);
verifyError(testCase,@()motifdemo.algorithmInfo("missing"),'motifdemo:Unavailable');
end
function testHelpForOtherExistingFamilies(testCase)
for id=["stamp","mass_v2","mass_v3","mass_v4","stomp","momp_score"]
    info=motifdemo.algorithmInfo(id);
    verifyNotEmpty(testCase,info.summary);verifyNotEmpty(testCase,info.steps);
end
end
function testHelpButtonsAndVersionBatch(testCase)
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close()); %#ok<NASGU>
verifyEqual(testCase,string(app.Version.Value),"momp_v9");
verifyTrue(testCase,all(ismember(testCase.TestData.ids,string(app.Version.ItemsData))));
app.Version.Value='momp_v2';callback=app.VersionHelp.ButtonPushedFcn;callback(app.VersionHelp,[]);
verifyEqual(testCase,string(app.HelpWindows{end}.UserData.id),"momp_v2");
verifyGreaterThanOrEqual(testCase,numel(findobj(app.HelpWindows{end},'Type','uitab')),4);
app.Mode.Value='versions';app.onMode();
for id=testCase.TestData.ids
    verifyNotEmpty(testCase,findobj(app.Plan,'Tag',char("variant-help-"+id)));
end
jobs=app.selectedJobs();verifyEqual(testCase,numel(jobs),9); % Baseline + sáu bản chính + v9 GPU + score.
verifyEqual(testCase,jobs(1),"baseline_mass_v1");
verifyGreaterThan(testCase,app.MainGrid.RowHeight{4},56);
app.JobIds=testCase.TestData.ids;app.Results=cell(1,6);app.createCards();
verifyEqual(testCase,numel(app.CardHelpButtons),6);
verifyEqual(testCase,numel(app.Cards.ColumnWidth),3);
callback=app.CardHelpButtons{4}.ButtonPushedFcn;callback(app.CardHelpButtons{4},[]);
verifyEqual(testCase,string(app.HelpWindows{end}.UserData.id),"momp_v5");
app.Mode.Value='families';app.onMode();app.PlanVersions{2}.Value='momp_v3';  % cột 1 là Baseline
button=findobj(app.Plan,'Tag','family-help-MOMP');callback=button.ButtonPushedFcn;callback(button,[]);
verifyEqual(testCase,string(app.HelpWindows{end}.UserData.id),"momp_v3");
windows=app.HelpWindows;app.close();
verifyTrue(testCase,all(cellfun(@(w)~isgraphics(w),windows)));
end

function testStampHelpCompleteness(testCase)
ids=["stamp","mass_v2","mass_v3","mass_v4"];summaries=strings(1,4);
for k=1:4
    info=motifdemo.algorithmInfo(ids(k));summaries(k)=info.summary;
    verifyEqual(testCase,numel(info.steps),6);
    verifyGreaterThanOrEqual(testCase,numel(info.differences),3);
    verifyGreaterThanOrEqual(testCase,numel(info.parameters),4);
    verifyGreaterThanOrEqual(testCase,numel(info.integration),6);
    verifyGreaterThanOrEqual(testCase,numel(info.limitations),3);
    verifyTrue(testCase,isfile(fullfile(testCase.TestData.root,info.sourceFile)));
    [titles,descriptions]=motifdemo.algorithmSteps(struct('id',ids(k),'family',"STAMP"));
    verifyEqual(testCase,numel(titles),6);
    verifyEqual(testCase,descriptions(2:end),info.steps(2:end));
end
verifyEqual(testCase,numel(unique(summaries)),4);
info=motifdemo.algorithmInfo("mass_v3");
verifyTrue(testCase,contains(strjoin(info.parameters),"nextpow2"));
info=motifdemo.algorithmInfo("mass_v4");
verifyTrue(testCase,contains(strjoin(info.steps),"DCT"));
verifyTrue(testCase,contains(strjoin(info.parameters),"Signal Processing Toolbox"));
end

function testStampButtonsAndSelectedSources(testCase)
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
app.Family.Value='STAMP';app.onFamily();
verifyEqual(testCase,string(app.Version.Value),"stamp");
ids=["stamp","mass_v2","mass_v3","mass_v4"];
verifyEqual(testCase,string(app.Version.ItemsData),ids);
app.Mode.Value='versions';app.onMode();
verifyEqual(testCase,app.selectedJobs(),["baseline_mass_v1",ids]);  % Baseline chạy trước
for id=ids
    button=findobj(app.Plan,'Tag',char("variant-help-"+id));
    callback=button.ButtonPushedFcn;callback(button,[]);
    verifyEqual(testCase,string(app.HelpWindows{end}.UserData.id),id);
end
app.JobIds=ids;app.Results=cell(1,4);app.createCards();
callback=app.CardHelpButtons{4}.ButtonPushedFcn;callback(app.CardHelpButtons{4},[]);
verifyEqual(testCase,string(app.HelpWindows{end}.UserData.id),"mass_v4");
catalog=jsondecode(fileread(fullfile(testCase.TestData.root,'SOURCE_CATALOG.json')));
rows=catalog.sources;if iscell(rows),rows=[rows{:}];end
for row=reshape(rows,1,[])
    verifyTrue(testCase,isfile(fullfile(testCase.TestData.root,row.path)),row.path);
end
policy=jsondecode(fileread(fullfile(testCase.TestData.root,'tools','excluded_variants.json')));
for file=reshape(string(policy.paths),1,[])
    verifyFalse(testCase,isfile(fullfile(testCase.TestData.root,file)));
    verifyFalse(testCase,any(string({rows.path})==file));
end
verifyTrue(testCase,isfile(fullfile(testCase.TestData.root, ...
    'src','STAMP','Time_series_Self_Join_Fast_Parfor.m')));
end

function testIntegratedMompHelperLabels(testCase)
catalog=jsondecode(fileread(fullfile(testCase.TestData.root,'SOURCE_CATALOG.json')));
rows=catalog.sources;if iscell(rows),rows=[rows{:}];end
expected=["src/MOMP/ktip_v1.m","src/MOMP/github_699300b/ktip_v2.m", ...
    "src/MOMP/mpx_v2.m","src/MOMP/paa.m"];
helpers=rows(string({rows.family})=="MOMP" & string({rows.category})=="helper");
integrated=contains(string({helpers.status}),"Có bản tích hợp");
verifyEqual(testCase,sort(string({helpers(integrated).path})),sort(expected));
for path=expected
    row=rows(string({rows.path})==path);
    assertNumElements(testCase,row,1);
    verifyTrue(testCase,contains(row.status,"không chạy độc lập"),char(path));
end
end

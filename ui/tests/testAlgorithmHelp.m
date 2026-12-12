function tests=testAlgorithmHelp
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(root,fullfile(root,'ui'));
testCase.TestData.root=root;
catalog=motifdemo.catalog();
testCase.TestData.ids=[catalog([catalog.enabled]).id];
end
function testHelpCompletenessForEveryEntry(testCase)
summaries=strings(0,1);
for id=testCase.TestData.ids
    info=motifdemo.algorithmInfo(id);
    verifyNotEmpty(testCase,info.summary,char(id));
    verifyGreaterThanOrEqual(testCase,numel(info.steps),4,char(id));
    verifyGreaterThanOrEqual(testCase,numel(info.integration),3,char(id));
    verifyNotEmpty(testCase,info.limitations,char(id));
    verifyTrue(testCase,isfile(fullfile(testCase.TestData.root,info.sourceFile)),char(id));
    entry=motifdemo.catalog();entry=entry([entry.id]==id);
    [titles,descriptions]=motifdemo.algorithmSteps(struct('id',id,'family',entry.family,'detail',struct));
    verifyEqual(testCase,numel(titles),numel(descriptions),char(id));
    summaries(end+1)=info.summary; %#ok<AGROW>
end
verifyEqual(testCase,numel(unique(summaries)),numel(summaries));
verifyError(testCase,@()motifdemo.algorithmInfo("missing"),'motifdemo:Unavailable');
verifyError(testCase,@()motifdemo.algorithmInfo("momp_v2"),'motifdemo:Unavailable');
end
function testMompAndMpxHelp(testCase)
info=motifdemo.algorithmInfo("momp_v9");
verifyTrue(testCase,contains(info.author,'Maryam Shahcheraghi'));
verifyTrue(testCase,contains(info.paperUrl,'10.1109/ICKG63256.2024.00049'));
verifyTrue(testCase,contains(strjoin(info.parameters),"m >= 128"));
verifyTrue(testCase,contains(strjoin(info.differences),"FIX 4"));
verifyTrue(testCase,contains(strjoin(info.differences),"FIX 6"));
verifyTrue(testCase,contains(strjoin(info.integration),"run_original"));
info=motifdemo.algorithmInfo("mpx");
verifyTrue(testCase,contains(strjoin(info.parameters),"floor(m/2)+1"));
verifyTrue(testCase,contains(info.sourceFile,"mpx_v2.m"));
end
function testHelpButtonsAndBatches(testCase)
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close()); %#ok<NASGU>
verifyEqual(testCase,string(app.Version.Value),"momp_v9");
verifyEqual(testCase,string(app.Version.ItemsData),"momp_v9");
callback=app.VersionHelp.ButtonPushedFcn;callback(app.VersionHelp,[]);
verifyEqual(testCase,string(app.HelpWindows{end}.UserData.id),"momp_v9");
verifyGreaterThanOrEqual(testCase,numel(findobj(app.HelpWindows{end},'Type','uitab')),4);
verifyTrue(testCase,any(string(app.Family.Items)=="MPX"));
app.Mode.Value='families';app.onMode();
for family=["MOMP","STAMP","STOMP","MPX"]
    verifyNotEmpty(testCase,findobj(app.Plan,'Tag',char("family-help-"+family)),char(family));
end
jobs=app.selectedJobs();
verifyEqual(testCase,jobs(1),"brute_force");
verifyTrue(testCase,all(ismember(["momp_v9","stamp","stomp","mpx"],jobs)));
app.PlanVersions{3}.Value='mass_v3';  % cột 1 là Brute Force, cột 3 là STAMP
button=findobj(app.Plan,'Tag','family-help-STAMP');callback=button.ButtonPushedFcn;callback(button,[]);
verifyEqual(testCase,string(app.HelpWindows{end}.UserData.id),"mass_v3");
windows=app.HelpWindows;app.close();
verifyTrue(testCase,all(cellfun(@(w)~isgraphics(w),windows)));
end

function testStampHelpCompleteness(testCase)
ids=["stamp","mass_v2","mass_v3","mass_v4"];summaries=strings(1,4);
for k=1:4
    info=motifdemo.algorithmInfo(ids(k));summaries(k)=info.summary;
    verifyEqual(testCase,numel(info.steps),6);
    verifyGreaterThanOrEqual(testCase,numel(info.differences),2);
    verifyGreaterThanOrEqual(testCase,numel(info.parameters),4);
    verifyTrue(testCase,contains(strjoin(info.differences),"FIX 1"));
    verifyTrue(testCase,isfile(fullfile(testCase.TestData.root,info.sourceFile)));
    [titles,descriptions]=motifdemo.algorithmSteps(struct('id',ids(k),'family',"STAMP"));
    verifyEqual(testCase,numel(titles),6);
    verifyEqual(testCase,descriptions(2:end),info.steps(2:end));
end
verifyEqual(testCase,numel(unique(summaries)),4);
info=motifdemo.algorithmInfo("mass_v3");
verifyTrue(testCase,contains(strjoin(info.parameters),"4096"));
info=motifdemo.algorithmInfo("mass_v4");
verifyTrue(testCase,contains(strjoin(info.steps),"DCT"));
verifyTrue(testCase,contains(strjoin(info.parameters),"nextpow2"));
end

function testStampButtonsAndSelectedSources(testCase)
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
app.Family.Value='STAMP';app.onFamily();
verifyEqual(testCase,string(app.Version.Value),"stamp");
ids=["stamp","mass_v2","mass_v3","mass_v4"];
verifyEqual(testCase,string(app.Version.ItemsData),ids);
app.Mode.Value='versions';app.onMode();
verifyEqual(testCase,app.selectedJobs(),["brute_force",ids]);  % Brute Force chạy trước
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
policy=jsondecode(fileread(fullfile(testCase.TestData.root,'ui','tests','fixtures','excluded_variants.json')));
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

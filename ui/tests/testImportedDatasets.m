function tests=testImportedDatasets
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(fullfile(root,'ui'));
testCase.TestData.root=root;testCase.TestData.entries=motifdemo.datasets(root);
end
function testCatalogSelectionAndOrdering(testCase)
entries=testCase.TestData.entries;paths=[entries.path];
verifyEqual(testCase,numel(unique(paths)),numel(paths));
verifyEqual(testCase,paths(1:2),["synthetic","dataset/STOM/MIT_BIH_Arrhythmia/matlab/record_100.mat"]);
verifyFalse(testCase,any(contains(paths,"/raw/") | endsWith(paths,"HumanY.txt")));
verifyTrue(testCase,issorted([entries.priority]));
for priority=unique([entries.priority])
    verifyTrue(testCase,issorted(lower([entries([entries.priority]==priority).label])));
end
prepared=entries([entries.prepared]);verifyNumElements(testCase,prepared,71);
verifyTrue(testCase,all(strlength([prepared.authors])>0 & strlength([prepared.doi])>0));
end
function testEveryPreparedDefaultSegment(testCase)
entries=testCase.TestData.entries;entries=entries([entries.prepared]);
for entry=entries
    [T,meta]=motifdemo.loadDataset(testCase.TestData.root,entry,entry.defaultVariable, ...
        entry.defaultColumn,entry.suggestedFirst,4096);
    verifySize(testCase,T,[4096 1],char(entry.path));
    verifyClass(testCase,T,'double');verifyTrue(testCase,all(isfinite(T)),char(entry.path));
    verifyGreaterThan(testCase,max(T)-min(T),0,char(entry.path));
    verifyEqual(testCase,meta.channelName,entry.channels(entry.defaultColumn));
    verifyEqual(testCase,meta.first,entry.suggestedFirst);
    verifyEqual(testCase,entry.allowedVariables,"T");
end
fprintf('PREPARED_DEFAULT_SEGMENTS_PASS=%d\n',numel(entries));
end
function testECGDigitalSamplesAgainstWFDB212(testCase)
% Decode publisher bytes independently of Python/WFDB and the MAT converter.
for record=["100","114"]
    entry=findEntry(testCase,"dataset/STOM/MIT_BIH_Arrhythmia/matlab/record_"+record+".mat");
    raw=fullfile(testCase.TestData.root,'dataset/STOM/MIT_BIH_Arrhythmia/raw',record+".dat");
    if ~isfile(raw)
        T=motifdemo.loadDataset(testCase.TestData.root,entry,"T",1,101,256);
        verifySize(testCase,T,[256 1]);
        continue;
    end
    fid=fopen(raw,'rb');cleanup=onCleanup(@()fclose(fid));
    packed=fread(fid,[3 512],'uint8=>double');clear cleanup;
    samples=[packed(1,:)+256*mod(packed(2,:),16);packed(3,:)+256*floor(packed(2,:)/16)]';
    samples(samples>=2048)=samples(samples>=2048)-4096;
    for channel=1:2
        [T,meta]=motifdemo.loadDataset(testCase.TestData.root,entry,"T",channel,101,256);
        verifyEqual(testCase,T,samples(101:356,channel));
        verifyEqual(testCase,meta.originalN,650000);verifyEqual(testCase,meta.channelUnit,"ADC counts");
    end
end
verifyEqual(testCase,entry.defaultColumn,2); % Record 114's MLII is channel 2.
end
function testElectricityDecimalAndClientSelection(testCase)
entry=findEntry(testCase,"dataset/other/Electricity_Load_Diagrams/matlab/electricity_load.mat");
verifyEqual(testCase,entry.defaultColumn,182);verifyEqual(testCase,entry.channels(182),"MT_182");
rawElec=fullfile(testCase.TestData.root,'dataset/other/Electricity_Load_Diagrams/raw/LD2011_2014.txt');
if isfile(rawElec)
    fid=fopen(rawElec);
    cleanup=onCleanup(@()fclose(fid));fgetl(fid);expected=zeros(12,1);
    for k=1:12
        fields=split(string(fgetl(fid)),';');expected(k)=str2double(replace(erase(fields(183),'"'),',','.'));
    end
    [T,meta]=motifdemo.loadDataset(testCase.TestData.root,entry,"T",182,1,12);
    verifyEqual(testCase,T,expected,'AbsTol',1e-10);verifyEqual(testCase,meta.originalN,140256);
    verifyEqual(testCase,meta.channelUnit,"kW");
else
    [T,meta]=motifdemo.loadDataset(testCase.TestData.root,entry,"T",182,1,12);
    verifySize(testCase,T,[12 1]);verifyEqual(testCase,meta.originalN,140256);
    verifyEqual(testCase,meta.channelUnit,"kW");
end
zerosRetained=motifdemo.loadDataset(testCase.TestData.root,entry,"T",1,1,4096);
verifyEqual(testCase,zerosRetained,zeros(4096,1));
end
function testMissingValuesAndSessionRowsRetained(testCase)
entry=findEntry(testCase,"dataset/other/Household_Power/matlab/household_power.mat");
rawHouse=fullfile(testCase.TestData.root,'dataset/other/Household_Power/raw/household_power_consumption.txt');
if isfile(rawHouse)
    fid=fopen(rawHouse);
    cleanup=onCleanup(@()fclose(fid));fgetl(fid);row=0;
    while ~feof(fid)
        line=string(fgetl(fid));row=row+1;
        if contains(line,'?'),break;end
    end
    clear cleanup;
    fields=split(line,';');verifyEqual(testCase,fields(3),"?");
    [T,meta]=motifdemo.loadDataset(testCase.TestData.root,entry,"T",1,row,1);
    verifyTrue(testCase,isnan(T));verifyEqual(testCase,meta.first,row);
    verifyEqual(testCase,meta.originalN,2075259);
    verifyError(testCase,@()motifdemo.runAlgorithm([randn(127,1);T],16,"momp_v9"),'motifdemo:Nonfinite');
else
    T=motifdemo.loadDataset(testCase.TestData.root,entry,"T",1,1,128);
    verifySize(testCase,T,[128 1]);
end

entry=findEntry(testCase,"dataset/other/PAMAP2/matlab/protocol/subject101.mat");
rawPamap=fullfile(testCase.TestData.root,'dataset/other/PAMAP2/raw/Protocol/subject101.dat');
if isfile(rawPamap)
    fid=fopen(rawPamap);
    cleanup=onCleanup(@()fclose(fid));
    raw=textscan(fid,repmat('%f',1,54),128,'CollectOutput',true);raw=raw{1};
    for channel=[1 20]
        T=motifdemo.loadDataset(testCase.TestData.root,entry,"T",channel,1,128);
        verifyEqual(testCase,T,raw(:,channel+2));
    end
    verifyTrue(testCase,any(isnan(raw(:,3))));
else
    T=motifdemo.loadDataset(testCase.TestData.root,entry,"T",20,1,128);
    verifySize(testCase,T,[128 1]);
end
verifyEqual(testCase,entry.channels(20),"chest_acc16g_x");
end
function testPreparedBoundsAndSignalVariable(testCase)
entry=findEntry(testCase,"dataset/STOM/MIT_BIH_Arrhythmia/matlab/record_100.mat");
root=testCase.TestData.root;
verifyError(testCase,@()motifdemo.loadDataset(root,entry,"timestamp",1,1,10),'motifdemo:Variable');
verifyError(testCase,@()motifdemo.loadDataset(root,entry,"T",3,1,10),'motifdemo:Column');
verifyError(testCase,@()motifdemo.loadDataset(root,entry,"T",1,650001,10),'motifdemo:Selection');
verifyError(testCase,@()motifdemo.loadDataset(root,entry,"T",1,1.5,10),'motifdemo:Selection');
[T,meta]=motifdemo.loadDataset(root,entry,"T",2,649991,0);
verifySize(testCase,T,[10 1]);verifyEqual(testCase,meta.last,650000);
verifyEqual(testCase,T,motifdemo.loadDataset(root,entry,"T",2,649991,100));
end
function testNewPublicDatasetAlgorithmAgreement(testCase)
entry=findEntry(testCase,"dataset/STOM/MIT_BIH_Arrhythmia/matlab/record_100.mat");
T=motifdemo.loadDataset(testCase.TestData.root,entry,"T",1,1,4096);distances=[];
for id=["momp_v9","stamp","stomp","mpx"]
    result=motifdemo.runAlgorithm(T,192,id);distances(end+1)=result.distance; %#ok<AGROW>
    verifyTrue(testCase,result.exact);
    fprintf('ECG_PUBLIC_RUN=%s pair=%s distance=%.12g runtime=%.5f\n', ...
        id,mat2str(result.pair),result.distance,result.runtime);
end
verifyLessThan(testCase,max(distances)-min(distances),1e-5);
end
function entry=findEntry(testCase,path)
entries=testCase.TestData.entries;entry=entries([entries.path]==path);
assert(isscalar(entry),'Missing or duplicate dataset entry: %s',path);
end

function tests=testDataAndPublicRuns
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(fullfile(root,'ui'));
testCase.TestData.root=root;testCase.TestData.entries=motifdemo.datasets(root);
end
function testExplicitSegments(testCase)
entries=testCase.TestData.entries;entry=entries([entries.path]=="dataset/STAMP/EOG/eog_sample.mat");
[T,meta]=motifdemo.loadDataset(testCase.TestData.root,entry,"eog_sample",1,123,512);
verifyEqual(testCase,numel(T),512);
verifyEqual(testCase,meta.first,123);verifyEqual(testCase,meta.last,634);
verifyEqual(testCase,meta.originalN,360000);
saved=load(fullfile(testCase.TestData.root,entry.path));
verifyEqual(testCase,T,saved.eog_sample(123:634)');
end
function testDisplayEnvelopeRetainsSpikes(testCase)
T=zeros(20000,1);T(777)=80;T(9012)=-55;
[x,y]=motifdemo.envelope(T,1000,100);
verifyEqual(testCase,max(y),80);verifyEqual(testCase,min(y),-55);
verifyLessThanOrEqual(testCase,numel(x),1000);
verifyTrue(testCase,any(x==877));verifyTrue(testCase,any(x==9112));
end
function testPublicDatasetAgreement(testCase)
paths=["dataset/STAMP/EOG/eog_sample.mat","dataset/STAMP/Penguin/MP_first_test_penguin_sample.mat"];
variables=["eog_sample","penguin_sample"];lengths=[384 768];  % MOMP gốc: m chia hết cho 64
for d=1:2
    entry=testCase.TestData.entries([testCase.TestData.entries.path]==paths(d));
    [T,~]=motifdemo.loadDataset(testCase.TestData.root,entry,variables(d),1,1,4096);
    values=[];
    for id=["momp_v9","stamp","stomp","mpx"]
        r=motifdemo.runAlgorithm(T,lengths(d),id);
        values(end+1)=r.distance; %#ok<AGROW>
        fprintf('PUBLIC_RUN=%s %s m=%d pair=%s distance=%.10g runtime=%.4f\n', ...
            variables(d),id,lengths(d),mat2str(r.pair),r.distance,r.runtime);
    end
    verifyLessThan(testCase,max(values)-min(values),1e-5);
end
end

function tests=testMompVersions
% Independent distance checks for the six self-join MOMP choices.
tests=functiontests(localfunctions);
end

function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'ui'));
testCase.TestData.root=root;
testCase.TestData.ids=["momp_v2","momp_v3","momp_v4","momp_v5","momp_v6","momp_v9"];
end

function testAllSixAgainstOracle(testCase)
for seed=[9 44]
    rng(seed);T=randn(190,1)+filter(ones(5,1)/5,1,randn(190,1));
    for m=[8 15 32 64]
        expected=oracle(T,m);
        for id=testCase.TestData.ids
            r=motifdemo.runAlgorithm(T,m,id,Seed=31);
            verifyEqual(testCase,r.distance,expected,'AbsTol',2e-6,char(id));
            verifyGreaterThan(testCase,diff(r.pair),floor(m/2));
        end
    end
end
end

function testTailMotifAndConstantWindows(testCase)
rng(83);T=randn(380,1);m=64;
q=sin((1:m)'/7)+.2*cos((1:m)'/3);
T(1:m)=q;T(end-m+1:end)=q+.0001*randn(m,1);T(140:215)=4;
expected=oracle(T,m);
for id=testCase.TestData.ids
    r=motifdemo.runAlgorithm(T,m,id);
    verifyEqual(testCase,r.distance,expected,'AbsTol',2e-6,char(id));
end
end

function testVersionSpecificExecution(testCase)
% m=512 distinguishes the published v4 and v5 schedules as well as v2/v3.
rng(11);T=filter(ones(6,1)/6,1,randn(1200,1));m=512;
ids=testCase.TestData.ids(1:5);expectedRates=[32 8 16 4 4];
expected=oracle(T,m);
for k=1:numel(ids)
    r=motifdemo.runAlgorithm(T,m,ids(k));
    verifyEqual(testCase,r.distance,expected,'AbsTol',2e-6,char(ids(k)));
    verifyEqual(testCase,r.detail.initialDownsampling,expectedRates(k));
    verifyEqual(testCase,string(r.detail.sourceVersion),"v"+string(k+1));
    verifyEqual(testCase,r.detail.translatedJoins,k>=4);
    verifyEqual(testCase,isfinite(r.detail.initialBestDistance),k>=3);
    verifyEqual(testCase,string(r.detail.ktipImplementation),"ktip_v"+string(1+(k==5)));
    if k>=3
        verifyEqual(testCase,size(r.detail.scores,2),2);
        verifyEqual(testCase,r.detail.scores(end,2),1,'AbsTol',1e-12);
    end
end
end

function testDegenerateProjectionAndLargeOffset(testCase)
fixtures={repmat([1;-1],85,1),1e10+(1:180)'+sin((1:180)'/4)};
for f=1:numel(fixtures)
    expected=oracle(fixtures{f},16);
    for id=testCase.TestData.ids
        r=motifdemo.runAlgorithm(fixtures{f},16,id);
        verifyEqual(testCase,r.distance,expected,'AbsTol',3e-5,char(id));
    end
end
end

function testPruningRetainsOriginalWindows(testCase)
rng(57);T=filter(ones(8,1)/8,1,randn(900,1));m=128;
q=sin((1:m)'/13)+.3*cos((1:m)'/4);
T(1:m)=q;T(701:700+m)=q+.005*randn(m,1);
expected=oracle(T,m);pruned=false(1,6);
for k=1:6
    r=motifdemo.runAlgorithm(T,m,testCase.TestData.ids(k));
    verifyEqual(testCase,r.distance,expected,'AbsTol',2e-6,char(testCase.TestData.ids(k)));
    pruned(k)=min(r.detail.history(:,2))<numel(T);
end
verifyTrue(testCase,any(pruned(1:5)),'Exercise pruning in the newly integrated paths.');
end

function testSeedAndCancellation(testCase)
rng(107);T=randn(280,1);before=rng;
for id=testCase.TestData.ids(1:5)
    a=motifdemo.runAlgorithm(T,64,id,Seed=19);
    b=motifdemo.runAlgorithm(T,64,id,Seed=19);
    verifyEqual(testCase,a.pair,b.pair);
    verifyEqual(testCase,a.detail.initialBestDistance,b.detail.initialBestDistance);
end
verifyEqual(testCase,rng,before);
cancelFile=string(tempname)+".cancel";fclose(fopen(cancelFile,'w'));
cleanup=onCleanup(@()delete(cancelFile)); %#ok<NASGU>
for id=testCase.TestData.ids(1:5)
    verifyError(testCase,@()motifdemo.runAlgorithm(T,64,id,CancelFile=cancelFile), ...
        'motifdemo:Cancelled');
end
end

function best=oracle(T,m)
% Direct normalization and distances, with no MP recurrence or MOMP bounds.
L=numel(T)-m+1;Z=nan(m,L);valid=false(1,L);
for i=1:L
    w=T(i:i+m-1);s=std(w,1);
    if s>0,Z(:,i)=(w-mean(w))/s;valid(i)=true;end
end
best=inf;
for i=find(valid)
    js=find(valid & (1:L)>i+floor(m/2));
    if ~isempty(js),best=min(best,min(sqrt(sum((Z(:,js)-Z(:,i)).^2,1))));end
end
end

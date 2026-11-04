function tests=testAlgorithms
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'ui'));
testCase.TestData.root=root;
end
function testAgainstIndependentOracle(testCase)
catalog=motifdemo.catalog();ids=[catalog([catalog.enabled]).id];
for seed=[1 7 21]
    rng(seed);
    T=randn(180,1)+cumsum(randn(180,1))*.2;
    for m=[8 15 32]
        expected=oracle(T,m);
        for id=ids
            r=motifdemo.runAlgorithm(T,m,id);
            verifyEqual(testCase,r.distance,expected,'AbsTol',2e-6, ...
                sprintf('%s seed=%d m=%d',id,seed,m));
            verifyGreaterThan(testCase,diff(r.pair),floor(m/2));
        end
    end
end
end
function testBoundaryAndConstantWindows(testCase)
rng(3);T=randn(220,1);m=24;
T(1:m)=sin((1:m)'/3);T(end-m+1:end)=T(1:m)+1e-4*randn(m,1);
T(70:110)=2;
catalog=motifdemo.catalog();
for id=[catalog([catalog.enabled]).id]
    r=motifdemo.runAlgorithm(T,m,id);
    verifyEqual(testCase,r.distance,oracle(T,m),'AbsTol',2e-6,char(id));
end
end
function testExclusionBoundary(testCase)
m=16;T=repmat([1;2;4;3;-1;-2;-4;-3],12,1);
for id=["momp_v9","stamp","mass_v3","stomp"]
    r=motifdemo.runAlgorithm(T,m,id);
    verifyGreaterThan(testCase,diff(r.pair),floor(m/2));
    verifyEqual(testCase,r.distance,oracle(T,m),'AbsTol',2e-6,char(id));
end
end
function testValidation(testCase)
verifyError(testCase,@()motifdemo.runAlgorithm(ones(100,1),16,"momp_v9"),'motifdemo:NoPair');
verifyError(testCase,@()motifdemo.runAlgorithm([1;NaN;randn(98,1)],16,"stamp"),'motifdemo:Nonfinite');
verifyError(testCase,@()motifdemo.runAlgorithm(randn(100,1),2,"stamp"),'motifdemo:Length');
end
function testPruningAndLargerLengths(testCase)
rng(57);T=filter(ones(8,1)/8,1,randn(900,1));m=128;
% Smooth shifts give informative KTIP bounds; white noise need not prune.
q=sin((1:m)'/13)+.3*cos((1:m)'/4);
T(1:m)=q;T(701:700+m)=q+.005*randn(m,1);
expected=oracle(T,m);
for id=["momp_v9","momp_score"]
    r=motifdemo.runAlgorithm(T,m,id);
    verifyEqual(testCase,r.distance,expected,'AbsTol',2e-6,char(id));
    verifyLessThan(testCase,min(r.detail.history(:,2)),numel(T));
end
end
function testDegeneratePAAAndOffsets(testCase)
fixtures={repmat([1;-1],70,1), 1e10+(1:150)'+sin((1:150)'/4)};
for f=1:numel(fixtures)
    for id=["momp_v9","momp_score","stamp","mass_v4","stomp"]
        r=motifdemo.runAlgorithm(fixtures{f},16,id);
        verifyEqual(testCase,r.distance,oracle(fixtures{f},16),'AbsTol',3e-5,char(id));
    end
end
end
function testCancellation(testCase)
file=string(tempname)+".cancel";fclose(fopen(file,'w'));cleanup=onCleanup(@()delete(file));
verifyError(testCase,@()motifdemo.runAlgorithm(randn(100,1),16,"stamp",CancelFile=file),'motifdemo:Cancelled');
verifyError(testCase,@()motifdemo.runAlgorithm(randn(100,1),16,"stomp",CancelFile=file),'motifdemo:Cancelled');
end
function testStompFullProfileAndTrace(testCase)
rng(42);T=randn(75,1);m=9;
r=motifdemo.runAlgorithm(T,m,"stomp");L=numel(T)-m+1;
expected=inf(L,1);
for i=1:L
    a=T(i:i+m-1);a=(a-mean(a))/std(a,1);
    for j=1:L
        if abs(i-j)<=floor(m/2),continue;end
        b=T(j:j+m-1);b=(b-mean(b))/std(b,1);
        expected(i)=min(expected(i),norm(a-b));
    end
end
verifyEqual(testCase,r.detail.profile,expected,'AbsTol',2e-6);
verifyEqual(testCase,r.detail.fftRows,1);
verifyEqual(testCase,r.detail.recurrenceRows,L-1);
verifyLessThanOrEqual(testCase,numel(r.trace),400);
verifyEqual(testCase,string(r.trace{end}.phase),"Hoàn tất");
verifyEqual(testCase,r.trace{end}.pair,r.pair);
verifyEqual(testCase,r.trace{end}.distance,r.distance);
verifyError(testCase,@()motifdemo.runAlgorithm(T,m,"scrimp"),'motifdemo:Unavailable');
end
function testBoundedMeasuredTrace(testCase)
before=motifdemo.context("get");cleanup=onCleanup(@()motifdemo.context("set",before));
c=struct('cancelFile',"",'sink',[],'clock',tic,'last',-inf,'phase',"",'trace',{{}},'traceCompactions',0);
motifdemo.context("set",c);
for k=1:1000
    motifdemo.checkpoint(k,1000,"fixture-"+k,1001-k,[1 100]);
end
c=motifdemo.context("get");
verifyLessThanOrEqual(testCase,numel(c.trace),400);
verifyGreaterThan(testCase,c.traceCompactions,0);
verifyEqual(testCase,c.trace{1}.done,1);
verifyEqual(testCase,c.trace{end}.done,1000);
verifyEqual(testCase,c.trace{end}.distance,1);
end
function best=oracle(T,m)
% Direct independent z-normalized Euclidean computation, no FFT/MP recurrence.
best=inf;
for i=1:numel(T)-m+1
    a=T(i:i+m-1);sa=std(a,1);if sa==0,continue;end
    a=(a-mean(a))/sa;
    for j=i+floor(m/2)+1:numel(T)-m+1
        b=T(j:j+m-1);sb=std(b,1);if sb==0,continue;end
        best=min(best,norm(a-(b-mean(b))/sb));
    end
end
end

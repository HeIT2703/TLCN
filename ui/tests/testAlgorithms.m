function tests=testAlgorithms
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'ui'));
testCase.TestData.root=root;
end
function testAgainstIndependentOracle(testCase)
% Every algorithm except MOMP (which needs m >= 128) on short series and small m.
catalog=motifdemo.catalog();ids=[catalog([catalog.enabled]).id];ids(ids=="momp_v9")=[];
for seed=[1 7 21]
    rng(seed);
    T=randn(240,1)+cumsum(randn(240,1))*.2;
    for m=[8 16 32]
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
function testMompAgainstOracle(testCase)
% The original MOMP assumes m >= 128 and m divisible by 64.
for seed=[3 11]
    rng(seed);T=cumsum(randn(1100,1));m=128;
    r=motifdemo.runAlgorithm(T,m,"momp_v9");
    verifyEqual(testCase,r.distance,oracle(T,m),'AbsTol',2e-6,sprintf('seed=%d',seed));
    verifyGreaterThan(testCase,diff(r.pair),floor(m/2));
end
rng(57);T=filter(ones(8,1)/8,1,randn(1200,1));m=128;
q=sin((1:m)'/13)+.3*cos((1:m)'/4);
T(1:m)=q;T(801:800+m)=q+.005*randn(m,1);
r=motifdemo.runAlgorithm(T,m,"momp_v9");
verifyEqual(testCase,r.distance,oracle(T,m),'AbsTol',2e-6);
end
function testExclusionBoundary(testCase)
% Every algorithm uses the same exclusion |i-j| > floor(m/2).
m=16;T=repmat([1;2;4;3;-1;-2;-4;-3],12,1)+1e-3*sin((1:96)');
for id=["brute_force","stamp","mass_v2","mass_v3","mass_v4","stomp","mpx"]
    r=motifdemo.runAlgorithm(T,m,id);
    verifyGreaterThan(testCase,diff(r.pair),floor(m/2),char(id));
    verifyEqual(testCase,r.distance,oracle(T,m),'AbsTol',2e-6,char(id));
end
end
function testValidation(testCase)
verifyError(testCase,@()motifdemo.runAlgorithm(ones(100,1),16,"stamp"),'motifdemo:NoPair');
verifyError(testCase,@()motifdemo.runAlgorithm([1;NaN;randn(98,1)],16,"stamp"),'motifdemo:Nonfinite');
verifyError(testCase,@()motifdemo.runAlgorithm(randn(100,1),2,"stamp"),'motifdemo:Length');
% The original code does not handle constant windows: rejected, never altered.
rng(3);T=randn(220,1);T(70:110)=2;
verifyError(testCase,@()motifdemo.runAlgorithm(T,24,"stamp"),'original:Input');
% The original MOMP needs m >= 128 and m divisible by 64.
verifyError(testCase,@()motifdemo.runAlgorithm(cumsum(randn(1000,1)),100,"momp_v9"),'original:Input');
verifyError(testCase,@()motifdemo.runAlgorithm(cumsum(randn(1000,1)),64,"momp_v9"),'original:Input');
end
function testRunsOriginalCodeUnchangedInput(testCase)
% The UI result is exactly the shared adapter's result on the raw series (no centering).
rng(5);T=1e3+cumsum(randn(700,1));m=64;
addpath(fullfile(testCase.TestData.root,'ui','integrations','ORIGINAL'));
for pair={"stamp","stamp";"mass_v3","stamp_mass_v3";"stomp","stomp";"mpx","mpx";"brute_force","bf"}'
    r=motifdemo.runAlgorithm(T,m,pair{1});
    direct=run_original(T,m,pair{2},Seed=21);
    verifyEqual(testCase,r.pair,direct.pair,char(pair{1}));
    verifyEqual(testCase,r.algorithmDistance,direct.reportedDistance,char(pair{1}));
    verifyEqual(testCase,string(r.detail.codeSource),"original");
    verifyNotEmpty(testCase,r.detail.sha256);
end
end
function testUnavailableEntries(testCase)
% Integrated variants are no longer offered.
for id=["scrimp","momp_v2","momp_v6","momp_v9_gpu","momp_score"]
    verifyError(testCase,@()motifdemo.runAlgorithm(randn(100,1),16,id),'motifdemo:Unavailable',char(id));
end
end
function testFinalTraceOnly(testCase)
rng(42);T=randn(300,1);m=16;
r=motifdemo.runAlgorithm(T,m,"stomp");
verifyEqual(testCase,string(r.trace{end}.phase),"Hoàn tất");
verifyEqual(testCase,r.trace{end}.pair,r.pair);
verifyEqual(testCase,r.trace{end}.distance,r.distance);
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

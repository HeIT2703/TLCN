function tests=testIncrementalMotif
%TESTINCREMENTALMOTIF Exact incremental streaming engine (stream_incr).
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(root,fullfile(root,'ui'));
testCase.TestData.root=root;
end

function testEveryPrefixMatchesOracle(testCase)
% After every appended sample the motif equals the brute-force answer of the prefix.
for seed=[2 11]
    rng(seed);T=randn(160,1)+cumsum(randn(160,1))*.3;
    for m=[6 13]
        e=motifdemo.IncrementalMotif(m,numel(T));
        for N=1:numel(T)
            e.append(T(N));
            if N<m+floor(m/2)+1
                verifyFalse(testCase,e.hasPair());continue;
            end
            if mod(N,9)==0 || N==numel(T)
                verifyEqual(testCase,e.Best,oracle(T(1:N),m),'AbsTol',1e-9, ...
                    sprintf('seed=%d m=%d N=%d',seed,m,N));
                verifyGreaterThan(testCase,diff(e.Pair),floor(m/2));
                verifyLessThanOrEqual(testCase,e.Pair(2)+m-1,N);
            end
        end
    end
end
end

function testBatchAppendEqualsSingleSamples(testCase)
rng(5);T=cumsum(randn(400,1));m=16;
a=motifdemo.IncrementalMotif(m,400);a.append(T);
b=motifdemo.IncrementalMotif(m,400);for k=1:400,b.append(T(k));end
c=motifdemo.IncrementalMotif(m,400);c.append(T(1:150));c.append(T(151:151));c.append(T(152:end));
verifyEqual(testCase,a.Best,b.Best,'AbsTol',1e-12);verifyEqual(testCase,a.Pair,b.Pair);
verifyEqual(testCase,c.Best,b.Best,'AbsTol',1e-12);verifyEqual(testCase,c.Pair,b.Pair);
end

function testProfileMatchesBruteForce(testCase)
rng(8);T=randn(220,1)+cumsum(randn(220,1))*.2;m=12;
e=motifdemo.IncrementalMotif(m,220,TrackProfile=true);
e.append(T(1:130));verifyEqual(testCase,e.profile(),bruteProfile(T(1:130),m),'AbsTol',1e-9);
e.append(T(131:end));verifyEqual(testCase,e.profile(),bruteProfile(T,m),'AbsTol',1e-9);
end

function testConstantWindowsResyncAndOffset(testCase)
% Flat runs never pair; frequent resync keeps the answer; a large offset is harmless.
% The best pair here is two step-shaped windows (one flat run plus one sample)
% with d = 0 in exact arithmetic. Near d = 0 the square root in sqrt(2m(1-r))
% amplifies rounding (an r error of 7e-15 already gives d = 5e-7), so the
% check is on the pair and on d^2 = 2m(1-r), where the error stays near 1e-13.
rng(3);T=randn(300,1);m=20;T(60:110)=2;T(200:230)=-1;T(250:269)=T(10:29)+1e-3*randn(20,1);
[expected,pair]=oracle(T,m);
for offset=[0 1e6]
    e=motifdemo.IncrementalMotif(m,300,ResyncEvery=7);e.append(T+offset);
    verifyEqual(testCase,sort(e.Pair),pair,sprintf('offset=%g',offset));
    verifyEqual(testCase,e.Best^2,expected^2,'AbsTol',1e-9,sprintf('offset=%g',offset));
    verifyGreaterThan(testCase,e.Resyncs,10);
    verifyLessThan(testCase,e.MaxDrift,1e-6);
end
end

function testLongSeriesAgainstStomp(testCase)
% A longer random walk: same distance as the STOMP adapter through runAlgorithm.
rng(12);T=cumsum(randn(3000,1));m=64;
r1=motifdemo.runAlgorithm(T,m,"stream_incr");r2=motifdemo.runAlgorithm(T,m,"stomp");
verifyEqual(testCase,r1.distance,r2.distance,'AbsTol',1e-8);
verifyEqual(testCase,r1.pair,r2.pair);
verifyEqual(testCase,r1.detail.updates,numel(T)-m);
end

function testInputGuards(testCase)
e=motifdemo.IncrementalMotif(8,20);
verifyError(testCase,@()e.append([1;NaN]),'motifdemo:Nonfinite');
e.append(randn(20,1));
verifyError(testCase,@()e.append(1),'motifdemo:Capacity');
verifyError(testCase,@()e.profile(),'motifdemo:NoProfile');
end

function testUIIncrementalStreaming(testCase)
% The default streaming engine runs inside the UI: no worker, no run folder,
% exact answer on every published prefix, never ahead of the data clock.
root=testCase.TestData.root;
before=dir(fullfile(root,'results','tp*'));
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
rng(91);T=randn(60,1);q=randn(5,1);T(3:7)=q;T(20:24)=q+.02*randn(5,1);
app.Mode.Value='single';app.M.Value=5;
app.T=T;app.Metadata.first=1001;app.Metadata.last=1000+numel(T);
app.Metadata.n=numel(T);app.Metadata.originalN=1000+numel(T);
app.Metadata.label="Synthetic · incremental streaming";
app.StreamToggle.Value=true;app.onStreamToggle();
verifyEqual(testCase,string(app.StreamEngine.Value),"incremental");
verifyEqual(testCase,char(app.StreamEngine.Enable),'on');
% 60 samples at 0.1 s: long enough that the first frames of the hidden
% figure do not swallow the whole stream (at 0.03 s every sample had
% already arrived before the first published prefix).
app.WindowSize.Value=20;app.StreamInterval.Value=.1;drawnow;
app.startRun();
verifyTrue(testCase,app.Running && app.IncrementalMode && isempty(app.Process));
verifyEqual(testCase,app.JobIds,"stream_incr");
seen=[];started=tic;
while app.Running && toc(started)<60
    drawnow;pause(.02);
    r=app.Results{1};
    if ~isempty(r) && ~ismember(r.n,seen)
        verifyEqual(testCase,r.distance,oracle(T(1:r.n),5),'AbsTol',1e-7,sprintf('n=%d',r.n));
        verifyLessThanOrEqual(testCase,r.n,app.ReceivedCount);
        seen(end+1)=r.n; %#ok<AGROW>
    end
end
verifyFalse(testCase,app.Running,app.Status.Text);
verifyEqual(testCase,app.ReceivedCount,numel(T));
verifyEqual(testCase,app.Results{1}.n,numel(T));
verifyEqual(testCase,app.Results{1}.distance,oracle(T,5),'AbsTol',1e-7);
verifyGreaterThanOrEqual(testCase,numel(seen),3);
verifyTrue(testCase,contains(app.CardStatuses{1}.Text,'Exact trên 60 mẫu'));
verifyEqual(testCase,numel(dir(fullfile(root,'results','tp*'))),numel(before));
detail=app.inspectResult(1);verifyTrue(testCase,isgraphics(detail.Figure));
end

function [best,pair]=oracle(T,m)
best=inf;pair=[0 0];
for i=1:numel(T)-m+1
    a=T(i:i+m-1);sa=std(a,1);if sa==0 || all(a==a(1)),continue;end
    a=(a-mean(a))/sa;
    for j=i+floor(m/2)+1:numel(T)-m+1
        b=T(j:j+m-1);sb=std(b,1);if sb==0 || all(b==b(1)),continue;end
        d=norm(a-(b-mean(b))/sb);if d<best,best=d;pair=[i j];end
    end
end
end

function P=bruteProfile(T,m)
L=numel(T)-m+1;P=inf(L,1);Z=zeros(m,L);ok=false(L,1);
for i=1:L
    a=T(i:i+m-1);if all(a==a(1)),continue;end
    Z(:,i)=(a-mean(a))/std(a,1);ok(i)=true;
end
for i=1:L
    if ~ok(i),continue;end
    for j=1:L
        if ~ok(j) || abs(i-j)<=floor(m/2),continue;end
        P(i)=min(P(i),norm(Z(:,i)-Z(:,j)));
    end
end
end

function tests=testBaselineGpu
%TESTBASELINEGPU Baseline vét cạn MASS v1, các bản GPU (CuPy) và Batch luôn chạy Baseline đầu.
tests=functiontests(localfunctions);
end
function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(root,fullfile(root,'ui'));
addpath(fullfile(root,'ui','integrations','GPU'),fullfile(root,'ui','integrations','BASELINE'), ...
    fullfile(root,'ui','integrations','MOMP'));
testCase.TestData.root=root;
end

function testBaselineMatchesBruteForce(testCase)
% Baseline CPU trả đúng cặp {i, j} của vét cạn theo định nghĩa trên nhiều kiểu dữ liệu.
for seed=[1 7]
    rng(seed);
    cases={cumsum(randn(600,1)),sin((1:600)'/9)+.05*randn(600,1),randn(600,1)};
    for c=1:numel(cases)
        T=cases{c};T(200:240)=3;                 % thêm một đoạn hằng
        for m=[16 33]
            [best,pair]=oracle(T,m);
            r=motifdemo.runAlgorithm(T,m,"baseline_mass_v1");
            verifyEqual(testCase,r.pair,pair,sprintf('seed=%d case=%d m=%d',seed,c,m));
            verifyEqual(testCase,r.distance,best,'AbsTol',1e-8);
            verifyEqual(testCase,r.detail.device,"cpu");
            verifyGreaterThanOrEqual(testCase,r.detail.tieCount,1);
        end
    end
end
end

function testBaselineReportsTies(testCase)
% Ba bản sao giống hệt của cùng một mẫu: ba cặp có d = 0, Baseline ghi đồng hạng
% và chọn cặp có chỉ số nhỏ nhất theo thứ tự từ điển.
rng(2);q=randn(40,1);T=[randn(70,1);q;randn(90,1);q;randn(80,1);q;randn(60,1)];
r=motifdemo.runAlgorithm(T,40,"baseline_mass_v1");
verifyGreaterThanOrEqual(testCase,r.detail.tieCount,3);
verifyEqual(testCase,r.pair,[71 201]);
verifyLessThan(testCase,r.distance,1e-6);
end

function testGpuVariantsMatchCpu(testCase)
% Khi có GPU: Baseline GPU, MPX GPU và MOMP v9 GPU cho cùng cặp với bản CPU.
assumeTrue(testCase,gpu_backend("available"),"Không có GPU: "+gpu_backend("reason"));
rng(5);T=cumsum(randn(8192,1));m=128;
rc=motifdemo.runAlgorithm(T,m,"baseline_mass_v1");
rg=motifdemo.runAlgorithm(T,m,"baseline_mass_v1_gpu");
verifyEqual(testCase,rg.detail.device,"gpu");
verifyEqual(testCase,rg.pair,rc.pair);
verifyEqual(testCase,rg.distance,rc.distance,'AbsTol',1e-10);
ok=isfinite(rc.detail.nnDist);
verifyLessThan(testCase,max(abs(rg.detail.nnDist(ok)-rc.detail.nnDist(ok))),1e-8);
m9=motifdemo.runAlgorithm(T,m,"momp_v9");mg=motifdemo.runAlgorithm(T,m,"momp_v9_gpu");
verifyEqual(testCase,mg.pair,m9.pair);verifyEqual(testCase,mg.pair,rc.pair);
verifyGreaterThan(testCase,mg.detail.gpu.gpuCalls,0);
end

function testMpxGpuMatchesMpxV2(testCase)
% Profile của mpx_gpu khớp mpx_v2 (CPU) cả khi chuỗi là các đoạn ghép và ở chế độ thô.
assumeTrue(testCase,gpu_backend("available"),"Không có GPU: "+gpu_backend("reason"));
rng(14);T=cumsum(randn(7000,1));m=64;
c=struct('cancelFile',"",'sink',[],'clock',tic,'last',-inf,'phase',"",'trace',{{}},'traceCompactions',0);
motifdemo.context("set",c);
[P1,~,l1]=mpx_v2(T,m/2+1,m,(1:7000)');
[P2,~,l2,~,info]=mpx_gpu(T,m/2+1,m,(1:7000)');
verifyEqual(testCase,info.device,"gpu");
verifyLessThan(testCase,max(abs(P1-P2),[],'omitnan'),1e-9);verifyEqual(testCase,l2,l1);
map=[(1:3000)';(3800:6000)';(6500:7000)'];work=T(map);
[P1,~,l1]=mpx_v2(work,m/2+1,m,map);[P2,~,l2]=mpx_gpu(work,m/2+1,m,map);
verifyEqual(testCase,isnan(P1),isnan(P2));
verifyLessThan(testCase,max(abs(P1-P2),[],'omitnan'),1e-9);verifyEqual(testCase,l2,l1);
[P1,~,l1]=mpx_v2(work,20,m,map,true);[P2,~,l2]=mpx_gpu(work,20,m,map,true);
verifyLessThan(testCase,max(abs(P1-P2),[],'omitnan'),1e-9);verifyEqual(testCase,l2,l1);
end

function testGpuFallsBackToCpu(testCase)
% MOMP_GPU=off: bản GPU vẫn chạy, trả đúng cặp bằng CPU và ghi lý do quay về.
previous=getenv('MOMP_GPU');restore=onCleanup(@()resetGpu(previous));
setenv('MOMP_GPU','off');gpu_backend("reset");
rng(3);T=cumsum(randn(5000,1));m=64;
r=motifdemo.runAlgorithm(T,m,"baseline_mass_v1_gpu");
verifyEqual(testCase,r.detail.device,"cpu");
verifyTrue(testCase,contains(r.detail.fallback,"MOMP_GPU=off"));
g=motifdemo.runAlgorithm(T,m,"momp_v9_gpu");
verifyEqual(testCase,g.detail.gpu.gpuCalls,0);
verifyEqual(testCase,g.pair,r.pair);
% Bảng kết quả ghi rõ bản GPU đã chạy trên CPU.
e=@(id,fam,ver,x)struct('id',id,'family',fam,'version',ver,'status',"completed",'pair',x.pair, ...
    'distance',x.distance,'correlation',1,'runtime',x.runtime,'detail',x.detail);
rows=motifdemo.resultRows({e("baseline_mass_v1_gpu","BASELINE","Vét cạn · MASS v1 · GPU",r), ...
    e("momp_v9_gpu","MOMP","v9 · GPU",g)},struct('first',1),m);
verifyTrue(testCase,endsWith(string(rows{1,2}),"→ CPU (dự phòng)"));
verifyTrue(testCase,endsWith(string(rows{2,2}),"→ CPU (dự phòng)"));
verifyEqual(testCase,string(rows{2,12}),"Khớp");
end

function testBatchRunsBaselineFirst(testCase)
% Batch thuật toán: Baseline luôn được chọn (không bỏ chọn được) và đứng đầu;
% Batch phiên bản của nhóm khác cũng có Baseline ở đầu; bảng có cột đối chiếu.
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close());
app.Mode.Value='families';app.onMode();
ids=app.selectedJobs();
verifyEqual(testCase,ids(1),"baseline_mass_v1");
verifyEqual(testCase,numel(ids),4);
verifyEqual(testCase,char(app.PlanChecks{1}.Enable),'off');
verifyTrue(testCase,app.PlanChecks{1}.Value);
app.PlanVersions{1}.Value='baseline_mass_v1_gpu';
verifyEqual(testCase,app.selectedJobs(),["baseline_mass_v1_gpu","momp_v9","stamp","stomp"]);
app.Mode.Value='versions';app.Family.Value='MOMP';app.onFamily();app.onMode();
ids=app.selectedJobs();verifyEqual(testCase,ids(1),"baseline_mass_v1");
verifyTrue(testCase,all(startsWith(ids(2:end),"momp")));
verifyEqual(testCase,numel(app.ResultTable.ColumnName),13);
base=struct('id',"baseline_mass_v1",'family',"BASELINE",'version',"Vét cạn · MASS v1",'status',"completed", ...
    'pair',[10 300],'m',32,'distance',1.5,'correlation',.96,'runtime',8, ...
    'detail',struct('tiePairs',[10 300;12 302]));
same=struct('id',"momp_v9",'family',"MOMP",'version',"v9 · tích hợp",'status',"completed", ...
    'pair',[10 300],'m',32,'distance',1.5,'correlation',.96,'runtime',.5);
tie=same;tie.id="stomp";tie.family="STOMP";tie.pair=[12 302];tie.runtime=2;
other=same;other.id="stamp";other.family="STAMP";other.pair=[40 500];other.distance=1.7;other.runtime=4;
[rows,summary]=motifdemo.resultRows({base,same,tie,other},struct('first',1),32);
verifyEqual(testCase,rows(:,12)',{'Mốc','Khớp','Khớp (đồng hạng)','Khác · Δd=0.2'});
verifyEqual(testCase,rows(:,13)',{'1×','16×','4×','2×'});
verifyTrue(testCase,endsWith(summary,"khớp Baseline 2/3"));
end

function resetGpu(previous)
setenv('MOMP_GPU',previous);gpu_backend("reset");
end

function [best,pair]=oracle(T,m)
best=inf;pair=[0 0];
for i=1:numel(T)-m+1
    a=T(i:i+m-1);if all(a==a(1)),continue;end
    a=(a-mean(a))/std(a,1);
    for j=i+floor(m/2)+1:numel(T)-m+1
        b=T(j:j+m-1);if all(b==b(1)),continue;end
        d=norm(a-(b-mean(b))/std(b,1));if d<best,best=d;pair=[i j];end
    end
end
end

function tests=testBruteForce
%TESTBRUTEFORCE Brute Force hai vòng lặp theo định nghĩa (bf_pure_2loop) và vị trí của nó trong Batch.
tests=functiontests(localfunctions);
end

function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(root,fullfile(root,'ui'));
testCase.TestData.root=root;
end

function testMatchesDefinitionAndExperimentCopy(testCase)
% Brute Force hai vòng lặp (bf_pure_2loop, bản duy nhất dùng chung với thực nghiệm): cùng cặp và
% cùng khoảng cách với brute_force_motif và với khoảng cách tính trực tiếp trên hai đoạn gốc.
addpath(fullfile(testCase.TestData.root,'ui','tests','fixtures'));
for seed=1:3
    rng(seed);T=cumsum(randn(1500,1));m=64;
    r=motifdemo.runAlgorithm(T,m,"brute_force");
    [best,pair]=brute_force_motif(T,m);
    verifyEqual(testCase,r.pair,pair);
    verifyEqual(testCase,r.distance,best,'AbsTol',1e-8);
    verifyEqual(testCase,string(r.family),"BRUTEFORCE");
    verifyTrue(testCase,endsWith(string(r.detail.files(1)),"bf_pure_2loop.m"));
end
end

function testAgreesWithExactAlgorithms(testCase)
rng(7);T=cumsum(randn(4096,1));m=128;
bf=motifdemo.runAlgorithm(T,m,"brute_force");
for id=["stamp","mass_v2","stomp","mpx","momp_v9"]
    r=motifdemo.runAlgorithm(T,m,id);
    verifyEqual(testCase,r.pair,bf.pair,char(id));
    verifyEqual(testCase,r.distance,bf.distance,'AbsTol',1e-6,char(id));
end
end

function testConstantWindowsRejectedAndPeriodicSeries(testCase)
% Mã gốc không nhận đoạn hằng: báo lỗi, không sửa dữ liệu. Sóng sin tuần hoàn: khoảng cách ~0.
T=[zeros(200,1);sin(2*pi*(1:1800)'/100)];
verifyError(testCase,@()motifdemo.runAlgorithm(T,100,"brute_force"),'original:Input');
r=motifdemo.runAlgorithm(sin(2*pi*(1:1200)'/100),100,"brute_force");
verifyLessThan(testCase,r.distance,1e-6);
verifyGreaterThan(testCase,diff(r.pair),50);
end

function testNearTiesDoNotHideOptimum(testCase)
% Chuỗi gần tuyến tính: rất nhiều cặp sát nhau; cặp tối ưu thật là hai bản sao trùng khít
% (431, 475), khoảng cách 0. Brute Force hai vòng lặp tính mọi cặp nên phải trả đúng cặp này.
k=(0:511)';T=k+1e-4*sin(0.738*k.*k+0.31*k);
T(431:434)=[0 1.00015 1.9999 3.00003]'+400;T(475:478)=T(431:434);
r=motifdemo.runAlgorithm(T,4,"brute_force");
verifyEqual(testCase,r.pair,[431 475]);
verifyLessThan(testCase,r.distance,1e-6);
end

function testBatchRunsBruteForceFirst(testCase)
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close()); %#ok<NASGU>
app.Mode.Value='families';app.onMode();
jobs=app.selectedJobs();
verifyEqual(testCase,jobs(1),"brute_force");
verifyEqual(testCase,numel(jobs),5);  % Brute Force, MOMP, STAMP, STOMP, MPX
box=app.PlanChecks{1};
verifyEqual(testCase,string(box.Text),"Brute Force (chạy đầu)");
verifyEqual(testCase,string(box.Enable),"off");
end

function testBatchWorkerCompletesBruteForce(testCase)
% Tiến trình Batch thật: Brute Force (mã nhóm, không có trong SOURCES.json) phải hoàn tất và
% mang SHA-256 tính từ tệp; STAMP (mã tải về) giữ mã băm ghi trong SOURCES.json.
root=testCase.TestData.root;
folder=string(tempname);mkdir(folder);cleanup=onCleanup(@()rmdir(folder,'s')); %#ok<NASGU>
T=cumsum(randn(RandStream('mt19937ar','Seed',3),1200,1));
meta=struct('first',1,'n',numel(T),'last',numel(T));
save(fullfile(folder,'input.mat'),'T','meta');
config=struct('ids',{{'brute_force','stamp'}},'m',64,'repeats',1,'seed',1,'root',root);
configPath=fullfile(folder,'config.json');
fid=fopen(configPath,'w');fwrite(fid,jsonencode(config));fclose(fid);
motifdemo.batchWorker(configPath);
a=load(fullfile(folder,'job_001.mat')).result;
b=load(fullfile(folder,'job_002.mat')).result;
verifyEqual(testCase,string(a.status),"completed");
verifyEqual(testCase,string(b.status),"completed");
verifyEqual(testCase,sort(a.pair),sort(b.pair));
verifyMatches(testCase,a.sourceSHA256,"^[0-9a-f]{64}$");
verifyEqual(testCase,a.sourceSHA256, ...
    motifdemo.sourceSHA256(root,"ui/integrations/ORIGINAL/BRUTEFORCE/bf_pure_2loop.m",{}));
manifest=jsondecode(fileread(fullfile(root,'SOURCES.json')));files=manifest.files;
if ~iscell(files),files=num2cell(files);end
k=find(cellfun(@(f)string(f.path),files)=="src/STAMP/Time_series_Self_Join_Fast.m",1);
verifyEqual(testCase,b.sourceSHA256,string(files{k}.sha256));
end

function testResultRowsCompareWithBruteForce(testCase)
e=@(id,fam,ver,pair,d,t)struct('id',id,'family',fam,'version',ver,'status',"completed", ...
    'pair',pair,'m',64,'distance',d,'correlation',.9,'runtime',t,'detail',struct( ...
    'tiePairs',[10 300;20 310]));
base=e("brute_force","BRUTEFORCE","Theo định nghĩa",[10 300],1,2);
same=e("momp_v9","MOMP","v9 · tích hợp",[10 300],1,.5);
tie=e("stomp","STOMP","mSTAMP 1D · tích hợp",[20 310],1,1);
[rows,summary]=motifdemo.resultRows({base,same,tie},struct('first',1,'samplingHz',NaN),64);
verifyEqual(testCase,rows(:,12)',{'Mốc','Khớp','Khớp (đồng hạng)'});
verifyEqual(testCase,rows{2,13},'4×');
verifyTrue(testCase,endsWith(summary,"khớp Brute Force 2/2"));
end

function testStampWithMassVersionsMatchesStamp(testCase)
rng(11);T=cumsum(randn(2048,1));m=64;
ref=motifdemo.runAlgorithm(T,m,"stamp");
for id=["mass_v2","mass_v3","mass_v4"]
    r=motifdemo.runAlgorithm(T,m,id);
    verifyEqual(testCase,r.distance,ref.distance,'AbsTol',1e-6,char(id));
    verifyEqual(testCase,string(r.family),"STAMP");
end
end

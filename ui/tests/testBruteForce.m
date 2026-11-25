function tests=testBruteForce
%TESTBRUTEFORCE Brute Force theo định nghĩa (brute_force_ui) và vị trí của nó trong Batch.
tests=functiontests(localfunctions);
end

function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'ui'));
testCase.TestData.root=root;
end

function testMatchesDefinitionAndExperimentCopy(testCase)
% Cùng cặp và cùng khoảng cách với brute_force_motif (bản dùng trong thực nghiệm) và với
% khoảng cách tính trực tiếp trên hai đoạn gốc.
addpath(fullfile(testCase.TestData.root,'bao-cao','output','experiments'));
for seed=1:3
    rng(seed);T=cumsum(randn(3000,1));m=64;
    r=motifdemo.runAlgorithm(T,m,"brute_force");
    [best,pair]=brute_force_motif(T,m);
    verifyEqual(testCase,r.pair,pair);
    verifyEqual(testCase,r.distance,best,'AbsTol',1e-8);
    verifyEqual(testCase,string(r.family),"BRUTEFORCE");
    verifyGreaterThanOrEqual(testCase,r.detail.secondDist,r.distance);
end
end

function testAgreesWithExactAlgorithms(testCase)
rng(7);T=cumsum(randn(4096,1));m=128;
bf=motifdemo.runAlgorithm(T,m,"brute_force");
for id=["stamp","stomp","momp_v9"]
    r=motifdemo.runAlgorithm(T,m,id);
    verifyEqual(testCase,r.distance,bf.distance,'AbsTol',1e-6,char(id));
end
end

function testConstantWindowsAndTies(testCase)
% Sóng sin tuần hoàn: nhiều cặp cùng khoảng cách tối ưu. Brute Force liệt kê đồng hạng và
% chọn cặp nhỏ nhất theo thứ tự từ điển; đoạn hằng ở đầu chuỗi bị loại.
T=[zeros(200,1);sin(2*pi*(1:1800)'/100)];m=100;
r=motifdemo.runAlgorithm(T,m,"brute_force");
verifyGreaterThan(testCase,r.detail.tieCount,1);
verifyEqual(testCase,r.pair,r.detail.tiePairs(1,:));
verifyEqual(testCase,r.detail.tiePairs,sortrows(r.detail.tiePairs));
verifyGreaterThan(testCase,r.pair(1),101);   % các đoạn nằm trọn trong phần hằng bị loại
end

function testBatchRunsBruteForceFirst(testCase)
app=run_motif_demo(Visible="off");cleanup=onCleanup(@()app.close()); %#ok<NASGU>
app.Mode.Value='families';app.onMode();
jobs=app.selectedJobs();
verifyEqual(testCase,jobs(1),"brute_force");
verifyEqual(testCase,numel(jobs),4);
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
    motifdemo.sourceSHA256(root,"ui/integrations/BRUTEFORCE/brute_force_ui.m",{}));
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

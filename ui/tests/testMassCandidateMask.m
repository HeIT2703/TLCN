function tests=testMassCandidateMask
%TESTMASSCANDIDATEMASK Ranh giới lỗi số học của STAMP với MASS V2/V3/V4 (stamp_mass_ui):
%   giá trị bất thường ở đích không hợp lệ (đoạn hằng, vùng loại trừ) không được làm dừng
%   lượt chạy; ở đích hợp lệ thì phải báo lỗi.
tests=functiontests(localfunctions);
end

function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'ui'));testCase.TestData.root=root;
addpath(fullfile(root,'ui','integrations','STAMP'));
end

function testExcludedErrorsDoNotAbort(testCase)
cleanup=profileFixture("excluded"); %#ok<NASGU>
T=(1:24)';m=4;valid=true(numel(T)-m+1,1);valid(1:3)=false;   % ba đích đầu là đoạn không hợp lệ
for id=["mass_v2","mass_v3","mass_v4"]
    [P,I]=stamp_mass_ui(T,m,id,valid);
    P(~valid)=inf;[best,i]=min(P);
    verifyEqual(testCase,best,1);verifyGreaterThan(testCase,abs(I(i)-i),floor(m/2));
end
end

function testEligibleNegativeStillFails(testCase)
cleanup=profileFixture("negative"); %#ok<NASGU>
for id=["mass_v2","mass_v3","mass_v4"]
    verifyError(testCase,@()stamp_mass_ui((1:24)',4,id,true(21,1)),'motifdemo:Numerical');
end
end

function testEligibleNonfiniteStillFails(testCase)
for mode=["nan","inf"]
    cleanup=profileFixture(mode);
    for id=["mass_v2","mass_v3","mass_v4"]
        verifyError(testCase,@()stamp_mass_ui((1:24)',4,id,true(21,1)),'motifdemo:Numerical');
    end
    clear cleanup;
end
end

function testStatorFullSelfJoin(testCase)
data=load(fullfile(testCase.TestData.root,'dataset','MOMP', ...
    'stator_winding','stator_winding.mat'),'stator_winding');
T=data.stator_winding(1:32768);m=512;
reference=motifdemo.runAlgorithm(T,m,"stomp");
result=motifdemo.runAlgorithm(T,m,"mass_v2");
verifyEqual(testCase,result.distance,reference.distance,'AbsTol',2e-6);
verifyEqual(testCase,result.pair,[361 30815]);
verifyEqual(testCase,result.distance,0.76774682834805419,'AbsTol',2e-6);
fprintf('MASS_STATOR_REGRESSION pair=%s distance=%.15g runtime=%.3f\n', ...
    mat2str(result.pair),result.distance,result.runtime);
end

function cleanup=profileFixture(mode)
% Thay ba hàm MASS bằng bản giả trả distance profile toàn 1 kèm giá trị bất thường có kiểm soát.
folder=tempname;mkdir(folder);previousPath=path;
cleanup=onCleanup(@()removeFixture(folder,previousPath));
for name=["MASS_V2","MASS_V3","MASS_V4"]
    body="D=ones(numel(T)-numel(Q)+1,1);";
    switch mode
        case "excluded",body=body+"D(1)=NaN;D(2)=Inf;D(3)=sqrt(-10);";
        case "negative",body=body+"D(end)=sqrt(-10);";
        case "nan",body=body+"D(end)=NaN;";
        case "inf",body=body+"D(end)=Inf;";
    end
    fid=fopen(fullfile(folder,name+".m"),'w');assert(fid>=0);
    fprintf(fid,'function D=%s(T,Q,varargin)\n%s\nend\n',name,body);fclose(fid);
end
addpath(folder,'-begin');
assert(startsWith(string(which('MASS_V2')),string(folder)));
end

function removeFixture(folder,previousPath)
path(previousPath);
for name=["MASS_V2","MASS_V3","MASS_V4"]
    file=fullfile(folder,name+".m");if isfile(file),delete(file);end
end
if isfolder(folder),rmdir(folder);end
end

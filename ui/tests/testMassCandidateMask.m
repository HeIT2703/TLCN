function tests=testMassCandidateMask
tests=functiontests(localfunctions);
end

function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(fullfile(root,'ui'));testCase.TestData.root=root;
end

function testExcludedErrorsDoNotAbort(testCase)
cleanup=profileFixture("excluded");
T=(1:24)';m=4;valid=true(numel(T)-m+1,1);
for id=["mass_v2","mass_v3","mass_v4"]
    [best,pair]=motifdemo.massSearch(T,m,id,valid);
    verifyEqual(testCase,best,1);verifyGreaterThan(testCase,diff(pair),floor(m/2));
end
end

function testEligibleNegativeStillFails(testCase)
cleanup=profileFixture("negative");
for id=["mass_v2","mass_v3","mass_v4"]
    verifyError(testCase,@()motifdemo.massSearch((1:24)',4,id,true(21,1)), ...
        'motifdemo:Numerical');
end
end

function testEligibleNonfiniteStillFails(testCase)
for mode=["nan","inf"]
    cleanup=profileFixture(mode);
    for id=["mass_v2","mass_v3","mass_v4"]
        verifyError(testCase,@()motifdemo.massSearch((1:24)',4,id,true(21,1)), ...
            'motifdemo:Numerical');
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
% Inject controlled primitive failures to test the wrapper's error boundary.
% The first three targets are always excluded for m=4 and ascending queries.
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
% Delete only the three files created above, then remove the empty directory.
for name=["MASS_V2","MASS_V3","MASS_V4"]
    file=fullfile(folder,name+".m");if isfile(file),delete(file);end
end
if isfolder(folder),rmdir(folder);end
end

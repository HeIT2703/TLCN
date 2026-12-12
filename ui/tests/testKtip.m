function tests=testKtip
%TESTKTIP KTIP (ktip_v1 của mã gốc MOMP) so với định nghĩa trên nhiều loại chuỗi, mọi mức dsr và biên.
%   Định nghĩa (hai phía): KTIP_dsr(i) = max_{|l| < dsr, 1 <= i+l <= L} || z_i - z_{i+l} ||, với z là
%   đoạn con đã chuẩn hóa Z. Cột c của ktip_v1 ứng với dsr = 2^c. Bổ sung 12/2026 (mở rộng U7).
tests=functiontests(localfunctions);
end

function setupOnce(testCase)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(root,fullfile(root,'ui'),fullfile(root,'src','MOMP'));  % ktip_v1 gốc mà momp_v9 gốc dùng
testCase.TestData.root=root;
end

function testRandomWalkAllLevels(testCase)
rng(7,'twister');checkKtip(testCase,cumsum(randn(600,1)),32,64,1e-8);
rng(8,'twister');checkKtip(testCase,cumsum(randn(1200,1)),128,64,1e-8);
end

function testSineWithNoise(testCase)
rng(9,'twister');k=(0:799)';T=sin(2*pi*k/50)+0.01*randn(800,1);
checkKtip(testCase,T,64,32,1e-8);
end

function testLargeSpikes(testCase)
% Gai biên độ lớn như các chuỗi đối kháng của mục 4.5.2.
rng(10,'twister');T=cumsum(randn(700,1));T([150 151 400 520])=[1e3 -1e3 5e2 -8e2];
checkKtip(testCase,T,32,16,1e-8);
end

function testNearConstantSegment(testCase)
% Đoạn gần hằng (độ lệch chuẩn ~1e-4 so với mức 10): cửa sổ hằng tuyệt đối bị loại từ bước kiểm
% tra đầu vào, còn cửa sổ gần hằng vẫn được chuẩn hóa nên dễ mất độ chính xác số học.
rng(11,'twister');T=cumsum(randn(800,1));T(301:500)=10+1e-4*randn(200,1);
checkKtip(testCase,T,32,16,1e-6);
end

function testLengthNotPowerOfTwo(testCase)
rng(12,'twister');checkKtip(testCase,cumsum(randn(500,1)),48,16,1e-8);
end

function testShortSeriesBoundaries(testCase)
% Chuỗi ngắn: mọi cửa sổ đều gần biên, phạm vi độ trễ bị cắt ở cả hai đầu.
rng(13,'twister');checkKtip(testCase,cumsum(randn(80,1)),32,16,1e-8);
rng(14,'twister');checkKtip(testCase,cumsum(randn(40,1)),8,8,1e-8);
end

function checkKtip(testCase,T,m,dsr,relTol)
K=ktip_v1(T,m,dsr);
L=numel(T)-m+1;
verifySize(testCase,K,[L log2(dsr)]);
Z=zeros(m,L);
for i=1:L, Z(:,i)=zscore1(T(i:i+m-1)); end
for c=1:log2(dsr)
    w=2^c;Kb=zeros(L,1);
    for i=1:L
        js=max(1,i-w+1):min(L,i+w-1);
        Kb(i)=max(sqrt(sum((Z(:,js)-Z(:,i)).^2,1)));
    end
    err=max(abs(K(:,c)-Kb)./max(1,Kb));
    verifyLessThan(testCase,err,relTol, ...
        sprintf('m = %d, dsr = %d: sai lệch tương đối lớn nhất %.3g',m,w,err));
end
end

function z=zscore1(x)
s=std(x,1);z=(x-mean(x))/s;
end

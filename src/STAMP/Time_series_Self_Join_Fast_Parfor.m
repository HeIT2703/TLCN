% Compute the self-similarity join of a given time series A
% Chin-Chia Michael Yeh 01/26/2016
%
% [MatrixProfile, MatrixProfileIndex] = Time_series_Self_Join_Fast_Parfor(A, SubsequenceLength, workerNum)
% Output:
%     MatrixProfile: matrix porfile of the self-join (vector)
%     MatrixProfileIndex: matrix porfile index of the self-join (vector)
% Input:
%     A: input time series (vector)
%     SubsequenceLength: interested subsequence length (scalar)
%     workerNum: the number of worker for MATLAB's Parallel Computing Toolbox (scalar)
%
% Chin-Chia Michael Yeh, Yan Zhu, Liudmila Ulanova, Nurjahan Begum, Yifei Ding, Hoang Anh Dau, 
% Diego Furtado Silva, Abdullah Mueen, and Eamonn Keogh, "Matrix Profile I: All Pairs Similarity 
% Joins for Time Series," ICDM 2016, http://www.cs.ucr.edu/~eamonn/MatrixProfile.html
%

function [MatrixProfile, MPindex] = Time_series_Self_Join_Fast_Parfor(A, SubsequenceLength, workerNum)
%% setup parpool
if isempty(which('parpool'))
    if matlabpool('size') <= 0 %#ok<*DPOOL>
        matlabpool(workerNum);
    elseif matlabpool('size')~= workerNum
        matlabpool('close');
        matlabpool(workerNum);
    end
else
    parProfile = gcp('nocreate');
    if isempty(gcp('nocreate'))
        parpool(workerNum);
    elseif parProfile.NumWorkers ~= workerNum
        delete(gcp('nocreate'));
        parpool(workerNum);
    end
end

%% set trivial match exclusion zone
exclusionZone = round(SubsequenceLength/4);

%% check input
if SubsequenceLength > length(A)/2
    error('Error: Time series is too short relative to desired subsequence length');
end
if SubsequenceLength < 4
    error('Error: Subsequence length must be at least 4');
end
if length(A) == size(A, 2)
   A = A'; 
end

%% initialization
MatrixProfileLength = length(A) - SubsequenceLength + 1;
[X, n, sumx2, sumx, meanx, sigmax2, sigmax] = ...
    fastfindNNPre(A, SubsequenceLength);

%% compute the matrix profile
% preprocess for parfor
pickedIdx = randperm(MatrixProfileLength);
pickedIdxs = cell(1, workerNum);
for i = 1:workerNum
    pickedIdxs{i} = pickedIdx(i:workerNum:MatrixProfileLength);
end
MatrixProfiles = zeros(MatrixProfileLength, workerNum);
MPindexs = zeros(MatrixProfileLength, workerNum);

% par for
parfor i = 1:workerNum
    pickedIdx = pickedIdxs{i};
    MPindex = zeros(MatrixProfileLength, 1);
    MatrixProfile = inf(MatrixProfileLength, 1);
    for j = 1:length(pickedIdx)
        % compute the distance profile
        idx = pickedIdx(j);
        subsequence = A(idx:idx+SubsequenceLength-1);
        distanceProfile = fastfindNN(X, subsequence, n, SubsequenceLength, ...
            sumx2, sumx, meanx, sigmax2, sigmax);
        distanceProfile = abs(distanceProfile);
        
        % apply exclusion zone
        exclusionZoneStart = max(1, idx-exclusionZone);
        exclusionZoneEnd = min(MatrixProfileLength, idx+exclusionZone);
        distanceProfile(exclusionZoneStart:exclusionZoneEnd) = inf;
        
        % figure out and store the neareest neighbor
        if j == 1
            MatrixProfile = distanceProfile;
            MPindex(:) = idx;
            [MatrixProfile(idx), MPindex(idx)] = min(distanceProfile);
        else
            updatePos = distanceProfile < MatrixProfile;
            MPindex(updatePos) = idx;
            MatrixProfile(updatePos) = distanceProfile(updatePos);
            [MatrixProfile(idx), MPindex(idx)] = min(distanceProfile);
        end
    end
    MPindexs(:, i) = MPindex;
    MatrixProfiles(:, i) = MatrixProfile;
end

% merge output of parfor
MatrixProfile = inf(MatrixProfileLength, 1);
MPindex = zeros(MatrixProfileLength, 1);
for i = 1:workerNum
    updatePos = MatrixProfiles(:, i) < MatrixProfile;
    MatrixProfile(updatePos) = MatrixProfiles(updatePos, i);
    MPindex(updatePos) = MPindexs(updatePos, i);
end

%% The following two functions are modified from the code provided in the following URL
%  http://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html
function [X, n, sumx2, sumx, meanx, sigmax2, sigmax] = fastfindNNPre(x, m)
n = length(x);
x(n+1:2*n) = 0;
X = fft(x);
cum_sumx = cumsum(x);
cum_sumx2 =  cumsum(x.^2);
sumx2 = cum_sumx2(m:n)-[0;cum_sumx2(1:n-m)];
sumx = cum_sumx(m:n)-[0;cum_sumx(1:n-m)];
meanx = sumx./m;
sigmax2 = (sumx2./m)-(meanx.^2);
sigmax = sqrt(sigmax2);

function dist = fastfindNN(X, y, n, m, sumx2, sumx, meanx, sigmax2, sigmax)
%x is the data, y is the query
y = (y-mean(y))./std(y,1);                      %Normalize the query
y = y(end:-1:1);                                %Reverse the query
y(m+1:2*n) = 0;

%The main trick of getting dot products in O(n log n) time
Y = fft(y);
Z = X.*Y;
z = ifft(Z);

%compute y stats -- O(n)
sumy = sum(y);
sumy2 = sum(y.^2);

%computing the distances -- O(n) time
dist = (sumx2 - 2*sumx.*meanx + m*(meanx.^2))./sigmax2 - 2*(z(m:n) - sumy.*meanx)./sigmax + sumy2;
%dist = 1-dist./(2*m);
dist = sqrt(dist);

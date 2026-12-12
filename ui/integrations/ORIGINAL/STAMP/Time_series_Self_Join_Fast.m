% Compute the self-similarity join of a given time series A
% Chin-Chia Michael Yeh 01/26/2016
%
% [MatrixProfile, MatrixProfileIndex] = Time_series_Self_Join_Fast(A, SubsequenceLength)
% Output:
%     MatrixProfile: matrix porfile of the self-join (vector)
%     MatrixProfileIndex: matrix porfile index of the self-join (vector)
% Input:
%     A: input time series (vector)
%     SubsequenceLength: interested subsequence length (scalar)
%
% Chin-Chia Michael Yeh, Yan Zhu, Liudmila Ulanova, Nurjahan Begum, Yifei Ding, Hoang Anh Dau, 
% Diego Furtado Silva, Abdullah Mueen, and Eamonn Keogh, "Matrix Profile I: All Pairs Similarity 
% Joins for Time Series," ICDM 2016, http://www.cs.ucr.edu/~eamonn/MatrixProfile.html
%

function [MatrixProfile, MPindex] = Time_series_Self_Join_Fast(A, SubsequenceLength)
%% set trivial match exclusion zone
exclusionZone = floor(SubsequenceLength/2); % [FIX 1] common exclusion |i-j| > floor(m/2) (was round(m/4))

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
MatrixProfile = zeros(MatrixProfileLength, 1);
MPindex = zeros(MatrixProfileLength, 1);
[X, n, sumx2, sumx, meanx, sigmax2, sigmax] = ...
    fastfindNNPre(A, SubsequenceLength);

%% compute the matrix profile
% [OPT 1] fastfindNN is written inline in the loop (its original code is kept unchanged at the end of this file)
% and every vector of length MatrixProfileLength or 2n is written into a buffer allocated once, in blocks of at
% most 32768 elements. The original loop creates several such arrays per query; on Windows an array of more
% than about 1 MB is taken directly from the operating system each time, so every query pays hundreds of page
% faults. The squares of the padded query are written into a second buffer (yPad2) so that sum(yPad2) adds exactly
% the same 2n values as sum(yPad.^2) without creating a new 2n array. The results of fft/ifft are new arrays in
% MATLAB and stay as in the original.
% [OPT 2] The first term of the distance, (sumx2 - 2*sumx.*meanx + m*(meanx.^2))./sigmax2, depends only on A
% and m: it is computed once instead of once per query.
% Every element goes through the same arithmetic in the same order as in the original, so the matrix profile
% and its index are identical to the original output.
blk = 32768;
m = SubsequenceLength;
term1 = (sumx2 - 2*sumx.*meanx + m*(meanx.^2))./sigmax2;
yPad = zeros(2*n, 1);                       % query reversed and padded with zeros to length 2n (fastfindNN)
yPad2 = zeros(2*n, 1);                      % yPad.^2: squares of the first m elements, zeros after them
distanceProfile = zeros(MatrixProfileLength, 1);
pickedIdx = randperm(MatrixProfileLength);
for i = 1:MatrixProfileLength
    % compute the distance profile: fastfindNN(X, subsequence, n, m, sumx2, sumx, meanx, sigmax2, sigmax), abs
    idx = pickedIdx(i);
    subsequence = A(idx:idx+SubsequenceLength-1);
    y = (subsequence-mean(subsequence))./std(subsequence,1);     %Normalize the query
    yPad(1:m) = y(end:-1:1);                                     %Reverse the query, zeros after it
    Y = fft(yPad);
    Z = X.*Y;
    z = ifft(Z);
    sumy = sum(yPad);
    yPad2(1:m) = yPad(1:m).^2;
    sumy2 = sum(yPad2);                                          % = sum(yPad.^2), same 2n values
    for a = 1:blk:MatrixProfileLength
        e = min(MatrixProfileLength, a + blk - 1);
        d = term1(a:e) - 2*(z(a+m-1:e+m-1) - sumy.*meanx(a:e))./sigmax(a:e) + sumy2;
        distanceProfile(a:e) = abs(sqrt(d));
    end
    
    % apply exclusion zone
    exclusionZoneStart = max(1, idx-exclusionZone);
    exclusionZoneEnd = min(MatrixProfileLength, idx+exclusionZone);
    distanceProfile(exclusionZoneStart:exclusionZoneEnd) = inf;
    
    % figure out and store the neareest neighbor
    if i == 1
        MatrixProfile(:) = distanceProfile;
        MPindex(:) = idx;
        [MatrixProfile(idx), MPindex(idx)] = min(distanceProfile);
    else
        for a = 1:blk:MatrixProfileLength
            e = min(MatrixProfileLength, a + blk - 1);
            dp = distanceProfile(a:e);
            mp = MatrixProfile(a:e);
            updatePos = dp < mp;
            mp(updatePos) = dp(updatePos);
            MatrixProfile(a:e) = mp;
            mpi = MPindex(a:e);
            mpi(updatePos) = idx;
            MPindex(a:e) = mpi;
        end
        [MatrixProfile(idx), MPindex(idx)] = min(distanceProfile);
    end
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

% [OPT 1] Not called any more: the loop above computes the same values in blocks. Kept as the reference code.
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
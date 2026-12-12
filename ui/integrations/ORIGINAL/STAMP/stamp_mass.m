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

function [MatrixProfile, MPindex] = stamp_mass(A, SubsequenceLength, massVersion, k)
% [STAMP-MASS] Copy of Time_series_Self_Join_Fast (with FIX 1). Only the distance
% profile routine is replaced by the authors' MASS_V2 / MASS_V3 / MASS_V4 (src/MASS).
% massVersion: 2, 3 or 4. k: block size of MASS_V3 / MASS_V4.
% [OPT 2] src/MASS stays unchanged. Its code is reproduced in the loop below, line by line, and the parts that
% depend only on A, m and k (moving mean and standard deviation of A, the FFT/DCT of A or of each block of A)
% are computed once before the loop instead of once per query, as STAMP already does for MASS V1
% (fastfindNNPre). The unused call of fastfindNNPre of the first version of this file is removed.
% [OPT 1] As in Time_series_Self_Join_Fast: vectors of length MatrixProfileLength are written into buffers
% allocated once, in blocks of at most 32768 elements; the MASS_V3 / MASS_V4 results are written in place
% instead of being concatenated block after block. Results of fft/ifft/dct are new arrays and stay as in MASS.
% Every element goes through the same arithmetic in the same order as in src/MASS, so the output is identical.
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
blk = 32768;
m = SubsequenceLength;
n = length(A);
L = MatrixProfileLength;

%% [OPT 2] parts of MASS that depend only on A, m and k
switch massVersion
    case 2      % MASS_V2(x, y), x = A
        meanx = movmean(A,[m-1 0]);
        sigmax = movstd(A,[m-1 0],1);
        X = fft(A);
        yPad = zeros(n, 1);                                     % y(m+1:n) = 0
    case 3      % MASS_V3(x, y, k), x = A
        meanx = movmean(A,[m-1 0]);
        sigmax = movstd(A,[m-1 0],1);
        js = 1:k-m+1:n-k+1;                                     % for j = 1:k-m+1:n-k+1
        Xb = cell(numel(js), 1);
        for b = 1:numel(js)
            Xb{b} = fft(A(js(b):js(b)+k-1));                    % X = fft(x(j:j+k-1))
        end
        jl = js(end)+k-m;                                       % j = j+k-m
        kl = n-jl;                                              % k = n-j
        if kl >= m
            Xl = fft(A(jl+1:n));                                % X = fft(x(j+1:n))
        end
        yk = zeros(k, 1);                                       % y(m+1:k) = 0
    case 4      % MASS_V4(T, Q, k), T = A
        batch = get_batch_size(k, m);
        jv = 1 : batch-m+1 : n-m+1;                             % for j = 1 : batch-m+1 : n-m+1
        nbv = zeros(numel(jv), 1); Nv = nbv; siv = nbv; p2v = nbv;
        Xc = cell(numel(jv), 1); sT = Xc; yPadB = Xc;
        for b = 1:numel(jv)
            right = jv(b) + batch - 1;
            if right >= n
                right = n;
            end
            seg = A(jv(b):right);
            nb = length(seg);
            p2 = floor((nb-m+1)/2);                             % DCT_padding(x, y)
            p1 = p2+floor((m+1)/2);
            p4 = nb-m+p1-p2;
            x_pad = zeros(nb+p1, 1);
            x_pad(1+p1:end) = seg;
            yPadB{b} = zeros(m+p2+p4, 1);
            nbv(b) = nb;
            siv(b) = p1-p2+1;
            Nv(b) = length(x_pad);                              % N = length(x_pad)
            Xc{b} = dct(x_pad, 'Type', 2);                      % Xc = dct(x_pad, 'Type', 2)
            sigmaT = movstd(seg,[m-1 0],1);                     % sigmaT = movstd(T(j:right),[m-1 0],1)
            sT{b} = sigmaT(m:end);
            p2v(b) = p2;
        end
    otherwise
        error('stamp_mass: massVersion must be 2, 3 or 4');
end

%% compute the matrix profile
distanceProfile = zeros(L, 1);
pickedIdx = randperm(MatrixProfileLength);
for i = 1:MatrixProfileLength
    % compute the distance profile
    idx = pickedIdx(i);
    subsequence = A(idx:idx+SubsequenceLength-1);
    switch massVersion % [STAMP-MASS] distance profile by the original MASS routine, then abs
        case 2      % distanceProfile = MASS_V2(A, subsequence)
            meany = mean(subsequence);
            sigmay = std(subsequence,1);
            yPad(1:m) = subsequence(end:-1:1);
            Y = fft(yPad);
            Z = X.*Y;
            z = ifft(Z);
            for a = 1:blk:L
                e = min(L, a + blk - 1);
                d = 2*(m-(z(a+m-1:e+m-1)-m*meanx(a+m-1:e+m-1)*meany)./(sigmax(a+m-1:e+m-1)*sigmay));
                distanceProfile(a:e) = abs(sqrt(d));
            end
        case 3      % distanceProfile = MASS_V3(A, subsequence, k)
            meany = mean(subsequence);
            sigmay = std(subsequence,1);
            yk(1:m) = subsequence(end:-1:1);
            Y = fft(yk);                                        % the same for every block of the query
            for b = 1:numel(js)
                j = js(b);
                Z = Xb{b}.*Y;
                z = ifft(Z);
                d = 2*(m-(z(m:k)-m*meanx(m+j-1:j+k-1)*meany)./(sigmax(m+j-1:j+k-1)*sigmay));
                distanceProfile(j:j+k-m) = abs(sqrt(d));
            end
            if kl >= m
                Y = fft(yk(1:kl));                              % y(k+1:end) = []; Y = fft(y)
                Z = Xl.*Y;
                z = ifft(Z);
                d = 2*(m-(z(m:kl)-m*meanx(jl+m:n)*meany)./(sigmax(jl+m:n)*sigmay));
                distanceProfile(jl+1:jl+kl-m+1) = abs(sqrt(d));
            end
        case 4      % distanceProfile = MASS_V4(A, subsequence, k)
            Q = zNorm(subsequence);
            for b = 1:numel(jv)
                if b == 1 || Nv(b) ~= Nv(b-1) || p2v(b) ~= p2v(b-1)
                    % [OPT 2] y_pad depends only on Q, N and p2: blocks of the same shape share its DCT (as V3
                    % shares the FFT of the query); a block of another shape computes its own, as in the original
                    yPadB{b}(1+p2v(b):p2v(b)+m) = Q;            % y_pad(1+p2:1+p2+m-1) = y
                    Yc = dct(yPadB{b}, 'Type', 2);              % DCT_dot_product(T(j:right), Q)
                end
                dct_product = Xc{b} .* Yc;
                dct_product(Nv(b) + 1) = 0;
                dct_product(1) = dct_product(1) * sqrt(2);
                dot_p = dct(dct_product, 'Type', 1);
                dot_p(1) = dot_p(1) * 2;
                dot_p = sqrt(2*Nv(b)) * dot_p(siv(b): siv(b)+nbv(b)-m);
                d = sqrt(2*(m-(dot_p./sT{b})));
                distanceProfile(jv(b):jv(b)+nbv(b)-m) = abs(d);
            end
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
        for a = 1:blk:L
            e = min(L, a + blk - 1);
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

%% get_batch_size of MASS_V4 (src/MASS/MASS_V4.m), unchanged
function dct_batch_size = get_batch_size(target_batch_size, m)
    dct_batch_size = floor((2*target_batch_size-2)/3) -1;
    if dct_batch_size < m
        dct_batch_size = m;
    end
    pad_length = dct_batch_size + floor((dct_batch_size-m+1)/2) + floor((m+1)/2);
    while pad_length < target_batch_size
        dct_batch_size = dct_batch_size + 1;
        pad_length = dct_batch_size + floor((dct_batch_size-m+1)/2) + floor((m+1)/2);
    end
    if (pad_length > target_batch_size)
        dct_batch_size = dct_batch_size - 1;
    end

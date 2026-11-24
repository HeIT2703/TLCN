function [best, pair, detail] = baseline_mass_v1(T, m, valid, device)
%BASELINE_MASS_V1 Baseline của đồ án: vét cạn dùng MASS v1. Nhóm thực hiện.
%   Duyệt lần lượt MỌI đoạn con làm truy vấn theo thứ tự 1..L (không ngẫu nhiên),
%   tính hồ sơ khoảng cách tới mọi đoạn bằng MASS v1 - hàm fastfindNN trong mã
%   STAMP của Chin-Chia Michael Yeh và cộng sự, dựa trên MASS của Abdullah Mueen -
%   bỏ vùng loại trừ |i - j| <= floor(m/2) và các đoạn hằng, rồi giữ láng giềng
%   gần nhất của từng truy vấn. Cặp motif là truy vấn có khoảng cách nhỏ nhất.
%
%   Kiểm chứng số học (để đáp án chính xác tuyệt đối): MASS v1 tính tích vô hướng
%   bằng FFT nên mỗi khoảng cách có sai số dấu phẩy động nhỏ (lớn nhất khi khoảng
%   cách gần 0, vì d = sqrt(d^2)). Mọi cặp có bình phương khoảng cách MASS không vượt
%   best^2*(1+1e-6) + 2m*1e-7 được tính lại trực tiếp
%   theo định nghĩa (chuẩn hóa Z hai đoạn rồi lấy chuẩn Euclid); cặp có khoảng cách
%   trực tiếp nhỏ nhất là đáp án. Hai cặp được xem là đồng hạng (TIE) khi khoảng
%   cách trực tiếp chênh không quá 1e-9*max(1, best); khi đó chọn cặp có (i, j)
%   nhỏ nhất theo thứ tự từ điển, và chi tiết ghi lại số cặp đồng hạng.
%
%   device: "cpu" (mặc định) hoặc "gpu" (cùng công thức MASS v1, FFT float64 theo lô
%   trên GPU qua gpu_backend; tự quay về CPU nếu không có GPU hoặc tràn VRAM).
%
%   detail: nnDist, nnIdx (láng giềng gần nhất MASS của từng truy vấn), massBest,
%           secondDist (cặp tốt thứ hai khác cặp tốt nhất, theo MASS), candidates,
%           tieCount, tiePairs, tieTol, device ("cpu"/"gpu"), fallback, timing.
arguments
    T (:,1) double
    m (1,1) double
    valid (:,1) logical = true(numel(T)-m+1, 1)
    device (1,1) string = "cpu"
end
n = numel(T); L = n - m + 1; ex = floor(m/2);
[X, nn, sumx2, sumx, meanx, sigmax2, sigmax] = fastfindNNPre(T, m);
timing = struct('h2d', 0, 'compute', 0, 'd2h', 0, 'batch', NaN, 'vram', 0);
fallback = "";
used = "cpu";
if device == "gpu"
    try
        if ~gpu_backend("available"), error('momp:gpuUnavailable', '%s', gpu_backend("reason")); end
        gm = gpu_backend("module");
        r = gm.mass_v1_nn(T, int32(m), int32(ex), double(valid), sumx2, sumx, meanx, sigmax2, sigmax);
        nnDist = gpu_backend("py2mat", r{'nn_d'});
        nnIdx = gpu_backend("py2mat", r{'nn_j'});
        tm = r{'timing'};
        timing = struct('h2d', double(tm{'h2d'}), 'compute', double(tm{'compute'}), ...
            'd2h', double(tm{'d2h'}), 'batch', double(r{'batch'}), 'vram', double(tm{'vram_peak_mb'}));
        used = "gpu";
        motifdemo.checkpoint(L, L, "Baseline · MASS v1 · GPU", [], []);
    catch e
        % Thực nghiệm đặt MOMP_GPU_STRICT=1: lỗi GPU (kể cả tràn VRAM) được báo ra ngoài
        % thay vì lặng lẽ chạy CPU, để không trộn thời gian CPU vào cột GPU.
        if strcmp(getenv('MOMP_GPU_STRICT'), '1'), error('momp:gpuFailed', 'GPU: %s', e.message); end
        fallback = string(e.message);
    end
end
if used == "cpu"
    nnDist = inf(L, 1); nnIdx = zeros(L, 1);
    for q = 1:L
        if mod(q, 1024) == 1
            motifdemo.checkpoint(q-1, L, "Baseline · MASS v1", nnDist(1:max(1,q-1)), nnIdx(1:max(1,q-1)));
        end
        if ~valid(q), continue; end
        d = abs(fastfindNN(X, T(q:q+m-1), nn, m, sumx2, sumx, meanx, sigmax2, sigmax));
        d(max(1, q-ex):min(L, q+ex)) = inf;   % vùng loại trừ |i - j| <= floor(m/2)
        d(~valid) = inf;
        d(isnan(d)) = inf;
        [nnDist(q), nnIdx(q)] = min(d);
    end
end
nnDist(~valid) = inf;

% ---- kiểm chứng số học và phát hiện đồng hạng ----
massBest = min(nnDist);
if ~isfinite(massBest)
    error('motifdemo:NoPair', 'Không có cặp đoạn hợp lệ.');
end
band2 = massBest^2 * (1 + 1e-6) + 2*m*1e-7;
% Mỗi truy vấn chỉ giữ một láng giềng, nên các cặp đồng hạng có chung một đoạn có thể
% không hiện ra. Tính lại hồ sơ đầy đủ (MASS v1, CPU) của các truy vấn nằm trong dải và
% lấy MỌI đối tác trong dải. Giới hạn 10000 cặp để dữ liệu tuần hoàn tuyệt đối không làm
% bước này bùng nổ (khi đó tieTruncated = true).
MAXPAIRS = 10000; truncated = false;
cand = zeros(0, 2);
for qq = reshape(find(nnDist.^2 <= band2), 1, [])
    d = abs(fastfindNN(X, T(qq:qq+m-1), nn, m, sumx2, sumx, meanx, sigmax2, sigmax));
    d(max(1, qq-ex):min(L, qq+ex)) = inf; d(~valid) = inf; d(isnan(d)) = inf;
    js = find(d.^2 <= band2);
    cand = [cand; sort([repmat(qq, numel(js), 1), js(:)], 2)]; %#ok<AGROW>
    if size(cand, 1) > 4*MAXPAIRS
        cand = unique(cand, 'rows');
        if size(cand, 1) > MAXPAIRS, truncated = true; break; end
    end
end
cand = unique(cand, 'rows');
direct = zeros(size(cand, 1), 1);
for k = 1:size(cand, 1)
    za = motifdemo.normalize(T(cand(k,1):cand(k,1)+m-1));
    zb = motifdemo.normalize(T(cand(k,2):cand(k,2)+m-1));
    direct(k) = norm(za - zb);
end
best = min(direct);
tieTol = 1e-9 * max(1, best);
tied = find(abs(direct - best) <= tieTol);
tiePairs = sortrows(cand(tied, :));
pair = tiePairs(1, :);
best = direct(ismember(cand, pair, 'rows'));
others = nnDist;
others(pair) = inf;
partnerIsBest = ismember(sort([(1:L)', nnIdx], 2), pair, 'rows');
others(partnerIsBest) = inf;
detail = struct('nnDist', nnDist, 'nnIdx', nnIdx, 'massBest', massBest, ...
    'secondDist', min(others), 'candidates', size(cand, 1), 'tieCount', numel(tied), ...
    'tiePairs', tiePairs, 'tieTol', tieTol, 'tieTruncated', truncated, ...
    'device', used, 'fallback', fallback, 'timing', timing);
end

% ------------------------------------------------------------------------
% MASS v1: hai hàm dưới đây chép nguyên văn từ src/STAMP/Time_series_Self_Join_Fast.m
% (Chin-Chia Michael Yeh, 2016), vốn "modified from the code provided in
% http://www.cs.unm.edu/~mueen/FastestSimilaritySearch.html" (Abdullah Mueen).
% ------------------------------------------------------------------------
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
end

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
end

function [best,pair,detail] = brute_force_ui(T,m,valid)
%BRUTE_FORCE_UI Brute Force theo định nghĩa: tìm cặp motif Top-1 bằng cách xét mọi cặp đoạn con.
%   Nhóm thực hiện. Mỗi đoạn con độ dài m được chuẩn hóa Z trực tiếp (trừ trung bình, chia độ
%   lệch chuẩn quần thể); khoảng cách Euclid chuẩn hóa của mọi cặp (i, j) với |i - j| > floor(m/2)
%   được tính, không dùng FFT, công thức truy hồi hay cắt tỉa.
%
%   Cách tính: với z_i đã chuẩn hóa thì ||z_i||^2 = m, nên ||z_i - z_j||^2 = 2m - 2<z_i, z_j>.
%   Mọi tích vô hướng <z_i, z_j> được tính theo khối hàng bằng phép nhân ma trận Z(:,hàng)' * Z
%   (chi phí O(L^2 m), L = n - m + 1; bộ nhớ: ma trận Z có m x L số thực, khối G khoảng 256 MiB).
%
%   Kiểm chứng (để đáp án đúng theo định nghĩa, không phụ thuộc làm tròn của phép nhân ma trận):
%   mọi cặp có bình phương khoảng cách không vượt best^2*(1 + 1e-6) + 2m*1e-7 được tính lại trực
%   tiếp ||z_a - z_b|| bằng motifdemo.normalize trên hai đoạn gốc. Cặp có khoảng cách trực tiếp nhỏ
%   nhất là đáp án; các cặp chênh không quá 1e-9*max(1, best) là đồng hạng, chọn cặp (i, j) nhỏ nhất
%   theo thứ tự từ điển và ghi lại danh sách (tối đa 10.000 cặp).
%
%   detail: tieCount, tiePairs, tieTol, candidates, secondDist (khoảng cách nhỏ nhất của mọi cặp
%           khác cặp đáp án), memoryGB (bộ nhớ ước tính), blockRows.
arguments
    T (:,1) double
    m (1,1) double
    valid (:,1) logical = true(numel(T)-m+1, 1)
end
n = numel(T); L = n - m + 1; ex = floor(m/2);
blockRows = max(1, floor(2^25 / L));
needGB = (8*m*L + 2*8*blockRows*L) / 2^30;
checkMemory(needGB);
motifdemo.checkpoint(0, L, "Brute Force · chuẩn hóa Z mọi đoạn", [], []);

% ---- chuẩn hóa Z trực tiếp từng đoạn (theo khối cột để không lặp từng phần tử) ----
Z = zeros(m, L); s = zeros(1, L); off = (0:m-1)';
for b0 = 1:4096:L
    b1 = min(L, b0+4095);
    W = T(off + (b0:b1));
    W = W - mean(W, 1);
    sb = sqrt(sum(W.^2, 1) / m);
    s(b0:b1) = sb;
    sb(sb == 0) = 1;
    Z(:, b0:b1) = W ./ sb;
end
valid = valid(:) & (s(:) > 0);

% ---- mọi cặp: nhân ma trận theo khối hàng ----
MP = inf(L, 1); MPI = zeros(L, 1);
for b0 = 1:blockRows:L
    motifdemo.checkpoint(b0-1, L, "Brute Force · mọi cặp (nhân ma trận theo khối)", MP, MPI);
    b1 = min(L, b0+blockRows-1); rows = b0:b1;
    D2 = max(0, 2*m - 2*(Z(:, rows)' * Z));
    for r = 1:numel(rows)
        i = rows(r);
        D2(r, max(1, i-ex):min(L, i+ex)) = inf;          % vùng loại trừ |i - j| <= floor(m/2)
    end
    D2(:, ~valid) = inf; D2(~valid(rows), :) = inf;      % đoạn hằng
    [v, j] = min(D2, [], 2);
    MP(rows) = sqrt(v); MPI(rows) = j;
end
motifdemo.checkpoint(L, L, "Brute Force · kiểm chứng cặp tốt nhất", MP, MPI);
best0 = min(MP);
if ~isfinite(best0)
    error('motifdemo:NoPair', 'Brute Force: không có cặp đoạn hợp lệ ngoài vùng loại trừ.');
end

% ---- kiểm chứng trực tiếp các cặp sát giá trị nhỏ nhất ----
band2 = best0^2 * (1 + 1e-6) + 2*m*1e-7;
MAXPAIRS = 10000; truncated = false;
cand = zeros(0, 2);
for q = reshape(find(MP.^2 <= band2), 1, [])
    d2 = max(0, 2*m - 2*(Z(:, q)' * Z));
    d2(max(1, q-ex):min(L, q+ex)) = inf; d2(~valid) = inf;
    js = find(d2 <= band2);
    cand = [cand; sort([repmat(q, numel(js), 1), js(:)], 2)]; %#ok<AGROW>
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
tol = 1e-9 * max(1, best);
ties = sortrows(cand(direct <= best + tol, :));
if size(ties, 1) > MAXPAIRS, ties = ties(1:MAXPAIRS, :); truncated = true; end
pair = ties(1, :);

others = true(L, 1); others(pair) = false;
second = min(MP(others));
detail = struct('tieCount', size(ties, 1), 'tiePairs', ties, 'tieTol', tol, 'tieTruncated', truncated, ...
    'candidates', size(cand, 1), 'secondDist', second, 'memoryGB', needGB, 'blockRows', blockRows);
end

function checkMemory(needGB)
% Chặn trước khi cấp phát ma trận Z khi RAM còn trống không đủ (Windows: hàm memory).
availGB = NaN;
try
    [~, sys] = memory;
    availGB = sys.PhysicalMemory.Available / 2^30;
catch
end
if isfinite(availGB) && needGB > 0.8*availGB
    error('motifdemo:Memory', ['Brute Force cần khoảng %.1f GB RAM (ma trận các đoạn đã chuẩn hóa) ', ...
        'nhưng máy chỉ còn %.1f GB trống. Hãy giảm n hoặc m.'], needGB, availGB);
end
end

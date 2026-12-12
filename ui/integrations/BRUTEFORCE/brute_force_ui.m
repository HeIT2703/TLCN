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
%   tiếp ||z_a - z_b|| bằng motifdemo.normalize trên hai đoạn gốc (xét hết mọi cặp trong dải, không
%   dừng sớm). Cặp có khoảng cách trực tiếp nhỏ nhất là đáp án; các cặp chênh không quá
%   1e-9*max(1, best) là đồng hạng, chọn cặp (i, j) nhỏ nhất theo thứ tự từ điển; best là khoảng
%   cách trực tiếp của chính cặp đó. Danh sách đồng hạng lưu tối đa 10.000 cặp (tieTruncated).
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

% ---- kiểm chứng trực tiếp MỌI cặp sát giá trị nhỏ nhất ----
% Sửa 12/2026: bản trước dừng thu thập ứng viên (break) khi vượt 10.000 cặp, TRƯỚC bước tính
% trực tiếp, nên khi có rất nhiều cặp gần nhau có thể bỏ sót cặp tối ưu. Nay mọi hàng q trong dải
% đều được xét và khoảng cách trực tiếp được tính ngay; giới hạn 10.000 chỉ áp cho DANH SÁCH đồng
% hạng lưu lại (giữ các cặp nhỏ nhất theo thứ tự từ điển), không ảnh hưởng tới best và pair.
% Dải sàng band2 rộng hơn sai số làm tròn của tích vô hướng (cỡ m*eps) nhiều bậc.
band2 = best0^2 * (1 + 1e-6) + 2*m*1e-7;
MAXPAIRS = 10000; droppedMin = inf;
best = inf; nCand = 0;
% keepPairs/keepDist: các cặp có thể là đồng hạng của best
keepPairs = zeros(0, 2); keepDist = zeros(0, 1);
for q = reshape(find(MP.^2 <= band2), 1, [])
    d2 = max(0, 2*m - 2*(Z(:, q)' * Z));
    d2(max(1, q-ex):min(L, q+ex)) = inf; d2(~valid) = inf;
    js = find(d2 <= band2);
    js = js(js > q);              % mỗi cặp xét đúng một lần
    if isempty(js), continue; end
    nCand = nCand + numel(js);
    za = motifdemo.normalize(T(q:q+m-1));
    dq = zeros(numel(js), 1);
    for k = 1:numel(js)
        zb = motifdemo.normalize(T(js(k):js(k)+m-1));
        dq(k) = norm(za - zb);
    end
    best = min(best, min(dq));
    tolNow = 1e-9 * max(1, best);
    keepPairs = [keepPairs; repmat(q, numel(js), 1), js(:)]; %#ok<AGROW>
    keepDist = [keepDist; dq]; %#ok<AGROW>
    sel = keepDist <= best + tolNow;
    keepPairs = keepPairs(sel, :); keepDist = keepDist(sel);
    if size(keepPairs, 1) > MAXPAIRS
        [keepPairs, o] = sortrows(keepPairs); keepDist = keepDist(o);
        droppedMin = min(droppedMin, min(keepDist(MAXPAIRS+1:end)));
        keepPairs = keepPairs(1:MAXPAIRS, :);
        keepDist = keepDist(1:MAXPAIRS);
    end
end
tol = 1e-9 * max(1, best);
truncated = droppedMin <= best + tol;   % có đồng hạng bị bỏ
sel = keepDist <= best + tol;
[ties, o] = sortrows(keepPairs(sel, :));
tieDist = keepDist(sel); tieDist = tieDist(o);
pair = ties(1, :);
best = tieDist(1);                % khoảng cách trực tiếp của cặp được báo
cand = zeros(nCand, 0);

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

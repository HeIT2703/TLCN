function [best, pair, MP, MPI] = brute_force_motif(T, m)
%BRUTE_FORCE_MOTIF Đáp án đối chiếu theo đúng định nghĩa (vét cạn mọi cặp đoạn con).
%   Chi phí O(L^2 m) phép nhân-cộng (L = n-m+1), thực hiện bằng phép nhân ma
%   trận (BLAS) theo khối nên chạy được tới n = 2^17 trên máy của nhóm.
%   Mỗi đoạn con được chuẩn hóa Z trực tiếp (độ lệch chuẩn quần thể, chia m),
%   khoảng cách Euclid tính từ ma trận Gram theo từng khối, cặp hợp lệ khi
%   |i-j| > floor(m/2), đoạn hằng bị loại. Không dùng FFT, tổng tích lũy
%   hay công thức cập nhật nào của STAMP/STOMP/MPX, nên độc lập với chúng.
T = double(T(:)); n = numel(T); L = n - m + 1; ex = floor(m/2);
Z = zeros(m, L); valid = true(1, L);
for i = 1:L
    x = T(i:i+m-1); x = x - mean(x); s = norm(x)/sqrt(m);
    if s == 0, valid(i) = false; else, Z(:,i) = x/s; end
end
MP = inf(L,1); MPI = zeros(L,1);
block = max(1, floor(2^25 / L));          % mỗi ma trận khối G, D2 khoảng 256 MiB (đỉnh bộ nhớ >= 512 MiB cộng Z)
for b0 = 1:block:L
    b1 = min(L, b0+block-1); rows = b0:b1;
    G = Z(:,rows)' * Z;                    % tích vô hướng giữa các đoạn đã chuẩn hóa
    D2 = max(0, 2*m - 2*G);                % ||za-zb||^2 = 2m - 2<za,zb>
    for r = 1:numel(rows)
        i = rows(r);
        D2(r, max(1,i-ex):min(L,i+ex)) = inf;   % vùng loại trừ
    end
    D2(:, ~valid) = inf; D2(~valid(rows), :) = inf;
    [v, j] = min(D2, [], 2);
    MP(rows) = sqrt(v); MPI(rows) = j;
end
[best, i] = min(MP); pair = sort([i, MPI(i)]);
end

function exp0_mass_versions(resDir, grid)
%EXP0_MASS_VERSIONS Đối chiếu bốn bản MASS với vét cạn trên distance profile (mục 4.3.1).
%   Bốn bản: fastfindNN (MASS dạng đệm 2n nhúng trong STAMP), MASS_V2, MASS_V3,
%   MASS_V4 (các bản trong ui/integrations/MASS mà MOMP Lab chạy).
%   Chuẩn đối chiếu (vét cạn, bf_profile): chuẩn hóa Z từng cửa sổ theo định
%   nghĩa (trừ trung bình, chia độ lệch chuẩn quần thể) rồi lấy chuẩn Euclid
%   của hiệu với truy vấn đã chuẩn hóa; không dùng FFT hay tổng tích lũy.
%   Lưới cấu hình: dữ liệu RW (seed 1), EOG50, MITDB100; n = 2^14, 2^16, 2^17;
%   m = 128, 512, 1024; hai cách chuẩn bị dữ liệu:
%     affine : trừ T(1), chia biên độ lớn nhất (đúng như motifdemo.runAlgorithm);
%     raw    : dữ liệu gốc (để thấy ảnh hưởng của mức nền và biên độ).
%   Mỗi cấu hình: 20 truy vấn khác nhau (không lặp, chỉ cửa sổ không hằng), seed 5.
%   Quy trình đo: khởi động mọi bản trước khi đo; với mỗi truy vấn, bốn bản
%   chạy theo thứ tự xáo ngẫu nhiên; bấm giờ đúng lời gọi hàm. fastfindNN dùng
%   phần tiền xử lý fastfindNNPre tính một lần cho cả chuỗi (đúng cách STAMP
%   dùng), nên ghi riêng t_pre_ms và t_total20_s = t_pre + tổng 20 lời gọi.
%   Hậu xử lý chung: d = sqrt(max(0, real(D.^2))) như mã tích hợp.
%   Sai số tính trên tập J = các đích hợp lệ ngoài vùng loại trừ của truy vấn
%   (|j - q| > floor(m/2)), tức đúng các khoảng cách được dùng để tìm motif:
%     e_max = max|d - d_bf|, MAE = trung bình|d - d_bf|, RMSE = căn trung bình bình
%     phương, e_rel = max(|d - d_bf| / d_bf), nn_match = số truy vấn có láng giềng
%     gần nhất trùng vét cạn.
%   Đầu ra: results/exp0_mass_versions.csv (một dòng cho mỗi cấu hình x bản).
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
%   grid (tùy chọn): struct với datasets, nList, mList, outName - dùng cho lưới chung của
%   Chương 4 và Chương 5 (exp0_mass_grid: RW, EOG50; n = 2^15, 2^16; m = 128, 512, 1024).
if nargin < 2, grid = struct; end
root = momp_paths();
maxNumCompThreads(4);
tmp = fullfile(tempdir, 'momp_mass_extract');
extract_local_functions(fullfile(root,'ui','integrations','STAMP','Time_series_Self_Join_Fast.m'), ...
    ["fastfindNNPre","fastfindNN"], tmp);
addpath(tmp); addpath(fullfile(root,'ui','integrations','MASS'));
outName = 'exp0_mass_versions.csv'; if isfield(grid,'outName'), outName = grid.outName; end
out = fullfile(resDir, outName);
names = ["fastfindNN","MASS_V2","MASS_V3","MASS_V4"];
datasets = ["RW","EOG50","MITDB100"]; nList = 2.^[14 16 17]; mList = [128 512 1024];
if isfield(grid,'datasets'), datasets = grid.datasets; end
if isfield(grid,'nList'), nList = grid.nList; end
if isfield(grid,'mList'), mList = grid.mList; end
preps = ["affine","raw"]; nq = 20;
% ---- khởi động: một lần cho mỗi bản và cho vét cạn ----
Tw = make_dataset("RW", 2^12, 99); Qw = Tw(101:228);
[X,nn,s2,s1,mx,sx2,sx] = fastfindNNPre(Tw, 128);
fastfindNN(X,Qw,nn,128,s2,s1,mx,sx2,sx); MASS_V2(Tw,Qw); MASS_V3(Tw,Qw,1024); MASS_V4(Tw,Qw,1024); bf_profile(Tw,Qw,128);
rows = {};
for ds = datasets
    for n = nList
        if ds == "RW", T0 = make_dataset("RW", n, 1); else, T0 = load_star_dataset(ds, n, 1); end
        for prep = preps
            T = T0(:);
            if prep == "affine", T = T - T(1); a = max(abs(T)); if a > 0, T = T/a; end, end
            for m = mList
                [~, valid] = motifdemo.validateInput(T, m);
                L = n - m + 1; ex = floor(m/2);
                rng(5,'twister'); cand = find(valid); queries = cand(randperm(numel(cand), nq));
                k = min(n, 2^nextpow2(max(4*m,256))); k4 = max(k, ceil((3*m+1)/2));
                t0 = tic; [X,nn,s2,s1,mx,sx2,sx] = fastfindNNPre(T, m); tPre = toc(t0);
                tCall = zeros(nq,4); tBf = zeros(nq,1);
                eMax = zeros(nq,4); sAbs = zeros(1,4); sSq = zeros(1,4); cnt = 0; eRel = zeros(nq,4); nnOk = zeros(nq,4);
                for q = 1:nq
                    i0 = queries(q); Q = T(i0:i0+m-1);
                    t0 = tic; ref = bf_profile(T, Q, m); tBf(q) = toc(t0);
                    J = valid(:) & abs((1:L)' - i0) > ex;
                    D = cell(1,4);
                    for v = randperm(4)
                        switch v
                            case 1, t0 = tic; d = fastfindNN(X,Q,nn,m,s2,s1,mx,sx2,sx); tCall(q,v) = toc(t0);
                            case 2, t0 = tic; d = MASS_V2(T,Q); tCall(q,v) = toc(t0);
                            case 3, t0 = tic; d = MASS_V3(T,Q,k); tCall(q,v) = toc(t0);
                            case 4, t0 = tic; d = MASS_V4(T,Q,k4); tCall(q,v) = toc(t0);
                        end
                        D{v} = sqrt(max(0, real(d(:).^2)));
                    end
                    [~, jb] = min(ref(J));
                    for v = 1:4
                        e = D{v}(J) - ref(J);
                        eMax(q,v) = max(abs(e)); sAbs(v) = sAbs(v) + sum(abs(e)); sSq(v) = sSq(v) + sum(e.^2);
                        eRel(q,v) = max(abs(e) ./ max(ref(J), eps));
                        [~, jv] = min(D{v}(J)); nnOk(q,v) = (jv == jb);
                    end
                    cnt = cnt + nnz(J);
                end
                for v = 1:4
                    pre = 0; if v == 1, pre = tPre; end
                    rows(end+1,:) = {ds, prep, n, m, names(v), max(eMax(:,v)), sAbs(v)/cnt, sqrt(sSq(v)/cnt), ...
                        max(eRel(:,v)), sum(nnOk(:,v)), nq, 1000*median(tCall(:,v)), 1000*min(tCall(:,v)), ...
                        1000*max(tCall(:,v)), 1000*pre, pre + sum(tCall(:,v)), 1000*median(tBf), sum(tBf), k, k4}; %#ok<AGROW>
                end
                fprintf('[exp0] %-8s %-6s n=2^%d m=%4d | e_max %.2e %.2e %.2e %.2e | ms %.2f %.2f %.2f %.2f | bf %.1f ms\n', ...
                    ds, prep, log2(n), m, max(eMax), 1000*median(tCall), 1000*median(tBf));
            end
        end
    end
end
tbl = cell2table(rows, 'VariableNames', {'dataset','prep','n','m','version','e_max','mae','rmse','e_rel_max', ...
    'nn_match','queries','t_call_median_ms','t_call_min_ms','t_call_max_ms','t_pre_ms','t_total20_s', ...
    'bf_median_ms','bf_total20_s','batch_k','batch_k4'});
writetable(tbl, out);
rmpath(tmp);
end

function d = bf_profile(T, Q, m)
% Vét cạn theo định nghĩa: chuẩn hóa Z từng cửa sổ (hai lượt: trừ trung bình rồi
% chia độ lệch chuẩn quần thể), khoảng cách Euclid tới truy vấn đã chuẩn hóa.
T = T(:); n = numel(T); L = n - m + 1;
q = Q(:) - mean(Q); q = q / (norm(q)/sqrt(m));
d = nan(L,1); B = 4096; off = (0:m-1)';
for b0 = 1:B:L
    b1 = min(L, b0+B-1);
    W = T(off + (b0:b1));
    W = W - mean(W,1);
    s = sqrt(sum(W.^2,1)/m);
    Z = W ./ s;
    dd = sqrt(sum((Z - q).^2,1));
    dd(s == 0) = NaN;
    d(b0:b1) = dd(:);
end
end

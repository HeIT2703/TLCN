%TEST_CORRECTNESS Kiểm chứng tính chính xác của kết quả motif (mục 4.5.3).
%   Dữ liệu: random walk nhiều seed, chuỗi cấy sẵn motif (PLANT) và sóng sin
%   (nhiều cặp gần bằng nhau). Với mỗi chuỗi, nhóm chạy brute force (đáp án),
%   STAMP, STOMP, MOMP và MPX (bước cuối của MOMP chạy trên toàn chuỗi).
%   Tiêu chí đạt: |d_thuật toán - d_brute force| < 1e-6. Nếu cặp (i,j) khác
%   đáp án nhưng khoảng cách bằng nhau trong ngưỡng thì ghi nhận là "đồng hạng".
momp_paths();
outRes = getenv('MOMP_RESDIR');   % lần chạy results_v3 đặt biến này; mặc định results/
if isempty(outRes), outRes = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
tolD = 1e-6;
cfg = {};
for seed = 1:10
    for n = [4096 8192]
        for m = [128 256]
            cfg(end+1,:) = {"RW", n, seed, m, NaN}; %#ok<SAGROW>
        end
    end
end
for seed = 1:5
    cfg(end+1,:) = {"PLANT", 8192, seed, 256, 256}; %#ok<SAGROW>
end
cfg(end+1,:) = {"SINE", 8192, 1, 256, 300};
cfg(end+1,:) = {"NOISE", 8192, 1, 256, NaN};
rows = {};
for c = 1:size(cfg,1)
    [name, n, seed, m, param] = cfg{c,:};
    if isnan(param), [T, info] = make_dataset(name, n, seed); else, [T, info] = make_dataset(name, n, seed, param); end
    [dbInternal, pb] = brute_force_motif(T, m);
    % Khoảng cách đáp án tính lại bằng motifdemo.normalize như mọi thuật toán
    db = norm(motifdemo.normalize(T(pb(1):pb(1)+m-1)) - motifdemo.normalize(T(pb(2):pb(2)+m-1)));
    rows(end+1,:) = {name, seed, n, m, "brute_force", pb(1), pb(2), db, 0, true, true, info.plant(1), info.plant(2), NaN, dbInternal, abs(dbInternal-db)}; %#ok<SAGROW>
    for id = ["stamp","stomp","momp_v9","mpx_full"]
        if id == "mpx_full", r = run_mpx_full(T, m); else, r = motifdemo.runAlgorithm(T, m, id); end
        err = abs(r.distance - db);
        samePair = isequal(r.pair, pb);
        rows(end+1,:) = {name, seed, n, m, id, r.pair(1), r.pair(2), r.distance, err, err < tolD, samePair, ...
            info.plant(1), info.plant(2), r.runtime, r.algorithmDistance, abs(r.algorithmDistance - r.distance)}; %#ok<SAGROW>
    end
    fprintf('%-5s s=%2d n=%5d m=%3d đáp án (%d,%d) d=%.8f\n', name, seed, n, m, pb, db);
end
tbl = cell2table(rows,'VariableNames',{'dataset','seed','n','m','algorithm','motif_i','motif_j', ...
    'motif_dist','abs_err_vs_brute','pass','same_pair','plant_i','plant_j','time_s', ...
    'internal_dist','internal_vs_recomputed'});
writetable(tbl, fullfile(outRes,'test_correctness.csv'));
alg = tbl(tbl.algorithm ~= "brute_force",:);
fprintf('\nĐạt khoảng cách: %d/%d; trùng cặp: %d/%d; sai số lớn nhất %.3g\n', ...
    sum(alg.pass), height(alg), sum(alg.same_pair), height(alg), max(alg.abs_err_vs_brute));
pl = tbl(tbl.dataset=="PLANT" & tbl.algorithm=="brute_force",:);
fprintf('Sai lệch giữa khoảng cách nội bộ và khoảng cách tính lại: lớn nhất %.3g\n', max(tbl.internal_vs_recomputed));
fprintf('PLANT: đáp án trùng vị trí cấy: %d/%d\n', sum(pl.motif_i==pl.plant_i & pl.motif_j==pl.plant_j), height(pl));

function bf_ref_v4(resDir)
%BF_REF_V4 Đáp án Brute Force cho mọi cấu hình của Chương 5, chuẩn đối chiếu độ chính xác duy nhất.
%   Gọi motifdemo.runAlgorithm(T, m, "brute_force") - cùng đường chạy với mọi thuật toán khác
%   (ui/integrations/BRUTEFORCE/brute_force_ui.m: chuẩn hóa Z trực tiếp, mọi cặp bằng nhân ma trận
%   theo khối, kiểm chứng trực tiếp các cặp sát giá trị nhỏ nhất, liệt kê cặp đồng hạng).
%   Cấu hình: mọi cấu hình đã có trong bf_reference.csv (TN2 tới 2^17, TN3, TN4, TN7, EOG50), lưới
%   chung exp14 (RW, EOG50; n = 2^15, 2^16; m = 128, 512, 1024) và RW m = 1024 ở n = 2^18, 2^19
%   (TN2; Z khoảng 4,3 GB ở 2^19). Mỗi cấu hình một lần chạy; thời gian ghi để tham khảo.
%   Đầu ra: bf_ref_v4.csv (một dòng mỗi cấu hình, nối dần, chạy lại bỏ qua dòng đã có) và
%   bf_ref_v4_ties.csv (danh sách cặp đồng hạng khi có nhiều hơn một cặp tối ưu).
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results_v3'); end
momp_paths(); maxNumCompThreads(4);
out = fullfile(resDir, 'bf_ref_v4.csv'); outTies = fullfile(resDir, 'bf_ref_v4_ties.csv');
C = configs(resDir);
done = strings(0);
if isfile(out)
    t = readtable(out, 'TextType','string', 'Delimiter', ',');
    done = keyOf(t.dataset, t.seed, t.param, t.n, t.m);
end
for k = 1:size(C,1)
    [ds, seed, param, n, m] = C{k,:};
    key = keyOf(ds, seed, param, n, m);
    if any(done == key), continue; end
    T = loadSeries(ds, seed, param, n);
    r = motifdemo.runAlgorithm(T, m, "brute_force");
    d = r.detail;
    newFile = ~isfile(out);
    fid = fopen(out, 'a', 'n', 'UTF-8');
    if newFile
        fprintf(fid, 'dataset,seed,param,n,m,bf_i,bf_j,bf_dist,tie_count,second_dist,gap,candidates,memory_gb,time_s,threads\n');
    end
    fprintf(fid, '%s,%g,%.10g,%d,%d,%d,%d,%.12f,%d,%.12f,%.6e,%d,%.3f,%.4f,%d\n', ds, seed, param, n, m, ...
        r.pair(1), r.pair(2), r.distance, d.tieCount, d.secondDist, d.secondDist - r.distance, d.candidates, ...
        d.memoryGB, r.runtime, maxNumCompThreads);
    fclose(fid);
    if d.tieCount > 1
        newFile = ~isfile(outTies);
        fid = fopen(outTies, 'a', 'n', 'UTF-8');
        if newFile, fprintf(fid, 'dataset,seed,param,n,m,i,j\n'); end
        for q = 1:size(d.tiePairs, 1)
            fprintf(fid, '%s,%g,%.10g,%d,%d,%d,%d\n', ds, seed, param, n, m, d.tiePairs(q,1), d.tiePairs(q,2));
        end
        fclose(fid);
    end
    done(end+1) = key; %#ok<AGROW>
    fprintf('[bf4] %-9s seed=%g param=%g n=2^%d m=%4d: (%d,%d) d=%.8f ties=%d gap=%.3g  %.1f s\n', ds, seed, param, ...
        log2(n), m, r.pair, r.distance, d.tieCount, d.secondDist - r.distance, r.runtime);
end
end

function C = configs(resDir)
C = {};
for e = 15:16                                                                   % lưới chung exp14
    for m = [128 512 1024]
        C(end+1,:) = {"RW", 1, NaN, 2^e, m}; C(end+1,:) = {"EOG50", NaN, NaN, 2^e, m}; %#ok<AGROW>
    end
end
old = readtable(fullfile(resDir, 'bf_reference.csv'), 'TextType','string', 'Delimiter', ',');
for k = 1:height(old)                                                           % cấu hình cũ (n <= 2^17)
    C(end+1,:) = {old.dataset(k), old.seed(k), old.param(k), old.n(k), old.m(k)}; %#ok<AGROW>
end
for e = 18:19, C(end+1,:) = {"RW", 1, NaN, 2^e, 1024}; end                     % TN2, n lớn (chạy sau cùng)
keys = string(cellfun(@(a,b,c,d,e) char(keyOf(a,b,c,d,e)), C(:,1), C(:,2), C(:,3), C(:,4), C(:,5), ...
    'UniformOutput', false));
[~, keep] = unique(keys, 'stable'); C = C(keep,:);
end

function T = loadSeries(ds, seed, param, n)
switch ds
    case "RW", T = make_dataset("RW", n, seed);
    case "RWN", T = make_dataset("RWN", n, seed, param);
    case "NOISE", T = make_dataset("NOISE", n, seed);
    case "SINE", T = make_dataset("SINE", n, seed, param);
    otherwise, T = load_star_dataset(ds, n, 1);
end
end

function k = keyOf(ds, seed, param, n, m)
k = string(ds) + "|" + compose('%g', seed) + "|" + compose('%g', param) + "|" + compose('%d', n) + "|" + compose('%d', m);
end

function bf_reference(resDir)
%BF_REFERENCE Đáp án vét cạn (brute_force_motif) cho mọi cấu hình n <= 2^17 của Chương 5.
%   Đây là chuẩn đối chiếu của Thực nghiệm 1 (mục 5.2): mỗi cấu hình được tính
%   một lần, ghi vào results/bf_reference.csv; chạy lại sẽ bỏ qua dòng đã có.
%   Vét cạn chạy trên dữ liệu gốc (khoảng cách chuẩn hóa Z không đổi qua phép
%   affine mà các thuật toán dùng), khoảng cách được tính lại bằng
%   motifdemo.normalize trên hai đoạn của cặp tìm được.
if nargin < 1, resDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
momp_paths(); maxNumCompThreads(4);
out = fullfile(resDir, 'bf_reference.csv');
C = configs();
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
    t0 = tic; [best, pair] = brute_force_motif(T, m); el = toc(t0);
    za = motifdemo.normalize(T(pair(1):pair(1)+m-1)); zb = motifdemo.normalize(T(pair(2):pair(2)+m-1));
    newFile = ~isfile(out);
    fid = fopen(out, 'a', 'n', 'UTF-8');
    if newFile, fprintf(fid, 'dataset,seed,param,n,m,bf_i,bf_j,bf_dist,bf_internal,time_s,threads\n'); end
    fprintf(fid, '%s,%g,%.10g,%d,%d,%d,%d,%.12f,%.12f,%.4f,%d\n', ds, seed, param, n, m, pair(1), pair(2), ...
        norm(za-zb), best, el, maxNumCompThreads);
    fclose(fid);
    done(end+1) = key; %#ok<AGROW>
    fprintf('[bf] %-9s seed=%g param=%g n=2^%d m=%4d: (%d,%d) d=%.8f  %.1f s\n', ds, seed, param, log2(n), m, pair, norm(za-zb), el);
end
end

function C = configs()
C = {};
for e = 14:17, C(end+1,:) = {"RW", 1, NaN, 2^e, 1024}; end                     % TN2 (theo n)
for m = 2.^(7:11), C(end+1,:) = {"RW", 1, NaN, 2^16, m}; end                   % TN3 (theo m)
for s = [0 0.1 0.25 0.5 1 2], C(end+1,:) = {"RWN", 1, s, 2^16, 1024}; end      % TN4 (nhiễu)
C(end+1,:) = {"NOISE", 1, NaN, 2^16, 1024}; C(end+1,:) = {"SINE", 1, 300, 2^16, 1024};
[~, L] = load_star_dataset("list");
for k = 1:numel(L), C(end+1,:) = {L(k).key, NaN, NaN, 2^16, 512}; end         % TN7 (★)
for e = 14:17, C(end+1,:) = {"EOG50", NaN, NaN, 2^e, 512}; end                 % EOG50 theo n
for m = 2.^(7:11), C(end+1,:) = {"EOG50", NaN, NaN, 2^16, m}; end              % EOG50 theo m
% bỏ cấu hình trùng (ví dụ EOG50, 2^16, 512 xuất hiện ở cả TN7 và EOG50 theo n)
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

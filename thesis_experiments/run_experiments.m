function run_experiments(which)
%RUN_EXPERIMENTS Thực nghiệm cho Chương 4-5 tiểu luận MOMP.
% Mỗi thí nghiệm lưu riêng vào results/E*.mat; chạy lại sẽ bỏ qua thí nghiệm
% đã có kết quả. Gọi run_experiments(["E1","E3"]) để chạy một phần.
%   E1  So sánh 6 thuật toán trên 10 bộ dữ liệu (n = 32768)
%   E2  Thời gian chạy theo độ dài chuỗi n (random walk, CinC)
%   E3  Ảnh hưởng của độ dài motif m (CinC, n = 65536)
%   E4  Ảnh hưởng của nhiễu (CinC, n = 65536, m = 1024)
%   E5  Hai trường hợp xấu: nhiễu trắng và sóng sin có nhiễu
%   E6  Đường hội tụ best-so-far theo thời gian (tính anytime)
if nargin < 1, which = ["E1","E2","E3","E4","E5","E6"]; end
here = fileparts(mfilename('fullpath'));
addpath(here); addpath('D:/Learning/KLCN/Code/ui');
out = fullfile(here,'results'); if ~isfolder(out), mkdir(out); end
fprintf('MATLAB %s | threads=%d | %s\n', version, maxNumCompThreads, char(datetime));
for e = string(which)
    file = fullfile(out, e + ".mat");
    if isfile(file), fprintf('== %s đã có, bỏ qua\n', e); continue; end
    fprintf('\n===== %s bắt đầu %s =====\n', e, char(datetime));
    t0 = tic;
    R = feval("exp_" + e);   %#ok<NASGU>
    save(file,'R');
    fprintf('===== %s xong sau %.1f s =====\n', e, toc(t0));
end
end

% ---------------------------------------------------------------------
function R = exp_E1()
algs = ["momp_v9","mpx","stomp","scrimpp","stamp","mass_v2"];
cases = {"randomwalk",1,1024; "ECG",1,256; "EOG50",1,1024; "Penguin",1,256; ...
         "Insect",1,512; "Wind",1,512; "CinC",1,1024; "Stator",1,512; ...
         "Resp",1,1024; "Water",1,1024};
n = 32768; R = [];
% Lần chạy đầu bị dừng do lỗi số học của MASS trên Stator; các kết quả đã đo
% được lấy lại từ log (khoảng cách tính lại chính xác từ cặp i, j). MOMP chạy lại
% để có lịch sử từng vòng.
here = fileparts(mfilename('fullpath'));
logged = jsondecode(fileread(fullfile(here,'results','E1_from_log.json')));
for k = 1:size(cases,1)
    T = load_series(cases{k,1}, cases{k,2}, n);
    for a = algs
        hit = logged(strcmp({logged.dataset},cases{k,1}) & strcmp({logged.id},a));
        if a ~= "momp_v9" && ~isempty(hit)
            r = from_log(T, hit);
        else
            r = run(T, cases{k,3}, a);
        end
        r.dataset = string(cases{k,1});
        R = add(R, r, "E1");
    end
end
end

function r = from_log(T, h)
za = motifdemo.normalize(T(h.i:h.i+h.m-1)); zb = motifdemo.normalize(T(h.j:h.j+h.m-1));
r = struct('id',string(h.id),'n',h.n,'m',h.m,'runtime',h.runtime,'i',h.i,'j',h.j, ...
    'distance',norm(za-zb),'pruneRate',NaN,'initialDsr',NaN,'history',[],'trace',zeros(0,2), ...
    'status',"ok (log lần 1)",'dataset',"",'noise',NaN);
fprintf('%-8s n=%7d m=%5d  t=%9.3fs  pair=(%d,%d)  d=%.6f  [từ log]\n', r.id, r.n, r.m, r.runtime, r.i, r.j, r.distance);
end

function R = add(R, r, name)
R = [R, r];
here = fileparts(mfilename('fullpath'));
save(fullfile(here,'results', name + "_partial.mat"), 'R');
end

function R = exp_E2()
NAME = "E2";
R = [];
plan = {"randomwalk", 1024, [8192 16384 32768 65536 131072 262144]; ...
        "CinC",       1024, [8192 16384 32768 65536 131072 262144]};
limit = struct('momp_v9',inf,'mpx',inf,'stomp',131072,'scrimpp',65536, ...
               'stamp',32768,'mass_v2',32768);
for k = 1:size(plan,1)
    for n = plan{k,3}
        T = load_series(plan{k,1}, 1, n);
        for a = ["momp_v9","mpx","stomp","scrimpp","stamp","mass_v2"]
            if n > limit.(a), continue; end
            r = run(T, plan{k,2}, a); r.dataset = string(plan{k,1});
            R = add(R, r, NAME);
        end
    end
end
end

function R = exp_E3()
NAME = "E3";
R = []; T = load_series("CinC", 1, 65536);
for m = [128 256 512 1024 2048 4096]
    for a = ["momp_v9","mpx","stomp"]
        r = run(T, m, a); r.dataset = "CinC"; R = add(R, r, NAME);
    end
end
end

function R = exp_E4()
NAME = "E4";
R = []; T0 = load_series("CinC", 1, 65536); s = std(T0);
for level = [0 0.01 0.02 0.05 0.1 0.2 0.5 1]
    rng(7); T = T0 + level*s*randn(size(T0));
    for a = ["momp_v9","mpx"]
        r = run(T, 1024, a); r.dataset = "CinC"; r.noise = level;
        R = add(R, r, NAME);
    end
end
end

function R = exp_E5()
NAME = "E5";
R = []; n = 65536; t = (1:n)';
rng(3); W = randn(n,1);                              % "không gì là motif"
rng(4); S = sin(2*pi*t/500) + 0.05*randn(n,1);       % "mọi thứ đều là motif"
data = {"WhiteNoise", W; "NoisySine", S};
for k = 1:2
    for a = ["momp_v9","mpx","stomp"]
        r = run(data{k,2}, 1024, a); r.dataset = data{k,1}; R = add(R, r, NAME);
    end
end
end

function R = exp_E6()
NAME = "E6";
R = []; T = load_series("CinC", 1, 65536);
for a = ["momp_v9","mpx","stomp","scrimpp","stamp"]
    r = run(T, 1024, a); r.dataset = "CinC"; R = add(R, r, NAME);
end
end

% ---------------------------------------------------------------------
function r = run(T, m, a)
try
    if any(a == ["mpx","scrimpp"]), r = bench_custom(T, m, a);
    else, r = bench_one(T, m, a); end
    r.status = "ok";
catch err
    fprintf('%-8s n=%7d m=%5d  LỖI: %s\n', a, numel(T), m, err.message);
    r = struct('id',string(a),'n',numel(T),'m',m,'runtime',NaN,'i',NaN,'j',NaN, ...
        'distance',NaN,'pruneRate',NaN,'initialDsr',NaN,'history',[],'trace',zeros(0,2));
    r.status = "error: " + string(err.message);
end
r.dataset = ""; r.noise = NaN;
r = orderfields(r, {'id','n','m','runtime','i','j','distance','pruneRate','initialDsr', ...
    'history','trace','status','dataset','noise'});
end

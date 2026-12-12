function r = run_original(T, m, id, options)
%RUN_ORIGINAL Thin adapter around the authors' MATLAB code for one fixed-m motif search.
%   r = run_original(T, m, id) with id one of
%     "bf"            Brute Force, two nested loops (bf_pure_2loop.m, project code)
%     "stamp"         STAMP, Time_series_Self_Join_Fast.m (MASS V1 = fastfindNN)
%     "stamp_mass_v2" STAMP loop with the authors' MASS_V2 (src/MASS)
%     "stamp_mass_v3" STAMP loop with the authors' MASS_V3, k = min(4096, n)
%     "stamp_mass_v4" STAMP loop with the authors' MASS_V4, k = 2^nextpow2(n)
%     "stomp"         STOMP-based mSTAMP, mstamp.m (one dimension)
%     "mpx"           MPX, mpx_v2.m with minlag = floor(m/2)+1
%     "momp"          MOMP v9, momp_v9.m
%   The adapter only (1) checks the input, (2) puts the original files first on the
%   path and blocks the authors' printing/plotting with no-op stubs, (3) times the
%   call to the original function and nothing else, (4) reads the result. It never
%   changes T. Minimal fixes to the authors' files are listed in README.md here.
%   Every algorithm uses the same exclusion zone: |i - j| > floor(m/2).
%
%   Options: Seed (rng seed, default 21); Hash (SHA-256 of the files run, default true);
%   Log (default false): MOMP only, run with verbose = 1 and return the authors' per-round
%   log in r.log (captured with evalc; use for the pruning rate, not for timing).
%
%   r.status is "ok" or "error" (message in r.message, r.runtime = time to failure).
%   r.distance is recomputed from T (z-normalised with the population std);
%   r.reportedDistance is the value the original code returned.
arguments
    T {mustBeNumeric}
    m (1,1) double
    id (1,1) string
    options.Seed (1,1) double = 21
    options.Hash (1,1) logical = true
    options.Log (1,1) logical = false
end
here = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(fileparts(here)));
T = double(T(:));
n = numel(T);
checkInput(T, m, n, id);
spec = algorithmSpec(id, here, root, m, n);

r = struct('id', id, 'name', spec.name, 'status', "ok", 'message', "", ...
    'n', n, 'm', m, 'seed', options.Seed, 'pair', [NaN NaN], 'separation', NaN, ...
    'distance', NaN, 'reportedDistance', NaN, 'runtime', NaN, ...
    'parameters', spec.parameters, 'files', {spec.files}, 'sha256', {strings(0, 1)}, 'log', "");
if options.Log && id ~= "momp"
    error('original:Log', 'Tùy chọn Log chỉ dùng cho MOMP.');
end

% Path: stubs first (plots always; printing unless Log), then the original folders in the
% listed order; restored on exit.
oldPath = path;
restorePath = onCleanup(@() path(oldPath));
oldWarning = warning('off', 'MATLAB:dispatcher:nameConflict');
restoreWarning = onCleanup(@() warning(oldWarning));
folders = [{fullfile(here, 'stubs')}, spec.folders];
if ~options.Log
    folders = [{fullfile(here, 'stubs_print')}, folders];
else
    spec.args{2} = 1; % verbose = 1: the authors' per-round log
end
for k = numel(folders):-1:1
    addpath(folders{k}, '-begin');
end
for k = 1:numel(spec.functions)
    resolved = string(which(spec.functions(k)));
    if ~strcmpi(normalizePath(resolved), normalizePath(spec.expected(k)))
        error('original:Path', 'Hàm %s đang trỏ tới %s thay vì %s.', ...
            spec.functions(k), resolved, spec.expected(k));
    end
end
if options.Hash
    r.sha256 = hashFiles(spec.files);
end
fn = str2func(spec.function);
args = [{T}, spec.args];
out = cell(1, spec.nout);

rng(options.Seed, 'twister');
started = tic;
try
    if options.Log
        r.log = string(evalc('[out{:}] = fn(args{:});'));
    else
        [out{:}] = fn(args{:});
    end
    r.runtime = toc(started);
catch exception
    r.runtime = toc(started);
    r.status = "error";
    r.message = string(exception.message);
    return;
end

[r.reportedDistance, pair] = spec.read(out);
pair = sort(double(pair(:)'));
if numel(pair) ~= 2 || any(~isfinite(pair)) || any(pair < 1) || any(pair > n - m + 1)
    r.status = "error";
    r.message = "Mã gốc không trả về cặp motif hợp lệ: " + mat2str(pair);
    return;
end
r.pair = pair;
r.separation = pair(2) - pair(1);
r.distance = norm(znorm(T(pair(1):pair(1) + m - 1)) - znorm(T(pair(2):pair(2) + m - 1)));
end

function spec = algorithmSpec(id, here, root, m, n)
src = @(varargin) fullfile(root, 'src', varargin{:});
own = @(varargin) fullfile(here, varargin{:});
spec = struct('name', "", 'function', "", 'args', {{}}, 'nout', 2, 'read', [], ...
    'folders', {{}}, 'functions', strings(0, 1), 'expected', strings(0, 1), ...
    'files', strings(0, 1), 'parameters', struct());
readProfile = @(o) readMin(o{1}, o{2});
switch id
    case "bf"
        spec.name = "Brute Force (hai vòng lặp)";
        spec.function = "bf_pure_2loop"; spec.args = {m};
        spec.read = @(o) deal(o{1}, o{2});
        spec.folders = {own('BRUTEFORCE')};
        spec.functions = "bf_pure_2loop";
        spec.expected = string(own('BRUTEFORCE', 'bf_pure_2loop.m'));
    case "stamp"
        spec.name = "STAMP · MASS V1";
        spec.function = "Time_series_Self_Join_Fast"; spec.args = {m};
        spec.read = readProfile;
        spec.folders = {own('STAMP')};
        spec.functions = "Time_series_Self_Join_Fast";
        spec.expected = string(own('STAMP', 'Time_series_Self_Join_Fast.m'));
    case {"stamp_mass_v2", "stamp_mass_v3", "stamp_mass_v4"}
        version = str2double(extractAfter(id, "stamp_mass_v"));
        switch version
            case 2, k = NaN;
            case 3, k = min(4096, n);
            case 4, k = 2^nextpow2(n);
        end
        spec.name = "STAMP · MASS V" + version;
        spec.function = "stamp_mass"; spec.args = {m, version, k};
        spec.read = readProfile;
        % [OPT 2] stamp_mass.m reproduces the code of src/MASS/MASS_V<version>.m inside its loop (the parts that
        % depend only on T, m and k are computed once), so src/MASS is not called any more.
        spec.folders = {own('STAMP'), own('helpers')};
        spec.functions = "stamp_mass";
        spec.expected = string(own('STAMP', 'stamp_mass.m'));
        if version == 4
            spec.functions(end + 1) = "zNorm";
            spec.expected(end + 1) = string(own('helpers', 'zNorm.m'));
        end
        spec.parameters.k = k;
    case "stomp"
        spec.name = "STOMP (mSTAMP 1 chiều)";
        spec.function = "mstamp"; spec.args = {m, [], []};
        spec.read = @(o) readMin(o{1}(:, 1), o{2}(:, 1));
        spec.folders = {own('STOMP')};
        spec.functions = "mstamp";
        spec.expected = string(own('STOMP', 'mstamp.m'));
    case "mpx"
        spec.name = "MPX";
        spec.function = "mpx_v2"; spec.args = {floor(m / 2) + 1, m};
        spec.read = readProfile;
        spec.folders = {src('MOMP')};
        spec.functions = "mpx_v2";
        spec.expected = string(src('MOMP', 'mpx_v2.m'));
        spec.parameters.minlag = floor(m / 2) + 1;
    case "momp"
        spec.name = "MOMP v9";
        spec.function = "momp_v9"; spec.args = {m, 0, 0, 0};
        spec.read = @(o) deal(o{1}, o{2});
        spec.folders = {own('MOMP'), src('MOMP')};
        spec.functions = ["momp_v9"; "mpx_v2"; "ktip_v1"; "paa"];
        spec.expected = [string(own('MOMP', 'momp_v9.m')); string(src('MOMP', 'mpx_v2.m')); ...
            string(src('MOMP', 'ktip_v1.m')); string(src('MOMP', 'paa.m'))];
    otherwise
        error('original:Id', 'Không có thuật toán "%s".', id);
end
spec.files = spec.expected;
end

function [d, pair] = readMin(profile, index)
[d, i] = min(profile);
pair = [i, index(i)];
end

function checkInput(T, m, n, id)
if ~isreal(T) || any(~isfinite(T))
    error('original:Input', 'Chuỗi phải là số thực hữu hạn (không NaN/Inf).');
end
if m ~= fix(m) || m < 4 || m > floor(n / 2)
    error('original:Input', 'Cần 4 <= m <= n/2 (n = %d, m = %g).', n, m);
end
flat = ~(movmax(T, [0 m - 1], 'Endpoints', 'discard') > movmin(T, [0 m - 1], 'Endpoints', 'discard'));
if any(flat)
    error('original:Input', ['Chuỗi có %d đoạn con hằng (độ lệch chuẩn 0); khoảng cách chuẩn hóa Z ' ...
        'không xác định nên mã gốc không xử lý được.'], nnz(flat));
end
if id == "momp" && (m < 128 || mod(m, 64) ~= 0)
    error('original:Input', ['MOMP gốc dùng hệ số giảm mẫu ban đầu cố định 64 và giả định m chia hết ' ...
        'cho hệ số này: cần m >= 128 và m chia hết cho 64 (m = %g).'], m);
end
end

function z = znorm(x)
z = (x - mean(x)) / std(x, 1);
end

function p = normalizePath(p)
p = lower(strrep(string(p), '/', '\'));
end

function h = hashFiles(files)
h = strings(numel(files), 1);
for k = 1:numel(files)
    fid = fopen(files(k), 'r');
    bytes = fread(fid, inf, '*uint8');
    fclose(fid);
    md = java.security.MessageDigest.getInstance('SHA-256');
    digest = typecast(md.digest(bytes), 'uint8');
    h(k) = string(lower(reshape(dec2hex(digest, 2)', 1, [])));
end
end

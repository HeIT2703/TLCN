function out = gpu_backend(action, varargin)
%GPU_BACKEND Cầu nối MATLAB -> nhân GPU (motif_gpu.py, CuPy, float64). Nhóm thực hiện.
%   gpu_backend("available") -> true khi dùng được GPU (lần đầu khởi động Python)
%   gpu_backend("reason")    -> lý do không dùng được GPU ("" nếu dùng được)
%   gpu_backend("module")    -> mô-đun Python motif_gpu
%   gpu_backend("info")      -> struct: tên GPU, compute capability, VRAM, phiên bản CUDA/CuPy
%   gpu_backend("warmup")    -> thời gian khởi động (ngữ cảnh CUDA, biên dịch kernel, FFT), giây
%   gpu_backend("free")      -> giải phóng bộ nhớ đệm VRAM của CuPy
%   gpu_backend("reset")     -> dừng tiến trình Python (lần gọi sau khởi động lại)
%   gpu_backend("py2mat", x) -> chuyển mảng NumPy / số Python về double của MATLAB
%
%   Python chạy NGOÀI tiến trình MATLAB (pyenv ExecutionMode = OutOfProcess) bằng
%   môi trường riêng .venv-gpu ở gốc dự án, nên lỗi CUDA không làm sập giao diện.
%   Đặt biến môi trường MOMP_GPU=off để buộc mọi thuật toán GPU quay về CPU.
persistent mod reason
if nargin < 1, action = "available"; end
switch string(action)
    case "available"
        if isempty(mod) && isempty(reason), [mod, reason] = init(); end
        out = ~isempty(mod);
    case "reason"
        if isempty(mod) && isempty(reason), [mod, reason] = init(); end
        out = string(reason);
    case "module"
        if isempty(mod) && isempty(reason), [mod, reason] = init(); end
        if isempty(mod), error('momp:gpuUnavailable', 'Không dùng được GPU: %s', reason); end
        out = mod;
    case "info"
        m = gpu_backend("module");
        d = struct(m.info());
        out = struct('name', string(d.name), 'cc', string(d.cc), 'vramGB', double(d.vram_gb), ...
            'freeGB', double(d.free_gb), 'sm', double(d.sm), 'cudaRuntime', double(d.cuda_runtime), ...
            'cudaDriver', double(d.cuda_driver), 'cupy', string(d.cupy));
    case "warmup"
        m = gpu_backend("module");
        out = double(m.warmup());
    case "free"
        if ~isempty(mod), mod.free_memory(); end
        out = true;
    case "reset"
        mod = []; reason = [];
        try
            pe = pyenv;
            if pe.Status == "Loaded" && pe.ExecutionMode == "OutOfProcess", terminate(pe); end
        catch
        end
        out = true;
    case "py2mat"
        out = py2mat(varargin{1});
    otherwise
        error('momp:gpuAction', 'Lệnh không hợp lệ: %s', action);
end
end

function [mod, reason] = init()
mod = []; reason = "";
if strcmpi(getenv('MOMP_GPU'), 'off'), reason = "MOMP_GPU=off"; return; end
here = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(fileparts(here)));
exe = fullfile(root, '.venv-gpu', 'Scripts', 'python.exe');
if ~isfile(exe), reason = "chưa có môi trường Python .venv-gpu"; return; end
try
    pe = pyenv;
    if pe.Status == "Loaded" && ~strcmpi(string(pe.Executable), string(exe))
        if pe.ExecutionMode == "OutOfProcess"
            terminate(pe);
        else
            reason = "một Python khác đã được nạp trong tiến trình MATLAB"; return;
        end
    end
    pe = pyenv;
    if pe.Status == "NotLoaded" || ~strcmpi(string(pe.Executable), string(exe))
        pyenv('Version', exe, 'ExecutionMode', 'OutOfProcess');
    end
    sp = py.sys.path;
    if double(sp.count(here)) == 0, sp.insert(int32(0), here); end
    mod = py.importlib.import_module('motif_gpu');
    mod.info();                          % chạm thử GPU: lỗi driver/CUDA hiện ở đây
catch e
    mod = []; reason = string(e.message);
end
end

function x = py2mat(v)
if isa(v, 'py.numpy.ndarray')
    x = double(v);
    x = x(:);
elseif isa(v, 'py.float') || isa(v, 'py.int')
    x = double(v);
else
    x = double(v);
end
end

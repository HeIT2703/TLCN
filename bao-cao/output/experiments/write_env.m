function write_env(threads)
%WRITE_ENV Ghi cấu hình phần cứng/phần mềm vào results/env.txt (mục 4.1.1).
%   threads: số luồng tính toán dùng cho MỌI thuật toán (maxNumCompThreads).
if nargin < 1, threads = maxNumCompThreads; end
maxNumCompThreads(threads);
outRes = getenv('MOMP_RESDIR');   % lần chạy results_v3 đặt biến này; mặc định results/
if isempty(outRes), outRes = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results'); end
[~, cpu] = system('powershell -NoProfile -Command "(Get-CimInstance Win32_Processor).Name"');
[~, nc] = system('powershell -NoProfile -Command "(Get-CimInstance Win32_Processor).NumberOfCores"');
[~, nl] = system('powershell -NoProfile -Command "(Get-CimInstance Win32_Processor).NumberOfLogicalProcessors"');
cores = sprintf('%d nhân vật lý / %d luồng logic', str2double(nc), str2double(nl));
[~, os] = system('powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; \"$($o.Caption) $($o.Version) $($o.OSArchitecture)\""');
[~, mem] = memory;
v = ver; toolboxes = strjoin(string({v.Name}) + " " + string({v.Version}), "; ");
% GPU (nhân CuPy trong ui/integrations/GPU, Python riêng .venv-gpu)
root = momp_paths(); addpath(fullfile(root,'ui','integrations','GPU'));
gpuLine = "GPU: không dùng được";
try
    if gpu_backend("available")
        g = gpu_backend("info");
        [~, drv] = system('nvidia-smi --query-gpu=driver_version --format=csv,noheader');
        gpuLine = sprintf("GPU: %s (compute capability %s, %d SM, VRAM %.1f GB); driver %s; CUDA runtime %d.%d; CuPy %s; số thực float64", ...
            g.name, g.cc, g.sm, g.vramGB, strtrim(drv), floor(g.cudaRuntime/1000), mod(g.cudaRuntime,1000)/10, g.cupy);
    else
        gpuLine = "GPU: không dùng được (" + gpu_backend("reason") + ")";
    end
catch e
    gpuLine = "GPU: lỗi khi đọc thông tin (" + string(e.message) + ")";
end
pe = pyenv;
lines = [
    "Ngày ghi: " + string(datetime('now','Format','yyyy-MM-dd HH:mm'))
    "CPU: " + strtrim(string(cpu))
    "Số nhân/luồng: " + strtrim(string(cores))
    "RAM: " + sprintf('%.1f GB', mem.PhysicalMemory.Total/2^30)
    "Hệ điều hành: " + strtrim(string(os))
    "MATLAB: " + string(version)
    "Toolbox: " + toolboxes
    "maxNumCompThreads (dùng chung cho mọi thuật toán): " + maxNumCompThreads
    "feature numcores: " + feature('numcores')
    string(gpuLine)
    "Python (cho GPU): " + string(pe.Version) + " tại " + string(pe.Executable)
    ];
writelines(lines, fullfile(outRes,'env.txt'), 'Encoding','UTF-8');
fprintf('%s\n', lines);
end

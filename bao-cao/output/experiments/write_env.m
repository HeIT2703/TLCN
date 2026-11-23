function write_env(threads)
%WRITE_ENV Ghi cấu hình phần cứng/phần mềm vào results/env.txt (mục 4.1.1).
%   threads: số luồng tính toán dùng cho MỌI thuật toán (maxNumCompThreads).
if nargin < 1, threads = maxNumCompThreads; end
maxNumCompThreads(threads);
outRes = fullfile(fileparts(fileparts(mfilename('fullpath'))),'results');
[~, cpu] = system('powershell -NoProfile -Command "(Get-CimInstance Win32_Processor).Name"');
[~, nc] = system('powershell -NoProfile -Command "(Get-CimInstance Win32_Processor).NumberOfCores"');
[~, nl] = system('powershell -NoProfile -Command "(Get-CimInstance Win32_Processor).NumberOfLogicalProcessors"');
cores = sprintf('%d nhân vật lý / %d luồng logic', str2double(nc), str2double(nl));
[~, os] = system('powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; \"$($o.Caption) $($o.Version) $($o.OSArchitecture)\""');
[~, mem] = memory;
v = ver; toolboxes = strjoin(string({v.Name}) + " " + string({v.Version}), "; ");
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
    ];
writelines(lines, fullfile(outRes,'env.txt'), 'Encoding','UTF-8');
fprintf('%s\n', lines);
end

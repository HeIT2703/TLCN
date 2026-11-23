function outDir = extract_local_functions(srcFile, names, outDir)
%EXTRACT_LOCAL_FUNCTIONS Tách nguyên văn các hàm cục bộ ra file riêng để kiểm thử.
%   MATLAB không cho gọi hàm cục bộ từ bên ngoài file. Hàm này đọc file
%   nguồn, cắt đúng khối "function ..." của từng tên trong names (tới
%   dòng function kế tiếp hoặc hết file) và ghi ra outDir/<tên>.m, không
%   sửa nội dung. Nhờ vậy bài kiểm thử chạy đúng mã đang dùng.
if ~isfolder(outDir), mkdir(outDir); end
lines = splitlines(string(fileread(srcFile)));
starts = find(startsWith(strtrim(lines), "function"));
for k = 1:numel(names)
    hit = [];
    for s = starts'
        header = regexprep(lines(s), '^\s*function\s+', '');
        header = regexprep(header, '^.*=\s*', '');
        token = regexp(header, '^[A-Za-z]\w*', 'match', 'once');
        if token == names(k), hit = s; break; end
    end
    if isempty(hit), error('Không tìm thấy hàm %s trong %s', names(k), srcFile); end
    nxt = starts(starts > hit);
    if isempty(nxt), stop = numel(lines); else, stop = nxt(1) - 1; end
    writelines(lines(hit:stop), fullfile(outDir, names(k) + ".m"));
end
end

function h = sourceSHA256(root, file, files)
%SOURCESHA256 SHA-256 (hex) của tệp nguồn mà catalog ghi cho một bản mã.
%   Tệp tải về từ tác giả có trong SOURCES.json: trả mã băm đã ghi lúc tải.
%   Mã do nhóm tự viết (ví dụ ui/integrations/BRUTEFORCE/brute_force_ui.m) không thuộc
%   SOURCES.json: tính SHA-256 trực tiếp từ tệp trong kho mã.
%   files: danh sách manifest.files (cell) nếu đã đọc sẵn; bỏ trống thì đọc SOURCES.json.
if nargin < 3
    manifest = jsondecode(fileread(fullfile(root, 'SOURCES.json')));
    files = manifest.files;
end
if ~iscell(files), files = num2cell(files); end
index = [];
if ~isempty(files)
    paths = cellfun(@(f) string(f.path), files);
    index = find(paths == string(file), 1);
end
if ~isempty(index)
    h = string(files{index}.sha256);
    return
end
fid = fopen(fullfile(root, file), 'r');
if fid < 0
    error('motifdemo:Source', 'Không tìm thấy tệp nguồn %s.', file);
end
bytes = fread(fid, inf, '*uint8');
fclose(fid);
md = java.security.MessageDigest.getInstance('SHA-256');
digest = typecast(md.digest(bytes), 'uint8');
h = string(lower(reshape(dec2hex(digest, 2)', 1, [])));
end

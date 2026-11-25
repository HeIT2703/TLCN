function name = familyName(family)
%FAMILYNAME Tên hiển thị của họ thuật toán; mã họ trong catalog (ví dụ "BRUTEFORCE") giữ nguyên
%   cho các phép so sánh trong mã.
name = string(family);
name(name == "BRUTEFORCE") = "Brute Force";
end

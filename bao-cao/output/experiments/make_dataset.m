function [T, info] = make_dataset(name, n, seed, varargin)
%MAKE_DATASET Sinh các bộ dữ liệu tổng hợp dùng trong báo cáo (seed cố định).
%   RW     : random walk, cumsum(randn(n,1)).
%   RWN    : random walk cộng nhiễu Gauss, RW + sigma*randn(n,1)  (varargin{1}=sigma).
%   NOISE  : nhiễu thuần randn(n,1)  ("không gì là motif").
%   SINE   : sin(2*pi*t/P) + 0.01*randn, chu kỳ P không trùng m  (varargin{1}=P).
%   PLANT  : random walk có cấy hai bản sao (thêm nhiễu nhỏ 0.01) của cùng một
%            đoạn dài m tại hai vị trí đã biết (varargin{1}=m).
%   info ghi lại tham số sinh dữ liệu, kể cả vị trí cấy.
rng(seed,'twister');
info = struct('name',string(name),'n',n,'seed',seed,'param',NaN,'plant',[NaN NaN]);
switch upper(string(name))
    case "RW"
        T = cumsum(randn(n,1));
    case "RWN"
        sigma = varargin{1}; info.param = sigma;
        T = cumsum(randn(n,1));
        T = T + sigma*randn(n,1);
    case "NOISE"
        T = randn(n,1);
    case "SINE"
        P = varargin{1}; info.param = P;
        t = (1:n)';
        T = sin(2*pi*t/P) + 0.01*randn(n,1);
    case "PLANT"
        m = varargin{1}; info.param = m;
        T = cumsum(randn(n,1));
        shape = cumsum(randn(m,1));                       % hình dạng motif được cấy
        p1 = randi([1, floor(n/2)-m]);
        p2 = randi([floor(n/2)+1, n-m+1]);
        T(p1:p1+m-1) = T(p1) + shape - shape(1) + 0.01*randn(m,1);
        T(p2:p2+m-1) = T(p2) + 3*(shape - shape(1)) + 0.01*randn(m,1);  % lệch mức và biên độ
        info.plant = [p1 p2];
    otherwise
        error('Bộ dữ liệu %s chưa được định nghĩa.', name);
end
end

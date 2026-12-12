function z = zscore(x, flag, dim)
%ZSCORE Minimal shim for src/MOMP/momp_v9.m final plotting when Statistics Toolbox is absent.
if nargin < 2 || isempty(flag), flag = 0; end
if nargin < 3
    mu = mean(x);
    sd = std(x, flag);
else
    mu = mean(x, dim);
    sd = std(x, flag, dim);
end
sd(sd == 0) = 1;
z = (x - mu) ./ sd;
end

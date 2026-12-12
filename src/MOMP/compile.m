clc;

% Data loading   
rng(20242024); % set random seed
T = smooth((cumsum(randn(1,2^16))),128);  % make data 


m = 2048; %setting the motif length
[momp_out, momp_loc] = momp_v9(T, m, 1, 0, 0);

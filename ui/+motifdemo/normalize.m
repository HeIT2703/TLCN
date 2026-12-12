function z = normalize(x)
%NORMALIZE Population z-normalization; constant windows have no motif distance.
x=double(x(:)); x=x-mean(x);
s=norm(x)/sqrt(numel(x));
if ~isfinite(s) || s==0
    error('motifdemo:Constant','Không định nghĩa z-normalize cho đoạn hằng.');
end
z=x/s;
end

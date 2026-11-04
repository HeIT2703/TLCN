function [x,y]=envelope(T,budget,offset)
%ENVELOPE Display-only min/max decimation, preserving narrow peaks.
if nargin<2,budget=6000;end
if nargin<3,offset=0;end
n=numel(T);
if n<=budget,x=(1:n)'+offset;y=T(:);return;end
edges=round(linspace(1,n+1,floor(budget/2)+1));
x=zeros(2*(numel(edges)-1),1);y=x;
for k=1:numel(edges)-1
    first=edges(k); last=edges(k+1)-1;
    [lo,i]=min(T(first:last));[hi,j]=max(T(first:last));
    positions=[first+i-1,first+j-1];values=[lo hi];
    [positions,order]=sort(positions);
    x(2*k-1:2*k)=positions;y(2*k-1:2*k)=values(order);
end
x=x+offset;
end

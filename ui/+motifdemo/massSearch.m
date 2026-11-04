function [best,pair] = massSearch(T,m,id,valid)
% Exhaustive motif baseline built from the attributed query-only MASS sources.
L=numel(T)-m+1; best=inf;pair=[nan nan];
k=min(numel(T),2^nextpow2(max(4*m,256)));
for i=1:L
    motifdemo.checkpoint(i-1,L,"MASS exhaustive",best,pair,struct('nextQueryIndex',i));
    if ~valid(i), continue; end
    % Only future, nontrivial, nonconstant targets can affect this query.
    % Values at excluded targets (including self-distance) must not abort it.
    eligible=valid;
    eligible(1:min(L,i+floor(m/2)))=false;
    if ~any(eligible),continue;end
    Q=T(i:i+m-1);
    switch id
        case "mass_v2", D=MASS_V2(T,Q);
        case "mass_v3", D=MASS_V3(T,Q,k);
        case "mass_v4", D=MASS_V4(T,Q,max(k,ceil((3*m+1)/2)));
    end
    if numel(D)~=L, error('motifdemo:ProfileLength','MASS trả distance profile sai chiều dài.'); end
    % Tiny negative squared distances may become pure imaginary at roundoff.
    squared=real(D(:).^2);
    if any(~isfinite(squared(eligible)))
        error('motifdemo:Numerical','MASS có khoảng cách không hữu hạn tại đoạn hợp lệ.');
    end
    if any(squared(eligible)<-1e-6*m)
        error('motifdemo:Numerical','MASS có sai số âm vượt ngưỡng.');
    end
    D=inf(L,1);
    D(eligible)=sqrt(max(0,squared(eligible)));
    [value,j]=min(D);
    if value<best, best=value;pair=[i,j]; end
end
end

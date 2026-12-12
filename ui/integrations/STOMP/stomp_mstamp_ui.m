function [profile,index,detail] = stomp_mstamp_ui(T,m,valid)
%STOMP_MSTAMP_UI One-column integration of Yeh's STOMP-based mstamp.m.
% Author: Chin-Chia Michael Yeh, https://github.com/mcyeh/mstamp
% Commit b40961528493d369bf03d8b0fbc4be48201b2594, MATLAB/mstamp.m.
% The original multidimensional source is preserved in src/STOMP/.
% In one dimension its sorting/aggregation is identity. This adapter retains
% its FFT initialization and row recurrence; common exclusion and cancellation
% are project changes. See ui/INTEGRATIONS.md for attribution and limits.
n=numel(T);L=n-m+1;
motifdemo.checkpoint(0,L,"STOMP · khởi tạo FFT",[],[]);
padded=[T;zeros(m,1)];frequency=fft(padded);
sum1=cumsum([0;T]);sum2=cumsum([0;T.^2]);
mu=(sum1(m+1:end)-sum1(1:end-m))/m;
variance=(sum2(m+1:end)-sum2(1:end-m))/m-mu.^2;
sigma=sqrt(max(0,variance));
% Constants are excluded by the common exact mask. Recover a valid window's
% sigma if cumulative subtraction lost its variance, without changing input.
for k=find(valid & sigma==0)'
    sigma(k)=std(T(k:k+m-1),1);
end
if any(~isfinite(sigma(valid)) | sigma(valid)==0)
    error('motifdemo:Numerical','STOMP có độ lệch chuẩn không hợp lệ tại cửa sổ hợp lệ.');
end
query=[flipud(T(1:m));zeros(n,1)];
product=real(ifft(frequency.*fft(query)));
first=product(m:n);last=first;
if any(~isfinite(first))
    error('motifdemo:Numerical','STOMP có tích vô hướng không hữu hạn.');
end
profile=inf(L,1);index=zeros(L,1);best=inf;pair=[nan nan];
ex=floor(m/2);
for i=1:L
    % i=1 uses FFT; later rows reuse the previous row's dot products.
    if i>1
        last(2:L)=last(1:L-1)-T(1:L-1)*T(i-1)+T(m+1:n)*T(i+m-1);
        last(1)=first(i);
    end
    if valid(i)
        squared=2*(m-(last-m*mu*mu(i))./(sigma*sigma(i)));
        D=sqrt(max(0,real(squared)));
        D(~valid)=inf;
        D(max(1,i-ex):min(L,i+ex))=inf;
        [profile(i),index(i)]=min(D);
        if profile(i)<best,best=profile(i);pair=[i,index(i)];end
    end
    motifdemo.checkpoint(i,L,"STOMP · truy hồi tích vô hướng",best,pair, ...
        struct('queryIndex',i,'fftRows',1,'recurrenceRows',max(0,i-1)));
end
detail=struct('implementation',"Yeh mSTAMP, one-column STOMP integration", ...
    'fftRows',1,'recurrenceRows',L-1,'profile',profile,'profileIndex',index);
end

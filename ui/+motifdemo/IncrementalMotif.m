classdef IncrementalMotif < handle
    %INCREMENTALMOTIF Exact Top-1 motif (and optional Matrix Profile) on a growing series.
    %   Each appended sample creates exactly one new window k = N-m+1. All
    %   previous pairs keep their z-normalized distance, so
    %       best(N) = min( best(N-1), min_{j <= k-floor(m/2)-1} d(j,k) ).
    %   The distances of the new window to every earlier window come from one
    %   covariance row, updated along the diagonals in O(1) per element with
    %   the MPX/SCAMP identity (Kamgar; Zimmerman et al., Matrix Profile XIV):
    %       cov(j,k) = cov(j-1,k-1) + df(j-1)*dg(k-1) + df(k-1)*dg(j-1),
    %       df(i) = (t(i+m)-t(i))/2,  dg(i) = (t(i+m)-mu(i+1)) + (t(i)-mu(i)).
    %   Cost per sample: O(N) time, O(N) memory. The first element of each row
    %   and the window statistics are computed directly (O(m)). Every
    %   ResyncEvery windows the row is recomputed exactly with a centred
    %   query, cov(j,k) = sum_l t(j+l)*(t(k+l)-mu(k)), to bound drift; the
    %   largest observed drift (in correlation units) is reported.
    %   TrackProfile also maintains the full Matrix Profile of the prefix
    %   (STAMPI style, Matrix Profile I: P(j) = min(P(j), d(j,k)), P(k) = min_j d(j,k)).
    %   Constant windows (no value change) never form a pair, exactly as
    %   motifdemo.validateInput defines them.
    %
    %   Cửa sổ trượt (Window = W hữu hạn): chỉ giữ W mẫu mới nhất, motif là cặp
    %   tốt nhất trong các đoạn nằm trọn trong W mẫu đó. Mỗi đoạn j nhớ láng giềng
    %   gần nhất nằm BÊN PHẢI nó, rightNN(j) = min_{k>j} d(j,k). Đoạn mới k chỉ làm
    %   rightNN(j) giảm; đoạn cũ nhất rời cửa sổ không làm sai rightNN của các đoạn
    %   còn lại (láng giềng bên phải của chúng vẫn còn trong cửa sổ). Cặp tốt nhất
    %   = min_j rightNN(j). Bộ đệm cố định 2W mẫu: khi đầy, dồn W mẫu cuối về đầu
    %   (O(W), trung bình O(1) mỗi mẫu) và neo lại mốc trừ để giá trị không trôi xa.
    %   Chi phí O(W) mỗi mẫu, bộ nhớ O(W) cố định; chỉ số trả về là chỉ số TOÀN CỤC
    %   (tính từ mẫu đầu tiên của dòng dữ liệu). Window = Inf giữ hành vi cũ.
    properties (SetAccess=private)
        m
        Exclusion
        Capacity
        N = 0
        Best = Inf
        Pair = [NaN NaN]
        TrackProfile = false
        MP = []
        MPI = []
        ResyncEvery = 1024
        Updates = 0
        Resyncs = 0
        MaxDrift = 0
        LastRaw = NaN
        Window = Inf        % số mẫu tối đa được giữ (Inf: giữ toàn bộ)
        Offset = 0          % chỉ số toàn cục = chỉ số trong bộ đệm + Offset
        Compactions = 0     % số lần dồn bộ đệm (cửa sổ trượt)
    end
    properties (Access=private)
        T            % received samples minus the first sample (affine shift)
        Shift = NaN
        Changes      % Changes(i): number of value changes in T(1:i)
        Mu
        InvNorm
        Valid
        Df
        Dg
        Cov          % covariance of the newest window with every earlier window
        SinceResync = 0
        NLocal = 0   % số mẫu đang nằm trong bộ đệm (cửa sổ trượt)
        RnnD         % rightNN(j): khoảng cách tới láng giềng gần nhất bên phải (cửa sổ trượt)
        RnnJ         % chỉ số toàn cục của láng giềng đó
    end
    methods
        function obj=IncrementalMotif(m,capacity,options)
            arguments
                m (1,1) double {mustBeInteger,mustBeGreaterThanOrEqual(m,4)}
                capacity (1,1) double {mustBePositive}
                options.TrackProfile (1,1) logical = false
                options.ResyncEvery (1,1) double {mustBeInteger,mustBePositive} = 1024
                options.Window (1,1) double {mustBePositive} = Inf
            end
            obj.m=m;obj.Exclusion=floor(m/2);obj.Capacity=capacity;
            obj.TrackProfile=options.TrackProfile;obj.ResyncEvery=options.ResyncEvery;
            if isfinite(options.Window)
                W=options.Window;
                if W~=floor(W) || W<m+floor(m/2)+2
                    error('motifdemo:Window','Cửa sổ trượt phải là số nguyên >= m + floor(m/2) + 2 (= %d).',m+floor(m/2)+2);
                end
                if obj.TrackProfile
                    error('motifdemo:WindowProfile','Cửa sổ trượt chỉ giữ motif Top-1, không giữ Matrix Profile.');
                end
                obj.Window=W;B=2*W;
                obj.T=zeros(B,1);obj.Changes=zeros(B,1);
                obj.Mu=zeros(B,1);obj.InvNorm=zeros(B,1);obj.Valid=false(B,1);
                obj.Df=zeros(B,1);obj.Dg=zeros(B,1);obj.Cov=zeros(B,1);
                obj.RnnD=inf(B,1);obj.RnnJ=zeros(B,1);
                return;
            end
            if ~isfinite(capacity) || capacity~=floor(capacity)
                error('motifdemo:Capacity','Dung lượng phải là số nguyên hữu hạn khi không dùng cửa sổ trượt.');
            end
            L=max(1,capacity-m+1);
            obj.T=zeros(capacity,1);obj.Changes=zeros(capacity,1);
            obj.Mu=zeros(L,1);obj.InvNorm=zeros(L,1);obj.Valid=false(L,1);
            obj.Df=zeros(L,1);obj.Dg=zeros(L,1);obj.Cov=zeros(L,1);
            if obj.TrackProfile,obj.MP=inf(L,1);obj.MPI=zeros(L,1);end
        end

        function append(obj,x)
            %APPEND Add samples in arrival order and update the exact motif.
            x=double(x(:));
            if any(~isfinite(x))
                error('motifdemo:Nonfinite','Dữ liệu streaming chứa NaN/Inf.');
            end
            if isfinite(obj.Window),obj.appendWindow(x);return;end
            if obj.N+numel(x)>obj.Capacity
                error('motifdemo:Capacity','Vượt dung lượng đã cấp (%d mẫu).',obj.Capacity);
            end
            % Work on local arrays and write them back once. The properties are
            % released first so each local array is the only reference and
            % element writes stay in place (no O(capacity) copy per call).
            T=obj.T;C=obj.Changes;mu=obj.Mu;inv=obj.InvNorm;valid=obj.Valid;
            df=obj.Df;dg=obj.Dg;cov=obj.Cov;mp=obj.MP;mpi=obj.MPI;
            obj.T=[];obj.Changes=[];obj.Mu=[];obj.InvNorm=[];obj.Valid=[];
            obj.Df=[];obj.Dg=[];obj.Cov=[];obj.MP=[];obj.MPI=[];
            m=obj.m;ex=obj.Exclusion;N=obj.N;best=obj.Best;pair=obj.Pair;
            last=obj.LastRaw;shift=obj.Shift;since=obj.SinceResync;
            updates=obj.Updates;resyncs=obj.Resyncs;drift=obj.MaxDrift;track=obj.TrackProfile;
            for s=1:numel(x)
                N=N+1;
                if N==1,shift=x(s);C(1)=0;else,C(N)=C(N-1)+(x(s)~=last);end
                last=x(s);T(N)=x(s)-shift;
                if N<m,continue;end
                k=N-m+1;w=T(k:N);mu(k)=sum(w)/m;c=w-mu(k);nrm=norm(c);
                valid(k)=C(N)-C(k)>0 && nrm>0;
                inv(k)=0;if valid(k),inv(k)=1/nrm;end
                if k==1,cov(1)=nrm^2;continue;end
                % df, dg of window k-1 need mu(k) and t(k-1+m) = t(N).
                df(k-1)=(T(N)-T(k-1))/2;dg(k-1)=(T(N)-mu(k))+(T(k-1)-mu(k-1));
                since=since+1;
                if since>=obj.ResyncEvery
                    exact=centredCov(T,c,k,m);
                    % Drift of the recurrence on the entries that are used
                    % (j = 2 .. k-ex-1), measured in correlation units.
                    used=1:max(0,k-ex-2);
                    if ~isempty(used)
                        moved=cov(used)+df(used)*dg(k-1)+df(k-1)*dg(used);
                        drift=max(drift,max(abs(moved-exact(used+1)).*inv(used+1)*inv(k)));
                    end
                    cov(1:k)=exact;since=0;resyncs=resyncs+1;
                else
                    newRow=zeros(k,1);
                    newRow(1)=(T(1:m)-mu(1))'*c;
                    newRow(2:k)=cov(1:k-1)+df(1:k-1)*dg(k-1)+df(k-1)*dg(1:k-1);
                    cov(1:k)=newRow;
                end
                updates=updates+1;
                last_j=k-ex-1;
                if last_j<1 || ~valid(k),continue;end
                r=cov(1:last_j).*inv(1:last_j)*inv(k);
                d=sqrt(max(0,2*m*(1-r)));
                d(~valid(1:last_j))=inf;
                [v,j]=min(d);
                if v<best,best=v;pair=[j k];end
                if track
                    mp(k)=v;mpi(k)=j;
                    better=d<mp(1:last_j);
                    mp(better)=d(better);mpi(better)=k;
                end
            end
            obj.T=T;obj.Changes=C;obj.Mu=mu;obj.InvNorm=inv;obj.Valid=valid;
            obj.Df=df;obj.Dg=dg;obj.Cov=cov;obj.MP=mp;obj.MPI=mpi;
            obj.N=N;obj.Best=best;obj.Pair=pair;obj.LastRaw=last;obj.Shift=shift;
            obj.SinceResync=since;obj.Updates=updates;obj.Resyncs=resyncs;obj.MaxDrift=drift;
        end

        function bytes=memoryBytes(obj)
            %MEMORYBYTES Tổng dung lượng các mảng nội bộ (byte), dùng để kiểm tra bộ nhớ không tăng.
            names=["T","Changes","Mu","InvNorm","Valid","Df","Dg","Cov","RnnD","RnnJ","MP","MPI"];
            bytes=0;
            for k=1:numel(names)
                v=obj.(names(k));info=whos('v');bytes=bytes+info.bytes;
            end
        end

        function r=windowRange(obj)
            %WINDOWRANGE Chỉ số toàn cục [mẫu đầu, mẫu cuối] đang được giữ.
            if isfinite(obj.Window)
                r=[max(1,obj.N-obj.Window+1),obj.N];
            else
                r=[min(1,obj.N),obj.N];
            end
        end

        function tf=hasPair(obj)
            tf=all(isfinite(obj.Pair));
        end

        function appendWindow(obj,x)
            %APPENDWINDOW Chế độ cửa sổ trượt: giữ W mẫu mới nhất, motif Top-1 chính xác trong cửa sổ.
            T=obj.T;C=obj.Changes;mu=obj.Mu;inv=obj.InvNorm;valid=obj.Valid;
            df=obj.Df;dg=obj.Dg;cov=obj.Cov;rd=obj.RnnD;rj=obj.RnnJ;
            obj.T=[];obj.Changes=[];obj.Mu=[];obj.InvNorm=[];obj.Valid=[];
            obj.Df=[];obj.Dg=[];obj.Cov=[];obj.RnnD=[];obj.RnnJ=[];
            m=obj.m;ex=obj.Exclusion;W=obj.Window;B=numel(T);
            N=obj.N;nl=obj.NLocal;off=obj.Offset;last=obj.LastRaw;shift=obj.Shift;
            since=obj.SinceResync;updates=obj.Updates;resyncs=obj.Resyncs;drift=obj.MaxDrift;
            comp=obj.Compactions;best=obj.Best;pair=obj.Pair;
            for s=1:numel(x)
                if nl==B
                    % Dồn bộ đệm: giữ W mẫu cuối. Đoạn cũ nhất còn sống ở bước sau cần
                    % hàng hiệp phương sai của đoạn liền trước nó, nên giữ W chứ không W-1.
                    a=nl-W+1;T(1:W)=T(a:nl);C(1:W)=C(a:nl);
                    keep=a:(nl-m+1);cnt=numel(keep);
                    mu(1:cnt)=mu(keep);inv(1:cnt)=inv(keep);valid(1:cnt)=valid(keep);
                    df(1:cnt)=df(keep);dg(1:cnt)=dg(keep);cov(1:cnt)=cov(keep);
                    rd(1:cnt)=rd(keep);rj(1:cnt)=rj(keep);
                    off=off+a-1;nl=W;comp=comp+1;
                    % Neo lại mốc trừ: cov, df, dg, chuẩn không đổi; trung bình dịch theo.
                    delta=T(W);T(1:W)=T(1:W)-delta;mu(1:cnt)=mu(1:cnt)-delta;shift=shift+delta;
                end
                N=N+1;nl=nl+1;
                if N==1,shift=x(s);C(nl)=0;else,C(nl)=C(nl-1)+(x(s)~=last);end
                last=x(s);T(nl)=x(s)-shift;
                if N<m,continue;end
                k=nl-m+1;w=T(k:nl);mu(k)=sum(w)/m;c=w-mu(k);nrm=norm(c);
                valid(k)=C(nl)-C(k)>0 && nrm>0;
                inv(k)=0;if valid(k),inv(k)=1/nrm;end
                rd(k)=inf;rj(k)=0;
                gk=k+off;                       % chỉ số toàn cục của đoạn mới
                if gk==1,cov(1)=nrm^2;continue;end
                df(k-1)=(T(nl)-T(k-1))/2;dg(k-1)=(T(nl)-mu(k))+(T(k-1)-mu(k-1));
                k0=max(1,nl-W+1);               % đoạn cũ nhất nằm trọn trong W mẫu cuối
                fresh=(k0==1 && off==0);        % phần tử đầu của hàng phải tính trực tiếp
                since=since+1;
                if since>=obj.ResyncEvery
                    exact=conv(T(k0:nl),flipud(c),'valid');
                    used=(k0+fresh):(k-ex-1);
                    if ~isempty(used)
                        moved=cov(used-1)+df(used-1)*dg(k-1)+df(k-1)*dg(used-1);
                        drift=max(drift,max(abs(moved-exact(used-k0+1)).*inv(used)*inv(k)));
                    end
                    cov(k0:k)=exact;since=0;resyncs=resyncs+1;
                elseif fresh
                    newRow=zeros(k,1);
                    newRow(1)=(T(1:m)-mu(1))'*c;
                    newRow(2:k)=cov(1:k-1)+df(1:k-1)*dg(k-1)+df(k-1)*dg(1:k-1);
                    cov(1:k)=newRow;
                else
                    jj=(k0:k)';
                    cov(jj)=cov(jj-1)+df(jj-1)*dg(k-1)+df(k-1)*dg(jj-1);
                end
                updates=updates+1;
                lastj=k-ex-1;
                if lastj>=k0 && valid(k)
                    jj=(k0:lastj)';
                    r=cov(jj).*inv(jj)*inv(k);
                    d=sqrt(max(0,2*m*(1-r)));
                    d(~valid(jj))=inf;
                    better=d<rd(jj);
                    rd(jj(better))=d(better);rj(jj(better))=gk;
                end
                % Cặp tốt nhất trong cửa sổ hiện tại: min_j rightNN(j).
                [v,i]=min(rd(k0:k));
                if isfinite(v),best=v;pair=[k0+i-1+off,rj(k0+i-1)];else,best=inf;pair=[NaN NaN];end
            end
            obj.T=T;obj.Changes=C;obj.Mu=mu;obj.InvNorm=inv;obj.Valid=valid;
            obj.Df=df;obj.Dg=dg;obj.Cov=cov;obj.RnnD=rd;obj.RnnJ=rj;
            obj.N=N;obj.NLocal=nl;obj.Offset=off;obj.LastRaw=last;obj.Shift=shift;
            obj.SinceResync=since;obj.Updates=updates;obj.Resyncs=resyncs;obj.MaxDrift=drift;
            obj.Compactions=comp;obj.Best=best;obj.Pair=pair;
        end

        function P=profile(obj)
            %PROFILE Matrix Profile of the received prefix (TrackProfile only).
            if ~obj.TrackProfile,error('motifdemo:NoProfile','Chưa bật TrackProfile.');end
            L=max(0,obj.N-obj.m+1);P=obj.MP(1:L);
        end
    end
end

function row=centredCov(T,c,k,m)
% Exact covariance of window k with windows 1..k using the centred query c:
% sum_l t(j+l)*c(l) equals sum_l (t(j+l)-mu(j))*c(l) because sum(c) = 0.
row=conv(T(1:k+m-1),flipud(c),'valid');
row=row(1:k);
end

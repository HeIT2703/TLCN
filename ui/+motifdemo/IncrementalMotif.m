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
    end
    methods
        function obj=IncrementalMotif(m,capacity,options)
            arguments
                m (1,1) double {mustBeInteger,mustBeGreaterThanOrEqual(m,4)}
                capacity (1,1) double {mustBeInteger,mustBePositive}
                options.TrackProfile (1,1) logical = false
                options.ResyncEvery (1,1) double {mustBeInteger,mustBePositive} = 1024
            end
            obj.m=m;obj.Exclusion=floor(m/2);obj.Capacity=capacity;
            obj.TrackProfile=options.TrackProfile;obj.ResyncEvery=options.ResyncEvery;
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

        function tf=hasPair(obj)
            tf=all(isfinite(obj.Pair));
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

function audit_extra()
oldPath=path; cp=onCleanup(@()path(oldPath));
addpath('D:/Learning/KLCN/Code/ui');
configs=[12 4;23 6;45 10;137 63;137 64;263 128;293 96];
ids=["momp_v9","momp_score","stamp","stomp","mass_v2"];
rows=struct('n',{},'m',{},'seed',{},'kind',{},'id',{},'expected',{},'actual',{},'status',{});
for c=1:size(configs,1)
 n=configs(c,1);m=configs(c,2);
 for seed=[4 29 88]
  rng(seed); W=randn(n,1);
  for kind=["white","smooth"]
   if kind=="smooth", T=filter(ones(9,1)/9,1,W);else,T=W;end
   if seed==88 && n>100,T(20:20+floor(m/2))=2;end
   expected=oracle(T,m);
   for id=ids
    row=struct('n',n,'m',m,'seed',seed,'kind',kind,'id',id,'expected',expected,'actual',NaN,'status',"");
    try
     r=motifdemo.runAlgorithm(T,m,id);row.actual=r.distance;
     if abs(row.actual-expected)>2e-6,row.status="mismatch";else,row.status="passed";end
    catch err,row.status=string(err.identifier)+": "+string(err.message);end
    rows(end+1)=row;
   end
  end
 end
end
bad=rows([rows.status]~="passed");disp(bad);
fprintf('EXTRA_AUDIT total=%d passed=%d failures=%d\n',numel(rows),sum([rows.status]=="passed"),numel(bad));
fid=fopen('C:/Users/lamhu/AppData/Local/Temp/motif_audit_20261103/extra_results.json','w','n','UTF-8');fprintf(fid,'%s',jsonencode(rows,PrettyPrint=true));fclose(fid);
end
function best=oracle(T,m)
L=numel(T)-m+1;Z=zeros(m,L);valid=false(L,1);
for i=1:L
 x=T(i:i+m-1);x=x-mean(x);s=norm(x)/sqrt(m);
 if s>0,Z(:,i)=x/s;valid(i)=true;end
end
best=inf;
for i=find(valid)'
 for j=i+floor(m/2)+1:L
  if valid(j),best=min(best,norm(Z(:,i)-Z(:,j)));end
 end
end
end

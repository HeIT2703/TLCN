function info = audit_mass_stator()
root='D:/Learning/KLCN/Code';
oldPath=path; c=onCleanup(@()path(oldPath));
addpath(fullfile(root,'ui')); addpath(fullfile(root,'ui','integrations','MASS'));
s=load(fullfile(root,'dataset','MOMP','stator_winding','stator_winding.mat'));
Traw=double(s.stator_winding(1:32768)); Traw=Traw(:); m=512;
[T,valid]=motifdemo.validateInput(Traw,m);
T=T-T(1); T=T/max(abs(T)); L=numel(T)-m+1;
info=struct('found',false,'n',numel(T),'m',m); started=tic;
for i=1:L
 if ~valid(i), continue; end
 D=MASS_V2(T,T(i:i+m-1)); sq=real(D(:).^2);
 bad=valid & (~isfinite(sq) | sq < -1e-6*m);
 if any(bad)
  jj=find(bad); eligible=jj(jj>i+floor(m/2));
  [minimum,j]=min(sq); a=Traw(i:i+m-1); b=Traw(j:j+m-1);
  za=(a-mean(a))/std(a,1); zb=(b-mean(b))/std(b,1);
  info=struct('found',true,'n',numel(T),'m',m,'query',i,'minIndex',j,'minSquared',minimum,'threshold',-1e-6*m,'badCount',numel(jj),'eligibleBadCount',numel(eligible),'badIndices',jj(1:min(12,end))','directDistance',norm(za-zb),'queryStd',std(T(i:i+m-1),1),'targetStd',std(T(j:j+m-1),1),'elapsed',toc(started));
  break;
 end
end
info.elapsed=toc(started); disp(jsonencode(info));
fid=fopen('C:/Users/lamhu/AppData/Local/Temp/motif_audit_20261103/mass_stator.json','w'); c2=onCleanup(@()fclose(fid)); fprintf(fid,'%s',jsonencode(info));
end

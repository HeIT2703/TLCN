function info = audit_mass_stator_full()
root='D:/Learning/KLCN/Code'; oldPath=path; c=onCleanup(@()path(oldPath));
addpath(fullfile(root,'ui')); addpath(fullfile(root,'ui','integrations','MASS'));
s=load(fullfile(root,'dataset','MOMP','stator_winding','stator_winding.mat'));
Traw=double(s.stator_winding(1:32768)); Traw=Traw(:); m=512;
[T,valid]=motifdemo.validateInput(Traw,m); T=T-T(1); T=T/max(abs(T)); L=numel(T)-m+1;
best=inf; pair=[nan nan]; totalBad=0; badQueries=0; eligibleBad=0; firstEligible=[]; started=tic;
for i=1:L
 if ~valid(i), continue; end
 D=MASS_V2(T,T(i:i+m-1)); sq=real(D(:).^2);
 bad=valid & (~isfinite(sq) | sq < -1e-6*m); totalBad=totalBad+nnz(bad); badQueries=badQueries+any(bad);
 active=valid; active(1:min(L,i+floor(m/2)))=false;
 jj=find(bad & active); eligibleBad=eligibleBad+numel(jj);
 if isempty(firstEligible) && ~isempty(jj), firstEligible=[i,jj(1),sq(jj(1))]; end
 sq(~active)=inf; [v,j]=min(max(0,sq)); if v<best, best=v; pair=[i,j]; end
end
za=motifdemo.normalize(Traw(pair(1):pair(1)+m-1)); zb=motifdemo.normalize(Traw(pair(2):pair(2)+m-1));
info=struct('n',numel(T),'m',m,'queries',L,'totalBad',totalBad,'badQueries',badQueries,'eligibleBad',eligibleBad,'firstEligible',firstEligible,'pair',pair,'fftDistance',sqrt(best),'directDistance',norm(za-zb),'elapsed',toc(started)); disp(jsonencode(info));
fid=fopen('C:/Users/lamhu/AppData/Local/Temp/motif_audit_20261103/mass_stator_full.json','w'); c2=onCleanup(@()fclose(fid)); fprintf(fid,'%s',jsonencode(info));
end

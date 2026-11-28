function report=t002_openloop(out)
% Three fixed grids, SAME held input at 0.01s command ticks. No feedback.
names={'PAPER_FULLTRACK','SOURCE_HALFTRACK','LEGACY_GEOMETRY'};
dt=[.01 .005 .0025]; report=repmat(struct('config','','endpoint_errors',[],'ratio',[],'energy_drift',[],'FK_residual',[]),1,3);
for k=1:3
 p=wmm_config(names{k}); trace=cell(2,3); energies=zeros(1,3); fk=zeros(1,3); ends=zeros(9,3);
 for j=1:3
  h=dt(j); N=round(1/h); t=(0:N)'*h;
  for mode=1:2
   x=p.x0; x(6:9)=[.4;-.2;.3;-.2]; m=wmm_matrices(x,p); E0=m.energy;
   X=zeros(N+1,9); Y=zeros(N+1,4); U=zeros(N,4); K=zeros(N+1,1);
   X(1,:)=x'; Y(1,:)=m.X'; K(1)=E0; nh=round(.01/h);
   for i=1:N
    tc=floor((i-1)/nh)*.01;
    if mode==1, u=[.12*cos(tc);.10*sin(tc);.07*cos(2*tc);.04*sin(2*tc)]; else, u=zeros(4,1); end
    x=wmm_step(x,u,p,h); m=wmm_matrices(x,p);
    X(i+1,:)=x'; Y(i+1,:)=m.X'; U(i,:)=u'; K(i+1)=m.energy;
    a=x(3); b=x(4); c=x(5);
    mount=x(1:2)+p.d*[cos(a);sin(a)];
    ee=mount+p.l1*[cos(a+b);sin(a+b)]+p.l2*[cos(a+b+c);sin(a+b+c)];
    fk(j)=max(fk(j),norm(m.X-[ee;mount],inf));
   end
   trace{mode,j}=struct('t',t,'x',X,'X',Y,'tau_cmd',U,'tau_log',U,'energy',K);
   if mode==1, ends(:,j)=x; else, energies(j)=max(abs(K-E0)); end
  end
 end
 save(fullfile(out,[names{k} '_openloop.mat']),'trace','dt');
 e=[norm(ends(:,1)-ends(:,2)),norm(ends(:,2)-ends(:,3))];
 report(k)=struct('config',names{k},'endpoint_errors',e,'ratio',e(1)/max(e(2),eps),'energy_drift',energies,'FK_residual',fk);
 assert(all(isfinite(e))&&all(isfinite(energies))&&all(fk<=1e-10)&&all(energies<=1e-6),'T002:OpenLoop','Energy/FK tolerance failed.');
 assert(e(1)<=1e-9 || (e(2)<e(1)&&e(1)/max(e(2),eps)>=8),'T002:Convergence','RK4 convergence failed.');
end
end

function report=t002_verify(owner,out)
% Frozen fixture protocol. Store individual residuals before final assertion.
names={'PAPER_FULLTRACK','SOURCE_HALFTRACK','LEGACY_GEOMETRY'}; seeds=22001:22003;
steps=[1e-4,1e-5,1e-6]; tolA=1e-10; tolR=1e-7; tolD=1e-6;
cols={'AS','SE','SE_direct','M_sym','Mn_sym','power','source_M','source_Cv','source_Cskew','source_J','source_dJ','source_dS','detJ','mixed','congruent','ABA','minEigM','minEigMn','cholM','cholMn'};
cartesian=cell(300,1); rows=zeros(300,numel(cols)); deriv=zeros(300,3,6); states=zeros(300,9); torques=zeros(300,4); idx=0;
for cfg=1:3
 p=wmm_config(names{cfg}); rng(seeds(cfg),'twister');
 for k=1:100
  idx=idx+1;
  q2=(.25+1.75*rand)*(-1)^k;
  x=[2*rand(2,1)-1;2*rand(2,1)-1;q2;4*rand(4,1)-2];
  u=4*rand(4,1)-2; D=.2*(1:4)';
  states(idx,:)=x'; torques(idx,:)=u';
  m=wmm_matrices(x,p); [dx,~]=wmm_rhs(x,u,p,D); f=wmm_task_forms(x,u,p,D);
  cartesian{idx}=struct('config',names{cfg},'x',x,'u',u,'D',D,'forms',f);
  o=t002_source_oracle(fullfile(owner,'sys.m'),x,p); nu=x(6:9);
  [~,cm]=chol(m.M); [~,cn]=chol(m.Mn);
  rows(idx,:)=[res(m.A*m.S,m.A)*1/max(1,norm(m.S,'fro')),res(m.S'*m.E-eye(4),eye(4)),...
    res(m.S'*m.E_direct-eye(4),eye(4)),res(m.M-m.M',m.M),res(m.Mn-m.Mn',m.Mn),...
    abs(m.qdot_mount'*m.E*u-nu'*u)/max(1,abs(nu'*u)),res(m.M-o.M,o.M),...
    res((m.C-o.C)*m.qdot_mount,o.C*m.qdot_mount),res(m.C+m.C'-o.C-o.C',o.C),...
    res(m.J-o.J,o.J),res(m.dJ-o.dJ,o.dJ),res(m.dS-o.dS,o.dS),...
    abs(det(m.J)+p.d*p.l1*p.l2*p.r^2*sin(q2)/p.B),...
    res(f.Xdd_mixed-f.Xdd_reduced,f.Xdd_reduced),res(f.Xdd_congruent-f.Xdd_reduced,f.Xdd_reduced),...
    double(~isequal(m,wmm_matrices(x,p))),min(eig(m.M)),min(eig(m.Mn)),cm,cn];
  % Pure call A-B-A, after unrelated state/configuration.
  wmm_matrices(p.x0,wmm_config('SOURCE_HALFTRACK'));
  rows(idx,16)=double(~isequal(m,wmm_matrices(x,p)));
  for j=1:3
   h=steps(j); xp=x; xm=x;
   xp(1:5)=x(1:5)+h*dx(1:5); xm(1:5)=x(1:5)-h*dx(1:5);
   a=wmm_matrices(xp,p); b=wmm_matrices(xm,p);
   Md=(a.M-b.M)/(2*h); Mnd=(a.Mn-b.Mn)/(2*h);
   % Independent central differences of energy mass give Christoffel velocity product.
   dM=zeros(7,7,7);
   for l=3:5
    xp=x; xm=x; xp(l)=xp(l)+h; xm(l)=xm(l)-h;
    ap=wmm_matrices(xp,p); am=wmm_matrices(xm,p);
    dM(:,:,l)=(ap.M-am.M)/(2*h);
   end
   qd=m.qdot_mount; Cch=zeros(7);
   for ii=1:7, for jj=1:7, for kk=1:7
     Cch(ii,jj)=Cch(ii,jj)+.5*(dM(ii,jj,kk)+dM(ii,kk,jj)-dM(jj,kk,ii))*qd(kk);
   end, end, end
   deriv(idx,j,:)=[res((a.X-b.X)/(2*h)-m.dX,m.dX),...
     res((a.S-b.S)/(2*h)-m.dS,m.dS),res((a.J-b.J)/(2*h)-m.dJ,m.dJ),...
     res(Md-m.C-m.C',Md),res(Mnd-m.Cn-m.Cn',Mnd),res((Cch-m.C)*qd,m.C*qd)];
  end
 end
end
% Independent symbolic identities reproduced as numeric checks in Owner MATLAB.
p=wmm_config; m=wmm_matrices(p.x0,p); pp=p; pp.B=2*p.B; pp.h=p.B; old=wmm_matrices(p.x0,pp);
expected=[zeros(1,4);p.r/4,-p.r/4,0,0;-p.r/4,p.r/4,0,0];
assert(res(m.A*old.S-expected,expected)<=tolA && res(old.S'*old.E-eye(4),eye(4))<=tolA);
assert(res(m.S'*old.E-[1.5,-.5,0,0;-.5,1.5,0,0;0,0,1,0;0,0,0,1],eye(4))<=tolA);
f=wmm_task_forms(p.x0,zeros(4,1),p,zeros(4,1)); mix=max(abs(f.Mmix-f.Mmix'),[],'all');
assert(mix>1 && abs(mix-1.8053616961367487)<1e-10);
% Save all regular-state results even if a numerical threshold fails.
save(fullfile(out,'regular_raw.mat'),'rows','cols','deriv','steps','states','torques','names','seeds','cartesian');
writetable(array2table(rows,'VariableNames',cols),fullfile(out,'regular_residuals.csv'));
regularPass=all(isfinite(rows(:)))&&all(rows(:,[1:5 7:13 16])<=tolA,'all')&&all(rows(:,[6 14 15])<=tolR,'all')&&all(rows(:,17:18)>0,'all')&&all(rows(:,19:20)==0,'all');
derivativePass=all(deriv<=tolD,'all');
edge=t002_r1_edges(out);
for cfg=1:3
 p=wmm_config(names{cfg}); x=p.x0; z=zeros(4,1); m=wmm_matrices(x,p);
 assert(isequal(wmm_reduced(x,z,p),zeros(9,1)));
 % Positive and negative independent actuator channels.
 for j=1:4
  for sg=[-1 1]
   u=z; u(j)=sg; dx=wmm_reduced(x,u,p); assert(res(m.Mn*dx(6:9)-u,u)<=tolR);
   assert(abs(m.qdot_mount'*m.E*u-x(6:9)'*u)<=tolA);
  end
 end
 [n,~,~]=wmm_truth(.37,x,z,p,'ZERO');
 [a,~,D]=wmm_truth(.37,x,z,p,'PAPER_OPPOSING');
 [b,~,L]=wmm_truth(.37,x,z,p,'LEGACY_PLUS');
 assert(isequal(D,-L)&&res(m.Mn*(a(6:9)-n(6:9))+D,D)<=tolR&&res(a+b-2*n,n)<=tolR);
 for q2=[0 pi]
  y=x; y(5)=q2; assert(all(isfinite(wmm_reduced(y,ones(4,1),p))));
  mustFail(@()wmm_task_forms(y,z,p,z),'WMM:SingularJ');
 end

end
p=wmm_config; x=p.x0;
for n={'B','d','m0'}
 q=p; q.(n{1})=0; mustFail(@()wmm_reduced(x,zeros(4,1),q),'WMM:Parameter');
end
mustFail(@()wmm_reduced(x,[NaN;0;0;0],p),'WMM:Input'); y=x; y(2)=Inf; mustFail(@()wmm_reduced(y,zeros(4,1),p),'WMM:State');
[ap,lg]=wmm_boundary([61;-61;60;-60],true); assert(isequal(ap,[60;-60;60;-60])&&isequal(lg.tau_log,ap));
assert(isequal(wmm_boundary([61;-61;60;-60],false),[61;-61;60;-60]));
stableRegular=all(cellfun(@(a)all(a.forms.pass([1 3 4 5]))&&a.forms.qr_reconstruction<=tolA&&a.forms.qr_orthogonality<=tolA,cartesian));
assert(regularPass&&derivativePass&&stableRegular&&edge.gate,'T002:Gate','See saved regular_raw.mat and edge_raw.mat.');
report=struct('edge',edge,'regular_fixtures',300,'max_regular',max(rows,[],1),'min_eigenvalues',min(rows(:,17:18),[],1),...
 'max_derivative_by_step',squeeze(max(deriv,[],1)),'columns',{cols},'mixed_asymmetry',mix,'status','PASS');
end
function y=res(a,b)
y=norm(a,'fro')/max(1,norm(b,'fro'));
end
function mustFail(f,id)
try, f(); catch E, assert(strcmp(E.identifier,id),'T002:UnexpectedError','%s',E.identifier); return; end
error('T002:ExpectedFailure','Expected %s',id);
end

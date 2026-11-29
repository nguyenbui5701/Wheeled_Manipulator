function g=n0_fast_graph(p,cfg)
% FAST-A: symbolic discrete nominal graph; build once, no truth inputs.
assert(isequal(p,wmm_config('PAPER_FULLTRACK'))&&isequal(cfg,n0_config()));
import casadi.*
clock=tic; x=SX.sym('x',9,1); u=SX.sym('u',4,1);
[dx,X,dX,Mn]=mount(x,u,p);
rhs=Function('fast_rhs',{x,u},{dx,X,dX,Mn});
[k1,~,~,m1]=rhs(x,u); x2=x+cfg.hPred*k1/2;
[k2,~,~,m2]=rhs(x2,u); x3=x+cfg.hPred*k2/2;
[k3,~,~,m3]=rhs(x3,u); x4=x+cfg.hPred*k3;
[k4,~,~,m4]=rhs(x4,u); y=x+cfg.hPred/6*(k1+2*k2+2*k3+k4);
step=Function('fast_step',{x,u},{y,[reshape(m1,16,1),reshape(m2,16,1),reshape(m3,16,1),reshape(m4,16,1)],[x,x2,x3,x4,k1,k2,k3,k4,y]});
% Output-only node map, including mass guard, no acceleration solve required.
obs=Function('fast_obs',{x},{X,dX,Mn});
z=MX.sym('z',80,1); x0=MX.sym('x0',9,1); up=MX.sym('up',4,1);
ref=MX.sym('ref',4,21); dref=MX.sym('dref',4,21); kb=MX.sym('kb',4,21);
U=reshape(z,4,20); state=x0; cur=x0; J=0; last=up; E=[]; Xs=[]; Vs=[]; masses={}; finiteParts={};
for j=1:21
 [xx,vv,mm]=obs(cur); Xs=[Xs,xx]; Vs=[Vs,vv]; %#ok<AGROW>
 masses{end+1}=reshape(mm,16,1); e=xx-ref(:,j); ev=vv-dref(:,j); E=[E,e];
 if j<=20
  uu=U(:,j); du=(uu-last)/cfg.Ts;
  J=J+cfg.Ts*(e'*cfg.Qp*e+ev'*cfg.Qv*ev+uu'*cfg.Ru*uu+du'*cfg.Rd*du); last=uu;
  for k=1:5
   [cur,mm,ff]=step(cur,uu); masses{end+1}=mm; finiteParts{end+1}=ff;
  end
  state=[state,cur];
 else, J=J+e'*cfg.P*e; end
end
c=[reshape(E(:,2:end)-kb(:,2:end),160/2,1);reshape(-E(:,2:end)-kb(:,2:end),160/2,1)];
% CasADi dc/dz = 160x80; MATLAB fmincon GC = transpose, dense.
grad=gradient(J,z); jac=jacobian(c,z);
F=Function('fast_rollout_ad',{z,x0,up,ref,dref,kb},{J,c,grad,jac,state,Xs,Vs,horzcat(masses{:}),horzcat(finiteParts{:})});
g=struct('id','N0_FAST_A_AD_SQP_V1','p',p,'cfg',cfg,'rhs',rhs,'step',step,'eval',F,'build_s',toc(clock));
end
function [dx,X,dX,Mn]=mount(x,u,p)
% Exact translation of wmm_matrices + nominal wmm_rhs. No D, no gravity.
import casadi.*
a=x(3); b=x(4); c=x(5); nu=x(6:9);
e=@(z)[cos(z);sin(z)]; n=@(z)[-sin(z);cos(z)];
g=eye(7); F=[eye(2),zeros(2,5)]; v=p.r*(nu(1)+nu(2))/2; om=p.r*(nu(1)-nu(2))/p.B;
sgn=[1,-1]; w=[1,1];
S=SX.zeros(7,4); S(1:2,1:2)=p.r/2*e(a)*w+p.d*p.r/p.B*n(a)*sgn;
S(3,1:2)=p.r/p.B*sgn; S(4,3)=1; S(5,4)=1; S(6,1)=1; S(7,2)=1;
Sd=SX.zeros(7,4); Sd(1:2,1:2)=om*(p.r/2*n(a)*w-p.d*p.r/p.B*e(a)*sgn);
E=SX.zeros(7,4); E(1:2,1:2)=e(a)/p.r*w; E(3,1:2)=p.h/p.r*sgn; E(4,3)=1; E(5,4)=1;
g0=g(3,:); g1=g0+g(4,:); g2=g1+g(5,:);
H0=F-p.d*n(a)*g0; D0=p.d*om*e(a)*g0;
HR=H0+p.h*n(a+pi/2)*g0; DR=D0-p.h*om*e(a+pi/2)*g0;
HL=H0-p.h*n(a+pi/2)*g0; DL=D0+p.h*om*e(a+pi/2)*g0;
H1=F+p.l11*n(a+b)*g1; D1=-p.l11*(om+nu(3))*e(a+b)*g1;
H2=F+p.l1*n(a+b)*g1+p.l22*n(a+b+c)*g2;
D2=-p.l1*(om+nu(3))*e(a+b)*g1-p.l22*(om+nu(3)+nu(4))*e(a+b+c)*g2;
H={H0,HR,HL,H1,H2}; Hd={D0,DR,DL,D1,D2}; mass=[p.m0,p.mw,p.mw,p.m1,p.m2];
M=SX.zeros(7,7); C=SX.zeros(7,7);
for k=1:5, M=M+mass(k)*(H{k}'*H{k}); C=C+mass(k)*(H{k}'*Hd{k}); end
M=M+p.I0*(g0'*g0)+p.I1*(g1'*g1)+p.I2*(g2'*g2)+p.Iw*(g(6,:)'*g(6,:)+g(7,:)'*g(7,:));
He=F+p.l1*n(a+b)*g1+p.l2*n(a+b+c)*g2;
J=[He;F]*S; pm=x(1:2)+p.d*e(a);
X=[pm+p.l1*e(a+b)+p.l2*e(a+b+c);pm]; dX=J*nu;
Mn=S'*M*S; Cn=S'*(M*Sd+C*S); En=S'*E;
dx=[v*e(a);om;nu(3:4);casadi.solve(Mn,En*u-Cn*nu)];
end

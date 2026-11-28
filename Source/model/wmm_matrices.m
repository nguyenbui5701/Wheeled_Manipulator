function m=wmm_matrices(x,p)
% Pure mount-coordinate matrices from body Jacobians and kinetic energy.
% x is axle-center state [xc yc phi q1 q2 nuR nuL nu1 nu2]'.
wmm_validate(p);
assert(isnumeric(x)&&isreal(x)&&isequal(size(x),[9 1])&&all(isfinite(x)),'WMM:State','Invalid state.');
a=x(3); b=x(4); c=x(5); nu=x(6:9);
e=@(z)[cos(z);sin(z)]; n=@(z)[-sin(z);cos(z)];
g=eye(7); F=[eye(2),zeros(2,5)];
v=p.r*(nu(1)+nu(2))/2; om=p.r*(nu(1)-nu(2))/p.B;
u=[1,-1]; w=[1,1];
S=zeros(7,4); S(1:2,1:2)=p.r/2*e(a)*w+p.d*p.r/p.B*n(a)*u;
S(3,1:2)=p.r/p.B*u; S(4,3)=1; S(5,4)=1; S(6,1)=1; S(7,2)=1;
Sd=zeros(7,4); Sd(1:2,1:2)=om*(p.r/2*n(a)*w-p.d*p.r/p.B*e(a)*u);
A=[-sin(a),cos(a),-p.d,0,0,0,0;...
 -cos(a),-sin(a),-p.h,0,0,p.r,0;...
 -cos(a),-sin(a),p.h,0,0,0,p.r];
E=zeros(7,4); E(1:2,1:2)=e(a)/p.r*w; E(3,1:2)=p.h/p.r*u; E(4,3)=1; E(5,4)=1;
Ed=g(:,[6 7 4 5]);
g0=g(3,:); g1=g0+g(4,:); g2=g1+g(5,:);
H0=F-p.d*n(a)*g0; D0=p.d*om*e(a)*g0;
HR=H0+p.h*n(a+pi/2)*g0; DR=D0-p.h*om*e(a+pi/2)*g0;
HL=H0-p.h*n(a+pi/2)*g0; DL=D0+p.h*om*e(a+pi/2)*g0;
H1=F+p.l11*n(a+b)*g1; D1=-p.l11*(om+nu(3))*e(a+b)*g1;
H2=F+p.l1*n(a+b)*g1+p.l22*n(a+b+c)*g2;
D2=-p.l1*(om+nu(3))*e(a+b)*g1-p.l22*(om+nu(3)+nu(4))*e(a+b+c)*g2;
H={H0,HR,HL,H1,H2}; Hd={D0,DR,DL,D1,D2}; mass=[p.m0,p.mw,p.mw,p.m1,p.m2];
M=zeros(7); C=zeros(7);
for k=1:5
 M=M+mass(k)*(H{k}'*H{k}); C=C+mass(k)*(H{k}'*Hd{k});
end
M=M+p.I0*(g0'*g0)+p.I1*(g1'*g1)+p.I2*(g2'*g2)+p.Iw*(g(6,:)'*g(6,:)+g(7,:)'*g(7,:));
% Constant angular Jacobians, hence no extra angular Coriolis terms.
He=F+p.l1*n(a+b)*g1+p.l2*n(a+b+c)*g2;
De=-p.l1*(om+nu(3))*e(a+b)*g1-p.l2*(om+nu(3)+nu(4))*e(a+b+c)*g2;
HX=[He;F]; dHX=[De;zeros(2,7)];
J=HX*S; Jd=dHX*S+HX*Sd;
pm=x(1:2)+p.d*e(a); X=[pm+p.l1*e(a+b)+p.l2*e(a+b+c);pm];
Mn=S'*M*S; Cn=S'*(M*Sd+C*S);
m=struct('A',A,'S',S,'dS',Sd,'E',E,'E_direct',Ed,'M',M,'C',C,'J',J,'dJ',Jd,...
 'Mn',Mn,'Cn',Cn,'En',S'*E,'X',X,'dX',J*nu,'qdot_mount',S*nu,...
 'position_rate',[v*e(a);om;nu(3:4)],'energy',.5*nu'*Mn*nu);
end

function [dx,X,V,M,C,J]=t004_oracle(x,u,p)
% Independent reduced body maps at axle center; no wmm_matrices or wmm_rhs.
a=x(3); b=x(4); c=x(5); nu=x(6:9);
e=@(q)[cos(q);sin(q)]; n=@(q)[-sin(q);cos(q)];
w=p.r/p.B*[1 -1 0 0]; w1=w+[0 0 1 0]; w2=w1+[0 0 0 1]; v=p.r/2*[1 1 0 0]; om=w*nu;
V0=e(a)*v; Vd=n(a)*om*v; Hm=V0+p.d*n(a)*w; Hmd=Vd-p.d*e(a)*om*w;
H={V0,V0-p.h*e(a)*w,V0+p.h*e(a)*w,Hm+p.l11*n(a+b)*w1,Hm+p.l1*n(a+b)*w1+p.l22*n(a+b+c)*w2};
Hd={Vd,Vd-p.h*n(a)*om*w,Vd+p.h*n(a)*om*w,Hmd-p.l11*e(a+b)*(w1*nu)*w1,Hmd-p.l1*e(a+b)*(w1*nu)*w1-p.l22*e(a+b+c)*(w2*nu)*w2};
mass=[p.m0 p.mw p.mw p.m1 p.m2]; M=diag([p.Iw p.Iw 0 0])+p.I0*w'*w+p.I1*w1'*w1+p.I2*w2'*w2; C=zeros(4);
for k=1:5, M=M+mass(k)*H{k}'*H{k}; C=C+mass(k)*H{k}'*Hd{k}; end
pm=x(1:2)+p.d*e(a); X=[pm+p.l1*e(a+b)+p.l2*e(a+b+c);pm];
J=[Hm+p.l1*n(a+b)*w1+p.l2*n(a+b+c)*w2;Hm]; V=J*nu;
dx=[V0*nu;om;nu(3:4);M\(u-C*nu)];
end

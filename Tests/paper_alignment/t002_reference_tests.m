function result=t002_reference_tests()
s=t002_paper_settings(); p=wmm_config;
assert(p.B==.182&&p.h==.091&&p.d==.1&&isequal(p.x0,[0;0;0;pi/3;-pi/3;zeros(4,1)]));
assert(isequal([p.m0 p.m1 p.m2 p.mw p.l1 p.l2 p.r p.I0 p.I1 p.I2 p.Iw],[17.25 2.56 1.07 .159 .514 .362 .0508 .297 .148 .0228 .0002]));
assert(all(s.k1==50)&&all(s.k2==5)&&all(s.width==1.1)&&all(s.eta==1)&&isequal(s.centers,-6:.5:6)&&s.cap==60&&s.horizon==50);
err=zeros(3,2);
for k=1:3
 h=[1e-4 1e-5 1e-6]; h=h(k);
 for t=[.1 .37 1.2 10]
  [X,dX,ddX]=wmm_reference(t); xp=wmm_reference(t+h); xm=wmm_reference(t-h);
  [~,dp]=wmm_reference(t+h); [~,dm]=wmm_reference(t-h);
  err(k,1)=max(err(k,1),norm((xp-xm)/(2*h)-dX,inf)); err(k,2)=max(err(k,2),norm((dp-dm)/(2*h)-ddX,inf));
  [kb,kd,kdd]=wmm_bound(t); [bp,bpd]=wmm_bound(t+h); [bm,bmd]=wmm_bound(t-h);
  assert(all(kb>0)&&norm((bp-bm)/(2*h)-kd,inf)<=1e-6&&norm((bpd-bmd)/(2*h)-kdd,inf)<=1e-6);
 end
end
assert(all(err<=1e-6,'all'));
result=struct('status','PASS','reference_residual',err);
end

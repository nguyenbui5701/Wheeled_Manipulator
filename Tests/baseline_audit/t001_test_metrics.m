function t001_test_metrics(owner)
% Execute separately on Owner MATLAB; no simulation. Original hash pre/post.
before=t001_inventory(owner);
t=(0:100)'*.01; T=1;
Xd=[.2*t+.65,-.1*sin(.2*pi*t)+.75,.2*t+.4,.1+zeros(size(t))];
d=[.2+zeros(size(t)),-.02*pi*cos(.2*pi*t),.2+zeros(size(t)),zeros(size(t))];
e=.25*ones(size(Xd)); kb=.5*ones(size(Xd)); u=2*ones(size(Xd));
m=t001_metrics(t,Xd+e,d,Xd,d,kb,u,T);
assert(abs(m.raw.E2-.25)<1e-12 && abs(m.raw.U2-16)<1e-12);
assert(abs(m.raw.J-126.6)<1e-10 && abs(m.raw.RMSE_vector-.5)<1e-12 && abs(m.raw.RMSE_aggregate-.25)<1e-12);
assert(all(abs(m.raw.IAE-.25)<1e-12)&&all(abs(m.raw.ITAE-.125)<1e-12));
assert(m.DU2_control_grid==0 && ~m.raw.BLF_violation);
% Exactly representable equality, e=0.5 for x_m at t=0; use computed error for exact equality.
X=Xd+e; b=abs(X-Xd); m=t001_metrics(t,X,d,Xd,d,b,u,T); assert(m.raw.BLF_violation);
% Non-grid raw spike, absent after interpolation to the common grid.
tt=sort([t;.005]); q=interp1(t,Xd,tt); v=interp1(t,d,tt); k=.5*ones(size(q));
z=zeros(size(q)); z(tt==.005,1)=61;
m=t001_metrics(tt,q,v,q,v,k,z,T);
assert(m.raw.torque_peak==61 && m.grid.torque_peak==0);
mustFail(@()t001_metrics(t(1:end-1),Xd(1:end-1,:),d(1:end-1,:),Xd(1:end-1,:),d(1:end-1,:),kb(1:end-1,:),u(1:end-1,:),T),'T001:Horizon');
mustFail(@()t001_metrics(t,Xd,d,Xd,d,kb,[],T),'T001:Dimensions');
mustFail(@()t001_metrics(t,Xd,d,Xd,d,kb,u(:,1:3),T),'T001:Dimensions');
mustFail(@()t001_metrics([t(1:2);t(2:end)],Xd,d,Xd,d,kb,u,T),'T001:Horizon');
after=t001_inventory(owner); assert(isequal(before,after),'T001:Integrity','Originals changed.');
disp('T001_METRIC_TOY_TESTS_PASS');
end
function mustFail(f,id)
try, f(); catch ME, assert(strcmp(ME.identifier,id),'Unexpected error: %s',ME.identifier); return; end
error('T001:ExpectedFailure','Expected %s',id);
end

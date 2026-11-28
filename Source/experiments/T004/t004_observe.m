function a=t004_observe(t,x,p)
m=wmm_matrices(x,p); [~,flag]=chol(m.Mn); assert(flag==0&&norm(m.Mn-m.Mn','fro')<=1e-10*max(1,norm(m.Mn,'fro')),'T004:Mass','Invalid inertia');
[Xd,dXd]=wmm_reference(t); kb=wmm_bound(t);
a=struct('t',t,'x',x,'X',m.X,'dX',m.dX,'Xd',Xd,'dXd',dXd,'kb',kb,'e',m.X-Xd,'ev',m.dX-dXd);
a.margin=kb-abs(a.e); assert(all(isfinite([x;a.e;a.ev;a.margin])),'T004:Observation','Nonfinite observation');
end

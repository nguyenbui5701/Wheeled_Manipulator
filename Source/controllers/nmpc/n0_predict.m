function pred=n0_predict(tk,x,z,p,cfg)
% Pure nominal prediction; optimizer candidates need not satisfy output constraints.
assert(isequal(cfg,n0_config())&&isequal(p,wmm_config('PAPER_FULLTRACK')),'N0:Config','Frozen configuration required');
assert(isnumeric(tk)&&isscalar(tk)&&isreal(tk)&&isfinite(tk)&&tk>=0,'N0:Time','Invalid time');
assert(isnumeric(z)&&isreal(z)&&isequal(size(z),[80 1])&&all(isfinite(z)),'N0:Decision','Invalid decision');
assert(isnumeric(x)&&isreal(x)&&isequal(size(x),[9 1])&&all(isfinite(x)),'N0:State','Invalid state');
U=reshape(z,4,cfg.Np); pred=struct('t',tk+(0:cfg.Np)*cfg.Ts,'U',U,'state',zeros(9,21),...
 'X',zeros(4,21),'dX',zeros(4,21),'Xd',zeros(4,21),'dXd',zeros(4,21),'kb',zeros(4,21));
for j=1:21
 pred.state(:,j)=x; m=wmm_matrices(x,p);
 [~,flag]=chol(m.Mn); assert(flag==0&&norm(m.Mn-m.Mn','fro')<=1e-10*max(1,norm(m.Mn,'fro')),'N0:Mass','Invalid inertia');
 pred.X(:,j)=m.X; pred.dX(:,j)=m.dX;
 [pred.Xd(:,j),pred.dXd(:,j)]=wmm_reference(pred.t(j));
 pred.kb(:,j)=wmm_bound(pred.t(j));
 if j<=20, for s=1:5, x=wmm_step(x,U(:,j),p,cfg.hPred); end; end
end
pred.e=pred.X-pred.Xd; pred.ev=pred.dX-pred.dXd; pred.margin=pred.kb-abs(pred.e);
assert(all(isfinite([pred.state(:);pred.e(:);pred.ev(:);pred.margin(:)])),'N0:Prediction','Nonfinite prediction');
end

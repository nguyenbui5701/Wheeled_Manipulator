function f=wmm_task_forms(x,u,p,D)
% Regular diagnostic only. Production reduced dynamics does not call this.
[dx,m]=wmm_rhs(x,u,p,D);
assert(rcond(m.J)>1e-10,'WMM:SingularJ','Task Jacobian ill-conditioned.');
T=m.S/m.J; Td=m.dS/m.J-T*m.dJ/m.J;
K=m.M*Td+m.C*T;
f.Mmix=m.S'*m.M*T; f.Cmix=m.S'*K;
f.Mx=T'*m.M*T; f.Cx=T'*K; f.Ex=T'*m.E;
f.Xdd_reduced=m.J*dx(6:9)+m.dJ*x(6:9);
f.Xdd_mixed=f.Mmix\(m.En*u-D-f.Cmix*m.dX);
f.Xdd_congruent=f.Mx\(f.Ex*u-(m.J'\D)-f.Cx*m.dX);
f.T=T; f.dT=Td;
end

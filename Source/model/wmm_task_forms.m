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
% Independent Cartesian diagnostics: no reduced acceleration on either RHS.
[L,flag]=chol(m.M,'lower'); assert(flag==0,'WMM:Mass','Full inertia not SPD.');
F=L'*T; [Q,R]=qr(F,0);
g=m.E*u-m.E_direct*D;
b=T'*g-f.Cx*m.dX;
f.Xdd_unshifted_normal_rhs=R\(R'\b); % preserve cancellation-sensitive variant
f.Xdd_unshifted=R\(Q'*(L\(g-K*m.dX)));
force=g-m.M*m.dS*x(6:9)-m.C*m.S*x(6:9);
f.Xdd_shifted=R\(Q'*(L\force))+m.dJ*x(6:9);
f.T=T; f.dT=Td;
f.condition=[cond(m.J),cond(f.Mx),cond(R),rcond(m.J)];
f.qr_reconstruction=norm(Q*R-F,'fro')/max(1,norm(F,'fro'));
f.qr_orthogonality=norm(Q'*Q-eye(4),'fro')/2;
f.rhs=b;
f.backward=zeros(1,5);
f.forward=zeros(1,5);
ys=[f.Xdd_congruent,f.Xdd_unshifted_normal_rhs,f.Xdd_unshifted,f.Xdd_shifted,f.Xdd_mixed];
for k=1:5
 y=ys(:,k); num=norm(f.Mx*y-b); den=norm(f.Mx,2)*norm(y)+norm(b);
 if den==0, f.backward(k)=0; if num~=0, f.backward(k)=Inf; end
 else, f.backward(k)=num/den; end
 f.forward(k)=norm(y-f.Xdd_reduced)/max(1,norm(f.Xdd_reduced));
end
f.finite=all(isfinite(ys),1)&isfinite(f.forward)&isfinite(f.backward);
f.pass=f.finite & f.forward<=1e-7;
end

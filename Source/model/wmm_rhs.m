function [dx,m]=wmm_rhs(x,u,p,D)
% D is explicitly supplied opposing reduced torque (Nm), not Cartesian force.
for a={u,D}
 v=a{1}; assert(isnumeric(v)&&isreal(v)&&isequal(size(v),[4 1])&&all(isfinite(v)),'WMM:Input','Invalid torque.');
end
m=wmm_matrices(x,p);
[~,flag]=chol(m.Mn);
assert(flag==0 && norm(m.Mn-m.Mn','fro')<=1e-10*max(1,norm(m.Mn,'fro')),'WMM:Mass','Invalid reduced inertia.');
dx=[m.position_rate;m.Mn\(m.En*u-m.Cn*x(6:9)-D)];
assert(all(isfinite(dx)),'WMM:Solve','Nonfinite acceleration.');
end

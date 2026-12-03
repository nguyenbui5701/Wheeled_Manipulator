function [v,a]=n0_verify_solution(z,fval,exitflag,reported,tk,x,uPrev,p,cfg)
% Independent assembly of scalar cost and constraints; same frozen physical predictor.
v=struct('accepted',false,'status','HOLD','cost',[],'reported_cost',[],'max_c',[],'reported_residual',[],'recomputed_residual',[],'cost_error',[],'residual_error',[]); a=[];
if ~isnumeric(exitflag)||~isreal(exitflag)||~isscalar(exitflag)||~isfinite(exitflag)||exitflag<=0, v.status='EXITFLAG'; return; end
if ~isnumeric(z)||~isreal(z)||~isequal(size(z),[80 1])||~all(isfinite(z)), v.status='DECISION'; return; end
if any(abs(z)>60), v.status='TORQUE_BOUND'; return; end
if ~isnumeric(fval)||~isreal(fval)||~isscalar(fval)||~isfinite(fval)||~isnumeric(reported)||~isreal(reported)||~isscalar(reported)||~isfinite(reported)||reported<0, v.status='SOLVER_REPORT'; return; end
n0_admission(tk,x,uPrev,p,cfg);
a=n0_predict(tk,x,z,p,cfg); J=0; last=uPrev; c=zeros(160,1);
for j=1:20
 e=a.X(:,j)-wmm_reference(a.t(j)); [~,dr]=wmm_reference(a.t(j));
 ev=a.dX(:,j)-dr; u=z(4*j-3:4*j); du=(u-last)/.05;
 J=J+.05*(500*(e'*e)+10*(ev'*ev)+.1*(u'*u)+.001*(du'*du)); last=u;
 k=4*j-3:4*j; en=a.X(:,j+1)-wmm_reference(a.t(j+1)); kb=wmm_bound(a.t(j+1));
 c(k)=en-kb; c(k+80)=-en-kb;
end
en=a.X(:,21)-wmm_reference(a.t(21)); J=J+500*(en'*en);
v.cost=J; v.reported_cost=fval; v.max_c=max(c); v.reported_residual=reported; v.recomputed_residual=max([0;c;abs(z)-60]);
v.cost_error=abs(J-fval)/max([1 abs(J) abs(fval)]);
v.residual_error=abs(v.recomputed_residual-reported)/max([1 v.recomputed_residual reported]);
if ~all(isfinite([J;c])), v.status='NONFINITE'; return; end
if any(c>0), v.status='PREDICTION_INFEASIBLE'; return; end
if v.cost_error>cfg.algebraTolerance||v.residual_error>cfg.algebraTolerance, v.status='SOLVER_MISMATCH'; return; end
v.accepted=true; v.status='ACCEPTED';
end

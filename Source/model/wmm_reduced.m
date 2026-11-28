function [dx,m]=wmm_reduced(x,u,p)
% Nominal prediction: physical torque supplied by caller, no hidden clip or disturbance.
[dx,m]=wmm_rhs(x,u,p,zeros(4,1));
end

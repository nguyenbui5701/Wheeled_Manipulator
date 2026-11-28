function [dx,m,D]=wmm_truth(t,x,u,p,mode)
assert(isscalar(t)&&isreal(t)&&isfinite(t),'WMM:Time','Invalid time.');
d=[2*sin(3*t);2*cos(3*t);5*sin(1.5*t)-5;5*cos(1.5*t)+5];
switch mode
 case 'PAPER_OPPOSING', D=d;
 case 'LEGACY_PLUS', D=-d;
 case 'ZERO', D=zeros(4,1);
 otherwise, error('WMM:Disturbance','Unknown sign mode.');
end
[dx,m]=wmm_rhs(x,u,p,D);
end

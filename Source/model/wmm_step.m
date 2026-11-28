function y=wmm_step(x,u,p,dt)
% Nominal RK4, zero-order held physical torque.
assert(isnumeric(dt)&&isscalar(dt)&&isreal(dt)&&isfinite(dt)&&dt>0,'WMM:Step','Invalid step.');
k1=wmm_reduced(x,u,p); k2=wmm_reduced(x+dt*k1/2,u,p);
k3=wmm_reduced(x+dt*k2/2,u,p); k4=wmm_reduced(x+dt*k3,u,p);
y=x+dt/6*(k1+2*k2+2*k3+k4);
assert(all(isfinite(y)),'WMM:Step','Nonfinite next state.');
end

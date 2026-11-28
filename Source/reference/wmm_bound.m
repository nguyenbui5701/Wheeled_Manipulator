function [kb,dkb,ddkb]=wmm_bound(t)
assert(isnumeric(t)&&isscalar(t)&&isreal(t)&&isfinite(t)&&t>=0,'WMM:Time','Nonnegative finite time required.');
kb=(.4*exp(-2*t)+.1)*ones(4,1);
dkb=-.8*exp(-2*t)*ones(4,1); ddkb=1.6*exp(-2*t)*ones(4,1);
end

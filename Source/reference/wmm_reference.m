function [X,dX,ddX]=wmm_reference(t)
assert(isnumeric(t)&&isscalar(t)&&isreal(t)&&isfinite(t),'WMM:Time','Scalar finite time required.');
X=[.2*t+.65;-.1*sin(.2*pi*t)+.75;.2*t+.4;.1];
dX=[.2;-.02*pi*cos(.2*pi*t);.2;0];
ddX=[0;.004*pi^2*sin(.2*pi*t);0;0];
end

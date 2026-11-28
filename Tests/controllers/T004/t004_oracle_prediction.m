function [A,J,c]=t004_oracle_prediction(tk,x,z,up,p)
% Separate scalar cost assembly, direct body-map RK4 and analytic reference.
A=zeros(9,21); J=0; c=zeros(160,1); ulast=up;
for j=0:20
 t=tk+.05*j; A(:,j+1)=x; [~,X,V]=t004_oracle(x,zeros(4,1),p);
 ref=[.2*t+.65;.75-.1*sin(.2*pi*t);.2*t+.4;.1];
 rv=[.2;-.02*pi*cos(.2*pi*t);.2;0]; e=X-ref; ev=V-rv; kb=.4*exp(-2*t)+.1;
 if j>0, ix=4*j-3:4*j; c(ix)=e-kb; c(ix+80)=-e-kb; end
 if j==20, J=J+500*sum(e.^2); break; end
 u=z(4*j+1:4*j+4); J=J+.05*(500*sum(e.^2)+10*sum(ev.^2)+.1*sum(u.^2)+.001*sum(((u-ulast)/.05).^2)); ulast=u;
 for i=1:5
  k1=t004_oracle(x,u,p); k2=t004_oracle(x+.005*k1,u,p); k3=t004_oracle(x+.005*k2,u,p); k4=t004_oracle(x+.01*k3,u,p);
  x=x+.01*(k1+2*k2+2*k3+k4)/6;
 end
end
end

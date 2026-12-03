function [c,ceq]=n0_constraints(z,tk,x,p,cfg)
a=n0_predict(tk,x,z,p,cfg); e=a.e(:,2:end); kb=a.kb(:,2:end);
c=[reshape(e-kb,80,1);reshape(-e-kb,80,1)]; ceq=[];
end

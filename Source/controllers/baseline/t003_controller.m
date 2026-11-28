function [tau,Wdot,d]=t003_controller(t,x,W,p,ID)
% Pure measured-state controller. No truth D or acceleration, no torque clipping.
assert(ischar(ID)&&any(strcmp(ID,{'B0','B1','B2','B3'})),'T003:ID','Invalid baseline ID.');
assert(isnumeric(t)&&isreal(t)&&isscalar(t)&&isfinite(t)&&t>=0,'T003:Input','Invalid time.');
assert(isnumeric(x)&&isreal(x)&&isequal(size(x),[9 1])&&all(isfinite(x)),'T003:Input','Invalid state.');
assert(isequal(p,wmm_config('PAPER_FULLTRACK')),'T003:Config','Frozen nominal configuration required.');
blf=any(strcmp(ID,{'B1','B3'})); nn=any(strcmp(ID,{'B2','B3'}));
if nn
    assert(isnumeric(W)&&isreal(W)&&isequal(size(W),[25 4])&&all(isfinite(W(:))),'T003:Weight','Invalid weights.');
else
    assert(isempty(W),'T003:Weight','No adaptive state for NN-off.');
end
m=wmm_matrices(x,p); rc=rcond(m.J);
assert(isfinite(rc)&&rc>1e-10,'T003:SingularJ','Task Jacobian ill-conditioned.');
[Xd,vd,ad]=wmm_reference(t); [kb,kd,kdd]=wmm_bound(t);
e=m.X-Xd; ev=m.dX-vd;
[alpha,adot,g]=t003_virtual(e,ev,vd,ad,kb,kd,kdd,blf);
z=m.dX-alpha;
T=m.S/m.J; Td=(m.dS-T*m.dJ)/m.J;
Mm=m.S'*m.M*T; Cm=m.S'*(m.M*Td+m.C*T);
assert(norm(m.En-eye(4),'fro')<=1e-10*2,'T003:Mapping','Physical torque map differs from identity.');
if nn
    [phi,F,Wdot]=t003_rbf(z,W);
else
    phi=zeros(0,4); F=zeros(4,1); Wdot=zeros(0,4);
end
tau=-g-5*Mm*z+Mm*adot+Cm*alpha+F;
assert(all(isfinite([tau;Wdot(:);Mm(:);Cm(:);z])),'T003:Finite','Nonfinite control.');
d=struct('X',m.X,'Xd',Xd,'dX',m.dX,'vd',vd,'e',e,'ev',ev,'kb',kb,...
    'alpha',alpha,'adot',adot,'z',z,'g',g,'phi',phi,'F',F,'rcondJ',rc,...
    'margin',kb-abs(e),'ratio',abs(e)./kb,'Mmix',Mm,'Cmix',Cm,'finite',true);
end

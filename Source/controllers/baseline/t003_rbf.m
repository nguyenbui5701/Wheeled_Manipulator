function [phi,force,Wdot]=t003_rbf(z,W)
% Eq14, Eq30: four uncoupled scalar networks, 25 centers each.
assert(isequal(size(z),[4 1])&&isreal(z)&&all(isfinite(z)),'T003:Input','Invalid RBF input.');
assert(isequal(size(W),[25 4])&&isreal(W)&&all(isfinite(W(:))),'T003:Weight','Invalid RBF weights.');
phi=exp(-((z.'-(-6:.5:6)')./1.1).^2);
force=sum(W.*phi,1)';
Wdot=-phi.*z.';
assert(all(isfinite([force;Wdot(:)])),'T003:Finite','Nonfinite RBF output.');
end

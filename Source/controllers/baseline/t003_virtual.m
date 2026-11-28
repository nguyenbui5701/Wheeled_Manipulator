function [alpha,adot,g]=t003_virtual(e,ev,vd,ad,kb,kd,kdd,blf)
% Eqs 16,17,21,42,43; strict domain before any division.
assert(all(isfinite([e;ev;vd;ad;kb;kd;kdd]))&&all(kb>0),'T003:Input','Invalid virtual-control input.');
if blf
    assert(all(abs(e)<kb),'T003:BLFDomain','Strict barrier interior required.');
    rho=kd./kb; drho=kdd./kb-rho.^2;
    g=e./(kb.^2-e.^2);
else
    rho=zeros(4,1); drho=rho; g=50*e;
end
alpha=vd-50*e+rho.*e;
adot=ad-50*ev+rho.*ev+drho.*e;
assert(all(isfinite([alpha;adot;g])),'T003:Finite','Nonfinite virtual control.');
end

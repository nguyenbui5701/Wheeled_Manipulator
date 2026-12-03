function n0_admission(tk,x,uPrev,p,cfg)
assert(isequal(cfg,n0_config())&&isequal(p,wmm_config('PAPER_FULLTRACK')),'N0:Config','Frozen configuration required');
assert(isscalar(tk)&&isnumeric(tk)&&isreal(tk)&&isfinite(tk)&&tk>=0,'N0:Time','Invalid time');
assert(isnumeric(uPrev)&&isreal(uPrev)&&isequal(size(uPrev),[4 1])&&all(isfinite(uPrev))&&all(abs(uPrev)<=60),'N0:PreviousTorque','Invalid previous applied torque');
[~,m]=wmm_reduced(x,uPrev,p);
assert(all(abs(m.X-wmm_reference(tk))<wmm_bound(tk)),'N0:InitialConstraint','Initial state not strictly interior');
end

function wmm_validate(p)
names={'B','h','d','r','m0','m1','m2','mw','l1','l2','l11','l22','I0','I1','I2','Iw'};
for k=1:numel(names)
 n=names{k};
 assert(isfield(p,n),'WMM:Parameter','Missing %s',n);
 v=p.(n);
 assert(isnumeric(v)&&isreal(v)&&isscalar(v)&&isfinite(v)&&v>0,'WMM:Parameter','Invalid %s',n);
end
assert(abs(p.B-2*p.h)<=1e-12*max(p.B,2*p.h),'WMM:Parameter','B must equal 2h.');
assert(p.l11<=p.l1&&p.l22<=p.l2,'WMM:Parameter','COM outside link.');
end

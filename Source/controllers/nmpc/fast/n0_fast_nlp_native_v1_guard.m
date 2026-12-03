function q=n0_fast_nlp_native_v1_guard(J,c,gr,jac,st,X,dX,mass,finiteParts)
% Same frozen n0_fast_cache numerical checks; add explicit real/full checks.
q=struct('J',full(J),'c',full(c),'grad',full(gr),'GC',full(jac)', 'state',full(st),'X',full(X),'dX',full(dX));
mass=full(mass); finiteParts=full(finiteParts);
assert(isequal(size(q.J),[1 1])&&isequal(size(q.c),[160 1])&&isequal(size(q.grad),[80 1])&&isequal(size(q.GC),[80 160])&&isequal(size(q.state),[9 21])&&isequal(size(q.X),[4 21])&&isequal(size(q.dX),[4 21]));
assert(isreal(mass)&&isreal(finiteParts)&&all(isfinite([q.J;q.c;q.grad;q.GC(:);q.state(:);q.X(:);q.dX(:);mass(:);finiteParts(:)])),'FAST:Nonfinite','Nonfinite graph evaluation');
assert(isequal(size(mass),[16 421])&&isequal(size(finiteParts),[9 900]));
assert(isreal(q.J)&&isreal(q.c)&&isreal(q.grad)&&isreal(q.GC)&&isreal(q.state)&&isreal(q.X)&&isreal(q.dX),'NATIVE:Complex','Complex graph output');
sym=mass-mass([1 5 9 13 2 6 10 14 3 7 11 15 4 8 12 16],:);
assert(all(sqrt(sum(sym.^2,1))<=1e-10*max(1,sqrt(sum(mass.^2,1)))),'FAST:Mass','Asymmetric mass');
for k=1:421
 [~,flag]=chol(reshape(mass(:,k),4,4)); assert(flag==0,'FAST:Mass','Non-SPD mass');
end
q.mass=mass; q.finiteParts=finiteParts;
end

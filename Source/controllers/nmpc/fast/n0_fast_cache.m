function api=n0_fast_cache(graph,tk,x,uPrev)
% Immutable context per solve. A single-entry EXACT cache (A-B-A => 3 misses).
p=graph.p; cfg=graph.cfg; n0_admission(tk,x,uPrev,p,cfg);
ts=tk+(0:20)*cfg.Ts; ref=zeros(4,21); dr=ref; kb=ref;
for j=1:21, [ref(:,j),dr(:,j)]=wmm_reference(ts(j)); kb(:,j)=wmm_bound(ts(j)); end
context=struct('tk',tk,'x',x,'uPrev',uPrev,'ref',ref,'dref',dr,'kb',kb);
key=[]; value=[]; counts=struct('requests',0,'hits',0,'misses',0,'rollouts',0,'objective_calls',0,'constraint_calls',0,'graph_eval_s',0,'guard_s',0,'objective_s',0,'constraint_s',0);
api=struct('objective',@objective,'constraints',@constraints,'evaluate',@evaluate,'stats',@stats,'context',context);
 function q=evaluate(z)
  assert(isa(z,'double')&&isreal(z)&&isequal(size(z),[80 1])&&all(isfinite(z)),'FAST:Decision','Invalid z');
  counts.requests=counts.requests+1;
  if ~isempty(key)&&isequal(typecast(key(:),'uint64'),typecast(z(:),'uint64'))
   counts.hits=counts.hits+1; q=value; return
  end
  counts.misses=counts.misses+1; key=[]; value=[];
  t=tic;
  [J,c,gr,jac,st,X,dX,mass,finiteParts]=graph.eval(z,x,uPrev,ref,dr,kb);
  counts.rollouts=counts.rollouts+1;
  q=struct('J',full(J),'c',full(c),'grad',full(gr),'GC',full(jac)', 'state',full(st),'X',full(X),'dX',full(dX));
  mass=full(mass); finiteParts=full(finiteParts); counts.graph_eval_s=counts.graph_eval_s+toc(t);
  t=tic;
  assert(isequal(size(q.J),[1 1])&&isequal(size(q.c),[160 1])&&isequal(size(q.grad),[80 1])&&isequal(size(q.GC),[80 160])&&isequal(size(q.state),[9 21])&&isequal(size(q.X),[4 21])&&isequal(size(q.dX),[4 21]));
  assert(isreal(mass)&&isreal(finiteParts)&&all(isfinite([q.J;q.c;q.grad;q.GC(:);q.state(:);q.X(:);q.dX(:);mass(:);finiteParts(:)])),'FAST:Nonfinite','Nonfinite graph evaluation');
  assert(isequal(size(mass),[16 421])&&isequal(size(finiteParts),[9 900]));
  % Original checks at all 21 output nodes and 400 RK4 RHS stages.
  % Vectorized symmetry guard followed by the SAME numerical chol for each mass.
  sym=mass-mass([1 5 9 13 2 6 10 14 3 7 11 15 4 8 12 16],:);
  assert(all(sqrt(sum(sym.^2,1))<=1e-10*max(1,sqrt(sum(mass.^2,1)))),'FAST:Mass','Asymmetric mass');
  for k=1:421
   [~,flag]=chol(reshape(mass(:,k),4,4)); assert(flag==0,'FAST:Mass','Non-SPD mass');
  end
  counts.guard_s=counts.guard_s+toc(t);
  key=z; value=q;
 end
 function [J,gr]=objective(z)
  t=tic; counts.objective_calls=counts.objective_calls+1; q=evaluate(z); J=q.J; gr=q.grad; counts.objective_s=counts.objective_s+toc(t);
 end
 function [c,ceq,GC,GCeq]=constraints(z)
  t=tic; counts.constraint_calls=counts.constraint_calls+1; q=evaluate(z); c=q.c; ceq=[]; GC=q.GC; GCeq=zeros(80,0); counts.constraint_s=counts.constraint_s+toc(t);
 end
 function q=stats(), q=counts; end
end

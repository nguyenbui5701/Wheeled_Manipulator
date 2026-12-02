function a=n0_fast_fwi_init(g,api,previous,caseID,emit,raw)
% Section42 deterministic restoration. No optimizer, no truth, no fallback.
clock=tic; assert(strcmp(g.id,'N0_FAST_A_AD_SQP_V1')&&any(strcmp(caseID,{'A','B'})));
z=n0_warm_start(previous); shape(z,[80 1]); assert(all(abs(z)<=60));
z0=z; prefix=['init_' caseID '_']; calls=0; rounds=0; scalar=0; finishing=false;
a=struct('backend','N0_FAST_A_AD_SQP_FWI_V1','graph_backend',g.id,'status','FWI_STOP','accepted',false,'z',[],'shift',z0,'requests',0,'svd_attempts',0,'scalar_attempts',0,'stats_before',api.stats());
try
 [q,merit]=evaluate(z,0,0); a.initial=merit;
 if merit.violations>0&&strcmp(caseID,'A')
  a.status='FWI_A_PASSTHROUGH_HOLD'; finish(); return
 end
 for round=1:8
  if merit.violations==0, break; end
  V=find(q.c>0); F=find(abs(z)<60); assert(~isempty(V));
  if isempty(F), a.status='FWI_EMPTY_FREE_HOLD'; finish(); return; end
  A=q.GC'; B=A(V,F); b=q.c(V); assert(all(isfinite(B(:)))&&all(isfinite(b)));
  rounds=rounds+1;
  emit(sprintf('%ssvd_%02d_intent.json',prefix,round),struct('round',round,'V',V,'F',F));
  [U,S,W]=svd(B,'econ'); k=min(size(B)); sigma=diag(S(1:k,1:k)); % safe for wide and 1-row B
  shape(sigma,[k 1]); assert(all(isfinite(U(:)))&&all(isfinite(W(:)))&&all(sigma>=0));
  sm=max(sigma); lambda=max(1e-8,1e-3*sm);
  if sm==0
   emit(sprintf('%ssvd_%02d_done.json',prefix,round),struct('sigma',sigma,'lambda',lambda,'status','ZERO_SPECTRUM'));
   a.status='FWI_ZERO_SPECTRUM_HOLD'; finish(); return
  end
  d=zeros(80,1); d(F)=-W(:,1:k)*((sigma./(sigma.^2+lambda^2)).*(U(:,1:k)'*b));
  shape(d,[80 1]); dn=norm(d,inf); if dn>0, d=d*min(1,20/dn); end
  slope=b'*(B*d(F)); assert(isfinite(slope),'FWI:NonfiniteSlope','Nonfinite slope');
  if dn==0||slope>=0
   emit(sprintf('%ssvd_%02d_done.json',prefix,round),struct('sigma',sigma,'lambda',lambda,'direction',d,'slope',slope,'status','NON_DESCENT'));
   a.status='FWI_NON_DESCENT_HOLD'; finish(); return
  end
  pos=d>0; neg=d<0; alphaBox=min([(60-z(pos))./d(pos);(-60-z(neg))./d(neg);Inf]);
  assert(isfinite(alphaBox)&&alphaBox>0,'FWI:Box','Invalid alphaBox');
  alpha0=min(1,.99*alphaBox);
  emit(sprintf('%ssvd_%02d_done.json',prefix,round),struct('sigma',sigma,'lambda',lambda,'direction',d,'slope',slope,'alphaBox',alphaBox,'alpha0',alpha0,'merit',merit,'status','DIRECTION_READY'));
  took=false;
  steps=alpha0*[1 .5 .25 .125 .0625 .03125];
  for trial=1:6
   alpha=steps(trial); zt=z+alpha*d; name=sprintf('%strial_%02d_%02d.json',prefix,round,trial);
   if any(~isfinite(zt))
    emit(name,struct('round',round,'trial',trial,'alpha',alpha,'status','NONFINITE_STOP'));
    error('FWI:Trial','Nonfinite trial');
   end
   if any(abs(zt)>60)
    emit(name,struct('round',round,'trial',trial,'alpha',alpha,'z',zt,'status','BOX_REJECT_NO_GRAPH')); continue
   end
   [qt,mt]=evaluate(zt,round,trial);
   rhs=merit.phi+1e-4*alpha*slope; assert(isfinite(rhs));
   feasible=mt.violations==0;
   armijo=mt.phi<=rhs&&mt.v<=merit.v;
   took=feasible||armijo;
   emit(name,struct('round',round,'trial',trial,'alpha',alpha,'graph_request',calls,'merit',mt,'rhs',rhs,'feasible',feasible,'armijo',armijo,'accepted',took));
   if took, z=zt; q=qt; merit=mt; break; end
  end
  if ~took, a.status='FWI_LINESEARCH_HOLD'; finish(); return; end
 end
 if merit.violations>0, a.status='FWI_BUDGET_HOLD'; finish(); return; end
 assert(all(q.c<=0)&&all(abs(z)<=60));
 a.final=merit; a.distance_L2=norm(z-z0); a.distance_Linf=norm(z-z0,inf);
 ctx=api.context;
 scalar=scalar+1; emit([prefix 'scalar_intent.json'],struct('attempt',scalar,'z',z));
 p=n0_predict(ctx.tk,ctx.x,z,g.p,g.cfg);
 for n={'X','dX','state','Xd','dXd','kb','e','ev','margin'}
  if strcmp(n{1},'state'), shape(p.(n{1}),[9 21]); else, shape(p.(n{1}),[4 21]); end
 end
 U=reshape(z,4,20); du=diff([ctx.uPrev U],1,2)/.05;
 ep=p.e(:,1:20); vp=p.ev(:,1:20);
 terms=[.05*500*sum(ep(:).^2),.05*10*sum(vp(:).^2),.05*.1*sum(U(:).^2),.05*.001*sum(du(:).^2),500*sum(p.e(:,21).^2)];
 c=[reshape(p.e(:,2:end)-p.kb(:,2:end),80,1);reshape(-p.e(:,2:end)-p.kb(:,2:end),80,1)];
 errors=[discrep(q.J,sum(terms)),discrep(q.c,c),discrep(q.state,p.state),discrep(q.X,p.X),discrep(q.dX,p.dX),discrep(ctx.ref,p.Xd),discrep(ctx.dref,p.dXd),discrep(ctx.kb,p.kb),discrep(max([0;q.c;abs(z)-60]),max([0;c;abs(z)-60]))];
 rid=raw([prefix 'scalar.mat'],struct('prediction',p,'terms',terms,'c',c,'errors',errors,'z',z));
 pass=all(errors<=1e-10)&&all(c<=0)&&all(abs(z)<=60);
 emit([prefix 'scalar_done.json'],struct('raw',rid,'errors',errors,'pass',pass,'margin',min(p.margin(:,2:end),[],'all')));
 if ~pass, a.status='FWI_SCALAR_HOLD'; finish(); return; end
 a.status='FWI_RESTORED'; if rounds==0, a.status='FWI_PASSTHROUGH'; assert(isequal(typecast(z,'uint64'),typecast(z0,'uint64'))); end
 a.z=z; a.accepted=true; finish();
catch E
 if finishing, rethrow(E); end
 a.accepted=false; a.z=[]; a.status='FWI_STRUCTURAL_STOP';
 a.error=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack);
 finish();
end
 function [q,m]=evaluate(zz,rr,tt)
  shape(zz,[80 1]); assert(all(abs(zz)<=60)&&calls<49&&(~strcmp(caseID,'A')||calls==0));
  calls=calls+1; evalName=sprintf('%sg_%02d',prefix,calls); before=api.stats();
  emit([evalName '_intent.json'],struct('request',calls,'round',rr,'trial',tt,'z',zz,'before',before));
  q=api.evaluate(zz);
  shape(q.J,[1 1]); shape(q.c,[160 1]); shape(q.GC,[80 160]); shape(q.grad,[80 1]); shape(q.state,[9 21]); shape(q.X,[4 21]); shape(q.dX,[4 21]);
  r=max(q.c,0); m=struct('J',q.J,'phi',.5*(r'*r),'v',max([0;q.c]),'violations',sum(q.c>0),'margin',-max(q.c));
  assert(all(isfinite([m.J m.phi m.v m.margin])));
  after=api.stats();
  assert(after.requests==before.requests+1&&after.hits+after.misses==after.requests&&after.rollouts==after.misses);
  rid=raw([evalName '.mat'],struct('z',zz,'q',q,'merit',m));
  emit([evalName '_done.json'],struct('request',calls,'raw',rid,'merit',m,'before',before,'after',after));
 end
 function finish()
  finishing=true;
  a.requests=calls; a.svd_attempts=rounds; a.scalar_attempts=scalar; a.stats_after=api.stats(); a.elapsed_s=toc(clock);
  assert(calls<=49&&rounds<=8&&scalar<=1);
  rid=raw([prefix 'result.mat'],a);
  emit([prefix 'result.json'],struct('status',a.status,'accepted',a.accepted,'requests',calls,'svd_attempts',rounds,'scalar_attempts',scalar,'raw',rid,'elapsed_s',a.elapsed_s,'stats',a.stats_after));
 end
end
function shape(x,s)
assert(isa(x,'double')&&isreal(x)&&~issparse(x)&&isequal(size(x),s)&&all(isfinite(x(:))),'FWI:Shape','Invalid numeric array');
end
function e=discrep(a,b)
assert(isequal(size(a),size(b))&&isreal(a)&&isreal(b)&&all(isfinite(a(:)))&&all(isfinite(b(:))));
e=norm(a(:)-b(:),inf)/max([1 norm(a(:),inf) norm(b(:),inf)]); assert(isfinite(e));
end

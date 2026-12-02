function a=n0_fast_fwi_v22_init(g,api,previous,caseID,emit,raw)
% Section45 two-stage convex QP restoration. No truth or fallback.
clock=tic; assert(strcmp(g.id,'N0_FAST_A_AD_SQP_V1')&&any(strcmp(caseID,{'A','B'})));
z=n0_warm_start(previous); shape(z,[80 1]); assert(all(abs(z)<=60));
z0=z; prefix=['init_' caseID '_']; calls=0; rounds=0; qpCalls=0; qpTime=0; scalar=0; scalarTime=0; finishing=false; acceptedRounds=0; admittedQPs=0;
a=struct('backend','N0_FAST_A_AD_SQP_FWI_V22','graph_backend',g.id,'status','FWI_STOP','case_id',caseID,'restoration_status','','admission_type','NONE','graph_gate',[],'scalar_gate',[],'graph_gate_receipt',[],'scalar_gate_receipt',[],'accepted',false,'z',[],'shift',z0,'requests',0,'qp_attempts',0,'scalar_attempts',0,'stats_before',api.stats());
try
 [q,merit,centerRaw]=evaluate(z,0,0); initialRaw=centerRaw; centerRequest=calls; a.initial=merit; Jscale=max(1,abs(q.J)); a.Jscale=Jscale;
 if merit.violations>0&&strcmp(caseID,'A')
  a.status='FWI_A_PASSTHROUGH_HOLD'; finish(); return
 end
 for round=1:8
  if merit.violations==0, break; end
  rounds=rounds+1;
  T=20; L=1; eta=1e-4;
  M=T*q.GC'/L; aa=(q.c+eta)/L; s0=max([0;aa]);
  lo=max(-ones(80,1),(-60-z)/T); hi=min(ones(80,1),(60-z)/T);
  shape(M,[160 80]); shape(aa,[160 1]); shape(lo,[80 1]); shape(hi,[80 1]);
  assert(all(lo<=0)&&all(hi>=0)&&s0>=0&&isfinite(s0));
  H1=1e-6*eye(81); f1=[zeros(80,1);1]; A1=[M,-ones(160,1)]; b1=-aa;
  witness=[zeros(80,1);s0]; assert(all(A1*witness<=b1)&&all(witness>=[lo;0])&&all(witness<=[hi;s0]));
  [p1,ok1]=callQP(H1,f1,A1,b1,[lo;0],[hi;s0],1,round,struct('z',z,'c',q.c,'Jscale',Jscale,'witness',witness));
  if ~ok1, a.status='FWI_QP1_HOLD'; finish(); return; end
  admittedQPs=admittedQPs+1;
  shat=max([0;aa+M*p1(1:80)]);
  rho=.1; delta=s0-shat; sbar=shat+rho*delta;
  finiteArithmetic=all(isfinite([s0 shat delta sbar]));
  capAdmitted=finiteArithmetic&&0<=shat&&shat<s0&&delta>0&&shat<=sbar&&sbar<s0;
  retained=s0-sbar; fraction=[];
  if delta>0&&finiteArithmetic, fraction=retained/delta; end
  emit(sprintf('%sslack_%02d.json',prefix,round),struct('s0',s0,'shat',shat,'returned_slack',p1(81),'rho',rho,'delta',delta,'sbar',sbar,'retained_predicted_improvement',retained,'retained_fraction',fraction,'finite_arithmetic',finiteArithmetic,'admitted',capAdmitted));
  assert(finiteArithmetic,'FWI:SlackNonfinite','Nonfinite progress-fraction slack arithmetic');
  if ~capAdmitted, a.status='FWI_QP_NO_PROGRESS_HOLD'; finish(); return; end
  E=eye(80); E(5:80,1:76)=E(5:80,1:76)-eye(76);
  Htorque=2*(.05*.1*eye(80)+(.001/.05)*(E'*E));
  H2=(T^2/Jscale)*Htorque+.01*eye(80); H2=(H2+H2')/2;
  f2=T*q.grad/Jscale; b2=sbar*ones(160,1)-aa;
  [p2,ok2]=callQP(H2,f2,M,b2,lo,hi,2,round,struct('z',z,'c',q.c,'Jscale',Jscale,'sbar',sbar,'witness',p1(1:80),'Htorque',Htorque));
  if ~ok2, a.status='FWI_QP2_HOLD'; finish(); return; end
  admittedQPs=admittedQPs+1;
  d=T*p2; shape(d,[80 1]); linear=q.GC'*d; shape(linear,[160 1]);
  vlin=max([0;q.c+linear]); assert(isfinite(vlin));
  emit(sprintf('%sdirection_%02d.json',prefix,round),struct('d',d,'vlin',vlin,'v',merit.v,'predicted_reduction',merit.v-vlin));
  if ~any(d~=0)||~(vlin<merit.v), a.status='FWI_NO_PREDICTED_PROGRESS_HOLD'; finish(); return; end
  took=false; steps=[1 .5 .25 .125 .0625 .03125];
  for trial=1:6
   alpha=steps(trial); zt=z+alpha*d; name=sprintf('%strial_%02d_%02d.json',prefix,round,trial);
   if any(~isfinite(zt))
    emit(name,struct('round',round,'trial',trial,'alpha',alpha,'status','NONFINITE_STOP'));
    error('FWI:Trial','Nonfinite trial');
   end
   if any(abs(zt)>60)
    emit(name,struct('round',round,'trial',trial,'alpha',alpha,'z',zt,'status','BOX_REJECT_NO_GRAPH')); continue
   end
   [qt,mt,trialRaw]=evaluate(zt,round,trial);
   vl=max([0;q.c+alpha*linear]); predicted=merit.v-vl; actual=merit.v-mt.v;
   assert(all(isfinite([vl predicted actual])));
   feasible=mt.violations==0;
   progress=predicted>0&&actual>=.1*predicted&&mt.phi<=merit.phi;
   took=feasible||progress;
   emit(name,struct('round',round,'trial',trial,'alpha',alpha,'graph_request',calls,'merit',mt,'vlin',vl,'predicted_reduction',predicted,'actual_reduction',actual,'feasible',feasible,'progress',progress,'accepted',took,'old_rows',find(q.c>0),'new_rows',find(q.c<=0&qt.c>0),'cured_rows',find(q.c>0&qt.c<=0)));
   if took, z=zt; q=qt; merit=mt; acceptedRounds=acceptedRounds+1; centerRaw=trialRaw; centerRequest=calls; break; end
  end
  if ~took, a.status='FWI_LINESEARCH_HOLD'; finish(); return; end
 end
 a.final=merit; a.distance_L2=norm(z-z0); a.distance_Linf=norm(z-z0,inf);
 bounded=merit.violations>0;
 if bounded
  a.restoration_status='FWI_BUDGET_HOLD';
  assert(strcmp(caseID,'B')&&rounds==8&&acceptedRounds==8&&qpCalls==16&&admittedQPs==16&&a.initial.violations>0);
  a.graph_gate=boundedGate(a.initial,merit,z);
  a.graph_gate.pass=a.graph_gate.pass&&merit.violations>0;
 else
  assert(all(q.c<=0)&&all(abs(z)<=60));
  a.restoration_status='FWI_RESTORED'; if rounds==0, a.restoration_status='FWI_PASSTHROUGH'; end
  a.graph_gate=struct('pass',true,'box_pass',true);
 end
 a.graph_gate.case_id=caseID; a.graph_gate.bounded=bounded;
 a.graph_gate.graph_feasible=all(q.c<=0);
 a.graph_gate.initial_raw=initialRaw; a.graph_gate.center_raw=centerRaw;
 a.graph_gate.center_request=centerRequest; a.graph_gate.initial=a.initial; a.graph_gate.final=merit;
 a.graph_gate.z=z; a.graph_gate.shift=z0; a.graph_gate.distance_L2=a.distance_L2; a.graph_gate.distance_Linf=a.distance_Linf;
 a.graph_gate.rounds=rounds; a.graph_gate.accepted_rounds=acceptedRounds;
 a.graph_gate.qp_attempts=qpCalls; a.graph_gate.admitted_qps=admittedQPs;
 a.graph_gate_receipt=emit([prefix 'graph_gate.json'],a.graph_gate);
 if ~a.graph_gate.pass, a.status='FWI_BOUNDED_ADMISSION_HOLD'; finish(); return; end
 ctx=api.context;
 scalar=scalar+1; emit([prefix 'scalar_intent.json'],struct('attempt',scalar,'z',z,'graph_gate',a.graph_gate_receipt));
 st=tic;
 try, p=n0_predict(ctx.tk,ctx.x,z,g.p,g.cfg); catch E, scalarTime=toc(st); rethrow(E); end
 scalarTime=toc(st);
 for n={'X','dX','state','Xd','dXd','kb','e','ev','margin'}
  if strcmp(n{1},'state'), shape(p.(n{1}),[9 21]); else, shape(p.(n{1}),[4 21]); end
 end
 U=reshape(z,4,20); du=diff([ctx.uPrev U],1,2)/.05;
 ep=p.e(:,1:20); vp=p.ev(:,1:20);
 terms=[.05*500*sum(ep(:).^2),.05*10*sum(vp(:).^2),.05*.1*sum(U(:).^2),.05*.001*sum(du(:).^2),500*sum(p.e(:,21).^2)];
 c=[reshape(p.e(:,2:end)-p.kb(:,2:end),80,1);reshape(-p.e(:,2:end)-p.kb(:,2:end),80,1)];
 errors=[discrep(q.J,sum(terms)),discrep(q.c,c),discrep(q.state,p.state),discrep(q.X,p.X),discrep(q.dX,p.dX),discrep(ctx.ref,p.Xd),discrep(ctx.dref,p.dXd),discrep(ctx.kb,p.kb),discrep(max([0;q.c;abs(z)-60]),max([0;c;abs(z)-60]))];
 rid=raw([prefix 'scalar.mat'],struct('prediction',p,'terms',terms,'c',c,'errors',errors,'z',z));
 agreement=all(errors<=1e-10); scalarFeasible=all(c<=0);
 if bounded
  rr=max(c,0); sm=struct('v',max([0;c]),'phi',.5*(rr'*rr),'J',sum(terms));
  a.scalar_gate=boundedGate(a.initial,sm,z);
  a.scalar_gate.pass=a.scalar_gate.pass&&~scalarFeasible&&agreement;
 else
  pass=all(errors<=1e-10)&&all(c<=0)&&all(abs(z)<=60);
  a.scalar_gate=struct('pass',pass,'box_pass',all(abs(z)<=60));
 end
 a.scalar_gate.bounded=bounded; a.scalar_gate.case_id=caseID;
 a.scalar_gate.graph_feasible=a.graph_gate.graph_feasible; a.scalar_gate.scalar_feasible=scalarFeasible;
 a.scalar_gate.agreement_pass=agreement; a.scalar_gate.errors=errors;
 a.scalar_gate.raw=rid; a.scalar_gate.graph_gate_receipt=a.graph_gate_receipt;
 a.scalar_gate_receipt=emit([prefix 'scalar_gate.json'],a.scalar_gate);
 pass=a.scalar_gate.pass;
 emit([prefix 'scalar_done.json'],struct('raw',rid,'errors',errors,'pass',pass,'margin',min(p.margin(:,2:end),[],'all'),'gate',a.scalar_gate_receipt));
 if ~pass, a.status='FWI_SCALAR_HOLD'; finish(); return; end
 if bounded
  a.status='FWI_BOUNDED_INITIALIZER_ADMITTED'; a.admission_type='BOUNDED_INFEASIBLE';
 else
  a.status='FWI_RESTORED'; if rounds==0, a.status='FWI_PASSTHROUGH'; assert(isequal(typecast(z,'uint64'),typecast(z0,'uint64'))); end
  a.admission_type='STRICT_FEASIBLE';
 end
 a.z=z; a.accepted=true; finish();
catch E
 if finishing, rethrow(E); end
 a.accepted=false; a.z=[]; a.status='FWI_STRUCTURAL_STOP';
 a.error=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack);
 finish();
end
 function [q,m,rid]=evaluate(zz,rr,tt)
  shape(zz,[80 1]); assert(all(abs(zz)<=60)&&calls<49&&(~strcmp(caseID,'A')||calls==0));
  calls=calls+1; evalName=sprintf('%sg_%02d',prefix,calls); before=api.stats();
  emit([evalName '_intent.json'],struct('request',calls,'round',rr,'trial',tt,'z',zz,'before',before));
  q=api.evaluate(zz);
  shape(q.J,[1 1]); shape(q.c,[160 1]); shape(q.GC,[80 160]); shape(q.grad,[80 1]); shape(q.state,[9 21]); shape(q.X,[4 21]); shape(q.dX,[4 21]);
  Uq=reshape(zz,4,20); duq=diff([api.context.uPrev Uq],1,2)/.05;
  r=max(q.c,0); m=struct('J',q.J,'phi',.5*(r'*r),'v',max([0;q.c]),'violations',sum(q.c>0),'margin',-max(q.c),'gradient_L2',norm(q.grad),'torque_cost',.05*.1*sum(Uq(:).^2),'slew_cost',.05*.001*sum(duq(:).^2));
  assert(all(isfinite([m.J m.phi m.v m.margin m.gradient_L2 m.torque_cost m.slew_cost])));
  after=api.stats();
  assert(after.requests==before.requests+1&&after.hits+after.misses==after.requests&&after.rollouts==after.misses);
  rid=raw([evalName '.mat'],struct('z',zz,'q',q,'merit',m));
  emit([evalName '_done.json'],struct('request',calls,'raw',rid,'merit',m,'before',before,'after',after));
 end
 function [y,ok]=callQP(H,f,A,b,lb,ub,stageID,rr,context)
  n=80+(stageID==1); shape(H,[n n]); shape(f,[n 1]); shape(A,[160 n]); shape(b,[160 1]); shape(lb,[n 1]); shape(ub,[n 1]);
  assert(isequal(H,H')&&all(lb<=ub)); [~,flag]=chol(H); assert(flag==0,'FWI:QP_PD','QP Hessian not PD');
  assert(qpCalls<16&&strcmp(caseID,'B')&&rr>=1&&rr<=8&&qpCalls==2*(rr-1)+stageID-1);
  opt=optimoptions('quadprog','Algorithm','interior-point-convex','Display','off','MaxIterations',100,'ConstraintTolerance',1e-9,'OptimalityTolerance',1e-8);
  options=struct('Algorithm',opt.Algorithm,'Display',opt.Display,'MaxIterations',opt.MaxIterations,'ConstraintTolerance',opt.ConstraintTolerance,'OptimalityTolerance',opt.OptimalityTolerance);
  assert(strcmp(options.Algorithm,'interior-point-convex')&&strcmp(options.Display,'off')&&options.MaxIterations==100&&options.ConstraintTolerance==1e-9&&options.OptimalityTolerance==1e-8);
  label=sprintf('%sqp_%02d_%d',prefix,rr,stageID);
  problem=struct('H',H,'f',f,'A',A,'b',b,'lb',lb,'ub',ub,'Aeq',[],'beq',[],'x0',[],'options',options,'context',context);
  pin=raw([label '_problem.mat'],problem);
  qpCalls=qpCalls+1;
  emit([label '_intent.json'],struct('attempt',qpCalls,'round',rr,'stage',stageID,'problem',pin,'invocation','UNKNOWN'));
  qt=tic;
  try
   [y,fval,exitflag,output,lambda]=quadprog(H,f,A,b,[],[],lb,ub,[],opt);
  catch Q
   elapsed=toc(qt); qpTime=qpTime+elapsed;
   raw([label '_exception.mat'],struct('elapsed_s',elapsed,'id',Q.identifier,'message',Q.message,'stack',Q.stack,'report',getReport(Q,'extended','hyperlinks','off')));
   rethrow(Q)
  end
  elapsed=toc(qt); qpTime=qpTime+elapsed;
  ret=raw([label '_return.mat'],struct('y',y,'fval',fval,'exitflag',exitflag,'output',output,'lambda',lambda,'elapsed_s',elapsed,'problem',pin));
  emit([label '_returned.json'],struct('attempt',qpCalls,'raw',ret,'invocation','CONFIRMED_RETURN','elapsed_s',elapsed));
  % Ordinary negative flags can have empty output vectors. Preserve, never admit.
  shape(exitflag,[1 1]); assert(isstruct(output)&&isscalar(output));
  if ~isempty(y), shape(y,[n 1]); end
  if ~isempty(fval), shape(fval,[1 1]); end
  fields={'iterations','firstorderopt','constrviolation'}; present=isfield(output,fields);
  reportOK=present(1);
  for j=1:3
   if present(j)
    value=output.(fields{j}); shape(value,[1 1]);
    reportOK=reportOK&&value>=0;
    if j==1, reportOK=reportOK&&value==fix(value)&&value<=100; end
   end
  end
  diagnostic=struct('present',present,'report_ok',reportOK,'flag_ok',exitflag==1,'primal_available',~isempty(y),'objective_available',~isempty(fval),'residual',[],'objective_error',[],'kkt_available',false);
  ok=false;
  if ~isempty(y)&&~isempty(fval)
   obj=.5*y'*H*y+f'*y; residualVector=[A*y-b;lb-y;y-ub]; residual=max([0;residualVector]); assert(all(isfinite([obj residual])));
   diagnostic.residual=residual; diagnostic.residual_vector=residualVector; diagnostic.objective_error=discrep(obj,fval);
   ok=exitflag==1&&reportOK&&residual<=1e-8&&diagnostic.objective_error<=1e-10;
   diagnostic.lambda_fields={}; if isstruct(lambda)&&isscalar(lambda), diagnostic.lambda_fields=fieldnames(lambda); end
   if isstruct(lambda)&&isscalar(lambda)&&all(isfield(lambda,{'ineqlin','lower','upper'}))
    if isequal(size(lambda.ineqlin),[160 1])&&isequal(size(lambda.lower),[n 1])&&isequal(size(lambda.upper),[n 1])
     shape(lambda.ineqlin,[160 1]); shape(lambda.lower,[n 1]); shape(lambda.upper,[n 1]);
     diagnostic.kkt_available=true;
     diagnostic.dual_negative=max([0;-lambda.ineqlin;-lambda.lower;-lambda.upper]);
     diagnostic.stationarity_inf=norm(H*y+f+A'*lambda.ineqlin+lambda.upper-lambda.lower,inf);
     diagnostic.complementarity_inf=norm([lambda.ineqlin.*(A*y-b);lambda.lower.*(lb-y);lambda.upper.*(y-ub)],inf);
     assert(all(isfinite([diagnostic.dual_negative diagnostic.stationarity_inf diagnostic.complementarity_inf])));
    end
   end
  end
  emit([label '_done.json'],struct('attempt',qpCalls,'raw',ret,'admitted',ok,'diagnostic',diagnostic));
 end
 function finish()
  finishing=true;
  if ~a.accepted, a.z=[]; a.admission_type='NONE'; end
  if isempty(a.restoration_status), a.restoration_status=a.status; end
  a.accepted_rounds=acceptedRounds; a.admitted_qps=admittedQPs;
  a.requests=calls; a.qp_attempts=qpCalls; a.rounds=rounds; a.qp_s=qpTime; a.scalar_s=scalarTime; a.scalar_attempts=scalar; a.stats_after=api.stats(); a.elapsed_s=toc(clock);
  assert(calls<=49&&rounds<=8&&qpCalls<=16&&scalar<=1);
  rid=raw([prefix 'result.mat'],a);
  emit([prefix 'result.json'],struct('status',a.status,'restoration_status',a.restoration_status,'admission_type',a.admission_type,'graph_gate',a.graph_gate_receipt,'scalar_gate',a.scalar_gate_receipt,'accepted_rounds',acceptedRounds,'admitted_qps',admittedQPs,'accepted',a.accepted,'requests',calls,'qp_attempts',qpCalls,'rounds',rounds,'qp_s',qpTime,'scalar_s',scalarTime,'scalar_attempts',scalar,'raw',rid,'elapsed_s',a.elapsed_s,'stats',a.stats_after));
 end
end
function out=boundedGate(initial,final,z)
v0=initial.v; phi0=initial.phi; J0=initial.J;
v=final.v; phi=final.phi; J=final.J;
for n={v0,phi0,J0,v,phi,J}, shape(n{1},[1 1]); end
shape(z,[80 1]);
assert(v0>0&&phi0>0&&J0>0&&v>=0&&phi>=0&&J>=0,'FWI:BoundedArithmetic','Invalid bounded gate arithmetic');
vmax=min(.1,.1*v0); phimax=.01*phi0; Jmax=.25*J0;
assert(all(isfinite([vmax phimax Jmax])));
vpass=v>0&&v<=vmax; phipass=phi<=phimax; Jpass=J<=Jmax; box=all(abs(z)<=60);
out=struct('v0',v0,'phi0',phi0,'J0',J0,'v',v,'phi',phi,'J',J,'vmax',vmax,'phimax',phimax,'Jmax',Jmax,'v_pass',vpass,'phi_pass',phipass,'J_pass',Jpass,'box_pass',box,'pass',vpass&&phipass&&Jpass&&box);
end
function shape(x,s)
assert(isa(x,'double')&&isreal(x)&&~issparse(x)&&isequal(size(x),s)&&all(isfinite(x(:))),'FWI:Shape','Invalid numeric array');
end
function e=discrep(a,b)
assert(isequal(size(a),size(b))&&isreal(a)&&isreal(b)&&all(isfinite(a(:)))&&all(isfinite(b(:))));
e=norm(a(:)-b(:),inf)/max([1 norm(a(:),inf) norm(b(:),inf)]); assert(isfinite(e));
end

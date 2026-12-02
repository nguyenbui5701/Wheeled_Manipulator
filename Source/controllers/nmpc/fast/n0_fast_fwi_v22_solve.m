function s=n0_fast_fwi_v22_solve(g,api,a,emit,raw)
% Offline B only. Same frozen SQP and strict independent verifier.
clock=tic; ctx=api.context; s=struct('backend','N0_FAST_A_AD_SQP_FWI_V22','graph_backend',g.id,'status','SOLVER_HOLD','accepted',false,'z',[],'fval',[],'exitflag',[],'output',[],'verification',[],'prediction',[],'attempted',false,'invocation','NEVER_CALLED','wall_s',[],'verification_s',[],'callback_before',api.stats(),'callback_after',[],'callback_delta',[],'admission_type','NONE','restoration_status','','graph_gate',[],'scalar_gate',[]);
try
 assert(a.accepted&&strcmp(a.case_id,'B')&&isa(a.z,'double')&&isreal(a.z)&&~issparse(a.z)&&isequal(size(a.z),[80 1])&&all(isfinite(a.z))&&all(abs(a.z)<=60));
 assert(a.initial.violations>0&&a.scalar_attempts==1&&a.accepted_rounds==a.rounds&&a.admitted_qps==a.qp_attempts&&a.qp_attempts==2*a.rounds&&a.rounds<=8&&a.requests<=49);
 gg=a.graph_gate; sg=a.scalar_gate;
 assert(gg.pass&&sg.pass&&sg.agreement_pass&&all(sg.errors<=1e-10)&&strcmp(gg.case_id,'B')&&strcmp(sg.case_id,'B')&&isequal(gg.z,a.z)&&isequaln(sg.graph_gate_receipt,a.graph_gate_receipt)&&gg.box_pass&&sg.box_pass);
 strict=strcmp(a.admission_type,'STRICT_FEASIBLE')&&strcmp(a.status,'FWI_RESTORED')&&strcmp(a.restoration_status,'FWI_RESTORED')&&~gg.bounded&&~sg.bounded&&gg.graph_feasible&&sg.graph_feasible&&sg.scalar_feasible&&a.final.violations==0;
 bounded=strcmp(a.admission_type,'BOUNDED_INFEASIBLE')&&strcmp(a.status,'FWI_BOUNDED_INITIALIZER_ADMITTED')&&strcmp(a.restoration_status,'FWI_BUDGET_HOLD')&&gg.bounded&&sg.bounded&&~gg.graph_feasible&&~sg.graph_feasible&&~sg.scalar_feasible&&a.rounds==8&&a.accepted_rounds==8&&a.qp_attempts==16&&a.admitted_qps==16&&a.final.violations>0;
 if bounded
  assert(gg.v_pass&&gg.phi_pass&&gg.J_pass&&sg.v_pass&&sg.phi_pass&&sg.J_pass&&gg.v>0&&sg.v>0&&gg.v<=gg.vmax&&sg.v<=gg.vmax&&gg.phi>=0&&sg.phi>=0&&gg.phi<=gg.phimax&&sg.phi<=gg.phimax&&gg.J>=0&&sg.J>=0&&gg.J<=gg.Jmax&&sg.J<=gg.Jmax);
  assert(gg.v0==a.initial.v&&gg.phi0==a.initial.phi&&gg.J0==a.initial.J&&gg.vmax==min(.1,.1*gg.v0)&&gg.phimax==.01*gg.phi0&&gg.Jmax==.25*gg.J0&&isequal([gg.v0 gg.phi0 gg.J0 gg.vmax gg.phimax gg.Jmax],[sg.v0 sg.phi0 sg.J0 sg.vmax sg.phimax sg.Jmax]));
 end
 assert(strict||bounded,'FWI:InitializerAdmission','No admitted B initializer');
 s.admission_type=a.admission_type; s.restoration_status=a.restoration_status; s.graph_gate=a.graph_gate_receipt; s.scalar_gate=a.scalar_gate_receipt;
 frozen=n0_options(); opt=frozen; opt.SpecifyObjectiveGradient=true; opt.SpecifyConstraintGradient=true;
 check=opt; check.SpecifyObjectiveGradient=false; check.SpecifyConstraintGradient=false;
 assert(isequaln(check,frozen),'FAST:Options','Only gradient flags may differ');
 assert(opt.MaxIterations==100&&opt.MaxFunctionEvaluations==20000);
 s.options=struct('Algorithm',opt.Algorithm,'UseParallel',opt.UseParallel,'SpecifyObjectiveGradient',opt.SpecifyObjectiveGradient,'SpecifyConstraintGradient',opt.SpecifyConstraintGradient,'FiniteDifferenceType',opt.FiniteDifferenceType,'FiniteDifferenceStepSize',opt.FiniteDifferenceStepSize,'TypicalX',opt.TypicalX,'MaxIterations',opt.MaxIterations,'MaxFunctionEvaluations',opt.MaxFunctionEvaluations,'ConstraintTolerance',opt.ConstraintTolerance,'OptimalityTolerance',opt.OptimalityTolerance,'StepTolerance',opt.StepTolerance,'Display',opt.Display);
 emit('solver_B_intent.json',struct('guess',a.z,'admission_type',s.admission_type,'restoration_status',s.restoration_status,'graph_gate',s.graph_gate,'scalar_gate',s.scalar_gate,'options',s.options,'before',s.callback_before));
 s.attempted=true; s.invocation='UNKNOWN'; t=tic;
 try
  [s.z,s.fval,s.exitflag,s.output]=fmincon(api.objective,a.z,[],[],[],[],-60*ones(80,1),60*ones(80,1),api.constraints,opt);
 catch E
  s.wall_s=toc(t); rethrow(E)
 end
 s.wall_s=toc(t); s.invocation='CONFIRMED_RETURN'; s.callback_after=api.stats();
 returned=raw('solver_B_return.mat',s);
 emit('solver_B_return.json',struct('raw',returned,'invocation',s.invocation,'wall_s',s.wall_s,'callback_after',s.callback_after));
 s.report_check=reportCheck(s.output);
 if ~s.report_check.valid, s.status='SOLVER_REPORT';
 else
  emit('verifier_B_intent.json',struct('returned',returned,'reported_residual',s.output.constrviolation));
  t=tic;
  try
   [s.verification,s.prediction]=n0_verify_solution(s.z,s.fval,s.exitflag,s.output.constrviolation,ctx.tk,ctx.x,ctx.uPrev,g.p,g.cfg);
  catch E
   s.verification_s=toc(t); rethrow(E)
  end
  s.verification_s=toc(t); s.accepted=s.verification.accepted; s.status=s.verification.status;
  emit('verifier_B_done.json',struct('accepted',s.accepted,'status',s.status,'prediction_returned',~isempty(s.prediction)));
 end
catch E
 s.accepted=false; s.status='EXCEPTION'; s.error_id=E.identifier; s.error=getReport(E,'extended','hyperlinks','off'); s.stack=E.stack;
end
s.callback_after=api.stats(); keys=fieldnames(s.callback_before);
for k=1:numel(keys), n=keys{k}; s.callback_delta.(n)=s.callback_after.(n)-s.callback_before.(n); end
s.end_to_end_s=toc(clock); rid=raw('solver_B_result.mat',s);
emit('solver_B_result.json',struct('raw',rid,'admission_type',s.admission_type,'restoration_status',s.restoration_status,'graph_gate',s.graph_gate,'scalar_gate',s.scalar_gate,'accepted',s.accepted,'status',s.status,'attempted',s.attempted,'invocation',s.invocation,'callback_delta',s.callback_delta,'wall_s',s.wall_s,'verification_s',s.verification_s,'end_to_end_s',s.end_to_end_s));
end
function q=reportCheck(o)
% Same report admission as frozen n0_solver_call; no changes to verifier.
q=struct('valid',false,'reason','OUTPUT_NOT_SCALAR_STRUCT');
if ~isstruct(o)||~isscalar(o), return; end
for f={'iterations','funcCount','constrviolation'}
 n=f{1}; q.reason=['INVALID_' n];
 if ~isfield(o,n), q.reason=['MISSING_' n]; return; end
 v=o.(n);
 if ~isnumeric(v)||~isreal(v)||~isscalar(v)||~isfinite(v)||v<0, return; end
 if ~strcmp(n,'constrviolation')&&v~=fix(v), return; end
end
q.valid=true; q.reason='PASS';
end

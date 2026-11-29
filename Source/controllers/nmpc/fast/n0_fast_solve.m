function s=n0_fast_solve(g,tk,x,up,previous)
% One explicit FAST-A SQP invocation. No fallback, no tuning, no retries.
allClock=tic; s=struct('backend',g.id,'accepted',false,'status','HOLD','z',[],'fval',[],'exitflag',[],'output',[],'verification',[],'prediction',[],'u',[],'guess',[],'prepare_s',[],'wall_s',[],'verification_s',[],'end_to_end_s',[],'callback_stats',[]);
try
 t=tic; api=n0_fast_cache(g,tk,x,up); s.guess=n0_warm_start(previous);
 frozen=n0_options(); opt=frozen; opt.SpecifyObjectiveGradient=true; opt.SpecifyConstraintGradient=true;
 check=opt; check.SpecifyObjectiveGradient=false; check.SpecifyConstraintGradient=false;
 assert(isequaln(check,frozen),'FAST:Options','Only gradient flags may differ');
 s.options=struct('Algorithm',opt.Algorithm,'UseParallel',opt.UseParallel,'SpecifyObjectiveGradient',opt.SpecifyObjectiveGradient,'SpecifyConstraintGradient',opt.SpecifyConstraintGradient,'FiniteDifferenceType',opt.FiniteDifferenceType,'FiniteDifferenceStepSize',opt.FiniteDifferenceStepSize,'TypicalX',opt.TypicalX,'MaxIterations',opt.MaxIterations,'MaxFunctionEvaluations',opt.MaxFunctionEvaluations,'ConstraintTolerance',opt.ConstraintTolerance,'OptimalityTolerance',opt.OptimalityTolerance,'StepTolerance',opt.StepTolerance,'Display',opt.Display);
 s.prepare_s=toc(t); t=tic;
 try
  [s.z,s.fval,s.exitflag,s.output]=fmincon(api.objective,s.guess,[],[],[],[],-60*ones(80,1),60*ones(80,1),api.constraints,opt);
 catch E
  s.wall_s=toc(t); s.callback_stats=api.stats(); rethrow(E)
 end
 s.wall_s=toc(t); s.callback_stats=api.stats();
 s.report_check=reportCheck(s.output);
 if ~s.report_check.valid, s.status='SOLVER_REPORT';
 else
  t=tic;
  try
   [s.verification,s.prediction]=n0_verify_solution(s.z,s.fval,s.exitflag,s.output.constrviolation,tk,x,up,g.p,g.cfg);
  catch E
   s.verification_s=toc(t); rethrow(E)
  end
  s.verification_s=toc(t); s.accepted=s.verification.accepted; s.status=s.verification.status;
  if s.accepted, s.u=s.z(1:4); end
 end
catch E
 s.status='EXCEPTION'; s.error_id=E.identifier; s.error=getReport(E,'extended','hyperlinks','off'); s.stack=E.stack;
end
s.end_to_end_s=toc(allClock);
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

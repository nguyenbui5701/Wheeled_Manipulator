function s=n0_solver_call(adapter,tk,x,uPrev,p,cfg,previous)
% Production passes @fmincon; test-only injection exercises exception path.
% No truth argument, no retry, no hidden fallback. Preserve returned candidate even if rejected.
s=struct('accepted',false,'status','HOLD','wall_s',[],'z',[],'fval',[],'exitflag',[],'output',[],'verification',[],'prediction',[],'u',[],'guess',[]);
try
 n0_admission(tk,x,uPrev,p,cfg); s.guess=n0_warm_start(previous); options=n0_options();
 start=tic;
 try
  [s.z,s.fval,s.exitflag,s.output]=adapter(@(z)n0_cost(z,tk,x,uPrev,p,cfg),s.guess,[],[],[],[],-60*ones(80,1),60*ones(80,1),@(z)n0_constraints(z,tk,x,p,cfg),options);
 catch E
  s.wall_s=toc(start); rethrow(E)
 end
 s.wall_s=toc(start);
 s.report_check=reportCheck(s.output);
 if ~s.report_check.valid
  s.status='SOLVER_REPORT'; s.error_id='N0:SolverReport'; s.error=s.report_check.reason; return
 end
 [s.verification,s.prediction]=n0_verify_solution(s.z,s.fval,s.exitflag,s.output.constrviolation,tk,x,uPrev,p,cfg);
 s.accepted=s.verification.accepted; s.status=s.verification.status;
 if s.accepted, s.u=s.z(1:4); end
catch E
 s.status='EXCEPTION'; s.error_id=E.identifier; s.error=getReport(E,'extended','hyperlinks','off'); s.stack=E.stack;
end
end
function q=reportCheck(o)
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

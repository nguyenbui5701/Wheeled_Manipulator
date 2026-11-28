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
 assert(isstruct(s.output)&&isfield(s.output,'constrviolation')&&isfield(s.output,'iterations')&&isfield(s.output,'funcCount'),'N0:SolverReport','Missing solver fields');
 [s.verification,s.prediction]=n0_verify_solution(s.z,s.fval,s.exitflag,s.output.constrviolation,tk,x,uPrev,p,cfg);
 s.accepted=s.verification.accepted; s.status=s.verification.status;
 if s.accepted, s.u=s.z(1:4); end
catch E
 s.status='EXCEPTION'; s.error_id=E.identifier; s.error=getReport(E,'extended','hyperlinks','off'); s.stack=E.stack;
end
end

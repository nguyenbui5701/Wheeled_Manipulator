function [report,g]=n0_fast_benchmark(out,stored,fixture,apiReceipt,mode,g,qualification)
% Bounded groups only. No original solver, no plant truth, no actual trajectory.
cfg=n0_config(); p=wmm_config('PAPER_FULLTRACK'); x=p.x0; up=zeros(4,1);
assert(stored.accepted&&stored.exitflag==2&&stored.output.iterations==77&&stored.output.funcCount==6332);
assert(abs(stored.wall_s-512.9987567)<=1e-6&&abs(stored.fval-26.694059881077713)<=1e-12&&abs(stored.verification.max_c+0.152229362811854)<=1e-12&&stored.output.constrviolation==0);
assert(isequal(stored.prediction.state(:,1),x)&&isequal(stored.guess,zeros(80,1))&&isequal(stored.u,stored.z(1:4)));
expected={'API_GRAPH_CACHE','EQUIVALENCE_AD','COLD_SOLVE','WARM_SOLVE'};
assert(isequal(fixture.groups(:),expected(:)));
report=struct('backend','N0_FAST_A_AD_SQP_V1','status','HOLD','groups',{{}},'actual_fast_solve_calls',0,'actual_original_solve_calls',0,'trajectory_count',0,'practical_target_s',5,'preferred_s',1);
% QUALIFY has no path to any optimizer call, even if a check fails.
if strcmp(mode,'QUALIFY')
 assert(isempty(g)&&isstruct(qualification)&&isscalar(qualification));
 [report,g]=qualify(out,apiReceipt,qualification,p,cfg,x,up); return
end
assert(strcmp(mode,'BENCHMARK'),'FAST:Mode','Unknown benchmark phase');
binding=qualification.binding; id=qualification.receipt;
assert(strcmp(binding.attempt,out)&&binding.pid==feature('getpid')&&strcmp(binding.cwd,pwd)&&strcmp(binding.token,'SA_T004_FAST_A_R1_BENCH_GO'));
assert(strcmp(g.id,report.backend)&&isequaln(g.qualification_binding,binding)&&isequal(g.p,p)&&isequal(g.cfg,cfg));
assert(isequaln(t004_io('hash',id.path),id)&&strcmp(id.path,fullfile(out,'fixture_01_API_GRAPH_CACHE.json')));
row=t004_io('readjson',id.path);
assert(strcmp(row.id,expected{1})&&strcmp(row.status,'PASS')&&isequaln(row.binding,jsondecode(jsonencode(binding)))&&isequaln(row,qualification.row)&&row.detail.graph_build_s==g.build_s&&isempty(row.warning)&&isempty(row.warning_id)&&isequal(row.handles_before,row.handles_after));
assert(isequaln(row.detail.api,jsondecode(jsonencode(apiReceipt)))&&strcmp(row.detail.symbolic_solve.status,'PASS'));
assert(isequaln(t004_io('hash',binding.source_manifest.path),binding.source_manifest)&&strcmp(binding.head,strtrim(gitHead())));
report.groups={row}; report.qualification_receipt=id; report.qualification_reused=true;
cold=[]; next=x;
for i=2:4
 id=expected{i}; row=struct('id',id,'status','HOLD','detail',[]); handles=sort(fopen('all')); [priorWarning,priorId]=lastwarn;
 try
  assert(isempty(priorWarning)&&isempty(priorId),'FAST:Warning','Warning before fixture');
  switch id
   case 'EQUIVALENCE_AD'
    next=x;
    for k=1:5, next=wmm_step(next,stored.u,p,cfg.hPred); end
    % Constructed nominal state is a prediction only, not a plant trajectory.
    assert(near(next,stored.prediction.state(:,2))<=cfg.algebraTolerance);
    cases={struct('id','Q3_STORED','tk',0,'x',x,'up',up,'z',stored.z),struct('id','ZERO','tk',0,'x',x,'up',up,'z',zeros(80,1)),struct('id','SINE','tk',0,'x',x,'up',up,'z',.1*sin((1:80)')),struct('id','NEXT_NOMINAL','tk',.05,'x',next,'up',stored.u,'z',n0_warm_start(stored.z))};
    dirs=[cos((1:80)'*.37),eye(80,1),unit(40),unit(80)];
    dirs=dirs./sqrt(sum(dirs.^2,1)); hs=[1e-4,1e-5,1e-6]; rows=cell(numel(cases),1); mutationRejected=false; eqPass=true; fdPass=true;
    for k=1:numel(cases)
     a=cases{k}; api=n0_fast_cache(g,a.tk,a.x,a.up); q=api.evaluate(a.z);
     pred=n0_predict(a.tk,a.x,a.z,p,cfg); J=n0_cost(a.z,a.tk,a.x,a.up,p,cfg); [c,ceq]=n0_constraints(a.z,a.tk,a.x,p,cfg); assert(isempty(ceq));
     u=a.z(1:4); [dx,X,dX,Mn]=g.rhs(a.x,u); [ndx,nm]=wmm_reduced(a.x,u,p); [step,~,~]=g.step(a.x,u);
     eq=[near(full(dx),ndx),near(full(X),nm.X),near(full(dX),nm.dX),near(full(Mn),nm.Mn),near(full(step),wmm_step(a.x,u,p,cfg.hPred)),near(q.state,pred.state),near(q.X,pred.X),near(q.dX,pred.dX),near(api.context.ref,pred.Xd),near(api.context.dref,pred.dXd),near(api.context.kb,pred.kb),near(q.J,J),near(q.c,c)];
     if k==1, eq=[eq,near(q.J,stored.fval),near(q.state,stored.prediction.state),near(q.X,stored.prediction.X),near(q.dX,stored.prediction.dX)]; end
     errors=zeros(3,4,2); signErrors=zeros(3,4,2);
     for d=1:4
      adJ=q.grad'*dirs(:,d); adc=q.GC'*dirs(:,d);
      for j=1:3
       zp=a.z+hs(j)*dirs(:,d); zm=a.z-hs(j)*dirs(:,d);
       fdJ=(n0_cost(zp,a.tk,a.x,a.up,p,cfg)-n0_cost(zm,a.tk,a.x,a.up,p,cfg))/(2*hs(j));
       fdc=(n0_constraints(zp,a.tk,a.x,p,cfg)-n0_constraints(zm,a.tk,a.x,p,cfg))/(2*hs(j));
       errors(j,d,1)=near(adJ,fdJ); errors(j,d,2)=near(adc,fdc);
       signErrors(j,d,1)=near(-adJ,fdJ); signErrors(j,d,2)=near(-adc,fdc);
      end
     end
     good=errors<=cfg.fdTolerance; adjacent=squeeze(any(good(1:2,:,:)&good(2:3,:,:),1)); passed=all(adjacent(:));
     mutationRejected=mutationRejected||any(signErrors(:)>cfg.fdTolerance);
     eqPass=eqPass&&all(eq<=cfg.algebraTolerance); fdPass=fdPass&&passed;
     rows{k}=struct('case_id',a.id,'context',a,'equivalence_errors',eq,'fd_errors',errors,'sign_mutation_errors',signErrors,'adjacent_steps_pass',passed,'max_c',max(c));
    end
    detail=struct('rows',{rows},'directions',dirs,'h',hs,'constructed_next',next,'next_source','ORIGINAL_NOMINAL_STEP_WITH_STORED_Q3_U0','equivalence_pass',eqPass,'fd_pass',fdPass,'wrong_sign_rejected',mutationRejected);
    row.detail=t004_io('mat',fullfile(out,'equivalence_ad.mat'),detail);
    assert(eqPass&&fdPass&&mutationRejected,'FAST:Equivalence','Equivalence or AD gate failed');
    row.status='PASS';
   case 'COLD_SOLVE'
    t=tic; report.actual_fast_solve_calls=report.actual_fast_solve_calls+1;
    cold=n0_fast_solve(g,0,x,up,[]);
    cold.evidence_write_s=[]; mid=t004_io('mat',fullfile(out,'cold_solve.mat'),cold); elapsed=toc(t);
    row.detail=summary(cold,mid,elapsed,g.build_s);
    row.detail.q3_wall_s=512.9987567; row.detail.q3_cost=26.694059881077713;
    row.detail.cold_cost_limit=row.detail.q3_cost+1e-5*max(1,abs(row.detail.q3_cost));
    row.detail.cold_cost_pass=cold.accepted&&cold.fval<=row.detail.cold_cost_limit;
    if cold.accepted
     row.detail.first_torque_delta=cold.u-stored.u; row.detail.full_U_difference_norm=norm(cold.z-stored.z);
     row.detail.prediction_state_difference=near(cold.prediction.state,stored.prediction.state);
     row.detail.prediction_X_difference=near(cold.prediction.X,stored.prediction.X);
     row.detail.prediction_min_margin=min(cold.prediction.margin(:));
    end
    if ~isempty(cold.wall_s)&&cold.wall_s>0, row.detail.cold_speedup=512.9987567/cold.wall_s; end
    if row.detail.cold_cost_pass, row.status='PASS'; end
   case 'WARM_SOLVE'
    assert(~isempty(cold)&&cold.accepted&&cold.fval<=26.694059881077713+1e-5*max(1,abs(26.694059881077713)));
    t=tic; report.actual_fast_solve_calls=report.actual_fast_solve_calls+1;
    warm=n0_fast_solve(g,.05,next,stored.u,cold.z);
    mid=t004_io('mat',fullfile(out,'warm_solve.mat'),warm); elapsed=toc(t);
    row.detail=summary(warm,mid,elapsed,0); row.detail.constructed_state=next; row.detail.previous_torque=stored.u; row.detail.warm_guess_exact=isequal(warm.guess,n0_warm_start(cold.z));
    if warm.accepted&&row.detail.warm_guess_exact, row.status='PASS'; end
  end
 catch E
  row.error_id=E.identifier; row.error=getReport(E,'extended','hyperlinks','off'); row.stack=E.stack; row.status='HOLD';
 end
 [row.warning,row.warning_id]=lastwarn; row.handles_before=handles; row.handles_after=sort(fopen('all'));
 if ~isempty(row.warning)||~isempty(row.warning_id)||~isequal(row.handles_before,row.handles_after), row.status='HOLD'; end
 t004_io('json',fullfile(out,sprintf('fixture_%02d_%s.json',i,id)),row);
 report.groups{end+1}=row; fprintf('%s %s\n',id,row.status); disp(row.detail);
 if ~strcmp(row.status,'PASS'), break; end
end
if numel(report.groups)==4&&all(cellfun(@(q)strcmp(q.status,'PASS'),report.groups))
 c=report.groups{3}.detail; w=report.groups{4}.detail;
 report.status='NUMERICAL_PASS_PRACTICAL_HOLD';
 if c.solver_wall_s<=5&&w.solver_wall_s<=5, report.status='BENCH_RECORDED_PENDING_SA'; end
 report.preferred_pass=c.solver_wall_s<=1&&w.solver_wall_s<=1;
 report.estimate_100_tick_s=c.solver_wall_s+99*w.solver_wall_s;
 report.estimate_1000_tick_s=c.solver_wall_s+999*w.solver_wall_s;
 report.estimate_limit='Two measured nominal calls only; not p99 or actual closed loop.';
end
end
function q=summary(s,mid,elapsed,graph)
q=struct('accepted',s.accepted,'status',s.status,'candidate',mid,'exitflag',s.exitflag,'cost',s.fval,'solver_wall_s',s.wall_s,'prepare_s',s.prepare_s,'verification_s',s.verification_s,'controller_end_to_end_s',s.end_to_end_s,'graph_build_s',graph,'controller_plus_graph_s',s.end_to_end_s+graph,'controller_plus_evidence_s',elapsed,'evidence_write_s',max(0,elapsed-s.end_to_end_s),'callback_stats',s.callback_stats,'output',s.output,'verification',s.verification,'first_torque',[],'all_torques_within_cap',false);
if isequal(size(s.z),[80 1])&&isreal(s.z), q.first_torque=s.z(1:4); q.all_torques_within_cap=all(isfinite(s.z))&&all(abs(s.z)<=60); end
end
function e=near(a,b)
assert(isequal(size(a),size(b))&&isreal(a)&&isreal(b)&&all(isfinite([a(:);b(:)])));
e=max(abs(a(:)-b(:))./max(1,max(abs(a(:)),abs(b(:)))));
end
function x=unit(k), x=zeros(80,1); x(k)=1; end
function [row,g]=qualify(out,apiReceipt,binding,p,cfg,x,up)
% Move the original complete group unchanged in meaning, before consumption.
g=[]; tAll=tic; handles=sort(fopen('all'));
row=struct('id','API_GRAPH_CACHE','status','HOLD','phase','PRE_MARKER','binding',binding,'detail',struct(),'actual_fast_solve_calls',0,'actual_original_solve_calls',0,'trajectory_count',0);
try
 [w,wi]=lastwarn; assert(isempty(w)&&isempty(wi));
 row.detail.symbolic_solve=symbolicSolveProbe(cfg);
 assert(strcmp(row.detail.symbolic_solve.status,'PASS'),'FAST:SXSolveProbe','Symbolic solve/derivative mismatch');
    g=n0_fast_graph(p,cfg);
    assert(strcmp(g.id,'N0_FAST_A_AD_SQP_V1')); g.qualification_binding=binding; row.detail.graph_build_s=g.build_s;
    t=tic; api=n0_fast_cache(g,0,x,up); A=zeros(80,1); B=.1*sin((1:80)');
    [J,dJ]=api.objective(A); [c,ceq,GC,GCeq]=api.constraints(A);
    assert(isfinite(J)&&isequal(size(dJ),[80 1])&&isequal(size(c),[160 1])&&isequal(size(GC),[80 160])&&isempty(ceq)&&isequal(size(GCeq),[80 0])&&~issparse(GC)&&isreal(GC));
    qa=api.evaluate(A); qb=api.evaluate(B); qa2=api.evaluate(A); stats=api.stats();
    assert(isequaln(qa,qa2)&&~isequal(qa.J,qb.J)&&stats.misses==3&&stats.hits==2&&stats.rollouts==3);
    % Identical decision but changed independent context must miss and recompute.
    changed={n0_fast_cache(g,.05,x,up),n0_fast_cache(g,0,x+[.001;zeros(8,1)],up),n0_fast_cache(g,0,x,.01*ones(4,1))};
    ctx=cell(3,1);
    for k=1:3
     a=changed{k}; q=a.evaluate(A); s=a.stats(); assert(s.misses==1&&s.hits==0&&s.rollouts==1&&~isequal(a.context,api.context)&&~isequal(q.J,qa.J));
     ctx{k}=struct('context',a.context,'J',q.J,'stats',s);
    end
    options=n0_options(); options.SpecifyObjectiveGradient=true; options.SpecifyConstraintGradient=true;
    assert(strcmp(options.Algorithm,'sqp')&&options.SpecifyObjectiveGradient&&options.SpecifyConstraintGradient&&~options.UseParallel);
    row.detail=struct('api',apiReceipt,'symbolic_solve',row.detail.symbolic_solve,'graph_build_s',g.build_s,'graph_cache_check_s',toc(t),'cache',stats,'mutated_contexts',{ctx},'GC_size',size(GC),'GCeq_size',size(GCeq));
    row.status='PASS';
catch E
 row.status='HOLD'; row.error_id=E.identifier; row.error=getReport(E,'extended','hyperlinks','off'); row.stack=E.stack;
end
row.elapsed_s=toc(tAll); [row.warning,row.warning_id]=lastwarn;
row.handles_before=handles; row.handles_after=sort(fopen('all'));
if ~isempty(row.warning)||~isempty(row.warning_id)||~isequal(handles,row.handles_after), row.status='HOLD'; end
if ~strcmp(row.status,'PASS'), g=[]; end
t004_io('json',fullfile(out,'fixture_01_API_GRAPH_CACHE.json'),row);
fprintf('PRE_MARKER_API_GRAPH_CACHE=%s elapsed_s=%.9g\n',row.status,row.elapsed_s);
if isfield(row,'error'), disp(row.error); end
end
function q=symbolicSolveProbe(cfg)
% Same MATLAB dispatch as mount, no fallback. Nonconstant SPD A and RHS.
import casadi.*
t=SX.sym('t',1,1);
A=[4+t^2,t,0,0;t,5+t^2,.2,0;0,.2,6+t^2,t/2;0,0,t/2,7+t^2];
b=[1+t;2-t^2;sin(t);3+t];
y=solve(A,b); dy=jacobian(y,t);
F=Function('fast_sx_solve_probe',{t},{A,b,y,dy});
points=[-.3,0,.4]; h=1e-5; rows=cell(numel(points),1); passed=true;
for k=1:numel(points)
 v=points(k); [a,bv,z,dz]=F(v); a=full(a); bv=full(bv); z=full(z); dz=full(dz);
 [an,bn]=numericProbe(v); [ap,bp]=numericProbe(v+h); [am,bm]=numericProbe(v-h);
 [~,flag]=chol(an); assert(flag==0&&isequal(size(z),[4 1])&&isequal(size(dz),[4 1]));
 errs=[near(a,an),near(bv,bn),near(z,an\bn),near(a*z,bv),near(dz,(ap\bp-am\bm)/(2*h))];
 passed=passed&&all(errs(1:4)<=cfg.algebraTolerance)&&errs(5)<=cfg.fdTolerance;
 rows{k}=struct('point',v,'matrix',a,'rhs',bv,'solution',z,'derivative',dz,'errors',errs);
end
status='HOLD'; if passed, status='PASS'; end
q=struct('status',status,'dispatch','solve(A,b)','points',points,'fd_step',h,'rows',{rows});
end
function [a,b]=numericProbe(t)
a=[4+t^2,t,0,0;t,5+t^2,.2,0;0,.2,6+t^2,t/2;0,0,t/2,7+t^2];
b=[1+t;2-t^2;sin(t);3+t];
end
function s=gitHead()
[rc,s]=system('git rev-parse HEAD'); assert(rc==0);
end

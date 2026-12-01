function result=n0_fast_q5b_run(out,authorization,marker)
% Sole symbolic worker. One graph; no symbolic object or closure escapes.
assert(strcmp(authorization,'SA_T004_FAST_Q5B_GO')&&isfile(marker),'FASTQ5:Held','Consumed admission required');
cluster='Q5b'; mode='PAPER_OPPOSING'; T=5; backend='N0_FAST_A_AD_SQP_V1';
assert(isfolder(out)&&isempty(dir(fullfile(out,'tick_*.mat'))),'T004:Attempt','Fresh attempt required');
cfg=n0_config(); p=wmm_config('PAPER_FULLTRACK'); pTruth=wmm_config('PAPER_FULLTRACK'); x=p.x0; previous=[]; uPrev=zeros(4,1);
assert(cfg.Ts==.05&&cfg.hPlant==.01&&cfg.Np==20&&cfg.substeps==5&&isequal(p,pTruth));
graphID=char(java.util.UUID.randomUUID()); graphClock=tic;
t004_io('json',fullfile(out,'graph_intent.json'),struct('backend',backend,'graph_id',graphID,'graph_build_attempts',1));
g=n0_fast_graph(p,cfg); graphSetup=toc(graphClock); assert(strcmp(g.id,backend));
t004_io('json',fullfile(out,'graph_live.json'),struct('backend',backend,'graph_id',graphID,'graph_builds',1,'graph_build_s',g.build_s,'graph_setup_s',graphSetup));
metric=t004_metrics([],'init'); timing=zeros(round(T/cfg.Ts),1); nTiming=0; acceptedTicks=0; lastHash='GENESIS'; wrapperAttempts=0; knownCalls=0; unknownCalls=0; e2e=zeros(100,1); nE2E=0;
result=struct('status','HOLD','mode',mode,'requested_T',T,'accepted_ticks',0,'accepted_steps',0,'failed_tick',[],'failed_phase','','last_hash',lastHash);
% Flat raw columns: time, substep (0..5), stage(0 node,1..4 RK4), observation valid,
% state9,X4,dX4,Xd4,dXd4,kb4,e4,ev4,margin4,cmd4,applied4,D4,rhs9. Total 66.
columns={'t','substep','stage','valid','x(9)','X(4)','dX(4)','Xd(4)','dXd(4)','kb(4)','e(4)','ev(4)','margin(4)','command(4)','applied(4)','D(4)','rhs(9)'};
t004_io('json',fullfile(out,'case_config.json'),struct('cluster',cluster,'backend',backend,'graph_id',graphID,'mode',mode,'T',T,'cfg',cfg,'p',p,'pTruth',pTruth,'columns',{columns},'ncols',66,'raw_applied_semantics','At stage: RHS call attempted; at substep node: held input for attempted integration; initial node NaN. Accepted duration only from interval.'));
a=t004_observe(0,x,pTruth); metric=t004_metrics(metric,'observe',a);
t004_io('mat',fullfile(out,'initial_node.mat'),a); 
for k=0:round(T/cfg.Ts)-1
 tk=k*cfg.Ts; raw=nan(26,66); n=0; solve=[]; cmd=[]; u=[]; phase='SOLVE'; err=[]; stop=false; tickCompleted=0; attempted=false;
 diag=struct('backend',backend,'graph_id',graphID,'tick',k,'invocation','UNKNOWN','wrapper_attempt',1,'controller_s',[],'prepare_s',[],'solver_s',[],'verification_s',[],'solver_e2e_s',[],'x',x,'uPrev',uPrev);
 t004_io('json',fullfile(out,sprintf('solve_intent_%06d.json',k)),diag);
 wrapperAttempts=wrapperAttempts+1; controllerClock=tic;
 try
  solve=n0_fast_solve(g,tk,x,uPrev,previous);
  diag.controller_s=toc(controllerClock); nE2E=nE2E+1; e2e(nE2E)=diag.controller_s;
  diag.prepare_s=solve.prepare_s; diag.solver_s=solve.wall_s; diag.verification_s=solve.verification_s; diag.solver_e2e_s=solve.end_to_end_s;
  if isnumeric(solve.wall_s)&&isscalar(solve.wall_s)&&isfinite(solve.wall_s)&&solve.wall_s>=0, diag.invocation='CONFIRMED'; end
  assert(strcmp(solve.backend,backend),'FASTQ5:Backend','Unexpected solver backend');
  if ~isempty(solve.wall_s), nTiming=nTiming+1; timing(nTiming)=solve.wall_s; end
  if ~solve.accepted, phase=['SOLVER_' solve.status]; stop=true;
  else
   cmd=solve.u; u=cmd; assert(all(abs(u)<=60)); 
   metric=t004_metrics(metric,'command',cmd);
   n=n+1; raw(n,1:4)=[tk 0 0 0]; raw(n,5:13)=x'; raw(n,46:49)=cmd';
   a=t004_observe(tk,x,pTruth); raw(n,:)=row(a,0,0,cmd,nan(4,1),nan(4,1),nan(9,1)); 
   for l=1:5
    t=(5*k+l-1)*cfg.hPlant; base=x; ks=zeros(9,4); stages=repmat(a,1,4);
    for j=1:4
     phase=sprintf('RK4_%d_%d',l,j);
     if j==1, y=base; tj=t; elseif j==2, y=base+cfg.hPlant*ks(:,1)/2; tj=t+cfg.hPlant/2; elseif j==3, y=base+cfg.hPlant*ks(:,2)/2; tj=t+cfg.hPlant/2; else, y=base+cfg.hPlant*ks(:,3); tj=t+cfg.hPlant; end
     n=n+1; raw(n,1:4)=[tj l j 0]; raw(n,5:13)=y'; raw(n,46:49)=cmd';
     a=t004_observe(tj,y,pTruth); raw(n,:)=row(a,l,j,cmd,nan(4,1),nan(4,1),nan(9,1)); metric=t004_metrics(metric,'observe',a);
     if any(a.margin<0), phase='ACTUAL_STAGE_VIOLATION'; stop=true; break; end
     if ~attempted, attempted=true; metric=t004_metrics(metric,'attempt',u,cfg.Ts); end
     raw(n,50:53)=u'; % actual RHS call attempted; no duration credited until accepted node
     [ks(:,j),~,D]=wmm_truth(tj,y,u,pTruth,mode); raw(n,54:57)=D'; raw(n,58:66)=ks(:,j)'; stages(j)=a;
    end
    if stop, break; end
    phase='ACCEPTED_NODE'; next=base+cfg.hPlant/6*(ks(:,1)+2*ks(:,2)+2*ks(:,3)+ks(:,4)); tn=(5*k+l)*cfg.hPlant;
    n=n+1; raw(n,1:4)=[tn l 0 0]; raw(n,5:13)=next'; raw(n,46:49)=cmd'; raw(n,50:53)=u';
    a=t004_observe(tn,next,pTruth); raw(n,:)=row(a,l,0,cmd,u,nan(4,1),nan(9,1)); metric=t004_metrics(metric,'observe',a);
    if any(a.margin<0), phase='ACTUAL_NODE_VIOLATION'; stop=true; break; end
    nextMetric=metric;
    if tickCompleted==0, nextMetric=t004_metrics(nextMetric,'completed_control',u,cfg.Ts); end
    nextMetric=t004_metrics(nextMetric,'step',stages,u,cfg.hPlant);
    x=next; metric=nextMetric; tickCompleted=tickCompleted+1;
   end
  end
 catch E
  stop=true; err=struct('id',E.identifier,'message',getReport(E,'extended','hyperlinks','off'),'stack',E.stack);
 end
 if ~stop&&tickCompleted==5, acceptedTicks=acceptedTicks+1; previous=solve.z; uPrev=u; phase='COMPLETE'; end
 if isempty(diag.controller_s), diag.controller_s=toc(controllerClock); nE2E=nE2E+1; e2e(nE2E)=diag.controller_s; end
 if strcmp(diag.invocation,'CONFIRMED'), knownCalls=knownCalls+1; else, unknownCalls=unknownCalls+1; end
 % One bounded file per attempted tick; no numerical loop reads evidence.
 interval=t004_metrics([],'interval',k,cmd,u,attempted,tickCompleted,phase);
 payload=struct('tick',k,'raw',raw(1:n,:),'solver',solve,'last_accepted_state',x,'completed_substeps',tickCompleted,'metric',metric,'phase',phase,'exception',err,'interval',interval,'fast_diagnostics',diag);
 id=t004_io('mat',fullfile(out,sprintf('tick_%06d.mat',k)),payload);
 journal=struct('tick',k,'previous_sha256',lastHash,'mat',id,'rows',n,'completed_substeps',tickCompleted,'phase',phase,'accepted_steps',metric.steps,'accepted_ticks',acceptedTicks,'J',metric.J,'interval',interval);
 ji=t004_io('journal',fullfile(out,sprintf('commit_%06d.json',k)),journal); lastHash=ji.sha256;
 result.accepted_ticks=acceptedTicks; result.accepted_steps=metric.steps; result.last_hash=lastHash;
 fprintf('%s %s tick=%d steps=%d phase=%s invocation=%s controller_s=%.6f\n',cluster,backend,k,metric.steps,phase,diag.invocation,diag.controller_s);
 if stop, result.failed_tick=k; result.failed_phase=phase; result.status='FAILED_PARTIAL'; break; end
 if strcmp(cluster,'Q5b')&&k==19
  early=struct('status','HOLD','ticks',acceptedTicks,'steps',metric.steps,'last_hash',lastHash,'state',x,'metric',t004_metrics(metric,'final',1),'solver_count',nTiming,'wall_s',timing(1:nTiming));
  try
   [~,~,es,et]=committed(out,cfg,T,lastHash,metric,acceptedTicks);
   assert(es==100&&et==20&&acceptedTicks==20&&metric.steps==100&&nTiming==20&&metric.command_ticks==20&&metric.control_ticks==20&&metric.attempted_ticks==20&&metric.violations==0&&metric.min_margin>=0&&early.metric.full_horizon&&isfinite(metric.J));
   [msg,wid]=lastwarn; assert(isempty(msg)&&isempty(wid));
   early.fast_accounting=fastCommitted(out,graphID,20);
   assert(wrapperAttempts==20&&knownCalls==20&&unknownCalls==0&&early.fast_accounting.confirmed==20&&early.fast_accounting.unknown==0&&nE2E==20);
   early.status='PASS';
  catch E
   early.error_id=E.identifier; early.error=getReport(E,'extended','hyperlinks','off');
  end
  result.early_gate=t004_io('json',fullfile(out,'early_gate_20_ticks.json'),early);
  fprintf('PAPER_OPPOSING_EARLY_GATE=%s TICKS=%d STEPS=%d\n',early.status,acceptedTicks,metric.steps);
  if ~strcmp(early.status,'PASS'), result.failed_tick=k; result.failed_phase='EARLY_GATE'; result.status='FAILED_PARTIAL'; break; end
 end
end
if strcmp(cluster,'Q5b')&&~isfield(result,'early_gate')
 early=struct('status','HOLD','ticks',acceptedTicks,'steps',metric.steps,'last_hash',lastHash,'state',x,'metric',t004_metrics(metric,'final',1),'solver_count',nTiming,'failure_phase',result.failed_phase);
 result.early_gate=t004_io('json',fullfile(out,'early_gate_20_ticks.json'),early);
end
[P,I,steps,ticks]=committed(out,cfg,T,lastHash,metric,acceptedTicks);
result.fast_accounting=fastCommitted(out,graphID,numel(I));
assert(result.fast_accounting.confirmed==knownCalls&&result.fast_accounting.unknown==unknownCalls&&result.fast_accounting.attempts==wrapperAttempts);
result.backend=backend; result.graph_id=graphID; result.graph_builds=1; result.graph_build_s=g.build_s; result.graph_setup_s=graphSetup;
result.wrapper_attempts=wrapperAttempts; result.confirmed_optimizer_calls=knownCalls; result.unknown_optimizer_calls=unknownCalls;
result.controller_timing=timingSummary(e2e(1:nE2E),cfg.Ts);
result.journal_count=numel(I);
result.control_interval_count=numel(I);
result.control_intervals=t004_io('mat',fullfile(out,'control_intervals.mat'),I);
result.control_interval_semantics='Command admitted separately; applied means actual truth call attempted; completed_duration only accepted substeps; DU2 on positive-duration intervals, attempted_DU2 separately including zero-duration attempt; no artificial initial jump.';
t004_io('mat',fullfile(out,'accepted_grid.mat'),P);
metric=t004_metrics(metric,'final',T); result.metric=metric; result.last_accepted_state=x;
if metric.full_horizon&&isempty(result.failed_tick)&&ticks==round(T/cfg.Ts)&&steps==round(T/cfg.hPlant)&&metric.violations==0
 assert(wrapperAttempts==100&&knownCalls==100&&unknownCalls==0&&nE2E==100&&metric.min_margin>=0&&metric.command_ticks==100&&metric.control_ticks==100&&metric.attempted_ticks==100);
 [msg,wid]=lastwarn; assert(isempty(msg)&&isempty(wid),'FASTQ5:Warning','Unexpected final warning');
 result.status='FULL_HORIZON_RECORDED_PENDING_SA';
end
timing=sort(timing(1:nTiming)); result.solver_count=nTiming; result.admitted_commands=metric.command_ticks;
if nTiming>0, result.timing=struct('p50',quant(timing,.5),'p95',quant(timing,.95),'max',timing(end),'deadline_misses',sum(timing>cfg.Ts)); else, result.timing=[]; end
result.derived_status='HOLD';
try
 t004_plot(out,P,I); result.derived_status='RECORDED_PENDING_SA';
catch E
 result.derived_error=getReport(E,'extended','hyperlinks','off');
end
t004_io('case_terminal',fullfile(out,'case_terminal.json'),result);
end
function v=row(a,l,j,cmd,u,D,rhs)
v=[a.t l j 1 a.x' a.X' a.dX' a.Xd' a.dXd' a.kb' a.e' a.ev' a.margin' cmd' u' D' rhs'];
end
function v=quant(x,p)
a=1+(numel(x)-1)*p; i=floor(a); v=x(i)+(a-i)*(x(ceil(a))-x(i));
end
function [P,I,steps,ticks]=committed(out,cfg,T,lastHash,metric,acceptedTicks)
% Independently verify durable ordered journal and committed MAT identities.
commits=dir(fullfile(out,'commit_*.json')); mats=dir(fullfile(out,'tick_*.mat')); assert(numel(commits)==numel(mats)); I=cell(numel(commits),1); U2=0; DU2=0; lastU=[]; priorPhase='COMPLETE';
prevHash='GENESIS'; steps=0; ticks=0; Jgrid=0;
% Bounded accepted grid, no resampling. Columns t,X,Xd,e,kb,command,applied,cumulative J.
P=nan(round(T/cfg.hPlant)+1,26); initial=load(fullfile(out,'initial_node.mat'),'payload'); aa=initial.payload;
P(1,1:17)=[aa.t aa.X' aa.Xd' aa.e' aa.kb']; P(1,26)=0;
for j=0:numel(commits)-1
 jf=fullfile(out,sprintf('commit_%06d.json',j)); mf=fullfile(out,sprintf('tick_%06d.mat',j));
 assert(strcmp(priorPhase,'COMPLETE'),'T004:JournalOrder','Tick after incomplete interval');
 q=t004_io('readjson',jf); t004_io('validate_journal',q); assert(isstruct(q)&&isscalar(q)&&isnumeric(q.tick)&&isscalar(q.tick)&&q.tick==j&&ischar(q.previous_sha256)&&strcmp(q.previous_sha256,prevHash)&&isstruct(q.mat)&&ischar(q.mat.path)&&strcmpi(q.mat.path,mf));
 assert(all(cellfun(@(v)isnumeric(v)&&isscalar(v)&&isfinite(v)&&v>=0&&v==fix(v),{q.rows,q.completed_substeps,q.accepted_steps,q.accepted_ticks}))&&q.rows<=26&&q.completed_substeps<=5&&isnumeric(q.J)&&isscalar(q.J)&&isfinite(q.J)&&q.J>=0&&ischar(q.phase));
 mid=t004_io('hash',mf); assert(isequal(mid,q.mat)); a=load(mf,'payload'); assert(a.payload.tick==j&&size(a.payload.raw,1)==q.rows&&a.payload.completed_substeps==q.completed_substeps);
 assert(isequaln(a.payload.interval,q.interval)&&strcmp(a.payload.phase,q.phase)&&a.payload.metric.steps==q.accepted_steps&&a.payload.metric.J==q.J);
 I{j+1}=a.payload.interval; priorPhase=q.phase;
 if q.completed_substeps>0
  u=q.interval.applied; U2=U2+q.interval.completed_duration*sum(u.^2);
  if ~isempty(lastU), DU2=DU2+sum((u-lastU).^2)/cfg.Ts; end; lastU=u;
 end
 rows=a.payload.raw; assert(size(rows,2)==66); ix=find(rows(:,3)==0&rows(:,2)>0&rows(:,4)==1); assert(numel(ix)>=q.completed_substeps);
 for l=1:q.completed_substeps
  v=rows(ix(l),:); assert(v(2)==l&&abs(v(1)-(5*j+l)*cfg.hPlant)<=1e-12&&isequal(v(46:49)',q.interval.command)&&isequal(v(50:53)',q.interval.applied)); stageRows=rows(rows(:,2)==l&rows(:,3)>0,:); assert(size(stageRows,1)==4&&isequal(stageRows(:,3),(1:4)')&&all(stageRows(:,4)==1)&&all(all(isfinite(stageRows(:,54:66))))&&isequal(stageRows(:,46:49),repmat(q.interval.command',4,1))&&isequal(stageRows(:,50:53),repmat(q.interval.applied',4,1)));
  Jgrid=Jgrid+500*cfg.hPlant/6*([1 2 2 1]*sum(stageRows(:,34:37).^2,2))+.1*cfg.hPlant*sum(v(50:53).^2);
  P(steps+l+1,:)=[v(1) v(14:17) v(22:25) v(34:37) v(30:33) v(46:49) v(50:53) Jgrid];
 end
 steps=steps+q.completed_substeps; assert(abs(Jgrid-q.J)<=1e-10*max(1,abs(q.J)));
 ticks=ticks+double(strcmp(q.phase,'COMPLETE')); assert(q.accepted_steps==steps&&q.accepted_ticks==ticks);
 jid=t004_io('hash',jf); prevHash=jid.sha256;
end
assert(strcmp(prevHash,lastHash)&&steps==metric.steps&&ticks==acceptedTicks&&abs(U2-metric.U2)<=1e-10*max(1,abs(metric.U2))&&abs(DU2-metric.DU2)<=1e-10*max(1,abs(metric.DU2))); P=P(1:steps+1,:);
end

function a=fastCommitted(out,graphID,n)
% Independently reconcile durable backend, invocation and accepted warm-start evidence.
a=struct('attempts',0,'confirmed',0,'unknown',0,'accepted',0,'graph_id',graphID);
assert(numel(dir(fullfile(out,'solve_intent_*.json')))==n);
previous=[]; uPrev=zeros(4,1); p=wmm_config('PAPER_FULLTRACK'); x=p.x0;
for k=0:n-1
 v=load(fullfile(out,sprintf('tick_%06d.mat',k)),'payload'); v=v.payload;
 it=t004_io('readjson',fullfile(out,sprintf('solve_intent_%06d.json',k))); d=v.fast_diagnostics;
 assert(strcmp(it.backend,'N0_FAST_A_AD_SQP_V1')&&strcmp(it.graph_id,graphID)&&it.tick==k&&it.wrapper_attempt==1&&strcmp(it.invocation,'UNKNOWN'));
 assert(strcmp(d.backend,it.backend)&&strcmp(d.graph_id,graphID)&&d.tick==k&&d.wrapper_attempt==1&&isscalar(d.controller_s)&&isfinite(d.controller_s)&&d.controller_s>=0);
 assert(isequal(d.x,x)&&isequal(d.uPrev,uPrev)&&isequal(it.x,x)&&isequal(it.uPrev,uPrev));
 a.attempts=a.attempts+1; s=v.solver;
 if strcmp(d.invocation,'CONFIRMED')
  assert(isstruct(s)&&isscalar(s.wall_s)&&isfinite(s.wall_s)&&s.wall_s>=0&&isequal(s.wall_s,d.solver_s)); a.confirmed=a.confirmed+1;
 else
  assert(strcmp(d.invocation,'UNKNOWN')); a.unknown=a.unknown+1;
 end
 if isstruct(s)
  assert(strcmp(s.backend,it.backend));
  if ~isempty(s.guess), assert(isequal(s.guess,n0_warm_start(previous))); end
  if s.accepted
   assert(s.verification.accepted&&s.verification.max_c<=0&&all(abs(s.u)<=60)&&isequal(s.u,s.z(1:4)));
   if ~isempty(v.interval.command), assert(isequal(v.interval.command,s.u)); end
   a.accepted=a.accepted+1;
  else
   assert(isempty(v.interval.command)&&~v.interval.attempted&&v.completed_substeps==0);
  end
 else
  assert(isempty(v.interval.command)&&~v.interval.attempted&&v.completed_substeps==0);
 end
 if strcmp(v.phase,'COMPLETE'), previous=s.z; uPrev=v.interval.applied; x=v.last_accepted_state; assert(isequal(uPrev,s.u)); end
end
end
function a=timingSummary(x,Ts)
if isempty(x), a=[]; else, x=sort(x); a=struct('count',numel(x),'p50',quant(x,.5),'p95',quant(x,.95),'max',x(end),'deadline_misses',sum(x>Ts)); end
end

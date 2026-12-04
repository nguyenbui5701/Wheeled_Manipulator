function out=n0_fast_nlp_native_v1_r2_offline_run(pub,stage,data,token,history)
assert(strcmp(token,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R2_GO'));
clock=tic; emit=@(name,obj)boundedJSON(pub,stage,name,obj);
raw=@(name,obj)boundedRaw(pub,stage,name,obj);
logwrite=@(name,s)boundedLog(pub,stage,name,s);
out=struct('status','NATIVE_STOP_PARTIAL','backend','N0_FAST_A_AD_IPOPT_NATIVE_V1','A_pass',false,'B_pass',false,'solver_accepted',false,'actual_trajectories',0,'truth_access',0,'candidate_application',0);
out.qualification=n0_fast_nlp_native_v1_r2_qualify(emit,raw,logwrite,history);
assert(out.qualification.direct&&out.qualification.convex&&out.qualification.failure);
emit('graph_build_intent.json',struct('attempt',1));
g=n0_fast_graph(wmm_config('PAPER_FULLTRACK'),n0_config());
assert(strcmp(g.id,'N0_FAST_A_AD_SQP_V1')); emit('graph_build_done.json',struct('backend',g.id,'build_s',g.build_s));
for k=1:2
 c=data(k); id=char('A'+k-1); assert(strcmp(c.id,id));
 t=tic; z=n0_warm_start(c.previous); assert(isequal(typecast(z,'uint64'),typecast(c.guess,'uint64'))&&all(abs(z)<=60));
 f=n0_fast_cache(g,.05,c.x,c.up); api=n0_fast_nlp_native_v1_cache(g,f.context); clear f
 emit(['init_' id '_graph_intent.json'],struct('attempt',1,'z',z,'context',api.context));
 q=api.evaluate(z,api.p);
 rid=raw(['init_' id '_graph.mat'],q); emit(['init_' id '_graph_done.json'],struct('raw',rid,'cache',api.stats()));
 emit(['init_' id '_scalar_intent.json'],struct('attempt',1,'z',z));
 st=tic; pred=n0_predict(.05,c.x,z,g.p,g.cfg); scalar_s=toc(st);
 [terms,cs,errors]=scalarCheck(pred,q,api.context,z);
 sid=raw(['init_' id '_scalar.mat'],struct('prediction',pred,'terms',terms,'c',cs,'errors',errors,'z',z));
 feasible=all(q.c<=0)&&all(cs<=0);
 pass=all(errors<=1e-10)&&all(abs(z)<=60)&&((k==1&&feasible)||(k==2&&any(q.c>0)&&any(cs>0)));
 emit(['init_' id '_scalar_done.json'],struct('raw',sid,'pass',pass,'errors',errors,'strict_feasible',feasible,'scalar_s',scalar_s));
 emit(['case_' id '_setup_done.json'],struct('pass',pass,'elapsed_s',toc(t),'bit_exact',true));
 if k==1
  out.A_pass=pass; if ~pass, out.status='NATIVE_A_HOLD'; break; end
 else
  out.B_pass=pass; if ~pass, out.status='NATIVE_B_INITIAL_HOLD'; break; end
  out=solveB(g,api,z,c,emit,raw,logwrite,out);
 end
 clear api
end
out.elapsed_s=toc(clock);
end
function out=solveB(g,api,z,c,emit,raw,logwrite,out)
L=n0_fast_nlp_native_v1_ledger(emit,'solver_B'); solver=[]; owners={};
out.status='NATIVE_SOLVER_HOLD';
try
  emit('solver_B_build_intent.json',struct('attempt',1)); t=tic;
  H=n0_fast_nlp_native_v1_hessian(g); hbuild=toc(t); t=tic;
  [solver,owners,registration,options]=n0_fast_nlp_native_v1_r2_build(80,265,160,api.evaluate,H,L,emit,'solver_B');
  emit('solver_B_build_done.json',struct('registration',{registration},'options',options,'hessian_build_s',hbuild,'solver_build_s',toc(t)));
  before=api.stats();
  r=n0_fast_nlp_native_v1_invoke(solver,owners,L,z,api.p,-60*ones(80,1),60*ones(80,1),-inf(160,1),zeros(160,1),emit,raw,logwrite,'solver_B');
  clear solver; clear owners;
  emit('solver_B_ownership_cleared.json',struct('solver_cleared_before_owners',true,'unload_verified',false));
  after=api.stats(); delta=diffStats(before,after);
 out=postB(g,api,c,emit,raw,out,L,r,delta,H);
catch E
 clear solver; clear owners;
 emit('solver_B_ownership_failure.json',struct('solver_cleared_before_owners',true,'unload_verified',false,'error',E.identifier));
 if ~L.fatal
  reason=E.identifier; if isempty(reason), reason='NATIVE:WorkerException'; end
  L.latch(reason,0);
 end
 out.status='NATIVE_STOP_PARTIAL'; out.solver_accepted=false;
 out.solver_exception=raw('solver_B_exception.mat',struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack));
end
v=L.snapshot(); out.final_ledger=emit('case_B_final_ledger.json',v);
if out.solver_accepted&&~v.eligible, out.solver_accepted=false; out.status='NATIVE_INTEGRITY_HOLD'; end
out.case_B_done=emit('case_B_done.json',struct('pass',out.solver_accepted,'status',out.status,'ledger',out.final_ledger));
end
function out=postB(g,api,c,emit,raw,out,L,r,delta,H)
  out.solver=struct('account',r.account_receipt,'raw',r.raw,'log',r.transcript,'ledger',r.final_ledger,'adapter_flag',r.adapter_flag,'wall_s',r.wall_s,'cpu_s',r.cpu_s,'cache_delta',delta);
  out.status='NATIVE_SOLVER_HOLD';
  if ~r.acceptable_account||L.fatal, return; end
  if delta.requests~=sum(r.account.ledger.A)||delta.hits+delta.misses~=delta.requests||delta.rollout_attempts~=delta.misses||delta.rollout_success~=delta.misses||r.hessian_attempts~=r.account.ledger.A(5)||r.hessian_success~=r.hessian_attempts
   L.latch('CACHE_ACCOUNTING_MISMATCH',0); emit('solver_B_cache_hold.json',delta); return
  end
  v=r.return; ss=r.stats;
  if ~rawValid(v,ss), L.latch('RAW_RETURN_OR_STATS_INVALID',0); return; end
  % Complete raw native history is already retained in typed MAT. No
  % decimation, no positive status if the declared history bound is exceeded.
  if ~historyValid(ss), L.latch('ITERATION_HISTORY_INVALID',0); return; end
  L.checkLive();
  emit('diagnostic_B_graph_intent.json',struct('attempt',1)); tt=tic;
  try, qf=api.evaluate(v.x,api.p); L.checkLive(); catch E, L.latch(E.identifier,0); rethrow(E); end
  gid=raw('diagnostic_B_graph.mat',qf); emit('diagnostic_B_graph_done.json',struct('raw',gid,'elapsed_s',toc(tt)));
  L.checkLive(); emit('diagnostic_B_hessian_intent.json',struct('attempt',1)); tt=tic;
  try, HH=full(H(v.x,api.p,1,v.lam_g)); shape(HH,[80 80]); L.checkLive(); catch E, L.latch(E.identifier,0); rethrow(E); end
  [d,details]=kkt(v,qf,HH); hid=raw('diagnostic_B_kkt.mat',details);
  emit('diagnostic_B_hessian_done.json',struct('raw',hid,'elapsed_s',toc(tt),'diagnostic',d));
  out.kkt=d;
  if r.adapter_flag~=1||d.primal>1e-8||any(abs(v.x)>60)||d.f_error>1e-10||d.g_error>1e-10, return; end
  L.checkLive(); emit('verifier_B_intent.json',struct('attempt',1,'adapter_flag',1,'native_status',ss.return_status)); tt=tic;
  try, [ver,pa]=n0_verify_solution(v.x,v.f,1,d.primal,.05,c.x,c.up,g.p,g.cfg); L.checkLive(); catch E, L.latch(E.identifier,0); rethrow(E); end
  vid=raw('verifier_B_result.mat',struct('verification',ver,'prediction',pa));
  emit('verifier_B_done.json',struct('raw',vid,'accepted',ver.accepted,'status',ver.status,'elapsed_s',toc(tt)));
  last=L.snapshot(); out.solver_accepted=ver.accepted&&strcmp(ver.status,'ACCEPTED')&&d.stationarity<=1e-6&&d.dual_sign<=1e-6&&d.complementarity<=1e-6&&last.eligible;
  if out.solver_accepted, out.status='NATIVE_OFFLINE_RECORDED_PENDING_SA'; end
  out.verifier=vid;
end
function [terms,c,errors]=scalarCheck(p,q,ctx,z)
for n={'X','dX','state','Xd','dXd','kb','e','ev','margin'}
 if strcmp(n{1},'state'), shape(p.(n{1}),[9 21]); else, shape(p.(n{1}),[4 21]); end
end
U=reshape(z,4,20); du=diff([ctx.uPrev U],1,2)/.05;
ep=p.e(:,1:20); vp=p.ev(:,1:20);
terms=[.05*500*sum(ep(:).^2),.05*10*sum(vp(:).^2),.05*.1*sum(U(:).^2),.05*.001*sum(du(:).^2),500*sum(p.e(:,21).^2)];
c=[reshape(p.e(:,2:end)-p.kb(:,2:end),80,1);reshape(-p.e(:,2:end)-p.kb(:,2:end),80,1)];
errors=[discrep(q.J,sum(terms)),discrep(q.c,c),discrep(q.state,p.state),discrep(q.X,p.X),discrep(q.dX,p.dX),discrep(ctx.ref,p.Xd),discrep(ctx.dref,p.dXd),discrep(ctx.kb,p.kb),discrep(max([0;q.c;abs(z)-60]),max([0;c;abs(z)-60]))];
shape(terms,[1 5]); shape(c,[160 1]); shape(errors,[1 9]);
end
function e=discrep(a,b), e=norm(a(:)-b(:),inf)/max([1;abs(a(:));abs(b(:))]); end
function shape(x,s), assert(isa(x,'double')&&isreal(x)&&~issparse(x)&&isequal(size(x),s)&&all(isfinite(x(:)))); end
function d=diffStats(a,b)
d=struct(); for n=fieldnames(a)', d.(n{1})=b.(n{1})-a.(n{1}); end
end
function ok=rawValid(v,s)
ok=false;
try
 for n={'x','lam_x'}, shape(v.(n{1}),[80 1]); end
 for n={'g','lam_g'}, shape(v.(n{1}),[160 1]); end
 shape(v.f,[1 1]);
 assert(islogical(s.success)&&isscalar(s.success)&&ischar(s.return_status)&&~isempty(s.return_status));
 assert(isnumeric(s.iter_count)&&isreal(s.iter_count)&&isscalar(s.iter_count)&&isfinite(s.iter_count)&&s.iter_count>=0&&s.iter_count<=100&&s.iter_count==fix(s.iter_count));
 ok=true;
catch
end
end
function ok=historyValid(s)
ok=false;
try
 h=s.iterations; names={'obj','inf_pr','inf_du','mu','d_norm','regularization_size','alpha_pr','alpha_du'};
 n=numel(h.obj); assert(n>=1&&n<=101);
 for k=1:numel(names), x=h.(names{k}); assert(isnumeric(x)&&isreal(x)&&numel(x)==n&&all(isfinite(x(:)))); end
 ok=true;
catch
end
end
function [d,detail]=kkt(v,q,H)
lm=v.lam_g; lx=v.lam_x; z=v.x;
station=q.grad+q.GC*lm+lx;
comp=[lm.*(-v.g);max(lx,0).*(60-z);max(-lx,0).*(z+60)];
G=q.GC'; eye80=eye(80); active=[G(abs(v.g)<=1e-8,:);eye80(abs(z-60)<=1e-8,:);-eye80(abs(z+60)<=1e-8,:)];
sv=svd(G); sa=svd(active); rankG=sum(sv>max(size(G))*eps(max([0;sv]))); rankA=sum(sa>max(size(active))*eps(max([0;sa])));
d=struct('primal',max([0;v.g;abs(z)-60]),'stationarity',norm(station,inf),'dual_sign',max([0;-lm]),'complementarity',norm(comp,inf),'f_error',discrep(q.J,v.f),'g_error',discrep(q.c,v.g),'hess_symmetry_fro',norm(H-H','fro'),'hess_norm_fro',norm(H,'fro'),'rank_full',rankG,'rank_active',rankA,'active_rows',size(active,1));
assert(all(isfinite(cell2mat(struct2cell(d)))));
detail=struct('diagnostic',d,'stationarity',station,'complementarity',comp,'full_singular_values',sv,'active_singular_values',sa,'hessian',H,'lam_x',lx,'lam_g',lm,'active_rows',active);
end
function checkStage(stage,add)
d=dir(fullfile(stage,'*')); d=d(~[d.isdir]); assert(sum([d.bytes])+add<=44*2^20,'NATIVE:StageBound','Worker evidence exceeds reserved stage bound');
end
function id=boundedJSON(pub,stage,name,obj)
checkStage(stage,2^16);
assert(numel(unicode2native([jsonencode(obj,'PrettyPrint',true) newline],'UTF-8'))<=2^16);
id=pub('json',fullfile(stage,name),obj); assert(id.bytes<=2^16&&isequaln(id,pub('hash',id.path)));
end
function id=boundedLog(pub,stage,name,s)
b=uint8(unicode2native(s,'UTF-8'));
if numel(b)>2^21
 md=java.security.MessageDigest.getInstance('SHA-256'); md.update(typecast(b(:),'int8'));
 hash=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[]));
 boundedJSON(pub,stage,[name '_overflow.json'],struct('bytes',numel(b),'sha256',hash,'full_transcript_published',false,'status','HOLD'));
 error('NATIVE:TranscriptBound','Native transcript exceeds per-call cap; raw result/account retained');
end
checkStage(stage,2^21); id=pub('bytes',fullfile(stage,name),b); assert(id.bytes==numel(b)&&isequaln(id,pub('hash',id.path)));
end
function id=boundedRaw(pub,stage,name,payload)
cap=2^20; checkStage(stage,cap);
dst=fullfile(stage,name); tmp=[dst '.work.mat']; assert(~isfile(tmp)&&~isfolder(tmp)&&~isfile(dst)&&~isfolder(dst));
save(tmp,'payload','-v7'); a=pub('hash',tmp); assert(a.bytes<=cap,'NATIVE:RawBound','MAT exceeds per-file limit');
v=load(tmp,'payload'); assert(isequaln(v.payload,payload),'NATIVE:MAT','MAT semantic mismatch');
fid=fopen(tmp,'rb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); [bytes,n]=fread(fid,a.bytes,'*uint8'); [~,er]=ferror(fid); assert(n==a.bytes&&er==0); clear own
id=pub('bytes',dst,bytes); assert(id.bytes==a.bytes&&id.crc32==a.crc32&&strcmp(id.sha256,a.sha256)); v=load(dst,'payload'); assert(isequaln(v.payload,payload)); delete(tmp);
end

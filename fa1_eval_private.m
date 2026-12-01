function final=fa1_eval_private(approval,releaseMain,selfSHA,selfBytes)
% FA1-EVAL: private exact-code diagnostic only; no control application.
head='2de6f453504660ed0ab4f13ad771290fa78f4569';
baseMain='b5cca5182c2c10a5d60b1ea1a86bff822ce98eca';
token='SA_T004_FAST_Q5B_FA1_EVAL_GO';
assert(strcmp(approval,token)&&ischar(releaseMain)&&~isempty(regexp(releaseMain,'^[0-9a-f]{40}$','once'))&&~strcmp(releaseMain,baseMain),'FA1:Held','Separate exact-code SA release required');
root='D:\dktn\Results\T004'; repo='D:\dktn\T004_FAST_Q5B_checkout_2de6f4535046';
cas='D:\dktn\Dependencies\casadi-3.7.2-windows64-matlab2018b';
zipPath=[cas '.zip']; self=[mfilename('fullpath') '.m'];
assert(strcmpi(self,'D:\dktn\FA1_private\fa1_eval_private.m')&&strcmpi(canon(self),self));
assert(isfolder(root)&&strcmpi(canon(root),root));
assert(strcmp(get(0,'Diary'),'off'),'FA1:Ownership','Fresh session must have diary off');
initial=session(); pub=[]; consumed=false; admitted=false; postOK=false; diag=[]; pre=[]; codeID=[];
attempt=fullfile(root,['FAST_Q5B_FA1_EVAL_' char(java.util.UUID.randomUUID())]);
assert(java.io.File(attempt).mkdir()&&strcmpi(canon(attempt),attempt));
stage=fullfile(attempt,'stage'); outer=fullfile(attempt,'outer');
assert(java.io.File(stage).mkdir()&&java.io.File(outer).mkdir());
marker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5B_FA1_EVAL_' head '.marker']);
lt=datetime('now','TimeZone','local');
rec=struct('status','STOP_NOT_INVOKED','head',head,'main',releaseMain,'token',token,'attempt',attempt,'repo',repo,'pid',feature('getpid'),'matlab',version,'os',system_dependent('getos'),'architecture',computer('arch'),'initial',initial,'utc_start',utc(),'local_start',char(lt),'timezone',char(lt.TimeZone),'utc_offset',char(tzoffset(lt)),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0,'actual_optimizer_calls',0,'actual_closed_loop_trajectories',0,'truth_access_count',0,'candidate_applications',0,'consumed',false,'command',sprintf('fa1_eval_private(''%s'',''%s'',''%s'',%d)',approval,releaseMain,selfSHA,selfBytes));
emergency(fullfile(stage,'STARTED.json'),rec);
log=fullfile(stage,'runtime.log');
try
 assert(ispc&&strcmp(computer('arch'),'win64')&&strcmp(version('-release'),'2023b')&&contains(version,'23.2.0.2515942')&&usejava('jvm'));
 assert(~any(rec.pid==[23672 9880 13616 4520 21964 22908 6392 19732 7660 2180])&&isempty(initial.warning)&&isempty(initial.warning_id)&&isempty(initial.casadi)&&isempty(initial.handles));
 [lm,lx,lc]=inmem('-completenames'); assert(~any(contains(lower([string(lm(:));string(lx(:));string(lc(:))]),'casadi')));
 assert(isempty(which('n0_fast_pub'))&&isempty(which('n0_fast_graph'))&&strcmp(get(0,'Diary'),'off'));
 [~,mem]=memory; rec.ram=mem.PhysicalMemory.Available; rec.disk=double(java.io.File(root).getUsableSpace());
 assert(rec.ram>=2*2^30&&rec.disk>=2e9&&isfolder(repo)&&strcmpi(canon(repo),repo));
 assert(strcmp(git(repo,'rev-parse HEAD'),head)&&isempty(git(repo,'status --porcelain --untracked-files=all')));
 [rc,v]=system(sprintf('git -C "%s" symbolic-ref -q HEAD',repo)); assert(rc==1&&isempty(strtrim(v)));
 assert(strcmp(git(repo,'remote get-url origin'),'https://github.com/nguyenbui5701/Wheeled_Manipulator.git')&&strcmp(git(repo,'config --local --get core.autocrlf'),'false'));
 refs=git(repo,'ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'); checkRefs(refs,releaseMain,head);
 % Fetch the exact already released documentation commit, not a checkout or branch update.
 git(repo,['fetch --no-tags origin ' releaseMain]);
 task=git(repo,['show ' releaseMain ':Task/T004.md']);
 assert(contains(task,['GO ONLY ' token])&&contains(task,head)&&contains(task,selfSHA),'FA1:Held','Exact code hash and token not released');
 pf=fullfile(repo,'Source','experiments','T004','fast','n0_fast_pub.m');
 assert(strcmp(git(repo,sprintf('hash-object --no-filters -- "%s"',pf)),'a960204195397c89c4d4c03e2d15e8af66e29238'));
 addpath(fileparts(pf),'-begin'); rehash; assert(strcmpi(which('n0_fast_pub'),pf)&&nargin('n0_fast_pub')==-2); pub=@n0_fast_pub;
 codeID=pub('hash',self); assert(codeID.bytes==selfBytes&&strcmp(codeID.sha256,selfSHA));
 diary(log); diary on;
 [inputPins,old]=inputs(pub,root);
 assert(strcmp(old.head,head)&&strcmp(old.status,'CASE_HOLD')&&old.pid==2180&&old.consumed&&old.integrity&&isequaln(old.source_pre,old.source_post)&&isequaln(old.history_pre,old.history_post));
 assert(strcmp(old.token,'SA_T004_FAST_Q5B_GO')&&strcmp(old.main,'10abe6281a44fadd8dee0b1d0ceb317ac8baf057'));
 pre=struct('code',codeID,'inputs',{inputPins},'source',{sourceProof(pub,repo,head,releaseMain,old)},'dependency',{dependencyProof(pub,cas,zipPath,old)},'markers',{markers(pub,root,old,marker,false)});
 emit(pub,stage,'source_pre.json',pre.source,2^20);
 emit(pub,stage,'dependency_pre.json',pre.dependency,4*2^20);
 emit(pub,stage,'input_pre.json',pre.inputs,2^17);
 emit(pub,stage,'markers_pre.json',pre.markers,2^16);
 data=makePoints(pub,root,inputPins);
 saveRaw(pub,stage,'fixed_points.mat',data,2^17);
 ledger=plan(); emit(pub,stage,'fixed_ledger.json',ledger,2^18);
 dirs={'Source/model','Source/reference','Source/controllers/nmpc','Source/controllers/nmpc/fast'};
 for k=1:numel(dirs), addpath(fullfile(repo,strrep(dirs{k},'/','\')),'-begin'); end
 rehash; rec.parser=parserProof(repo); emit(pub,stage,'parser.json',rec.parser,2^16);
 addpath(cas,'-begin'); rehash;
 for k=1:numel(old.dependency.api_names)
  w=which(old.dependency.api_names{k}); assert(strcmpi(w,old.dependency.api_paths{k})&&strcmpi(canon(w),w));
 end
 assert(strcmp(char(casadi.CasadiMeta.version()),'3.7.2'));
 [w,wi]=lastwarn; assert(isempty(w)&&isempty(wi)&&isequal(initial.handles,sort(fopen('all'))));
 rec.attestation=input('Fresh independent session, no competing heavy task, unused FA1-EVAL authorization? Type T004_UNUSED_CONFIRMED: ','s');
 assert(strcmp(rec.attestation,'T004_UNUSED_CONFIRMED'));
 assert(~isfile(marker)&&~isfolder(marker)); rec.preflight_end=utc(); rec.code=codeID;
 rec.status='PREFLIGHT_PASS'; emit(pub,stage,'preflight.json',rec,2^18);
 admitted=true;
 assert(java.io.File(marker).createNewFile(),'FA1:Consumed','Exclusive marker creation failed'); consumed=true; rec.consumed=true;
 rec.marker=pub('hash',marker); assert(rec.marker.bytes==0&&rec.marker.crc32==0&&strcmp(rec.marker.sha256,old.marker_identity.sha256));
 emit(pub,stage,'consumption.json',rec.marker,4096);
 % All symbolic objects and cache closures are owned by this private worker.
 diag=worker(pub,stage,data,ledger);
 rec.status=diag.status;
catch E
 rec.error=err(E); disp(rec.error.report);
 if consumed, rec.status='EVALUATOR_STOP_PARTIAL'; else, rec.status='STOP_NOT_INVOKED'; end
end
% Worker has returned or exception-unwound; no CasADi object crosses this boundary.
if ~isempty(pub)
 try, rec.before_restore=session(); catch E, rec.restore_capture_error=err(E); end
end
try
 diary off; path(initial.path); cd(initial.cwd);
 rec.after_restore=session(); assert(isequaln(initial,rec.after_restore),'FA1:Cleanup','Session restore mismatch');
 if isfile(log), assert(noWarning(log),'FA1:Warning','Runtime warning'); end
 rec.cleanup_pass=true;
catch E
 rec.cleanup_pass=false; rec.cleanup_error=err(E); rec.status='EVALUATOR_OWNERSHIP_HOLD'; disp(rec.cleanup_error.report);
end
rec.consumed=consumed; rec.admitted=admitted; rec.diag=diag; rec.utc_end=utc();
if ~isempty(pub)
 try
  if ~isempty(pre)
   [inp,old2]=inputs(pub,root);
   src=sourceProof(pub,repo,head,releaseMain,old2); dep=dependencyProof(pub,cas,zipPath,old2); mk=markers(pub,root,old2,marker,consumed);
   emit(pub,stage,'source_post.json',src,2^20); emit(pub,stage,'dependency_post.json',dep,4*2^20);
   emit(pub,stage,'input_post.json',inp,2^17); emit(pub,stage,'markers_post.json',mk,2^16);
   assert(isequaln(pre.inputs,inp)&&isequaln(pre.source,src)&&isequaln(pre.dependency,dep)&&isequaln(pre.markers,mk)&&isequaln(pre.code,pub('hash',self)));
   if consumed, assert(isequaln(rec.marker,pub('hash',marker))); end
   postOK=true;
  end
 catch E
  rec.post_error=err(E); rec.status='EVALUATOR_INTEGRITY_HOLD'; disp(rec.post_error.report);
 end
end
rec.post_identity_pass=postOK; rec.counts=counts(stage);
if strcmp(rec.status,'EVALUATOR_RECORDED_PENDING_SA')||strcmp(rec.status,'EVALUATOR_DIAGNOSTIC_HOLD')
 assert(consumed&&admitted&&postOK&&rec.cleanup_pass&&rec.counts.graph_attempts<=410&&rec.counts.scalar_attempts<=5);
end
final=rec;
try
 assert(~isempty(pub),'FA1:NoPublication','Frozen publication helper unavailable');
 term=emit(pub,stage,'terminal.json',rec,2^18);
 rawBound(attempt,60*2^20);
 pack=fullfile(outer,'stage_packaging.log'); diary(pack); diary on;
 arc=pub('archive',stage,fullfile(attempt,'stage.zip'),{'STARTED.json','terminal.json'});
 diary off; assert(noWarning(pack)); side=pub('hash',[arc.path '.sha256']); verifySide(pub,arc,side);
 st=struct('status',rec.status,'terminal',term,'archive',arc,'sidecar',side,'counts',rec.counts,'cleanup_pass',rec.cleanup_pass,'post_identity_pass',postOK);
 sd=emit(pub,attempt,'stage_final_disposition.json',st,2^17);
 ot=emit(pub,outer,'terminal.json',struct('status',rec.status,'stage',sd,'stage_packaging_log',pub('hash',pack),'session',session(),'code',codeID,'retry_count',0),2^18);
 rawBound(attempt,62*2^20);
 op=fullfile(attempt,'outer_packaging.log'); diary(op); diary on;
 oa=pub('archive',outer,fullfile(attempt,'outer.zip'),{'terminal.json','stage_packaging.log'});
 diary off; assert(noWarning(op)); os=pub('hash',[oa.path '.sha256']); verifySide(pub,oa,os);
 assert(isequaln(initial,session())&&isequaln(pub('hash',term.path),term)&&isequaln(pub('hash',sd.path),sd)&&isequaln(pub('hash',ot.path),ot));
 fd=emit(pub,attempt,'FA1_EVAL_final_disposition.json',struct('status',rec.status,'stage',sd,'outer_terminal',ot,'outer_archive',oa,'outer_sidecar',os,'outer_packaging_log',pub('hash',op),'counts',rec.counts,'consumed',consumed,'retry_count',0),2^17);
 verifySide(pub,arc,side); verifySide(pub,oa,os);
 verifyArchive(pub,stage,arc); verifyArchive(pub,outer,oa);
 rawBound(attempt,63*2^20);
 comp=emit(pub,attempt,'POST_PUBLICATION_COMPLETION.json',struct('status',rec.status,'final_disposition',fd,'postpublication_checks_completed',true,'post_identity_pass',postOK,'counts',rec.counts),2^16);
 assert(isequaln(pub('hash',fd.path),fd)&&isequaln(pub('hash',comp.path),comp)&&isequaln(initial,session()));
 ret=emit(pub,attempt,'LAUNCHER_RETURN.json',struct('status',rec.status,'completion',comp,'session',session(),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0),2^17);
 assert(isequaln(pub('hash',ret.path),ret)); rawBound(attempt,64*2^20);
 final=struct('status',rec.status,'attempt',attempt,'completion',comp,'return_receipt',ret,'counts',rec.counts);
catch E
 diary off; final.status='EVALUATOR_PUBLICATION_HOLD'; final.error=err(E); final.attempt=attempt;
 if ~consumed&&~isfile(fullfile(attempt,'FA1_EVAL_final_disposition.json')), final.status='STOP_NOT_INVOKED'; end
 emergency(fullfile(attempt,'PUBLICATION_OR_PREFLIGHT_HOLD.json'),struct('status',final.status,'original_status',rec.status,'error',err(E),'consumed',consumed,'counts',counts(stage),'attempt',attempt));
end
fprintf('FA1_EVAL_FINAL=%s\nEVIDENCE=%s\nNO_RETRY\n',final.status,attempt);
end

function out=worker(pub,stage,data,ledger)
p=wmm_config('PAPER_FULLTRACK'); cfg=n0_config(); assert(cfg.algebraTolerance==1e-10&&cfg.fdTolerance==1e-6&&cfg.cap==60&&cfg.Np==20&&cfg.Ts==.05&&cfg.hPred==.01);
emit(pub,stage,'graph_build_intent.json',struct('attempt',1,'utc',utc()),4096);
g=n0_fast_graph(p,cfg);
assert(strcmp(g.id,'N0_FAST_A_AD_SQP_V1'));
emit(pub,stage,'graph_build_done.json',struct('attempt',1,'graph_id',g.id,'build_s',g.build_s),4096);
D=data.directions; hs=data.steps; result=false(5,1); total=0;
for i=1:5
 id=char('A'+i-1); x=data.x(:,i); z=data.z(:,i); up=data.up; tk=.05;
 emit(pub,stage,sprintf('cache_%s_intent.json',id),struct('point',id,'utc',utc()),4096);
 api=n0_fast_cache(g,tk,x,up);
 emit(pub,stage,sprintf('cache_%s_done.json',id),struct('point',id,'status','ADMITTED'),4096);
 b=(i-1)*82; [q,total]=cacheCall(pub,stage,api,z,ledger(b+1),total,true);
 checkQ(q);
 ctx=api.context; assert(isequal(ctx.x,x)&&isequal(ctx.uPrev,up)&&ctx.tk==tk);
 total=graphIntent(pub,stage,ledger(b+2),z,total);
 [J,c,gr,jac,st,X,dX,mass,parts]=g.eval(z,x,up,ctx.ref,ctx.dref,ctx.kb);
 direct=struct('J',full(J),'c',full(c),'grad',full(gr),'GC',full(jac)','state',full(st),'X',full(X),'dX',full(dX));
 mass=full(mass); parts=full(parts); checkQ(direct);
 shape(mass,[16 421]); shape(parts,[9 900]); md=massDiag(mass);
 raw=struct('q',direct,'mass',mass,'finiteParts',parts,'mass_diag',md,'context',ctx);
 rawID=saveRaw(pub,stage,sprintf('g_%03d.mat',b+2),raw,2^20);
 graphDone(pub,stage,ledger(b+2),total,rawID,struct('guard_pass',true));
 clear J c gr jac st X dX mass parts raw
 emit(pub,stage,sprintf('scalar_%s_intent.json',id),struct('point',id,'attempt',i,'utc',utc()),4096);
 a=n0_predict(tk,x,z,p,cfg);
 checkPred(a);
 scalarID=saveRaw(pub,stage,sprintf('scalar_%s.mat',id),a,2^20);
 emit(pub,stage,sprintf('scalar_%s_done.json',id),struct('point',id,'attempt',i,'raw',scalarID),4096);
 qp=objectiveParts(q.X-ctx.ref,q.dX-ctx.dref,z,up,cfg);
 dp=objectiveParts(direct.X-ctx.ref,direct.dX-ctx.dref,z,up,cfg);
 sp=objectiveParts(a.e,a.ev,z,up,cfg);
 qe=q.X-ctx.ref; qm=ctx.kb-abs(qe); de=direct.X-ctx.ref; dm=ctx.kb-abs(de);
 qc=signedC(qe,ctx.kb); dc=signedC(de,ctx.kb); sc=signedC(a.e,a.kb);
 qr=residual(q.c,z); dr=residual(direct.c,z); sr=residual(sc,z);
 comparisons={}; keys={'J','c','grad','GC','state','X','dX'};
 for k=1:numel(keys), n=keys{k}; comparisons{end+1}=comparison(['cache_direct_' n],q.(n),direct.(n)); end
 for n={'state','X','dX'}, k=n{1}; comparisons{end+1}=comparison(['cache_scalar_' k],q.(k),a.(k)); end
 comparisons=[comparisons,{comparison('ref',ctx.ref,a.Xd),comparison('dref',ctx.dref,a.dXd),comparison('kb',ctx.kb,a.kb),comparison('cache_c_rebuilt',q.c,qc),comparison('direct_c_rebuilt',direct.c,dc),comparison('scalar_c',q.c,sc),comparison('direct_margin',qm,dm),comparison('scalar_margin',qm,a.margin),comparison('direct_terms',qp,dp),comparison('scalar_terms',qp,sp),comparison('cache_sum',q.J,sum(qp)),comparison('direct_sum',direct.J,sum(dp)),comparison('scalar_sum',q.J,sum(sp)),comparison('direct_residual',qr,dr),comparison('scalar_residual',qr,sr)}];
 if i==3||i==4
  j=i-2; comparisons{end+1}=comparison('stored_solver_objective',q.J,data.report(j,1));
  comparisons{end+1}=comparison('stored_solver_residual',qr,data.report(j,2));
 end
 agreement=all(cellfun(@(v)v.pass,comparisons));
 sd=stationarity(q.grad,q.GC',q.c,z);
 meta=struct('point',id,'J',q.J,'terms',qp,'direct_terms',dp,'scalar_terms',sp,'signed_c',q.c,'box_slack',60-abs(z),'margin',qm,'initial_min_margin',min(qm(:,1)),'future_min_margin',min(qm(:,2:end),[],'all'),'strict_feasible',all(q.c<=0)&&all(abs(z)<=60),'residual',qr,'scalar_residual',sr,'direct_residual',dr,'comparison',{comparisons},'agreement',agreement,'stationarity',sd,'mass_diag',md);
 saveRaw(pub,stage,sprintf('center_%s.mat',id),meta,2^20);
 fd=nan(10,4,4); ok=false(10,4); skipped=false(10,4);
 for j=1:10
  for k=1:4
   n=b+2+2*((j-1)*4+k-1); zp=z+hs(k)*D(:,j); zm=z-hs(k)*D(:,j);
   if any(abs(zp)>60)||any(abs(zm)>60)
    skipped(j,k)=true;
    emit(pub,stage,sprintf('skip_%03d.json',n+1),struct('plus',ledger(n+1),'minus',ledger(n+2),'status','BOUNDS_NOT_EVALUATED_HOLD'),4096); continue
   end
   [plus,total]=cacheCall(pub,stage,api,zp,ledger(n+1),total,false);
   [minus,total]=cacheCall(pub,stage,api,zm,ledger(n+2),total,false);
   fdJ=(plus.J-minus.J)/(2*hs(k)); adJ=q.grad'*D(:,j);
   fdC=(plus.c-minus.c)/(2*hs(k)); adC=q.GC'*D(:,j);
   cj=comparison('fdJ',fdJ,adJ); cc=comparison('fdC',fdC,adC);
   fd(j,k,:)=[cj.absolute cj.scaled cc.absolute cc.scaled];
   ok(j,k)=cj.scaled<=1e-6&&cc.scaled<=1e-6;
  end
 end
 directionPass=any(ok(:,1:3)&ok(:,2:4),2);
 stats=api.stats(); assert(stats.requests==1+2*sum(~skipped(:))&&stats.misses==stats.requests&&stats.hits==0&&stats.rollouts==stats.requests&&stats.objective_calls==0&&stats.constraint_calls==0);
 result(i)=agreement&&all(directionPass)&&~any(skipped(:));
 saveRaw(pub,stage,sprintf('fd_%s.mat',id),struct('point',id,'errors',fd,'joint_step_pass',ok,'direction_pass',directionPass,'skipped',skipped,'stats',stats,'pass',result(i)),2^18);
 emit(pub,stage,sprintf('point_%s_done.json',id),struct('point',id,'agreement',agreement,'fd_pass',all(directionPass),'skips',sum(skipped(:)),'pass',result(i),'J',q.J,'strict_feasible',meta.strict_feasible,'future_min_margin',meta.future_min_margin,'residual',qr,'stats',stats),4096);
 clear api q direct a md meta qp dp sp plus minus ctx
end
ct=counts(stage); assert(total==ct.graph_attempts&&total<=410&&ct.graph_done==total&&ct.scalar_attempts==5&&ct.scalar_done==5&&ct.cache_attempts==5&&ct.build_attempts==1&&ct.points_done==5);
status='EVALUATOR_DIAGNOSTIC_HOLD'; if all(result)&&total==410, status='EVALUATOR_RECORDED_PENDING_SA'; end
out=struct('status',status,'point_pass',result,'counts',ct,'optimizer_calls',0,'actual_trajectories',0,'truth_access',0,'candidate_application',0);
end

function [q,total]=cacheCall(pub,stage,api,z,row,total,center)
assert(strcmp(row.kind,'CACHE_CENTER')||strcmp(row.kind,'CACHE_FD'));
total=graphIntent(pub,stage,row,z,total); before=api.stats();
q=api.evaluate(z); checkQ(q); after=api.stats();
assert(after.requests==before.requests+1&&after.misses==before.misses+1&&after.rollouts==before.rollouts+1&&after.hits==before.hits);
if center, raw=q; cap=2^20; else, raw=struct('z',z,'J',q.J,'c',q.c); cap=2^15; end
rid=saveRaw(pub,stage,sprintf('g_%03d.mat',row.index),raw,cap);
graphDone(pub,stage,row,total,rid,after);
end
function total=graphIntent(pub,stage,row,z,total)
assert(total<410&&row.index>=1&&row.index<=410); shape(z,[80 1]); assert(all(abs(z)<=60));
total=total+1; emit(pub,stage,sprintf('g_%03d_intent.json',row.index),struct('row',row,'attempt_ordinal',total,'z',z,'utc',utc()),4096);
end
function graphDone(pub,stage,row,total,rid,stats)
emit(pub,stage,sprintf('g_%03d_done.json',row.index),struct('row',row,'attempt_ordinal',total,'raw',rid,'stats',stats,'status','RETURNED_GUARDED_PUBLISHED'),4096);
end
function ledger=plan()
ledger=repmat(struct('index',0,'point','','kind','','direction',0,'step',0,'sign',0),410,1); hs=[1e-2 1e-3 1e-4 1e-5];
n=0;
for i=1:5
 id=char('A'+i-1);
 for kind={'CACHE_CENTER','DIRECT_CENTER'}, n=n+1; ledger(n)=struct('index',n,'point',id,'kind',kind{1},'direction',0,'step',0,'sign',0); end
 for j=1:10, for k=1:4, for s=[1 -1]
  n=n+1; ledger(n)=struct('index',n,'point',id,'kind','CACHE_FD','direction',j,'step',hs(k),'sign',s);
 end, end, end
end
assert(n==410);
end

function data=makePoints(pub,root,ids)
A=cell(2,2);
for c=1:2
 offset=(c-1)*7; prev='GENESIS';
 for k=1:2
  f=ids{offset+k}.path; v=load(f,'payload'); a=v.payload;
  j=pub('readjson',ids{offset+2+k}.path); it=pub('readjson',ids{offset+4+k}.path);
  assert(j.tick==k-1&&a.tick==k-1&&it.tick==k-1&&strcmp(j.previous_sha256,prev)&&strcmp(j.mat.sha256,ids{offset+k}.sha256)&&j.mat.bytes==ids{offset+k}.bytes&&j.mat.crc32==ids{offset+k}.crc32&&strcmpi(j.mat.path,f));
  assert(isequal(it.x(:),a.fast_diagnostics.x)&&isequal(it.uPrev(:),a.fast_diagnostics.uPrev)&&strcmp(it.graph_id,a.fast_diagnostics.graph_id));
  shape(a.fast_diagnostics.x,[9 1]); shape(a.fast_diagnostics.uPrev,[4 1]); shape(a.solver.z,[80 1]); shape(a.solver.guess,[80 1]);
  assert(all(abs(a.solver.z)<=60)&&all(abs(a.solver.guess)<=60));
  A{c,k}=struct('x',a.fast_diagnostics.x,'up',a.fast_diagnostics.uPrev,'z',a.solver.z,'guess',a.solver.guess,'applied',a.interval.applied,'command',a.interval.command,'last',a.last_accepted_state,'steps',a.completed_substeps,'phase',a.phase,'accepted',a.solver.accepted,'exitflag',a.solver.exitflag,'report',[a.solver.fval,a.solver.output.constrviolation],'graph',it.graph_id);
  prev=ids{offset+2+k}.sha256;
 end
 ct=pub('readjson',ids{offset+7}.path);
 assert(strcmp(ct.graph_id,A{c,1}.graph)&&strcmp(A{c,1}.graph,A{c,2}.graph));
 if c==1, assert(strcmp(ct.status,'FULL_HORIZON_RECORDED_PENDING_SA')&&strcmp(ct.mode,'ZERO')&&ct.accepted_ticks==100&&ct.accepted_steps==500);
 else, assert(strcmp(ct.status,'FAILED_PARTIAL')&&strcmp(ct.mode,'PAPER_OPPOSING')&&ct.failed_tick==1&&strcmp(ct.failed_phase,'SOLVER_EXITFLAG')&&ct.accepted_ticks==1&&ct.accepted_steps==5&&strcmp(ct.last_hash,prev)); end
 a=A{c,1}; b=A{c,2};
 assert(a.accepted&&a.exitflag>0&&a.steps==5&&isequal(a.command,a.applied)&&isequal(a.applied,b.up)&&isequal(a.last,b.x)&&isequal(b.guess,[a.z(5:end);a.z(end-3:end)]));
end
a=A{1,1}; b=A{2,1}; c=A{1,2}; d=A{2,2};
assert(isequal(a.x,b.x)&&isequal(a.x,[0;0;0;pi/3;-pi/3;zeros(4,1)])&&isequal(a.up,zeros(4,1))&&isequal(b.up,a.up)&&isequal(a.guess,zeros(80,1))&&isequal(b.guess,a.guess)&&isequal(a.z,b.z)&&isequal(a.applied,b.applied)&&isequal(c.guess,d.guess)&&isequal(c.up,d.up));
assert(c.accepted&&c.exitflag>0&&~d.accepted&&d.exitflag==0&&d.steps==0&&isempty(d.applied)&&isempty(d.command)&&strcmp(d.phase,'SOLVER_EXITFLAG')&&isequal(d.last,b.last));
I=eye(80); directions=[I(:,[1:4 77:80]),ones(80,1)/sqrt(80),repmat([1;-1],40,1)/sqrt(80)];
data=struct('x',[c.x,d.x,c.x,d.x,d.x],'z',[c.guess,d.guess,c.z,d.z,c.z],'up',c.up,'report',[c.report;d.report],'directions',directions,'steps',[1e-2 1e-3 1e-4 1e-5],'tk',.05);
end

function checkQ(q)
shape(q.J,[1 1]); shape(q.c,[160 1]); shape(q.grad,[80 1]); shape(q.GC,[80 160]); shape(q.state,[9 21]); shape(q.X,[4 21]); shape(q.dX,[4 21]);
end
function checkPred(a)
shape(a.state,[9 21]); shape(a.U,[4 20]); shape(a.t,[1 21]);
for n={'X','dX','Xd','dXd','kb','e','ev','margin'}, shape(a.(n{1}),[4 21]); end
end
function shape(a,s)
assert(isa(a,'double')&&isreal(a)&&~issparse(a)&&isequal(size(a),s)&&all(isfinite(a(:))),'FA1:Shape','Invalid numeric output');
end
function q=comparison(id,a,b)
assert(isequal(size(a),size(b))&&isreal(a)&&isreal(b)&&all(isfinite(a(:)))&&all(isfinite(b(:))));
ab=norm(a(:)-b(:),inf); sc=ab/max([1,norm(a(:),inf),norm(b(:),inf)]);
assert(isfinite(ab)&&isfinite(sc)); q=struct('id',id,'absolute',ab,'scaled',sc,'pass',sc<=1e-10);
end
function v=objectiveParts(e,ev,z,up,cfg)
U=reshape(z,4,20); du=diff([up U],1,2)/cfg.Ts; ep=e(:,1:20); vp=ev(:,1:20);
v=[cfg.Ts*sum(ep.*(cfg.Qp*ep),'all'),cfg.Ts*sum(vp.*(cfg.Qv*vp),'all'),cfg.Ts*sum(U.*(cfg.Ru*U),'all'),cfg.Ts*sum(du.*(cfg.Rd*du),'all'),e(:,21)'*cfg.P*e(:,21)]; shape(v,[1 5]);
end
function c=signedC(e,kb)
c=[reshape(e(:,2:end)-kb(:,2:end),80,1);reshape(-e(:,2:end)-kb(:,2:end),80,1)]; shape(c,[160 1]);
end
function r=residual(c,z), r=max([0;c;abs(z)-60]); end
function q=massDiag(mass)
q=struct('eigenvalues',zeros(4,421),'singular_values',zeros(4,421),'condition2',zeros(1,421),'symmetry',zeros(1,421),'map',zeros(421,3));
for k=1:421
 M=reshape(mass(:,k),4,4); q.symmetry(k)=norm(M-M','fro')/max(1,norm(M,'fro'));
 [~,flag]=chol(M); assert(flag==0&&q.symmetry(k)<=1e-10,'FA1:Mass','Mass guard failed at %d',k);
 ev=sort(eig((M+M')/2),'ascend'); s=svd(M); shape(ev,[4 1]); shape(s,[4 1]); q.eigenvalues(:,k)=ev; q.singular_values(:,k)=s;
 if s(end)==0, q.condition2(k)=Inf; else, q.condition2(k)=s(1)/s(end); end
 node=floor((k-1)/21)+1; pos=mod(k-1,21);
 if pos==0, q.map(k,:)=[node 0 0]; else, q.map(k,:)=[node ceil(pos/4) mod(pos-1,4)+1]; end
end
[q.worst_condition,q.worst_column]=max(q.condition2); q.worst_map=q.map(q.worst_column,:); q.min_eigenvalue=min(q.eigenvalues,[],'all'); q.max_eigenvalue=max(q.eigenvalues,[],'all');
end
function q=stationarity(g,A,c,z)
shape(A,[160 80]); shape(g,[80 1]);
plus=z-60; minus=-z-60; I=eye(80); ai=find(c>=-1e-6); pi=find(plus>=-1e-6); mi=find(minus>=-1e-6);
act=[A(ai,:);I(pi,:);-I(mi,:)];
[f,~]=spectrum(A); [s,Vr]=spectrum(act);
gt=g-Vr*(Vr'*g); shape(gt,[80 1]);
q=struct('full',f,'active',s,'active_output_indices',ai,'active_upper_indices',pi,'active_lower_indices',mi,'exact_active_counts',[sum(c==0) sum(plus==0) sum(minus==0)],'violated_counts',[sum(c>0) sum(plus>0) sum(minus>0)],'active_matrix',act,'column_norms',sqrt(sum(A.^2,1)),'gradient_blocks',sqrt(sum(reshape(g,4,20).^2,1)),'gradient_norm2',norm(g),'gradient_norminf',norm(g,inf),'tangent_gradient',gt,'tangent_norm2',norm(gt),'tangent_norminf',norm(gt,inf),'tangent_normalized',norm(gt)/max(1,norm(g)),'feasible',all(c<=0)&&all(abs(z)<=60),'interpretation','ROW_SPACE_PROXY_NOT_ACTUAL_KKT_OR_SQP_HESSIAN');
end
function [q,Vr]=spectrum(A)
if isempty(A)
 q=struct('singular_values',zeros(0,1),'rank',0,'effective_rank',0,'tau',0,'min_nonzero',[],'nonzero_ratio',[],'condition','EMPTY','rows',size(A,1),'columns',size(A,2)); Vr=zeros(80,0); return
end
[~,S,V]=svd(A,'econ'); s=diag(S); assert(all(isfinite(s))&&isreal(s));
mx=max(s); tau=max(size(A))*eps(1)*mx; n=sum(s>tau); ne=sum(s>1e-8*mx); Vr=V(:,1:n);
mn=[]; ratio=[]; status='ZERO';
if n>0
 mn=s(n); ratio=s(1)/mn; status='FULL_MIN_DIMENSION';
 if n<min(size(A)), status='RANK_DEFICIENT_INFINITE'; end
end
q=struct('singular_values',s,'rank',n,'effective_rank',ne,'tau',tau,'min_nonzero',mn,'nonzero_ratio',ratio,'condition',status,'rows',size(A,1),'columns',size(A,2));
end

function [ids,old]=inputs(pub,root)
bases={'FAST_Q5A_R2_71652591-a4f7-4e09-8c7b-0022028ba4c6','FAST_Q5B_b7044d0a-e198-4f65-852b-6f213e093380'};
files={'tick_000000.mat','tick_000001.mat','commit_000000.json','commit_000001.json','solve_intent_000000.json','solve_intent_000001.json','case_terminal.json'};
sizes=[16351 17532 973 1031 418 611 4263;16875 3845 970 836 418 613 4190];
hashes={...
'8354bcc6ed075e763c1791c7ea53693b89d17c6dc3267169f6d0fa186a806a3f','dc89dee81b9e3942ad3a83cb843a78e487b36729e70228949d64723678ffe4eb','f2fc8549dadc4ec66e025beb87f9f37ea43c07b9774880d21386d1c79209b69a','76039a15a855e2c51fe1fc6ec3bf89804fb228e989f2aa804af0dfc6ce2d90d9','7a1566b4491e16b3d0a7a8309d9af738f81d751af13b66752bdb4e4def6dcbef','3a96b122f20b32c44dc2f839af02ec070182c934ed4e3b06e5234d1d0d45adb1','1964e5323b44aadcfcec16a8fc9b960e5136976cd8119bba3404277b2ff84fa8';...
'546c4a802c51c249a001f7c996bebeb827a8378453bcd2f339edff9e7b6a66be','c00029382ae49ca9133c27eb56c90e0ca16927e84ae0615bd0cb6abf738ba65b','6389d2bfff062b8ce1f10c771c40518da9055a2ba0b0b5c37e7bf7955fa8f6b7','49b3fdfa5ae07780156fb199ed48dbe0333f0714b5c47f54e1540e781cecdd7b','c1e98c8a7e8fbc5b0d4452630b52470c1c88ead5d6e09328d6408983fd03fca3','eac8963ce89bbae2c32a8968a43115b946495fccc5b507b1c952a5087a17d73b','045b9a0a9d8629032dfde8247bb39d666a8cc1173af97bbb9cac332f89e6a2b7'};
ids=cell(15,1);
for i=1:2, for j=1:7
 f=fullfile(root,bases{i},'stage',files{j}); a=pub('hash',f); assert(a.bytes==sizes(i,j)&&strcmp(a.sha256,hashes{i,j})); ids{(i-1)*7+j}=a;
end, end
f=fullfile(root,bases{2},'stage','terminal.json'); a=pub('hash',f);
assert(a.bytes==2307272&&strcmp(a.sha256,'dbcd775ca109b0eeb9a3ee6bd1bd6db4b42d6470a03ac3daa10586673f17ed53')); ids{15}=a;
old=pub('readjson',f);
end
function rows=sourceProof(pub,repo,head,mainHead,old)
assert(strcmp(git(repo,'rev-parse HEAD'),head)&&isempty(git(repo,'status --porcelain --untracked-files=all')));
[rc,v]=system(sprintf('git -C "%s" symbolic-ref -q HEAD',repo)); assert(rc==1&&isempty(strtrim(v)));
assert(strcmp(git(repo,'remote get-url origin'),'https://github.com/nguyenbui5701/Wheeled_Manipulator.git')&&strcmp(git(repo,'config --local --get core.autocrlf'),'false'));
checkRefs(git(repo,'ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'),mainHead,head);
assert(strcmp(git(repo,'rev-parse --verify "HEAD^{tree}"'),'3858e022f4e378c15a85543cd53b301733208f56'));
rr=old.source_pre.rows; if iscell(rr), rr=[rr{:}]; end
assert(isstruct(rr)&&numel(rr)==120&&numel(unique({rr.path}))==120);
paths=cellstr(splitlines(string(git(repo,'ls-files')))); assert(numel(paths)==120&&isequal(sort(paths(:)),sort({rr.path}')));
pins=relevantPins(); rows=cell(120,1);
for k=1:120
 e=rr(k); assert(~isempty(regexp(e.path,'^[A-Za-z0-9_. /-]+$','once'))&&~any(strcmp(strsplit(e.path,'/'),'..')));
 f=fullfile(repo,strrep(e.path,'/','\')); assert(startsWith(lower(f),[lower(repo) '\'])&&strcmpi(canon(f),f));
 a=pub('hash',f); b=git(repo,sprintf('rev-parse "HEAD:%s"',e.path));
 assert(strcmp(b,e.blob)&&strcmp(git(repo,sprintf('hash-object --no-filters -- "%s"',f)),b)&&a.bytes==e.bytes&&strcmp(a.sha256,e.sha256));
 rows{k}=struct('path',e.path,'blob',b,'identity',a);
end
for k=1:size(pins,1)
 i=find(strcmp({rr.path},pins{k,1})); assert(isscalar(i)&&strcmp(rr(i).blob,pins{k,2}));
end
end
function p=relevantPins()
p={...
'Source/controllers/nmpc/n0_options.m','64781cda40045e51d10ac41c691b4f919debd9c6';
'Source/controllers/nmpc/n0_config.m','1081e38cedd6c7924dfafa2824bdb79e88cd4d63';
'Source/controllers/nmpc/fast/n0_fast_graph.m','a692c9f6b0ac65883345e39e16feee030447f320';
'Source/controllers/nmpc/fast/n0_fast_cache.m','13f579b06dbf2253d2e1fa9efa65199f9a72f2a5';
'Source/controllers/nmpc/fast/n0_fast_solve.m','36bac44441f3e95d875724a2502e42d9ec8c2887';
'Source/controllers/nmpc/n0_predict.m','6d812a8c7d9ca9654d30e13493a8c2860ec82b8c';
'Source/controllers/nmpc/n0_verify_solution.m','1867331c314dc59d3e65568f5aec0c70cb60345f';
'Source/controllers/nmpc/n0_warm_start.m','6e27c2b65310f0ebfdc0e5f0383849b04f4c5848';
'Source/controllers/nmpc/n0_cost.m','10416e8d2dd99699223cf7e4d927f478616409c9';
'Source/controllers/nmpc/n0_constraints.m','36fad4c12a9ed41497ec52447a772f8ded2da932';
'Source/controllers/nmpc/n0_admission.m','687c4f04d5da2309b1ed71884eac8dc198e71be5';
'Source/model/wmm_config.m','3d31fcf076aed91cbf4ca0c9eefc14138911d76a';
'Source/model/wmm_matrices.m','a86d40df082560b4df530cabdb5cdf66d08ec02f';
'Source/model/wmm_rhs.m','8ccc1343a4f66a8b74dc2ca7c2c3cd615d0bfcc5';
'Source/model/wmm_reduced.m','9695a04a5037512a5709fe1e5ce0c9960c59a688';
'Source/model/wmm_step.m','3c1b546631434fc2b58deb1df950fa44f89a91d9';
'Source/model/wmm_truth.m','7e6ae4bc30b94c46e972b2ce13f9c7bff37e2634';
'Source/model/wmm_validate.m','c02ab9a5e975c66008d0c564063956e15ae93a32';
'Source/reference/wmm_reference.m','52af5ea7b7227da4ae77f61c1e7daaef391e4428';
'Source/reference/wmm_bound.m','0415ff8326641eb7fae9605efbf701033104c709';
'Source/experiments/T004/fast/n0_fast_q5a_run.m','979c3245f3ae9b1cbd57e577f4e8192bf36b9a1e';
'Source/experiments/T004/fast/n0_fast_q5b_run.m','82193ac5b0169a39a1f634acd55da68a9391ad96';
'Source/experiments/T004/t004_observe.m','8989be45557b10da29ecc094109a040cc9da4254';
'Source/metrics/t004_metrics.m','adec983bc99c116ef7b55a8b187ad6c3ed5ee041';
'Source/experiments/T004/fast/n0_fast_pub.m','a960204195397c89c4d4c03e2d15e8af66e29238';
};
end
function rows=dependencyProof(pub,cas,zipPath,old)
d=old.dependency; assert(strcmp(d.root,cas)&&strcmp(d.version,'3.7.2')&&d.member_count==2698&&strcmpi(canon(cas),cas));
a=pub('hash',zipPath); assert(a.bytes==50817115&&strcmp(a.sha256,'62c14a93949d907e4354c2a30741cfe03a64935b9fd88b2f14ef18edafefb28a')&&isequaln(a,d.archive));
p=d.files; if isstruct(p), p=num2cell(p); end
assert(iscell(p)&&numel(p)==2698); names=cell(2698,1); rows=cell(2699,1); rows{1}=a;
for k=1:2698
 e=p{k}; f=e.path; assert(startsWith(lower(f),[lower(cas) '\'])&&strcmpi(canon(f),f));
 a=pub('hash',f); assert(isequaln(a,e)); names{k}=f; rows{k+1}=a;
end
assert(numel(unique(lower(string(names))))==2698);
dd=dir(fullfile(cas,'**','*')); dd=dd(~[dd.isdir]); actual=cell(numel(dd),1);
for k=1:numel(dd), actual{k}=fullfile(dd(k).folder,dd(k).name); end
assert(isequal(sort(lower(string(actual))),sort(lower(string(names)))));
end
function rows=markers(pub,root,old,marker,consumed)
p=old.history_pre.markers; if isstruct(p), p=num2cell(p); end
assert(iscell(p)&&numel(p)==5); p{6}=old.marker_identity;
folder=fullfile(root,'FAST_A'); rows=cell(6,1); expected=cell(6,1);
for k=1:6
 e=p{k}; assert(strcmpi(fileparts(e.path),folder)); a=pub('hash',e.path);
 assert(isequaln(a,e)&&a.bytes==0&&a.crc32==0&&strcmp(a.sha256,'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'));
 rows{k}=a; [~,n,ext]=fileparts(e.path); expected{k}=[n ext];
end
assert(numel(unique(expected))==6);
if consumed, [~,n,ext]=fileparts(marker); expected{7}=[n ext]; end
d=dir(fullfile(folder,'CONSUMED_*.marker')); assert(~any([d.isdir])&&isequal(sort({d.name}'),sort(expected(:))));
for n={'CONSUMED_FAST_Q5A_5fa7079c9618b90f4598bcf524ff540f2bbb9dc4.marker','CONSUMED_FAST_Q5A_R1_b907c4ea08fbb829bf95703b8c6c676dcec360c5.marker'}
 f=fullfile(folder,n{1}); assert(~isfile(f)&&~isfolder(f));
end
if ~consumed, assert(~isfile(marker)&&~isfolder(marker)); end
end
function rows=parserProof(repo)
p={...
'Source/controllers/nmpc/fast/n0_fast_graph.m',2;
'Source/controllers/nmpc/fast/n0_fast_cache.m',4;
'Source/controllers/nmpc/n0_predict.m',5;
'Source/controllers/nmpc/n0_config.m',0;
'Source/controllers/nmpc/n0_admission.m',5;
'Source/model/wmm_config.m',1;
'Source/model/wmm_matrices.m',2;
'Source/model/wmm_validate.m',1;
'Source/model/wmm_step.m',4;
'Source/model/wmm_reduced.m',3;
'Source/model/wmm_rhs.m',4;
'Source/reference/wmm_reference.m',1;
'Source/reference/wmm_bound.m',1;
'Source/experiments/T004/fast/n0_fast_pub.m',-2};
rows=cell(size(p,1),1);
for k=1:size(p,1)
 expected=fullfile(repo,strrep(p{k,1},'/','\')); [~,n]=fileparts(expected); w=which(n); ar=nargin(n);
 rows{k}=struct('name',n,'expected',expected,'actual',w,'expected_arity',p{k,2},'actual_arity',ar,'pass',strcmpi(w,expected)&&ar==p{k,2});
end
assert(all(cellfun(@(v)v.pass,rows)));
end

function q=counts(stage)
q=struct('graph_attempts',numel(dir(fullfile(stage,'g_*_intent.json'))),'graph_done',numel(dir(fullfile(stage,'g_*_done.json'))),'scalar_attempts',numel(dir(fullfile(stage,'scalar_*_intent.json'))),'scalar_done',numel(dir(fullfile(stage,'scalar_*_done.json'))),'cache_attempts',numel(dir(fullfile(stage,'cache_*_intent.json'))),'build_attempts',numel(dir(fullfile(stage,'graph_build_intent.json'))),'points_done',numel(dir(fullfile(stage,'point_*_done.json'))),'skipped_pairs',numel(dir(fullfile(stage,'skip_*.json'))));
end
function id=saveRaw(pub,folder,name,payload,cap)
dst=fullfile(folder,name); tmp=[dst '.work.mat']; assert(~isfile(tmp)&&~isfolder(tmp)&&~isfile(dst)&&~isfolder(dst));
save(tmp,'payload','-v7'); a=pub('hash',tmp); assert(a.bytes<=cap,'FA1:RawBound','MAT exceeds per-file limit');
v=load(tmp,'payload'); assert(isequaln(v.payload,payload),'FA1:MAT','MAT semantic mismatch');
fid=fopen(tmp,'rb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); [raw,n]=fread(fid,a.bytes,'*uint8'); [~,er]=ferror(fid); assert(n==a.bytes&&er==0); clear own
id=pub('bytes',dst,raw); assert(id.bytes==a.bytes&&id.crc32==a.crc32&&strcmp(id.sha256,a.sha256)); v=load(dst,'payload'); assert(isequaln(v.payload,payload)); delete(tmp);
end
function id=emit(pub,folder,name,data,cap)
assert(numel(unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8'))<=cap,'FA1:ReceiptBound','Receipt exceeds cap: %s',name);
id=pub('json',fullfile(folder,name),data); assert(id.bytes<=cap&&isequaln(pub('hash',id.path),id));
end
function rawBound(attempt,limit)
d=dir(fullfile(attempt,'**','*')); d=d(~[d.isdir]); total=0;
for k=1:numel(d)
 if contains(d(k).folder,'.zip.verify')||endsWith(d(k).name,'.zip'), continue; end
 total=total+d(k).bytes;
end
assert(total<=limit,'FA1:RawBound','Raw evidence exceeds bound');
end
function verifySide(pub,a,s)
assert(isequaln(pub('hash',a.path),a)&&isequaln(pub('hash',s.path),s)&&strcmp(strtrim(fileread(s.path)),a.sha256));
end
function verifyArchive(pub,folder,a)
assert(isequaln(pub('hash',a.path),a)); mf=pub('readjson',fullfile(folder,'archive_manifest.json')); if isstruct(mf), mf=num2cell(mf); end
d=dir(fullfile(folder,'*')); d=d(~[d.isdir]); names=sort({d.name}); v=dir(fullfile([a.path '.verify'],'*')); v=v(~[v.isdir]); assert(isequal(names,sort({v.name}))&&numel(mf)+1==numel(names));
for k=1:numel(mf)
 e=mf{k}; [~,n,ext]=fileparts(e.path); f=[n ext]; assert(strcmpi(e.path,fullfile(folder,f))&&isequaln(pub('hash',e.path),e));
 x=pub('hash',fullfile([a.path '.verify'],f)); assert(x.bytes==e.bytes&&x.crc32==e.crc32&&strcmp(x.sha256,e.sha256));
end
x=pub('hash',fullfile(folder,'archive_manifest.json')); y=pub('hash',fullfile([a.path '.verify'],'archive_manifest.json')); assert(x.bytes==y.bytes&&x.crc32==y.crc32&&strcmp(x.sha256,y.sha256));
end
function s=session()
[w,wi]=lastwarn; s=struct('path',path,'cwd',pwd,'handles',sort(fopen('all')),'warning',w,'warning_id',wi,'casadi',which('casadi.Function'));
end
function ok=noWarning(f), ok=isempty(regexp(fileread(f),'(?mi)^\s*warning\s*:','once')); end
function e=err(E), e=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack); end
function t=utc(), t=char(datetime('now','TimeZone','UTC')); end
function p=canon(p), p=char(java.io.File(p).getCanonicalPath()); end
function v=git(repo,cmd)
[rc,v]=system(sprintf('git -C "%s" %s 2>&1',repo,cmd)); assert(rc==0,'FA1:Git','%s',v); v=strtrim(v);
end
function checkRefs(v,m,h)
l=splitlines(string(v)); assert(any(l==string(sprintf('%s\trefs/heads/main',m)))&&any(l==string(sprintf('%s\trefs/heads/task/t004-nominal-nmpc',h))));
end
function emergency(dst,data)
assert(~isfile(dst)&&~isfolder(dst)&&java.io.File(dst).createNewFile());
raw=uint8(unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8')); assert(numel(raw)<=2^20);
fid=fopen(dst,'wb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); n=fwrite(fid,raw,'uint8'); [~,er]=ferror(fid); assert(n==numel(raw)&&er==0); clear own
assert(isequaln(jsondecode(fileread(dst)),jsondecode(native2unicode(raw,'UTF-8'))));
end

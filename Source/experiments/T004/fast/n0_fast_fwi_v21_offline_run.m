function out=n0_fast_fwi_v21_offline_run(pub,stage,data,token)
% One offline two-context worker; never returns a commanded or applied input.
assert(strcmp(token,'SA_T004_FAST_Q5B_FWI_OFFLINE_V21_GO'));
clock=tic;
emit=@(name,obj)boundedJSON(pub,stage,name,obj);
raw=@(name,obj)boundedRaw(pub,stage,name,obj);
emit('graph_build_intent.json',struct('attempt',1));
t=tic; g=n0_fast_graph(wmm_config('PAPER_FULLTRACK'),n0_config()); build_s=toc(t);
assert(strcmp(g.id,'N0_FAST_A_AD_SQP_V1'));
emit('graph_build_done.json',struct('backend',g.id,'build_s',build_s));
out=struct('status','FWI_STOP_PARTIAL','backend','N0_FAST_A_AD_SQP_FWI_V21','graph_backend',g.id,'build_s',build_s,'A_pass',false,'B_pass',false,'solver_accepted',false,'actual_trajectories',0,'truth_access',0,'candidate_application',0);
for i=1:2
 id=char('A'+i-1); c=data(i); assert(strcmp(c.id,id));
 t=tic; emit(['cache_' id '_intent.json'],struct('id',id,'tk',.05));
 api=n0_fast_cache(g,.05,c.x,c.up); setup=toc(t);
 emit(['cache_' id '_done.json'],struct('setup_s',setup,'context',api.context));
 assert(isequal(typecast(n0_warm_start(c.previous),'uint64'),typecast(c.guess,'uint64')));
 caseClock=tic; a=n0_fast_fwi_v21_init(g,api,c.previous,id,emit,raw);
 if i==1
  out.A_pass=a.accepted&&strcmp(a.status,'FWI_PASSTHROUGH')&&a.requests==1&&a.qp_attempts==0&&a.rounds==0&&a.scalar_attempts==1&&isequal(typecast(a.z,'uint64'),typecast(c.guess,'uint64'));
  emit('case_A_done.json',struct('pass',out.A_pass,'status',a.status,'setup_s',setup,'elapsed_s',toc(caseClock),'solver_attempts',0));
  if ~out.A_pass, out.status='FWI_A_HOLD'; if strcmp(a.status,'FWI_STRUCTURAL_STOP'), out.status='FWI_STOP_PARTIAL'; end; break; end
 else
  out.B_pass=a.accepted&&strcmp(a.status,'FWI_RESTORED')&&a.initial.violations>0&&a.final.violations==0&&a.requests<=49&&a.qp_attempts<=16&&a.rounds<=8&&a.qp_attempts==2*a.rounds&&a.scalar_attempts==1;
  if ~out.B_pass
   out.status='FWI_RESTORATION_HOLD';
   if strcmp(a.status,'FWI_STRUCTURAL_STOP'), out.status='FWI_STOP_PARTIAL'; end
   emit('case_B_done.json',struct('pass',false,'status',a.status,'setup_s',setup,'elapsed_s',toc(caseClock),'solver_attempts',0)); break
  end
  s=n0_fast_fwi_v21_solve(g,api,a,emit,raw);
  out.solver_accepted=s.accepted&&strcmp(s.status,'ACCEPTED')&&strcmp(s.invocation,'CONFIRMED_RETURN');
  out.status='FWI_SOLVER_HOLD';
  if out.solver_accepted, out.status='FWI_OFFLINE_RECORDED_PENDING_SA'; end
  emit('case_B_done.json',struct('pass',out.solver_accepted,'status',s.status,'setup_s',setup,'elapsed_s',toc(caseClock),'solver_attempts',double(s.attempted),'invocation',s.invocation));
 end
 clear api a
end
out.elapsed_s=toc(clock);
end
function checkStage(stage,add)
d=dir(fullfile(stage,'*')); d=d(~[d.isdir]); assert(sum([d.bytes])+add<=44*2^20,'FWI:StageBound','Worker evidence exceeds reserved stage bound');
end
function id=boundedJSON(pub,stage,name,obj)
checkStage(stage,2^14); id=writeJSON(pub,stage,name,obj);
end
function id=boundedRaw(pub,stage,name,obj)
cap=rawCap(name); checkStage(stage,cap); id=saveRaw(pub,stage,name,obj,cap);
end
function cap=rawCap(name)
cap=2^19;
if ~isempty(regexp(name,'^init_[AB]_g_[0-9]+\.mat$','once')), cap=2^18;
elseif endsWith(name,'_problem.mat'), cap=327680;
elseif contains(name,'_qp_'), cap=196608;
end
end
function id=writeJSON(pub,stage,name,obj)
assert(numel(unicode2native([jsonencode(obj,'PrettyPrint',true) newline],'UTF-8'))<=2^14,'FWI:ReceiptBound','Receipt exceeds cap');
id=pub('json',fullfile(stage,name),obj); assert(id.bytes<=2^14&&isequaln(id,pub('hash',id.path)));
end
function id=saveRaw(pub,folder,name,payload,cap)
dst=fullfile(folder,name); tmp=[dst '.work.mat']; assert(~isfile(tmp)&&~isfolder(tmp)&&~isfile(dst)&&~isfolder(dst));
save(tmp,'payload','-v7'); a=pub('hash',tmp); assert(a.bytes<=cap,'FA1:RawBound','MAT exceeds per-file limit');
v=load(tmp,'payload'); assert(isequaln(v.payload,payload),'FA1:MAT','MAT semantic mismatch');
fid=fopen(tmp,'rb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); [raw,n]=fread(fid,a.bytes,'*uint8'); [~,er]=ferror(fid); assert(n==a.bytes&&er==0); clear own
id=pub('bytes',dst,raw); assert(id.bytes==a.bytes&&id.crc32==a.crc32&&strcmp(id.sha256,a.sha256)); v=load(dst,'payload'); assert(isequaln(v.payload,payload)); delete(tmp);
end

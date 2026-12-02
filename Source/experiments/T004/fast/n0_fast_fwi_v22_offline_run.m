function out=n0_fast_fwi_v22_offline_run(pub,stage,data,token)
% One offline two-context worker; never returns a commanded or applied input.
assert(strcmp(token,'SA_T004_FAST_Q5B_FWI_OFFLINE_V22_GO'));
clock=tic;
emit=@(name,obj)boundedJSON(pub,stage,name,obj);
raw=@(name,obj)boundedRaw(pub,stage,name,obj);
emit('graph_build_intent.json',struct('attempt',1));
t=tic; g=n0_fast_graph(wmm_config('PAPER_FULLTRACK'),n0_config()); build_s=toc(t);
assert(strcmp(g.id,'N0_FAST_A_AD_SQP_V1'));
emit('graph_build_done.json',struct('backend',g.id,'build_s',build_s));
out=struct('status','FWI_STOP_PARTIAL','backend','N0_FAST_A_AD_SQP_FWI_V22','graph_backend',g.id,'build_s',build_s,'A_pass',false,'B_pass',false,'B_initializer_admitted',false,'B_strict_feasible',false,'B_admission_type','NONE','B_restoration_status','','B_graph_gate',[],'B_scalar_gate',[],'B_rounds',0,'B_admitted_qps',0,'solver_accepted',false,'actual_trajectories',0,'truth_access',0,'candidate_application',0);
for i=1:2
 id=char('A'+i-1); c=data(i); assert(strcmp(c.id,id));
 t=tic; emit(['cache_' id '_intent.json'],struct('id',id,'tk',.05));
 api=n0_fast_cache(g,.05,c.x,c.up); setup=toc(t);
 emit(['cache_' id '_done.json'],struct('setup_s',setup,'context',api.context));
 assert(isequal(typecast(n0_warm_start(c.previous),'uint64'),typecast(c.guess,'uint64')));
 caseClock=tic; a=n0_fast_fwi_v22_init(g,api,c.previous,id,emit,raw);
 if i==1
  out.A_pass=a.accepted&&strcmp(a.admission_type,'STRICT_FEASIBLE')&&strcmp(a.status,'FWI_PASSTHROUGH')&&a.requests==1&&a.qp_attempts==0&&a.rounds==0&&a.scalar_attempts==1&&isequal(typecast(a.z,'uint64'),typecast(c.guess,'uint64'));
  emit('case_A_done.json',struct('pass',out.A_pass,'status',a.status,'setup_s',setup,'elapsed_s',toc(caseClock),'solver_attempts',0));
  if ~out.A_pass, out.status='FWI_A_HOLD'; if strcmp(a.status,'FWI_STRUCTURAL_STOP'), out.status='FWI_STOP_PARTIAL'; end; break; end
 else
  out.B_restoration_status=a.restoration_status; out.B_rounds=a.rounds; out.B_admitted_qps=a.admitted_qps;
  out.B_graph_gate=a.graph_gate_receipt; out.B_scalar_gate=a.scalar_gate_receipt;
  strict=a.accepted&&strcmp(a.status,'FWI_RESTORED')&&strcmp(a.admission_type,'STRICT_FEASIBLE')&&a.initial.violations>0&&a.final.violations==0&&a.requests<=49&&a.qp_attempts<=16&&a.rounds<=8&&a.qp_attempts==2*a.rounds&&a.scalar_attempts==1;
  bounded=a.accepted&&strcmp(a.status,'FWI_BOUNDED_INITIALIZER_ADMITTED')&&strcmp(a.admission_type,'BOUNDED_INFEASIBLE')&&strcmp(a.restoration_status,'FWI_BUDGET_HOLD')&&a.initial.violations>0&&a.final.violations>0&&a.requests<=49&&a.qp_attempts==16&&a.admitted_qps==16&&a.rounds==8&&a.accepted_rounds==8&&a.scalar_attempts==1;
  if strict||bounded
   gg=a.graph_gate; sg=a.scalar_gate;
   assert(gg.pass&&sg.pass&&sg.agreement_pass&&gg.graph_feasible==strict&&sg.graph_feasible==strict&&sg.scalar_feasible==strict&&gg.bounded==bounded&&sg.bounded==bounded);
   assert(isequaln(pub('readjson',a.graph_gate_receipt.path),jsondecode(jsonencode(gg)))&&isequaln(pub('readjson',a.scalar_gate_receipt.path),jsondecode(jsonencode(sg))));
   for link={a.graph_gate_receipt,a.scalar_gate_receipt,gg.initial_raw,gg.center_raw,sg.raw}, assert(isequaln(pub('hash',link{1}.path),link{1})); end
   assert(isequaln(sg.graph_gate_receipt,a.graph_gate_receipt)&&gg.center_request<=a.requests);
   out.B_initializer_admitted=true; out.B_strict_feasible=strict; out.B_admission_type=a.admission_type;
  end
  out.B_pass=out.B_initializer_admitted; % initializer admission alias, never a restoration or final-solver PASS
  if ~out.B_pass
   out.status='FWI_RESTORATION_HOLD';
   if strcmp(a.status,'FWI_STRUCTURAL_STOP'), out.status='FWI_STOP_PARTIAL'; end
   emit('case_B_done.json',struct('pass',false,'status',a.status,'setup_s',setup,'elapsed_s',toc(caseClock),'solver_attempts',0)); break
  end
  s=n0_fast_fwi_v22_solve(g,api,a,emit,raw);
  out.solver_accepted=s.accepted&&strcmp(s.status,'ACCEPTED')&&strcmp(s.invocation,'CONFIRMED_RETURN');
  out.status='FWI_SOLVER_HOLD';
  if out.solver_accepted
   if bounded, out.status='FWI_EXPLORATORY_OFFLINE_RECORDED_PENDING_SA'; else, out.status='FWI_OFFLINE_RECORDED_PENDING_SA'; end
  end
  emit('case_B_done.json',struct('pass',out.solver_accepted,'initializer_admitted',out.B_initializer_admitted,'strict_feasible',out.B_strict_feasible,'admission_type',out.B_admission_type,'restoration_status',out.B_restoration_status,'graph_gate',out.B_graph_gate,'scalar_gate',out.B_scalar_gate,'status',s.status,'setup_s',setup,'elapsed_s',toc(caseClock),'solver_attempts',double(s.attempted),'invocation',s.invocation));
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

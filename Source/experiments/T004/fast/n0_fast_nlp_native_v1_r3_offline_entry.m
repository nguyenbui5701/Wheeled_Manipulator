function final=n0_fast_nlp_native_v1_r3_offline_entry(repo,head,releaseMain,manifestSHA,approval,attempt,sessionFn)
% Section63 R3 native infrastructure correction; accepted Q0 mandatory.
base='27bcc301306c739b820d8e043ab08e3ad59980da';
sourceMain='88b00d3fd5d77f2d3db7477652a6d2dfedd54fa7';
token='SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_GO';
assert(strcmp(approval,token)&&~strcmp(releaseMain,sourceMain)&&~isempty(regexp(releaseMain,'^[0-9a-f]{40}$','once'))&&~isempty(regexp(head,'^[0-9a-f]{40}$','once'))&&~isempty(regexp(manifestSHA,'^[0-9a-f]{64}$','once')),'FWI:Held','Separate exact source release required');
root='D:\dktn\Results\T004'; cas='D:\dktn\Dependencies\casadi-3.7.2-windows64-matlab2018b'; zipPath=[cas '.zip'];
assert(isfolder(root)&&strcmpi(canon(root),root)&&isfolder(repo)&&strcmpi(canon(repo),repo)&&strcmp(get(0,'Diary'),'off'));
assert(strcmpi([mfilename('fullpath') '.m'],fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r3_offline_entry.m')));
assert(isa(sessionFn,'function_handle'));
sh=functions(sessionFn); assert(strcmp(sh.function,'n0_fast_nlp_native_v1_r1_session')&&strcmpi(sh.file,fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r1_session.m')));
initial=sessionFn('capture'); pub=[]; historyFn=[]; q0Gate=[]; schemaFn=[]; typedFn=[]; vq=[]; consumed=false; admitted=false; postOK=false; cleanupOK=false; pre=[]; diag=[];
assert(isfolder(attempt)&&strcmp(fileparts(attempt),root)&&startsWith(attempt,[root '\FAST_Q5B_NLP_NATIVE_V1_R3_'])&&~startsWith(attempt,[root '\FAST_Q5B_NLP_NATIVE_V1_R3_Q0_'])&&strcmpi(canon(attempt),attempt));
stage=fullfile(attempt,'stage'); outer=fullfile(attempt,'outer'); assert(java.io.File(stage).mkdir()&&java.io.File(outer).mkdir());
marker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R3_' head '.marker']);
lt=datetime('now','TimeZone','local');
rec=struct('status','STOP_NOT_INVOKED','head',head,'baseline',base,'main',releaseMain,'manifest_sha256',manifestSHA,'token',token,'attempt',attempt,'repo',repo,'pid',feature('getpid'),'matlab',version,'os',system_dependent('getos'),'architecture',computer('arch'),'utc_start',utc(),'local_start',char(lt),'timezone',char(lt.TimeZone),'utc_offset',char(tzoffset(lt)),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0,'actual_trajectories',0,'truth_access',0,'candidate_application',0,'consumed',false);
rec.command=sprintf('n0_fast_nlp_native_v1_r3_offline_entry(''%s'',''%s'',''%s'',''%s'',''%s'',''%s'',sessionFn)',repo,head,releaseMain,manifestSHA,approval,attempt);
emergency(fullfile(stage,'STARTED.json'),rec);
log=fullfile(stage,'runtime.log');
try
 assert(ispc&&strcmp(computer('arch'),'win64')&&strcmp(version('-release'),'2023b')&&contains(version,'23.2.0.2515942')&&usejava('jvm')&&license('test','Optimization_Toolbox'));
 assert(~any(rec.pid==[23672 9880 13616 4520 21964 22908 6392 19732 7660 2180 12236 11868 10600 2756 13636 17340 23048 9740])&&isempty(initial.warning)&&isempty(initial.warning_id)&&initial.absent&&initial.residency_paths_valid&&initial.capture_warning_unchanged&&isempty(initial.inmem_m)&&isempty(initial.inmem_mex)&&isempty(initial.inmem_class)&&isempty(initial.handles));
 [lm,lx,lc]=inmem('-completenames'); assert(~any(contains(lower([string(lm(:));string(lx(:));string(lc(:))]),'casadi')));
 assert(isempty(which('n0_fast_pub'))&&isempty(which('n0_fast_graph')));
 [~,mem]=memory; rec.ram=mem.PhysicalMemory.Available; rec.disk=double(java.io.File(root).getUsableSpace()); assert(rec.ram>=2*2^30&&rec.disk>=2e9);
 verifyRepo(repo,head,releaseMain,base,token,manifestSHA);
 pf=fullfile(repo,'Source','experiments','T004','fast','n0_fast_pub.m');
 assert(strcmp(git(repo,sprintf('hash-object --no-filters -- "%s"',pf)),'a960204195397c89c4d4c03e2d15e8af66e29238'));
 addpath(fileparts(pf),'-begin'); rehash; assert(strcmpi(which('n0_fast_pub'),pf)&&nargin('n0_fast_pub')==-2); pub=@n0_fast_pub;
 addpath(fullfile(repo,'Source','controllers','nmpc','fast'),'-begin'); rehash;
 historyFn=@n0_fast_nlp_native_v1_r3_history; q0Gate=@n0_fast_nlp_native_v1_r3_q0_gate; schemaFn=@n0_fast_nlp_native_v1_r3_schema; typedFn=@n0_fast_nlp_native_v1_r3_typed;
 assert(strcmpi(which('n0_fast_nlp_native_v1_r3_history'),fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r3_history.m'))&&strcmpi(which('n0_fast_nlp_native_v1_r3_q0_gate'),fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r3_q0_gate.m')));
 rec.initial_session=emit(pub,stage,'session_initial.json',initial,2^21);
 diary(log); diary on;
 [inp,old]=inputs(pub,root);
 assert(strcmp(old.head,'2de6f453504660ed0ab4f13ad771290fa78f4569')&&strcmp(old.status,'CASE_HOLD')&&old.pid==2180&&old.consumed&&old.integrity&&isequaln(old.source_pre,old.source_post)&&isequaln(old.history_pre,old.history_post));
 assert(strcmp(old.token,'SA_T004_FAST_Q5B_GO')&&strcmp(old.main,'10abe6281a44fadd8dee0b1d0ceb317ac8baf057'));
 fa=fa1Proof(pub,root); v1=v1Proof(pub,root); v2=v2Proof(pub,root); v21=v21Proof(pub,root); v22=v22Proof(pub,root); vn=nativeProof(pub,root); vr=r1Proof(pub,root,vn); vt=historyFn(pub,root); vq=q0Gate('admit',pub,repo,root,head,releaseMain,manifestSHA,vr.raw,vt);
 assert(vq.pid~=rec.pid);
 pre=struct('inputs',{inp},'source',{sourceProof(pub,repo,head,releaseMain,base,token,manifestSHA,vt)},'dependency',{dependencyProof(pub,cas,zipPath,old)},'fa1',{fa},'v1',{v1},'v2',{v2},'v21',{v21},'v22',{v22},'native_v1',{vn},'native_r1',{vr},'native_r2',{vt},'q0',{vq},'markers',{markers(pub,root,old,fa,v1,v2,v21,v22,vn,vr,vt,vq,marker,false)});
 rec.proof_pre=proofReceipts(pub,stage,pre,'pre');
 assert(numel(rec.proof_pre)==13&&rec.proof_pre{7}.bytes<=2^17&&rec.proof_pre{8}.bytes<=2^17&&rec.proof_pre{9}.bytes<=2^17&&rec.proof_pre{10}.bytes<=2^17&&rec.proof_pre{11}.bytes<=2^17&&rec.proof_pre{12}.bytes<=2^17&&rec.proof_pre{13}.bytes<=2^17);
 data=makeCases(pub,inp);
 rec.fixed_cases=saveRaw(pub,stage,'fixed_cases.mat',data,2^17);
 dirs={'Source/model','Source/reference','Source/controllers/nmpc','Source/controllers/nmpc/fast'};
 for k=1:numel(dirs), addpath(fullfile(repo,strrep(dirs{k},'/','\')),'-begin'); end
 addpath(cas,'-begin'); rehash;
 rec.parser_receipts=parserProof(pub,stage,repo);
 for k=1:numel(old.dependency.api_names)
  w=which(old.dependency.api_names{k}); assert(strcmpi(w,old.dependency.api_paths{k})&&strcmpi(canon(w),w));
 end
 assert(strcmp(char(casadi.CasadiMeta.version()),'3.7.2'));
 apiNames={'casadi.Callback','casadi.Function','casadi.MX','casadi.DM','casadi.Sparsity','casadi.nlpsol','casadi.has_nlpsol','casadi.CasadiMeta'}; apiPaths=cell(size(apiNames));
 for k=1:numel(apiNames)
  apiPaths{k}=which(apiNames{k}); assert(~isempty(apiPaths{k})&&startsWith(lower(apiPaths{k}),[lower(cas) '\'])&&strcmpi(canon(apiPaths{k}),apiPaths{k}));
 end
 rec.native_api=emit(pub,stage,'native_api.json',struct('names',{apiNames},'paths',{apiPaths},'casadi_version',char(casadi.CasadiMeta.version()),'solver_probe',false,'actual_qualification','AFTER_CONSUMPTION'),2^14);
 rec.admission_session=emit(pub,stage,'session_admission.json',sessionFn('capture'),2^21);
 % Prospective size check on compact terminal and individual session receipts.
 assert(rec.initial_session.bytes<=2^21&&rec.admission_session.bytes<=2^21);
 rec.attestation=input('Fresh independent session, no competing heavy task, unused NLP-NATIVE-V1 authorization? Type T004_UNUSED_CONFIRMED: ','s');
 assert(strcmp(rec.attestation,'T004_UNUSED_CONFIRMED'));
 [w,wi]=lastwarn; assert(isempty(w)&&isempty(wi)&&isequal(initial.handles,sort(fopen('all'))));
 assert(~isfile(marker)&&~isfolder(marker));
 rec.preflight_end=utc(); rec.status='PREFLIGHT_PASS';
 % Prospectively reserve worst-case structured payload before consuming.
 % Maximum 11 typed MATs *1MiB, three captured native transcripts*2MiB,
 % 100 routine JSON*64KiB; post proofs3.8125MiB, sessions10MiB,
 % Publication overhead15.9375MiB. Add 2x128KiB R2/Q0 post proofs and
 % 1MiB temporary MAT coexistence. Prospective reserve 54.5MiB, original caps unchanged.
 current=rawBytes(attempt); workerReserve=12*2^20+3*2^21+100*2^16;
 postReserve=3997696+4*2^17; overhead=16711680;
 reserve=workerReserve+postReserve+5*2^21+overhead;
 assert(reserve==54*2^20+4*2^17&&current+reserve<=64*2^20,'NATIVE:ProspectiveBound','Insufficient raw evidence reservation');
 ds=dir(fullfile(stage,'*')); ds=ds(~[ds.isdir]);
 assert(sum([ds.bytes])+workerReserve<=44*2^20,'NATIVE:ProspectiveStageBound','Insufficient worker stage reservation');
 rec.size_plan=emit(pub,stage,'size_plan.json',struct('current_bytes',current,'reserved_bytes',reserve,'total_bound',64*2^20,'worker_reserved_bytes',workerReserve,'typed_mat_max',11,'mat_cap',2^20,'mat_temporary_peak_extra',2^20,'native_log_max',3,'native_log_cap',2^21,'routine_json_cap',2^16,'worker_json_max',100,'worker_stage_cap',44*2^20,'post_proof_reserved_bytes',postReserve,'publication_overhead_reserved_bytes',overhead,'v22_proof_cap',2^17),2^14);
 assert(jsonSize(rec)<=2^17);
 rec.preflight=emit(pub,stage,'preflight.json',rec,2^18);
 % Verify all compact preflight links and exact parser inventory before consumption.
 assert(numel(rec.parser_receipts)==40);
 verifyLinks(pub,rec.proof_pre); verifyLinks(pub,rec.parser_receipts); verifyLinks(pub,{rec.initial_session,rec.admission_session,rec.fixed_cases,rec.native_api,rec.size_plan,rec.preflight});
 verifyRepo(repo,head,releaseMain,base,token,manifestSHA);
 admitted=true; assert(java.io.File(marker).createNewFile(),'FWI:Consumed','Exclusive marker failed'); consumed=true; rec.consumed=true;
 rec.marker=pub('hash',marker); assert(rec.marker.bytes==0&&rec.marker.crc32==0&&strcmp(rec.marker.sha256,old.marker_identity.sha256));
 emit(pub,stage,'consumption.json',rec.marker,4096);
 emit(pub,stage,'worker_intent.json',struct('utc',utc(),'backend','N0_FAST_A_AD_IPOPT_NATIVE_V1'),4096);
 workerHistory=vr; workerHistory.q0=vq;
 diag=n0_fast_nlp_native_v1_r3_offline_run(pub,stage,data,token,workerHistory); rec.worker_returned=true;
 rec.status=diag.status;
catch E
 if consumed, rec.status='NATIVE_STOP_PARTIAL'; else, rec.status='STOP_NOT_INVOKED'; end
 disp(getReport(E,'extended','hyperlinks','off')); rec.error_id=E.identifier;
 rec.error=safeError(pub,stage,'runtime_error.json',E);
end
% All graph and cache objects are confined to the worker.
try
 if ~isempty(pub), rec.before_restore=emit(pub,stage,'session_before_restore.json',sessionFn('capture'),2^21); end
catch E
 cleanupOK=false; rec.status='NATIVE_OWNERSHIP_HOLD'; rec.capture_error_id=E.identifier; rec.capture_error=safeError(pub,stage,'capture_error.json',E);
end
try
 diary off; path(initial.path); cd(initial.cwd); after=sessionFn('capture');
 if ~isempty(pub), rec.after_restore=emit(pub,stage,'session_after_restore.json',after,2^21); end
 assert(sessionFn('equal',initial,after),'NATIVE:Cleanup','Verified absence or session mismatch');
 if isfile(log), dd=dir(log); assert(dd.bytes<=2^21&&noWarning(log),'NATIVE:WarningOrLogBound','Runtime warning or diary bound'); end
 assert(isfield(rec,'before_restore')&&isfield(rec,'after_restore'));
 cleanupOK=true;
catch E
 rec.status='NATIVE_OWNERSHIP_HOLD'; rec.cleanup_error_id=E.identifier;
 rec.cleanup_error=safeError(pub,stage,'cleanup_error.json',E);
end
if ~isempty(pub)&&~isempty(pre)
 try
  [inp,old2]=inputs(pub,root); fa=fa1Proof(pub,root); v1=v1Proof(pub,root); v2=v2Proof(pub,root); v21=v21Proof(pub,root); v22=v22Proof(pub,root); vn=nativeProof(pub,root); vr=r1Proof(pub,root,vn); vt=historyFn(pub,root); vq=q0Gate('recheck',pub,vq);
  post=struct('inputs',{inp},'source',{sourceProof(pub,repo,head,releaseMain,base,token,manifestSHA,vt)},'dependency',{dependencyProof(pub,cas,zipPath,old2)},'fa1',{fa},'v1',{v1},'v2',{v2},'v21',{v21},'v22',{v22},'native_v1',{vn},'native_r1',{vr},'native_r2',{vt},'q0',{vq},'markers',{markers(pub,root,old2,fa,v1,v2,v21,v22,vn,vr,vt,vq,marker,consumed)});
  rec.proof_post=proofReceipts(pub,stage,post,'post');
  assert(numel(rec.proof_post)==13&&rec.proof_post{7}.bytes<=2^17&&rec.proof_post{8}.bytes<=2^17&&rec.proof_post{9}.bytes<=2^17&&rec.proof_post{10}.bytes<=2^17&&rec.proof_post{11}.bytes<=2^17&&rec.proof_post{12}.bytes<=2^17&&rec.proof_post{13}.bytes<=2^17);
  assert(isequaln(pre,post),'NATIVE:PostIdentity','Pre/post source or input/history proof differs');
  for j=1:13, assert(rec.proof_pre{j}.bytes==rec.proof_post{j}.bytes&&strcmp(rec.proof_pre{j}.sha256,rec.proof_post{j}.sha256),'NATIVE:PostBytes','Pre/post proof bytes differ'); end
  if consumed, assert(isequaln(rec.marker,pub('hash',marker))); end
  postOK=true;
 catch E
  rec.status='NATIVE_INTEGRITY_HOLD'; rec.post_error=safeError(pub,stage,'post_error.json',E);
 end
end
if ~isempty(pub)
 pairCount=0; if isfield(rec,'proof_pre')&&isfield(rec,'proof_post'), pairCount=min(numel(rec.proof_pre),numel(rec.proof_post)); end
 try
  rec.identity_gate=emit(pub,stage,'identity_gate.json',struct('pass',postOK,'proof_pairs',pairCount,'independent_of_session',true),2^16);
 catch E
  rec.identity_gate_error_id=E.identifier; rec.status='NATIVE_PUBLICATION_HOLD';
 end
 try
  rec.session_gate=emit(pub,stage,'session_gate.json',struct('pass',cleanupOK,'independent_of_identity',true,'unload_verified',false),2^16);
 catch E
  rec.session_gate_error_id=E.identifier; rec.status='NATIVE_PUBLICATION_HOLD';
 end
end
rec.consumed=consumed; rec.admitted=admitted; rec.diag=diag; rec.cleanup_pass=cleanupOK; rec.post_identity_pass=postOK; rec.counts=counts(stage); rec.utc_end=utc();
try
 assert(rec.counts.initializer_A<=1&&rec.counts.initializer_B<=1&&rec.counts.scalar<=2&&rec.counts.fixture_native<=2&&rec.counts.fixture_build<=2&&rec.counts.solver<=1&&rec.counts.solver_build<=1&&rec.counts.verifier<=1&&rec.counts.build<=1&&rec.counts.diagnostic_graph<=1&&rec.counts.diagnostic_hessian<=1);
 if strcmp(rec.status,'NATIVE_OFFLINE_RECORDED_PENDING_SA')
  assert(consumed&&admitted&&cleanupOK&&postOK&&rec.counts.initializer_A==1&&rec.counts.initializer_B==1&&rec.counts.graph_done==2&&rec.counts.scalar==2&&rec.counts.scalar_done==2&&rec.counts.fixture_native==2&&rec.counts.fixture_build==2&&rec.counts.solver==1&&rec.counts.solver_build==1&&rec.counts.build==1&&rec.counts.diagnostic_graph==1&&rec.counts.diagnostic_hessian==1&&rec.counts.verifier==1&&diag.A_pass&&diag.B_pass&&diag.solver_accepted);
  verifyLinks(pub,{rec.identity_gate,rec.session_gate});
  verifyAdmission(pub,stage,diag,schemaFn,typedFn);
 end
catch E
 rec.status='NATIVE_INTEGRITY_HOLD'; rec.budget_error_id=E.identifier;
end
final=struct('status',rec.status,'attempt',attempt);
try
 assert(~isempty(pub),'FWI:NoPublication','Frozen helper unavailable');
 assert(isstruct(rec)&&islogical(rec.cleanup_pass)&&islogical(rec.post_identity_pass)&&rec.retry_count==0);
 term=emit(pub,stage,'terminal.json',rec,2^18);
 rawBound(attempt,55*2^20);
 pack=fullfile(outer,'stage_packaging.log'); diary(pack); diary on;
 arc=pub('archive',stage,fullfile(attempt,'stage.zip'),{'STARTED.json','terminal.json'});
 diary off; assert(noWarning(pack)&&arc.bytes<=512*2^20); physicalBound(attempt); side=pub('hash',[arc.path '.sha256']); verifySide(pub,arc,side);
 sd=emit(pub,attempt,'stage_final_disposition.json',struct('status',rec.status,'terminal',term,'archive',arc,'sidecar',side,'counts',rec.counts),2^17);
 osess=emit(pub,outer,'session_outer.json',sessionFn('capture'),2^21);
 ot=emit(pub,outer,'terminal.json',struct('status',rec.status,'stage',sd,'stage_packaging_log',pub('hash',pack),'session',osess,'retry_count',0),2^18);
 rawBound(attempt,57*2^20);
 op=fullfile(attempt,'outer_packaging.log'); diary(op); diary on;
 oa=pub('archive',outer,fullfile(attempt,'outer.zip'),{'terminal.json','stage_packaging.log','session_outer.json'});
 diary off; assert(noWarning(op)&&oa.bytes<=512*2^20); physicalBound(attempt); os=pub('hash',[oa.path '.sha256']); verifySide(pub,oa,os);
 verifyLinks(pub,{term,sd,ot,osess});
 if cleanupOK
  assert(sessionFn('equal',initial,sessionFn('capture'))); verifyLinks(pub,{rec.initial_session,rec.before_restore,rec.after_restore});
  assert(sessionFn('equal',pub('readjson',rec.initial_session.path),pub('readjson',rec.after_restore.path))&&sessionFn('equal',pub('readjson',rec.initial_session.path),pub('readjson',osess.path)));
 end
 fd=emit(pub,attempt,'NATIVE_OFFLINE_final_disposition.json',struct('status',rec.status,'stage',sd,'outer_terminal',ot,'outer_archive',oa,'outer_sidecar',os,'outer_packaging_log',pub('hash',op),'counts',rec.counts,'consumed',consumed,'retry_count',0),2^17);
 verifySide(pub,arc,side); verifySide(pub,oa,os); verifyArchive(pub,stage,arc); verifyArchive(pub,outer,oa);
 rawBound(attempt,58*2^20);
 comp=emit(pub,attempt,'POST_PUBLICATION_COMPLETION.json',struct('status',rec.status,'final_disposition',fd,'postpublication_checks_completed',true,'post_identity_pass',postOK,'cleanup_pass',cleanupOK,'counts',rec.counts),2^16);
 verifyLinks(pub,{fd,comp});
 rs=emit(pub,attempt,'session_return.json',sessionFn('capture'),2^21);
 if cleanupOK, assert(sessionFn('equal',initial,sessionFn('capture'))&&sessionFn('equal',pub('readjson',rs.path),pub('readjson',rec.initial_session.path))); end
 ret=emit(pub,attempt,'ENTRY_RETURN.json',struct('status',rec.status,'completion',comp,'session',rs,'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0),2^17);
 verifyLinks(pub,{ret,rs}); rawBound(attempt,60*2^20); physicalBound(attempt);
 final=struct('status',rec.status,'attempt',attempt,'completion',comp,'entry_return',ret,'counts',rec.counts);
catch E
 diary off; final.status='NATIVE_PUBLICATION_HOLD';
 if ~consumed&&~isfile(fullfile(attempt,'NATIVE_OFFLINE_final_disposition.json')), final.status='STOP_NOT_INVOKED'; end
 emergency(fullfile(attempt,'PUBLICATION_OR_PREFLIGHT_HOLD.json'),struct('status',final.status,'original_status',rec.status,'error',err(E),'consumed',consumed,'counts',counts(stage),'attempt',attempt));
end
fprintf('NATIVE_OFFLINE_ENTRY_FINAL=%s\nEVIDENCE=%s\nNO_RETRY\n',final.status,attempt);
end

function verifyRepo(repo,head,mainHead,base,token,manifestSHA)
assert(strcmp(git(repo,'rev-parse HEAD'),head)&&isempty(git(repo,'status --porcelain --untracked-files=all')));
[rc,v]=system(sprintf('git -C "%s" symbolic-ref -q HEAD',repo)); assert(rc==1&&isempty(strtrim(v)));
assert(strcmp(git(repo,'remote get-url origin'),'https://github.com/nguyenbui5701/Wheeled_Manipulator.git')&&strcmp(git(repo,'config --local --get core.autocrlf'),'false'));
assert(strcmp(git(repo,'rev-parse --verify "HEAD^"'),'f500612bc90d567fc8cd9ac90c602db432c18f21')&&strcmp(git(repo,'rev-parse --verify "HEAD^^^"'),base));
refs=splitlines(string(git(repo,'ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc refs/heads/task/t004-fast-q5b-fwi-v1 refs/heads/task/t004-fast-q5b-fwi-v2 refs/heads/task/t004-fast-q5b-fwi-v21 refs/heads/task/t004-fast-q5b-fwi-v22 refs/heads/task/t004-fast-q5b-nlp-native-v1 refs/heads/task/t004-fast-q5b-nlp-native-v1-r1 refs/heads/task/t004-fast-q5b-nlp-native-v1-r2 refs/heads/task/t004-fast-q5b-nlp-native-v1-r3')));
assert(any(refs==string(sprintf('%s\trefs/heads/main',mainHead)))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-nominal-nmpc','2de6f453504660ed0ab4f13ad771290fa78f4569')))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-fwi-v1','2f433af1c27670340bc18c3e19a8b1286a313a0f')))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-fwi-v2','4910c09184d8502c0d641275c5a62405f5ed19bc')))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-fwi-v21','9550d2e49f9746aca70da19856c391badefd9662')))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-fwi-v22','d4e6edb0d57ab5ae86c50a4ad46766dc2d7a5029')))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-nlp-native-v1','02aa5e3f1235d204858b68b633f5f34003186bbe')))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-nlp-native-v1-r1','a123d292ff5e8d608ede298bb871219ccfe8b215')))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-nlp-native-v1-r2',base)))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-nlp-native-v1-r3',head))));
task=git(repo,['show ' mainHead ':Task/T004.md']);
assert(contains(task,['GO ONLY ' token])&&contains(task,['OWNER_APPROVED_RUNTIME ' token])&&contains(task,head)&&contains(task,manifestSHA),'FWI:Held','Exact distinct release missing');
end
function rows=sourceProof(pub,repo,head,mainHead,base,token,manifestSHA,vt)
verifyRepo(repo,head,mainHead,base,token,manifestSHA);
mp='Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_R3_MANIFEST.json'; mf=pub('hash',fullfile(repo,strrep(mp,'/','\'))); assert(strcmp(mf.sha256,manifestSHA));
sm=pub('readjson',mf.path); assert(strcmp(sm.parent,base)&&strcmp(sm.correction_parent,'f500612bc90d567fc8cd9ac90c602db432c18f21')&&strcmp(sm.proposed_token,token)&&strcmp(sm.runtime,'PROPOSED_HELD')&&sm.final_tree_count==193&&strcmp(sm.self_excluded,mp));
p=rowsOf(sm.preserved,173,{'path','blob','mode'}); a=rowsOf(sm.added,19,{'path','blob','mode','sha256','bytes'}); rr=pub('readjson',vt.source_pre.path); if isstruct(rr), rr=num2cell(rr); end
assert(iscell(rr)&&numel(rr)==173);
paths=cellstr(splitlines(string(git(repo,'ls-files'))));
expected=[cellfun(@(x)x.path,p,'UniformOutput',false);cellfun(@(x)x.path,a,'UniformOutput',false);{mp}];
assert(numel(paths)==193&&numel(unique(expected))==193&&isequal(sort(paths(:)),sort(expected(:))));
oldPaths=cellfun(@(x)x.path,rr,'UniformOutput',false); assert(numel(unique(oldPaths))==173);
rows=cell(193,1);
for k=1:193
 pathName=expected{k}; assert(~isempty(regexp(pathName,'^[A-Za-z0-9_. /-]+$','once'))&&~any(strcmp(strsplit(pathName,'/'),'..')));
 f=fullfile(repo,strrep(pathName,'/','\')); assert(startsWith(lower(f),[lower(repo) '\'])&&strcmpi(canon(f),f));
 b=git(repo,sprintf('rev-parse "HEAD:%s"',pathName)); id=pub('hash',f);
 assert(strcmp(git(repo,sprintf('hash-object --no-filters -- "%s"',f)),b));
 mode=git(repo,sprintf('ls-files --stage -- "%s"',pathName));
 if k<=173
  e=p{k}; j=find(strcmp(oldPaths,pathName)); assert(isscalar(j)); o=rr{j};
  assert(strcmp(e.blob,o.blob)&&strcmp(b,e.blob)&&strcmp(e.mode,o.mode)&&id.bytes==o.identity.bytes&&id.crc32==o.identity.crc32&&strcmp(id.sha256,o.identity.sha256));
  baseRow=git(repo,sprintf('ls-tree %s -- "%s"',base,pathName)); assert(startsWith(baseRow,[e.mode ' blob ' b char(9)]));
 elseif k<=192
  e=a{k-173}; assert(strcmp(b,e.blob)&&id.bytes==e.bytes&&strcmp(id.sha256,e.sha256)&&strcmp(e.mode,'100644'));
 else
  e=struct('mode','100644'); assert(isequaln(id,mf));
 end
 assert(startsWith(mode,[e.mode ' ' b ' 0' char(9)]));
 rows{k}=struct('path',pathName,'blob',b,'mode',e.mode,'identity',id);
end
end
function x=rowsOf(x,n,fields)
if isstruct(x), x=num2cell(x); end
assert(iscell(x)&&numel(x)==n); x=x(:);
for k=1:n
 e=x{k}; assert(isstruct(e)&&isscalar(e)&&isequal(sort(fieldnames(e)),sort(fields(:))));
 assert(ischar(e.path)&&isrow(e.path)&&ischar(e.blob)&&~isempty(regexp(e.blob,'^[0-9a-f]{40}$','once'))&&any(strcmp(e.mode,{'100644','100755'})));
 if isfield(e,'bytes'), assert(isa(e.bytes,'double')&&isscalar(e.bytes)&&isfinite(e.bytes)&&e.bytes>=0&&e.bytes==fix(e.bytes)&&~isempty(regexp(e.sha256,'^[0-9a-f]{64}$','once'))); end
end
end

function data=makeCases(pub,ids)
for i=1:2
 o=(i-1)*7;
 v=load(ids{o+1}.path,'payload'); a=v.payload;
 v=load(ids{o+2}.path,'payload'); b=v.payload; % only measured state and original shifted guess; rejected z is never referenced
 j0=pub('readjson',ids{o+3}.path); j1=pub('readjson',ids{o+4}.path);
 it0=pub('readjson',ids{o+5}.path); it1=pub('readjson',ids{o+6}.path); ct=pub('readjson',ids{o+7}.path);
 assert(j0.tick==0&&j1.tick==1&&a.tick==0&&b.tick==1&&it0.tick==0&&it1.tick==1&&strcmp(j0.previous_sha256,'GENESIS')&&strcmp(j1.previous_sha256,ids{o+3}.sha256));
 for k=1:2
  if k==1, j=j0; else, j=j1; end
  q=ids{o+k}; assert(strcmp(j.mat.sha256,q.sha256)&&j.mat.bytes==q.bytes&&j.mat.crc32==q.crc32&&strcmpi(j.mat.path,q.path));
 end
 assert(isequal(it0.x(:),a.fast_diagnostics.x)&&isequal(it0.uPrev(:),a.fast_diagnostics.uPrev)&&isequal(it1.x(:),b.fast_diagnostics.x)&&isequal(it1.uPrev(:),b.fast_diagnostics.uPrev));
 assert(strcmp(it0.graph_id,it1.graph_id)&&strcmp(it0.graph_id,a.fast_diagnostics.graph_id)&&strcmp(it1.graph_id,b.fast_diagnostics.graph_id)&&strcmp(ct.graph_id,it1.graph_id));
 assert(a.solver.accepted&&a.solver.exitflag>0&&a.completed_substeps==5&&isequal(a.interval.command,a.interval.applied)&&isequal(a.interval.applied,b.fast_diagnostics.uPrev)&&isequal(a.last_accepted_state,b.fast_diagnostics.x));
 assert(isequal(a.fast_diagnostics.x,[0;0;0;pi/3;-pi/3;zeros(4,1)])&&isequal(a.fast_diagnostics.uPrev,zeros(4,1))&&isequal(a.solver.guess,zeros(80,1)));
 z=a.solver.z; guess=b.solver.guess; x=b.fast_diagnostics.x; up=b.fast_diagnostics.uPrev;
 assert(isa(z,'double')&&isreal(z)&&isequal(size(z),[80 1])&&all(isfinite(z))&&all(abs(z)<=60));
 assert(isa(guess,'double')&&isequal(typecast(guess,'uint64'),typecast([z(5:end);z(end-3:end)],'uint64')));
 assert(isa(x,'double')&&isreal(x)&&isequal(size(x),[9 1])&&all(isfinite(x))&&isa(up,'double')&&isreal(up)&&isequal(size(up),[4 1])&&all(isfinite(up)));
 if i==1
  assert(strcmp(ct.status,'FULL_HORIZON_RECORDED_PENDING_SA')&&strcmp(ct.mode,'ZERO')&&ct.accepted_ticks==100&&ct.accepted_steps==500&&b.solver.accepted);
 else
  assert(strcmp(ct.status,'FAILED_PARTIAL')&&strcmp(ct.mode,'PAPER_OPPOSING')&&ct.failed_tick==1&&strcmp(ct.failed_phase,'SOLVER_EXITFLAG')&&ct.accepted_ticks==1&&ct.accepted_steps==5&&strcmp(ct.last_hash,ids{o+4}.sha256));
  assert(~b.solver.accepted&&b.solver.exitflag==0&&b.completed_substeps==0&&isempty(b.interval.applied)&&isempty(b.interval.command)&&isequal(b.last_accepted_state,a.last_accepted_state));
 end
 data(i)=struct('id',char('A'+i-1),'x',x,'up',up,'previous',z,'guess',guess); %#ok<AGROW>
 clear a b v
end
assert(isequal(data(1).previous,data(2).previous)&&isequal(data(1).up,data(2).up)&&isequal(data(1).guess,data(2).guess));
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

function fa=fa1Proof(pub,root)
d=fullfile(root,'FAST_Q5B_FA1_EVAL_ce2ca8cf-74b4-4961-9b26-6afeaf375941');
p={...
'PUBLICATION_OR_PREFLIGHT_HOLD.json',1152,'114059902f45a83fba9a6efeb507d3d463341cbc9d6a6e00cf2bd7a3487e0c57';
'stage/preflight.json',119719,'2e339adcf367a64708efb1bce43e797200085b279e4ac6bee098ca8cadf8de73';
'stage/source_pre.json',49497,'329876478c1f83d414eaf3e68bc482d1998fbee59b2978eed49f20bd9712f6c3';
'stage/source_post.json',49497,'329876478c1f83d414eaf3e68bc482d1998fbee59b2978eed49f20bd9712f6c3';
'stage/dependency_pre.json',768323,'59b3925dac96fc2d030ad3b0c408c963bd38efa040fbce72e3823dd2d6851e24';
'stage/dependency_post.json',768323,'59b3925dac96fc2d030ad3b0c408c963bd38efa040fbce72e3823dd2d6851e24';
'stage/input_pre.json',4288,'2de592d3a276e39015a10978f695177e68e5056c6efd6a94421ef36ec8a2de28';
'stage/input_post.json',4288,'2de592d3a276e39015a10978f695177e68e5056c6efd6a94421ef36ec8a2de28';
'stage/markers_pre.json',1640,'9c0cf8010ec8c2a5fdbb56449bf6dd331edbd8e6f70ebe2d9adb9005deb774c7';
'stage/markers_post.json',1640,'9c0cf8010ec8c2a5fdbb56449bf6dd331edbd8e6f70ebe2d9adb9005deb774c7';
'stage/consumption.json',262,'51d1bc38dbb63162c70cc39a25ebd233dcda03f58699143486ca20bdee1a4e91'};
ids=cell(size(p,1),1);
for k=1:size(p,1)
 a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;
end
h=pub('readjson',ids{1}.path); q=pub('readjson',ids{2}.path); mark=pub('readjson',ids{end}.path);
assert(strcmp(h.status,'EVALUATOR_PUBLICATION_HOLD')&&strcmp(h.original_status,'EVALUATOR_RECORDED_PENDING_SA')&&h.consumed&&h.counts.graph_attempts==410&&h.counts.graph_done==410&&h.counts.scalar_done==5&&h.counts.points_done==5);
assert(q.pid==12236&&strcmp(q.token,'SA_T004_FAST_Q5B_FA1_EVAL_GO')&&strcmp(q.head,'2de6f453504660ed0ab4f13ad771290fa78f4569'));
% Preserve original publication HOLD: only hash identities, do not recover or run any diagnostic.
fa=struct('pins',{ids},'marker',mark,'status',h.status,'counts',h.counts);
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

function v=v1Proof(pub,root)
d=fullfile(root,'FAST_Q5B_FWI_OFFLINE_V1_cbb6bd4b-43a5-4554-a40f-8c4a7ac041de');
p={...
'stage/terminal.json',14002,'d094f06a605f66221338af4f34f64f26d3c259c121b0970c423523648f30b11c';
'outer/terminal.json',987,'77868af3ef09954097aacaacf3cd6eaf29b565982f26ba724362c8eee260e250';
'stage.zip',1349067,'3c6143e972101040b92a0abd84af00676ffef6a750cc0cb711529475a0ea6c9b';
'outer.zip',16855,'1b7197bb45674a916fa91c084773fc1e8552502d0fef7376c8f86a5de5736b48';
'FWI_OFFLINE_final_disposition.json',1799,'dd8e95b8ce82269fe5e1e2ee6c984971eab271c3133e4840ca86238570c82af5';
'POST_PUBLICATION_COMPLETION.json',660,'d2eeb5692c6289f82f4155dbcf8afd23ebbf16be5a2eb12cd720171957b24e87';
'ENTRY_RETURN.json',736,'b9b3e9d731ad42b24de947234f1524e9d0cca215a1fa45a3aa4ccc5cafff2523';
'LAUNCHER_RETURN.json',5266,'c5d0159fb1edcf584a4129c10adfa87c07ce5246a1d2869f38b62e6e870dfa35';
'stage/init_A_result.mat',1333,'eac4f894bfb9116f22b1cb7215d6928751dca943b2b3c0cd017bd81ef56cf488';
'stage/init_B_result.mat',1315,'15d41b5ef2c425468b25e25de8c45c0cc77473b65074e3861724c10e76dc98d6';
'stage/init_B_g_13.mat',58769,'41d1fad6450aa4854899bd901d2e2d25a1977f29b02d50c4db3b2bb67ac24068';
'stage/consumption.json',269,'b2d0166c82267b8a83f7fdd82f257a170984049926fd727cd9ae34bb53298905'};
ids=cell(size(p,1),1);
for k=1:size(p,1)
 a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;
end
t=pub('readjson',ids{1}.path); marker=pub('readjson',ids{12}.path);
assert(strcmp(t.head,'2f433af1c27670340bc18c3e19a8b1286a313a0f')&&strcmp(t.main,'231ab859929a8c2e5fbaacb1628576b999996997')&&strcmp(t.token,'SA_T004_FAST_Q5B_FWI_OFFLINE_V1_GO')&&t.pid==11868&&t.consumed&&t.cleanup_pass&&t.post_identity_pass&&strcmp(t.status,'FWI_RESTORATION_HOLD'));
assert(t.counts.initializer_A==1&&t.counts.initializer_B==13&&t.counts.svd==8&&t.counts.scalar==1&&t.counts.solver==0&&t.diag.A_pass&&~t.diag.B_pass&&~t.diag.solver_accepted);
assert(isequaln(t.marker,marker)); 
pre=t.proof_pre; post=t.proof_post; if isstruct(pre), pre=num2cell(pre); end; if isstruct(post), post=num2cell(post); end
assert(iscell(pre)&&iscell(post)&&numel(pre)==5&&numel(post)==5);
names={'inputs','source','dependency','fa1','markers'};
for k=1:5
 assert(strcmpi(pre{k}.path,fullfile(d,'stage',[names{k} '_pre.json']))&&strcmpi(post{k}.path,fullfile(d,'stage',[names{k} '_post.json'])));
 verifyLinks(pub,{pre{k},post{k}}); assert(isequaln(pub('readjson',pre{k}.path),pub('readjson',post{k}.path)));
end
v=struct('pins',{ids},'proof_pre',{pre},'proof_post',{post},'source_pre',pre{2},'marker',marker,'status',t.status);
end
function v=v2Proof(pub,root)
d=fullfile(root,'FAST_Q5B_FWI_OFFLINE_V2_ae17ff5f-f0ee-44c7-986e-facf6aff0c6f');
p={...
'stage/terminal.json',15288,'4cc5fbe5260e2e335cefebe5718556bbec6a23442f1c06bd446f0930e0d01077';
'outer/terminal.json',989,'d96060de7617da6f2a1c68b7ced66d6789625b468b8b7cae46f2d2db3a1ec0c9';
'stage.zip',1030007,'e2e70c7c679f9a5a2b364802d6dd5953971a85a1ca2076427327180f4f827991';
'outer.zip',16855,'0cc01f1df0e84042094b29d98372266d63322913ebbc48e6baac2a323be604e0';
'FWI_OFFLINE_final_disposition.json',1858,'cce5702857834018a6aa55d647d7ea9df2378034815d7a24cbfb87e03f5ad5be';
'POST_PUBLICATION_COMPLETION.json',718,'89ccf89da296e0e932b20441a4e2b22861006dbcfce611e2b47db8b5ac237fb8';
'ENTRY_RETURN.json',736,'d56e63cb45716ab804b17071a9b9fc4da7049bdce6c602a4f2916c56316a19ba';
'LAUNCHER_RETURN.json',5429,'e1842f3178cebd2efaa13956421ff2319f16e545f9ce6a14c02a79f8b5b5be07';
'stage/init_A_result.mat',1428,'ccbc13d386ffe2f739fa8a48a40b1a41121f21fe785160e624752477543c6655';
'stage/init_B_result.mat',1413,'3c11fa4b2bbda8d0bae7dc82815b0a1dbe56893f3ff5bd4b7217ec49bc1a271f';
'stage/init_B_qp_02_2_problem.mat',42349,'720aaed02743648fd993b6735bbde5d74e83b43fc83bf97b6c7f5a7b48ffab72';
'stage/init_B_qp_02_2_return.mat',3123,'a3878303fdb807377557014c4174372b091cce0ba0ec8a484446320a514c29b0';
'stage/consumption.json',269,'e31abdfb4f90991b961c447d3e8e437861266b90dabeabecddeb94e7bbbd18db'};
ids=cell(size(p,1),1);
for k=1:size(p,1)
 a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;
end
t=pub('readjson',ids{1}.path); marker=pub('readjson',ids{13}.path);
assert(strcmp(t.head,'4910c09184d8502c0d641275c5a62405f5ed19bc')&&strcmp(t.main,'c5b2b9deeb282fb1ef6e138443c683640194c9b6')&&strcmp(t.token,'SA_T004_FAST_Q5B_FWI_OFFLINE_V2_GO')&&t.pid==10600&&t.consumed&&t.cleanup_pass&&t.post_identity_pass&&strcmp(t.status,'FWI_RESTORATION_HOLD'));
assert(t.counts.initializer_A==1&&t.counts.initializer_B==5&&t.counts.qp==4&&t.counts.qp1==2&&t.counts.qp2==2&&t.counts.scalar==1&&t.counts.solver==0&&t.diag.A_pass&&~t.diag.B_pass&&~t.diag.solver_accepted);
assert(isequaln(t.marker,marker));
pre=t.proof_pre; post=t.proof_post; if isstruct(pre), pre=num2cell(pre); end; if isstruct(post), post=num2cell(post); end
assert(iscell(pre)&&iscell(post)&&numel(pre)==6&&numel(post)==6);
names={'inputs','source','dependency','fa1','markers','v1'};
for k=1:6
 assert(strcmpi(pre{k}.path,fullfile(d,'stage',[names{k} '_pre.json']))&&strcmpi(post{k}.path,fullfile(d,'stage',[names{k} '_post.json'])));
 verifyLinks(pub,{pre{k},post{k}}); assert(isequaln(pub('readjson',pre{k}.path),pub('readjson',post{k}.path)));
end
v=struct('pins',{ids},'proof_pre',{pre},'proof_post',{post},'source_pre',pre{2},'marker',marker,'status',t.status);
end
function v=v21Proof(pub,root)
d=fullfile(root,'FAST_Q5B_FWI_OFFLINE_V21_9017019d-9e57-4519-b1d2-2386ae76ea28');
p={...
'stage/terminal.json',15953,'948b6f65ce7d6906b0fc2bd7a7074af8dff10a7a4554db55d26b1b450858e1b1';
'outer/terminal.json',990,'c38caac87a09b3f1629bfef9cb4c5c0bbd05e444664505b939bb143cb3beb567';
'stage.zip',2584603,'79fd409907153b73303a84c0de4b3bdf57757f0f05db16d8e15b2f7aff24c062';
'outer.zip',16858,'4fa169d8d553e35da170fc05e4b2b59d1294b051d0df6bbbc599cc7eaef9a103';
'FWI_OFFLINE_final_disposition.json',1863,'c274e88cfe363e97d5a98591929e86756226954330c8596a40f57f4e5255ff94';
'POST_PUBLICATION_COMPLETION.json',722,'7d9fc9aa04a9f071bce357a99a56765429b2531074af7a5c9f9db179bb186f2d';
'ENTRY_RETURN.json',738,'a0f0b15352c9ad649b48639641767a0812b3195c49e44467c811328006eefb52';
'LAUNCHER_RETURN.json',5533,'0b6a1c5f0b2246ac43bde3566165ded58dd44f5d660565295645d21292234d4d';
'stage/init_A_result.mat',1428,'8ef9de42633c0f918784bc144e7a39d7046a625728ff4dde45189854cbd40068';
'stage/init_B_result.mat',1418,'5c2c7c27606dc25b55d2394f57fd6b51c92f0d0c72a27ce779993cf81e1cb0a4';
'stage/init_B_g_21.mat',58718,'90e235e4d9ff31d96db9fbb3f803ccf80b9974782de0f37e4913794d7895818b';
'stage/consumption.json',270,'9860ab891dec7d8694663f6b3f9336b2b1c0bee764e745839540d3a1b2ebfeaf'};
ids=cell(size(p,1),1);
for k=1:size(p,1)
 a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;
end
t=pub('readjson',ids{1}.path); marker=pub('readjson',ids{12}.path);
assert(strcmp(t.head,'9550d2e49f9746aca70da19856c391badefd9662')&&strcmp(t.main,'f91e096e03681129f1886772a9f9fd4e4b3dfb45')&&strcmp(t.token,'SA_T004_FAST_Q5B_FWI_OFFLINE_V21_GO')&&t.pid==2756&&t.consumed&&t.cleanup_pass&&t.post_identity_pass&&strcmp(t.status,'FWI_RESTORATION_HOLD'));
assert(t.counts.initializer_A==1&&t.counts.initializer_B==21&&t.counts.qp==16&&t.counts.qp1==8&&t.counts.qp2==8&&t.counts.scalar==1&&t.counts.solver==0&&t.diag.A_pass&&~t.diag.B_pass&&~t.diag.solver_accepted);
assert(isequaln(t.marker,marker));
pre=t.proof_pre; post=t.proof_post; if isstruct(pre), pre=num2cell(pre); end; if isstruct(post), post=num2cell(post); end
assert(iscell(pre)&&iscell(post)&&numel(pre)==7&&numel(post)==7);
names={'inputs','source','dependency','fa1','markers','v1','v2'};
for k=1:7
 assert(strcmpi(pre{k}.path,fullfile(d,'stage',[names{k} '_pre.json']))&&strcmpi(post{k}.path,fullfile(d,'stage',[names{k} '_post.json'])));
 verifyLinks(pub,{pre{k},post{k}}); assert(isequaln(pub('readjson',pre{k}.path),pub('readjson',post{k}.path)));
end
v=struct('pins',{ids},'proof_pre',{pre},'proof_post',{post},'source_pre',pre{2},'marker',marker,'status',t.status);
end
function v=v22Proof(pub,root)
d=fullfile(root,'FAST_Q5B_FWI_OFFLINE_V22_86621c34-6ece-4fee-819b-1d9e26ed3541');
p={...
'LAUNCHER_RETURN.json',5603,'b650152646b2b4d873c41ec328840180287638c3a14e894218d77ef026b10e67';
'POST_PUBLICATION_COMPLETION.json',718,'e2458e281f25e605077eaf1c0817fb5b08bb60035e974f54243792fa0c678e92';
'outer/terminal.json',981,'97bded150018cf943418bb4f0c9026d9009b1a5a615036c20d609a9b3378b3d4';
'stage/terminal.json',17428,'1247a626922debfc1fea94c79e6f5f5217759663c0fd49557ea63dc459ac0616';
'stage/markers_post.json',2770,'f10597af78e64401572f3e8362f540f7554075a47649fda87102ba033cef9d5c';
'stage/case_A_done.json',124,'a1267229ef23cc6f40873ee62fbb7a6a1bbba3a0b20cbbe13cfde017374cea72';
'stage/case_B_done.json',938,'bd951cee47b565045338acbad0f033ae630dea1ed6b103535b3e5fdaf44e3e47';
'stage/init_B_graph_gate.json',5864,'bee5d4e268377347a94ce44f78b129bf50f73353880481edf5898b6466ee4585';
'stage/init_B_scalar_gate.json',1320,'cbb4b5df02566402e590d286b32f02d7a84c7e7e1ffa370dde1174d9192ec83e';
'stage/solver_B_result.mat',2690,'e9fe137ca1301ba6efa64d3e8273dd2d08c52957914b540ed5ca8073e25efe26';
'stage/verifier_B_done.json',80,'a41dd83aafad752083f3ada1b05874b9e22b72d47a156d3692231d8a46bd8204';
'stage/solver_B_return.mat',2373,'b74ecf88f666a9fca74feb071d8255822c4bdaec5c98f91bcbda97b27b757986'};
ids=cell(size(p,1),1);
for k=1:size(p,1)
 a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;
end
t=pub('readjson',ids{4}.path); marker=t.marker;
assert(strcmp(t.head,'d4e6edb0d57ab5ae86c50a4ad46766dc2d7a5029')&&strcmp(t.main,'005e402120f21761cb49440a4892e9c27b09fd9f')&&strcmp(t.token,'SA_T004_FAST_Q5B_FWI_OFFLINE_V22_GO')&&t.pid==13636&&t.consumed&&t.cleanup_pass&&t.post_identity_pass&&strcmp(t.status,'FWI_SOLVER_HOLD'));
assert(t.counts.initializer_A==1&&t.counts.initializer_B==21&&t.counts.qp==16&&t.counts.scalar==2&&t.counts.solver==1&&t.counts.verifier==1&&t.diag.A_pass&&t.diag.B_pass&&~t.diag.solver_accepted&&strcmp(t.diag.B_admission_type,'BOUNDED_INFEASIBLE'));
assert(strcmpi(marker.path,fullfile(root,'FAST_A','CONSUMED_FAST_Q5B_FWI_OFFLINE_V22_d4e6edb0d57ab5ae86c50a4ad46766dc2d7a5029.marker')));
pre=t.proof_pre; post=t.proof_post; if isstruct(pre), pre=num2cell(pre); end; if isstruct(post), post=num2cell(post); end
assert(iscell(pre)&&iscell(post)&&numel(pre)==8&&numel(post)==8);
names={'inputs','source','dependency','fa1','markers','v1','v2','v21'};
for k=1:8
 assert(strcmpi(pre{k}.path,fullfile(d,'stage',[names{k} '_pre.json']))&&strcmpi(post{k}.path,fullfile(d,'stage',[names{k} '_post.json'])));
 verifyLinks(pub,{pre{k},post{k}}); assert(isequaln(pub('readjson',pre{k}.path),pub('readjson',post{k}.path)));
end
assert(isequaln(post{5},ids{5}));
% Original transport independently verified from the Owner attachment.
% No new manual ZIP creation. If the original is present alongside its
% extracted attempt, verify exact identity; absence explicitly recorded.
transport=struct('bytes',8008483,'sha256','074f3ef16fa7a93dfd029f3f34d8782a7435ce6a1d2d7036823aa1c9724b97c3','regular_members',547,'aggregate','a1ba7beb1e6daa79834fbd124a802d7a7362c7c071af0f4dfe2672deb92ea75f','host_present',isfile([d '.zip']),'host_identity',[]);
if transport.host_present
 a=pub('hash',[d '.zip']); assert(a.bytes==transport.bytes&&strcmp(a.sha256,transport.sha256)); transport.host_identity=a;
end
v=struct('pins',{ids},'proof_pre',{pre},'proof_post',{post},'source_pre',pre{2},'marker',marker,'status',t.status,'transport',transport);
end
function v=nativeProof(pub,root)
d=fullfile(root,'FAST_Q5B_NLP_NATIVE_V1_ac0d34d0-65b2-4452-9f4a-0c464d32568a');
p={...
'LAUNCHER_STOP_OR_HOLD.json',7919,'ad156841997b64a6be90d79613f569bf0db94aba9f0e5ded56da004a8771a799';
'stage/terminal.json',20227,'83f819ca1907354d2f8914620bfe9b9e7b7b10c9610693d4af7725eb90224b10';
'stage/runtime_error.json',1622,'87c09bedebafaf47dd9229d2206b1aa86a0d6d187dcc25d67fdd154f8b1199fb';
'stage/cleanup_error.json',483,'9454caf131ecff91bee407f05c36db3cf600beabd33fcde358b596beeab7a80c';
'stage/post_error.json',476,'d0cc8cfab4374b9b7e8e38e6089e6dfda7db2a52ad628bf652705393d6037277';
'stage/fixture_direct_done.json',487,'092ddb989a2e472c47484da845c08d35f597c7fce1412ece84acf0d914a22d59';
'stage/consumption.json',268,'c2d4a5ff804146f5e34a42018355817bfdb3b931d5c463ff94939a6ad0dfa38b';
'POST_PUBLICATION_COMPLETION.json',776,'f63523229a7804b2e7b6326d4101b89cc3caea87f19f8f3adf7be3076023bd68';
'stage/source_pre.json',72105,'66e149cf9b04fe8895f51e2f19a81f1c4593fdfcebbd51549b80858661ee6afb';
'stage/markers_post.json',3055,'a9a072840bed8c6ec137a3dcdad26d07f2f5211e25f50a31b44e1515780227b3';
'stage/session_initial.json',113825,'aba54e4cf4328b007d6a02e671bfd592216491350e5dd2eea297ad922c3a95d0';
'stage/session_after_restore.json',113843,'7c11745520380e44359e97624a03a6691d8c5d834a9b84f3d203922be5cf0d61';
'stage/fixture_native_0_build_intent.json',50,'8c6b2a295fa2d6271868203391ee19e7f005ddc5a5b855c17e7d133cecb44260'};
ids=cell(size(p,1),1);
for k=1:size(p,1)
 a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;
end
t=pub('readjson',ids{2}.path); direct=pub('readjson',ids{6}.path);
assert(strcmp(t.head,'02aa5e3f1235d204858b68b633f5f34003186bbe')&&strcmp(t.main,'34952460d994b42edd8c8a447fb3ffa71749fe17')&&strcmp(t.token,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_GO')&&t.pid==17340&&t.consumed&&~t.cleanup_pass&&~t.post_identity_pass&&strcmp(t.status,'NATIVE_INTEGRITY_HOLD')&&t.retry_count==0);
q=t.counts; assert(q.fixture_build==1&&q.fixture_native==0&&q.build==0&&q.initializer_A==0&&q.initializer_B==0&&q.scalar==0&&q.solver==0&&q.verifier==0&&q.diagnostic_graph==0&&q.diagnostic_hessian==0);
assert(t.actual_trajectories==0&&t.truth_access==0&&t.candidate_application==0&&numel(t.parser_receipts)==29);
assert(direct.pass&&direct.count==20&&numel(direct.ids)==20);
expected={'G01_VALID','G02_REJECT','G03_REJECT','G04_REJECT','G05_REJECT','L19999','L20000','L20001','L_POST_LATCH','L_NO_FINAL_DIAG','L_ADMITTED_EXCEPTION','L_MISMATCH','S_SUCCESS','S_Solved_To_Acceptable_Level','S_Feasible_Point_Found','S_Maximum_Iterations_Exceeded','S_Invalid_Number_Detected','S_FALSE_SUCCESS','BOX_EXACT','D01_EXACT_HESSIAN'};
assert(isequal(direct.ids(:),expected(:)));
marker=t.marker; assert(strcmpi(marker.path,fullfile(root,'FAST_A','CONSUMED_FAST_Q5B_NLP_NATIVE_V1_02aa5e3f1235d204858b68b633f5f34003186bbe.marker')));
pre=t.proof_pre; post=t.proof_post; if isstruct(pre), pre=num2cell(pre); end; if isstruct(post), post=num2cell(post); end
assert(iscell(pre)&&iscell(post)&&numel(pre)==9&&numel(post)==9);
names={'inputs','source','dependency','fa1','markers','v1','v2','v21','v22'};
for k=1:9
 assert(strcmpi(pre{k}.path,fullfile(d,'stage',[names{k} '_pre.json']))&&strcmpi(post{k}.path,fullfile(d,'stage',[names{k} '_post.json'])));
 verifyLinks(pub,{pre{k},post{k}});
 assert(pre{k}.bytes==post{k}.bytes&&strcmp(pre{k}.sha256,post{k}.sha256));
end
assert(isequaln(pre{2},ids{9})&&isequaln(post{5},ids{10}));
transport=struct('bytes',1565324,'sha256','741b7a697675953f9d21ad3b318cc0c7e93b422039b48f4cd0b2641b76f74433','regular_members',161,'aggregate','64a241057b6ae1ef0e5b35deb554a8e840f90e19e5e43ac0a756a81b78912806','host_present',isfile([d '.zip']),'host_identity',[]);
if transport.host_present
 a=pub('hash',[d '.zip']); assert(a.bytes==transport.bytes&&strcmp(a.sha256,transport.sha256)); transport.host_identity=a;
end
v=struct('head',t.head,'pins',{ids},'proof_pre',{pre},'proof_post',{post},'source_pre',pre{2},'marker',marker,'direct',ids{6},'direct_pass',true,'direct_count',20,'status',t.status,'transport',transport);
end
function v=r1Proof(pub,root,vn)
d=fullfile(root,'FAST_Q5B_NLP_NATIVE_V1_R1_7f7bd408-a471-4ed7-a725-212ae9e98cf0');
p={...
'LAUNCHER_RETURN.json',10260,'a7557dcd3cea22bb4bab149335b9ced18274380aa50e9ac264cbad842250db35';
'stage/terminal.json',21639,'da0f9adc3008989846a8b4fb7b9a3921a51b0d4f3295c02073e2a3f31b1740e2';
'stage/runtime_error.json',1720,'a683c01578c17784738756a0a63f0cc3a440da92777fe1fc37c043407bc3da49';
'stage/fixture_native_0_inventory_raw.json',977,'2d9785dccc4f9b3f381a596c7a446f4be948daa06a792cb80baa53f46f8d0b1d';
'stage/fixture_native_0_inventory_normalized.json',412,'52fe1dcf2840b9279d3d999e219cf27a2785864ec4d8b2deea22ad189b84d57a';
'stage/fixture_native_0_build_failure.json',695,'10ead1ca2afd411bdbbdfaf234d9fb59c1ac4f7280bf3f4830c2fe4392cc0ae0';
'stage/fixture_inventory_compatibility.json',3061,'7f632b6ae427bf6a3ebdaf6b5ed8fcb7a6fef7013521c590bd2ad9a5f7d5a326';
'stage/fixture_session_compatibility.json',141,'dbfaf1e2d8c94067263ce58ce4c6e8ceae9fe47e3a74be5f6cca088d05909b16';
'stage/fixture_direct_inherited.json',433,'cb442f3b36558ccebb5006e3850c6bec3a310af80dd6a7441d36bd662361ad44';
'stage/consumption.json',269,'ffbe6b67ebceb35eb30353df1d76b4a648ee99931fcc1fc6041955f2417fbd28';
'stage/source_pre.json',76968,'11021674179291f2e126f6dc4d0bc47cba42537a17151e866cf103ea7e0657b1';
'stage/markers_post.json',3338,'b2bb27512ab544d0899b57b93d0d7ac5b0215e189d728218cb4aa000f14be064';
'stage/session_gate.json',82,'7ad701f93f596ff9126f047d2b6160fb9652cf95bb98faead23a055fda798a22';
'stage/identity_gate.json',74,'34a6e9c4090cbd71f8e007c6fddd76332fa5ffd0913e27f189f1b316a11b79c0';
'POST_PUBLICATION_COMPLETION.json',776,'4b58280d7f566f5a3c8bdf540368b00da95064bd7de90d9235474c45ce21980e';
'stage/fixture_native_0_build_intent.json',50,'8c6b2a295fa2d6271868203391ee19e7f005ddc5a5b855c17e7d133cecb44260'};
ids=cell(size(p,1),1);
for k=1:size(p,1)
 a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;
end
t=pub('readjson',ids{2}.path); launch=pub('readjson',ids{1}.path);
assert(strcmp(t.head,'a123d292ff5e8d608ede298bb871219ccfe8b215')&&strcmp(t.main,'61681fab77771f1d99c20ff93055edda001d7bce')&&strcmp(t.manifest_sha256,'48b033c5becce5e9e135948f5e3cd3a88f8d73dac791f7cd729bc36a7d49eec9')&&strcmp(t.token,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R1_GO')&&t.pid==23048&&t.consumed&&t.cleanup_pass&&t.post_identity_pass&&strcmp(t.status,'NATIVE_STOP_PARTIAL')&&t.retry_count==0);
assert(strcmp(launch.status,t.status)&&launch.entry_called&&launch.entry_returned&&launch.retry_count==0);
q=t.counts; assert(q.fixture_build==1&&q.fixture_native==0&&q.build==0&&q.initializer_A==0&&q.initializer_B==0&&q.graph_done==0&&q.scalar==0&&q.scalar_done==0&&q.solver==0&&q.solver_build==0&&q.verifier==0&&q.diagnostic_graph==0&&q.diagnostic_hessian==0);
assert(t.actual_trajectories==0&&t.truth_access==0&&t.candidate_application==0&&numel(t.parser_receipts)==31);
raw=pub('readjson',ids{4}.path);
M=uint16([110 108 112 95 102 0 0 0 0 0;110 108 112 95 103 0 0 0 0 0;110 108 112 95 103 114 97 100 95 102;110 108 112 95 104 101 115 115 95 108;110 108 112 95 106 97 99 95 103 0]);
assert(strcmp(raw.class,'char')&&raw.values_recorded&&isequal(raw.size(:),[5;10])&&isequal(raw.char_codes,double(M)));
failure=pub('readjson',ids{6}.path);
assert(strcmp(failure.id,'NATIVE:Inventory')&&strcmp(failure.phase,'inventory_validation')&&all(failure.ledger.T==0)&&all(failure.ledger.A==0)&&all(failure.ledger.R==0)&&~failure.ledger.started&&failure.owned_solver_and_callbacks_cleared&&~failure.unload_verified);
ic=pub('readjson',ids{7}.path); sc=pub('readjson',ids{8}.path); dc=pub('readjson',ids{9}.path);
assert(ic.count==8&&numel(ic.results)==8&&all(arrayfun(@(x)x.result.valid==x.expected,ic.results)));
assert(sc.count==9&&numel(sc.checks)==9&&sc.pass&&all(sc.checks));
assert(dc.pass&&dc.count==20&&dc.actual_replayed==0&&strcmp(dc.original_head,vn.head)&&isequaln(dc.source,vn.direct));
sg=pub('readjson',ids{13}.path); ig=pub('readjson',ids{14}.path); pc=pub('readjson',ids{15}.path);
assert(sg.pass&&sg.independent_of_identity&&~sg.unload_verified&&ig.pass&&ig.independent_of_session&&ig.proof_pairs==10&&pc.postpublication_checks_completed&&pc.cleanup_pass&&pc.post_identity_pass&&strcmp(pc.status,t.status));
marker=t.marker; assert(strcmpi(marker.path,fullfile(root,'FAST_A','CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R1_a123d292ff5e8d608ede298bb871219ccfe8b215.marker'))&&isequaln(marker,pub('readjson',ids{10}.path)));
pre=t.proof_pre; post=t.proof_post; if isstruct(pre), pre=num2cell(pre); end; if isstruct(post), post=num2cell(post); end
assert(iscell(pre)&&iscell(post)&&numel(pre)==10&&numel(post)==10);
names={'inputs','source','dependency','fa1','markers','v1','v2','v21','v22','native_v1'};
for k=1:10
 assert(strcmpi(pre{k}.path,fullfile(d,'stage',[names{k} '_pre.json']))&&strcmpi(post{k}.path,fullfile(d,'stage',[names{k} '_post.json'])));
 verifyLinks(pub,{pre{k},post{k}});
 assert(pre{k}.bytes==post{k}.bytes&&strcmp(pre{k}.sha256,post{k}.sha256));
end
assert(isequaln(pre{2},ids{11})&&isequaln(post{5},ids{12}));
transport=struct('bytes',1604636,'sha256','49e59ec02e7d4011d6b12ece6ecc8a2463bdaad6f58f6a9f5b033bf370939689','regular_members',173,'aggregate','8feddb18f7cf4f834cfea42dbb0358425c59e76d991a8220896fc302f5a96da7','host_present',isfile([d '.zip']),'host_identity',[]);
if transport.host_present
 a=pub('hash',[d '.zip']); assert(a.bytes==transport.bytes&&strcmp(a.sha256,transport.sha256)); transport.host_identity=a;
end
v=struct('head',vn.head,'r1_head',t.head,'pins',{ids},'proof_pre',{pre},'proof_post',{post},'source_pre',pre{2},'marker',marker,'direct',vn.direct,'direct_pass',true,'direct_count',20,'inventory',ids{7},'inventory_count',8,'session',ids{8},'session_count',9,'raw',ids{4},'matrix',M,'status',t.status,'transport',transport);
end
function rows=markers(pub,root,old,fa,v1,v2,v21,v22,vn,vr,vt,vq,marker,consumed)
p=old.history_pre.markers; if isstruct(p), p=num2cell(p); end
assert(iscell(p)&&numel(p)==5); p{6}=old.marker_identity; p{7}=fa.marker; p{8}=v1.marker; p{9}=v2.marker; p{10}=v21.marker; p{11}=v22.marker; p{12}=vn.marker; p{13}=vr.marker; p{14}=vt.marker; p{15}=vq.marker;
folder=fullfile(root,'FAST_A'); rows=cell(15,1); expected=cell(15,1);
for k=1:15
 e=p{k}; assert(strcmpi(fileparts(e.path),folder)); a=pub('hash',e.path);
 assert(isequaln(a,e)&&a.bytes==0&&a.crc32==0&&strcmp(a.sha256,'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'));
 rows{k}=a; [~,n,ext]=fileparts(e.path); expected{k}=[n ext];
end
assert(numel(unique(expected))==15);
if consumed, [~,n,ext]=fileparts(marker); expected{16}=[n ext]; end
d=dir(fullfile(folder,'CONSUMED_*.marker')); assert(~any([d.isdir])&&isequal(sort({d.name}'),sort(expected(:))));
for n={'CONSUMED_FAST_Q5A_5fa7079c9618b90f4598bcf524ff540f2bbb9dc4.marker','CONSUMED_FAST_Q5A_R1_b907c4ea08fbb829bf95703b8c6c676dcec360c5.marker'}
 f=fullfile(folder,n{1}); assert(~isfile(f)&&~isfolder(f));
end
if ~consumed, assert(~isfile(marker)&&~isfolder(marker)); end
end
function ids=parserProof(pub,stage,repo)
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
'Source/experiments/T004/fast/n0_fast_pub.m',-2;
'Source/controllers/nmpc/n0_options.m',0;
'Source/controllers/nmpc/n0_warm_start.m',1;
'Source/controllers/nmpc/n0_verify_solution.m',9;
'Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_ledger.m',-99;
'Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_oracle.m',-99;
'Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_guard.m',9;
'Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_cache.m',2;
'Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_r3_build.m',8;
'Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_r2_inventory.m',2;
'Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_reconcile.m',2;
'Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_hessian.m',1;
'Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_status.m',1;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_invoke.m',14;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_qualify.m',5;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_offline_entry.m',7;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r1_session.m',-2;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_offline_run.m',5;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_typed.m',2;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_decoder.m',-2;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_io.m',-6;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_first.m',4;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m',-2;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_channel.m',2;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_history.m',2;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m',-3;
'Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_verify.m',3};
% Entry resolved via captured handle and addpath in preflight.
ids=cell(size(p,1),1);
for k=1:size(p,1)
 expected=fullfile(repo,strrep(p{k,1},'/','\')); [~,n]=fileparts(expected);
 row=struct('name',n,'expected',expected,'expected_arity',p{k,2},'actual','','actual_arity',[],'pass',false);
 try
  row.actual=which(n);
  if p{k,2}==-99
   mc=meta.class.fromName(n); assert(~isempty(mc)&&strcmp(mc.Name,n)&&numel(mc.SuperclassList)==1);
   parent=mc.SuperclassList(1).Name; row.superclass=parent;
   if endsWith(n,'_ledger'), wanted='handle'; else, wanted='casadi.Callback'; end
   row.actual_arity=[]; row.pass=strcmpi(row.actual,expected)&&strcmp(parent,wanted);
  else
   row.actual_arity=nargin(n); row.pass=strcmpi(row.actual,expected)&&row.actual_arity==p{k,2};
  end
 catch E
  row.error_id=E.identifier; row.error=E.message;
 end
 ids{k}=emit(pub,stage,sprintf('parser_%02d.json',k),row,2^16); assert(row.pass,'FWI:Parser','Parser mismatch: %s',n);
end
end
function ids=proofReceipts(pub,stage,p,phase)
names={'inputs','source','dependency','fa1','markers','v1','v2','v21','v22','native_v1','native_r1','native_r2','q0'}; limits=[2^17 2^20 2*2^20 2^17 2^16 2^17 2^17 2^17 2^17 2^17 2^17 2^17 2^17]; ids=cell(13,1);
for k=1:13
 n=names{k}; ids{k}=emit(pub,stage,[n '_' phase '.json'],p.(n),limits(k));
end
end
function verifyLinks(pub,ids)
for k=1:numel(ids), assert(isequaln(pub('hash',ids{k}.path),ids{k})); end
end
function q=counts(stage)
q=struct('initializer_A',present(stage,'init_A_graph_intent.json'),'initializer_B',present(stage,'init_B_graph_intent.json'),'graph_done',numel(dir(fullfile(stage,'init_*_graph_done.json'))),'scalar',numel(dir(fullfile(stage,'init_*_scalar_intent.json'))),'scalar_done',numel(dir(fullfile(stage,'init_*_scalar_done.json'))),'fixture_native',present(stage,'fixture_native_0_intent.json')+present(stage,'fixture_native_1_intent.json'),'fixture_build',numel(dir(fullfile(stage,'fixture_native_*_build_intent.json'))),'solver',present(stage,'solver_B_intent.json'),'solver_build',present(stage,'solver_B_build_intent.json'),'verifier',present(stage,'verifier_B_intent.json'),'build',present(stage,'graph_build_intent.json'),'diagnostic_graph',present(stage,'diagnostic_B_graph_intent.json'),'diagnostic_hessian',present(stage,'diagnostic_B_hessian_intent.json'));
end
function k=present(stage,n), k=double(isfile(fullfile(stage,n))); end
function verifyAdmission(pub,stage,diag,schemaFn,typedFn)
q=diag.qualification; assert(q.direct&&q.convex&&q.failure&&q.native_invocations==2&&~isempty(q.plugin_line));
h=pub('readjson',q.direct_receipt.path); assert(h.pass&&h.count==20&&h.actual_replayed==0&&strcmp(h.original_head,'02aa5e3f1235d204858b68b633f5f34003186bbe')&&h.source.bytes==487&&strcmp(h.source.sha256,'092ddb989a2e472c47484da845c08d35f597c7fce1412ece84acf0d914a22d59')); verifyLinks(pub,{h.source});
ih=pub('readjson',q.inherited.path);
assert(ih.pass&&ih.actual_replayed==0&&ih.inventory_count==8&&ih.session_count==9&&ih.inventory.bytes==3061&&strcmp(ih.inventory.sha256,'7f632b6ae427bf6a3ebdaf6b5ed8fcb7a6fef7013521c590bd2ad9a5f7d5a326')&&ih.session.bytes==141&&strcmp(ih.session.sha256,'dbfaf1e2d8c94067263ce58ce4c6e8ceae9fe47e3a74be5f6cca088d05909b16'));
verifyLinks(pub,{q.inherited,q.decoder,ih.inventory,ih.session,q.q0});
iq=pub('readjson',q.q0.path); assert(iq.pass&&iq.count==24&&iq.total_count==67&&iq.actual_replayed==0&&isequaln(iq.decoder,q.decoder)&&iq.identity_inventory.files>0&&iq.identity_inventory.bytes<=224*2^20); verifyLinks(pub,{iq.source,iq.archive,iq.marker,iq.decoder,iq.suite,iq.parser,iq.wrapper_audit,iq.launcher_return});
dc=pub('readjson',q.decoder.path); assert(strcmp(dc.schema,'R3_DECODER_V1')&&dc.count==24&&dc.source.bytes==977&&strcmp(dc.source.sha256,'2d9785dccc4f9b3f381a596c7a446f4be948daa06a792cb80baa53f46f8d0b1d')); verifyLinks(pub,{dc.source});
for prefix={'fixture_native_0','fixture_native_1','solver_B'}
 nm=prefix{1}; iv=pub('readjson',fullfile(stage,[nm '_inventory_normalized.json'])); assert(iv.valid&&iv.supported&&isempty(iv.extra)&&isempty(iv.missing)&&isempty(iv.duplicates));
 for j=1:5, rr=pub('readjson',fullfile(stage,sprintf('%s_registration_%d.json',nm,j))); assert(rr.pass&&strcmp(rr.type,'CallbackInternal')&&schemaFn('registration_readback',rr,typedFn)); end
 rr=pub('readjson',fullfile(stage,[nm '_ownership_cleared.json'])); assert(rr.solver_cleared_before_owners&&~rr.unload_verified);
end
verifyLinks(pub,{q.receipt,q.direct_receipt,diag.solver.account,diag.solver.raw,diag.solver.log,diag.solver.ledger,diag.final_ledger,diag.case_B_done,diag.verifier});
for k=0:1
 f=pub('readjson',fullfile(stage,sprintf('fixture_native_%d_qualified.json',k)));
 assert(f.pass); verifyLinks(pub,{f.return_raw,f.account,f.log,f.diagnostic});
 assert(schemaFn('verify_projection',pub,f.return_raw,f.account,f.log,f.diagnostic,typedFn));
 a=pub('readjson',f.account.path); assert(a.stats_known&&a.counts_match);
 if k==0, assert(a.eligible&&all(a.native_calls>0)); else, assert(~a.eligible&&f.ledger.fatal); end
end
for id={'A','B'}
 x=pub('readjson',fullfile(stage,['init_' id{1} '_scalar_done.json'])); assert(x.pass&&all(x.errors<=1e-10)&&x.strict_feasible==strcmp(id{1},'A')); verifyLinks(pub,{x.raw});
end
assert(schemaFn('verify_projection',pub,diag.solver.raw,diag.solver.account,diag.solver.log,diag.projection_receipt,typedFn));
a=pub('readjson',diag.solver.account.path); l=pub('readjson',diag.final_ledger.path);
assert(a.eligible&&a.stats_known&&a.counts_match&&all(a.fields_present(:))&&l.eligible&&l.reconciled&&~l.fatal&&all(l.T==l.A+l.R)&&all(l.A==l.success+l.failed)&&sum(l.T)<=20000&&sum(l.R)==0&&isequal(a.native_calls,l.T));
assert(diag.solver.adapter_flag==1&&diag.kkt.stationarity<=1e-6&&diag.kkt.dual_sign<=1e-6&&diag.kkt.complementarity<=1e-6&&diag.kkt.primal<=1e-8);
v=load(diag.solver.raw.path,'payload'); assert(v.payload.confirmed&&isempty(v.payload.exception)&&islogical(v.payload.stats.success)&&isscalar(v.payload.stats.success)&&v.payload.stats.success&&strcmp(v.payload.stats.return_status,'Solve_Succeeded'));
it=v.payload.stats.iter_count; assert(isnumeric(it)&&isreal(it)&&isscalar(it)&&isfinite(it)&&it==fix(it)&&it>=0&&it<=100&&numel(v.payload.stats.iterations.obj)<=101&&numel(v.payload.stats.iterations.obj)>=1);
vv=load(diag.verifier.path,'payload'); assert(vv.payload.verification.accepted&&strcmp(vv.payload.verification.status,'ACCEPTED'));
c=pub('readjson',diag.case_B_done.path); assert(c.pass&&strcmp(c.status,'NATIVE_OFFLINE_RECORDED_PENDING_SA')&&isequaln(c.ledger,diag.final_ledger));
end
function id=safeError(pub,stage,name,E)
id=struct('id',E.identifier,'receipt_written',false);
try
 if isempty(pub), emergency(fullfile(stage,name),err(E)); id.receipt_written=true;
 else, id=emit(pub,stage,name,err(E),2^21); end
catch W
 id.receipt_error_id=W.identifier; fprintf(2,'%s\n',W.message);
end
end
function n=jsonSize(data), n=numel(unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8')); end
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
function physicalBound(attempt)
d=dir(fullfile(attempt,'**','*')); d=d(~[d.isdir]); assert(sum([d.bytes])<=256*2^20,'R3:PhysicalBound','Attempt including ZIP/verify/temp exceeds physical reserve');
end
function rawBound(attempt,limit)
assert(rawBytes(attempt)<=limit,'FWI:RawBound','Raw evidence exceeds bound');
end
function total=rawBytes(attempt)
d=dir(fullfile(attempt,'**','*')); d=d(~[d.isdir]); total=0;
for k=1:numel(d)
 if contains(d(k).folder,'.zip.verify')||endsWith(d(k).name,'.zip'), continue; end
 total=total+d(k).bytes;
end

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
function ok=noWarning(f), ok=isempty(regexp(fileread(f),'(?mi)^\s*warning\s*:','once')); end
function e=err(E), e=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack); end
function t=utc(), t=char(datetime('now','TimeZone','UTC')); end
function p=canon(p), p=char(java.io.File(p).getCanonicalPath()); end
function v=git(repo,cmd)
[rc,v]=system(sprintf('git -C "%s" %s 2>&1',repo,cmd)); assert(rc==0,'FA1:Git','%s',v); v=strtrim(v);
end
function emergency(dst,data)
assert(~isfile(dst)&&~isfolder(dst)&&java.io.File(dst).createNewFile());
raw=uint8(unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8')); assert(numel(raw)<=2^20);
fid=fopen(dst,'wb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); n=fwrite(fid,raw,'uint8'); [~,er]=ferror(fid); assert(n==numel(raw)&&er==0); clear own
assert(isequaln(jsondecode(fileread(dst)),jsondecode(native2unicode(raw,'UTF-8'))));
end

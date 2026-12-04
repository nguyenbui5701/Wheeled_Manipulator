function final=n0_fast_nlp_native_v1_r3_q0_entry(repo,head,releaseMain,manifestSHA,approval,attempt,sessionFn)
% Q0 is a distinct one-use pure MATLAB infrastructure stage. No CasADi calls.
token='SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_C2_GO'; sourceMain='7d1b5eac97067e3fa469825b95981628cfc6bf86';
assert(strcmp(approval,token)&&~strcmp(releaseMain,sourceMain)&&~isempty(regexp(releaseMain,'^[0-9a-f]{40}$','once'))&&~isempty(regexp(head,'^[0-9a-f]{40}$','once'))&&~isempty(regexp(manifestSHA,'^[0-9a-f]{64}$','once')),'R3:Held','Separate exact Q0 release required');
root='D:\dktn\Results\T004'; assert(isfolder(root)&&strcmpi(canon(root),root)&&isfolder(repo)&&strcmpi(canon(repo),repo)&&strcmp(fileparts(attempt),root)&&strcmpi(canon(attempt),attempt)&&startsWith(attempt,[root '\FAST_Q5B_NLP_NATIVE_V1_R3_Q0_C2_']));
assert(strcmpi([mfilename('fullpath') '.m'],fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r3_q0_entry.m')));
sf=functions(sessionFn); assert(strcmp(sf.function,'n0_fast_nlp_native_v1_r1_session')&&strcmpi(sf.file,fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r1_session.m')));
initial=sessionFn('capture'); stage=fullfile(attempt,'stage'); outer=fullfile(attempt,'outer'); bundle=fullfile(attempt,'bundle');
assert(java.io.File(stage).mkdir()&&java.io.File(outer).mkdir()&&java.io.File(bundle).mkdir());
marker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_C2_' head '.marker']);
rec=struct('status','STOP_NOT_INVOKED','head',head,'main',releaseMain,'manifest_sha256',manifestSHA,'token',token,'pid',feature('getpid'),'attempt',attempt,'repo',repo,'matlab',version,'os',system_dependent('getos'),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0,'consumed',false,'actual_casadi_calls',0,'actual_graph_calls',0,'actual_optimizer_calls',0,'actual_trajectories',0,'truth_access',0,'candidate_application',0,'utc_start',utc());
pub=[]; ch=[]; historyFn=[]; gate=[]; pre=[]; hist=[]; suite=[]; identityOK=false; cleanupOK=false; completed=false; phase='host_preflight';
try
 assert(ispc&&strcmp(computer('arch'),'win64')&&strcmp(version('-release'),'2023b')&&contains(version,'23.2.0.2515942')&&usejava('jvm'));
 assert(~any(rec.pid==[23672 9880 13616 4520 21964 22908 6392 19732 7660 2180 12236 11868 10600 2756 13636 17340 23048 9740 16112 7780])&&fresh(initial));
 [~,mem]=memory; rec.ram=mem.PhysicalMemory.Available; rec.disk=double(java.io.File(root).getUsableSpace()); assert(rec.ram>=2*2^30&&rec.disk>=2e9);
 addpath(fullfile(repo,'Source','experiments','T004','fast'),'-begin'); addpath(fullfile(repo,'Source','controllers','nmpc','fast'),'-begin'); rehash;
 assert(strcmpi(which('n0_fast_pub'),fullfile(repo,'Source','experiments','T004','fast','n0_fast_pub.m'))&&strcmpi(which('n0_fast_nlp_native_v1_r3_q0_suite'),fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r3_q0_suite.m')));
 pub=@n0_fast_pub; historyFn=@n0_fast_nlp_native_v1_r3_history; gate=@n0_fast_nlp_native_v1_r3_q0_gate;
 ch=n0_fast_nlp_native_v1_r3_channel(pub,stage); emit=ch.emit;
 rec.session_initial=ch.sized('session_initial.json',initial,2^21);
 phase='history_pre'; [hist,rec.history_trace_pre]=historyFn(pub,root,ch.sized,'history_trace_pre.json'); phase='history_pre_proof_write'; rec.history_pre=ch.sized('history_pre.json',hist,2^17);
 phase='git_source_pre'; [pre,rec.git_pre]=gate('source',pub,repo,head,releaseMain,manifestSHA,token,hist,ch.sized,'git_source_pre.json');
 phase='source_pre_proof_write'; rec.source_pre=ch.sized('source_pre.json',pre,2^20);
 markers(hist,marker,false);
 phase='decoder_source_read'; raw=pub('hash',fullfile(root,'FAST_Q5B_NLP_NATIVE_V1_R1_7f7bd408-a471-4ed7-a725-212ae9e98cf0','stage','fixture_native_0_inventory_raw.json'));
 assert(raw.bytes==977&&strcmp(raw.sha256,'2d9785dccc4f9b3f381a596c7a446f4be948daa06a792cb80baa53f46f8d0b1d'));
 q=pub('readjson',raw.path); assert(isequal(q.char_codes,double(n0_fast_nlp_native_v1_r3_decoder('matrix'))));
 phase='parser'; rec.parser=emit('q0_parser.json',pureParser(repo,pub,gate)); % only pure MATLAB source
 phase='wrapper_audit'; wr=gate('wrapper_rows',pub,hist); wlinks=cell(10,1); unresolved=0;
 for j=1:10, wlinks{j}=emit(sprintf('wrapper_%02d.json',j),wr{j}); unresolved=unresolved+wr{j}.unresolved_selectors; end
 rec.wrapper_audit=emit('wrapper_readonly.json',struct('rows',{wlinks},'count',10,'actual_api_called',false,'actual_return_types_verified',false,'unresolved_selectors',unresolved,'host_binding','UNVERIFIED_NATIVE_RUNTIME'));

 phase='resource_and_marker_gate'; rec.size_plan=emit('size_plan.json',struct('json_attempts_max',140,'routine_json_cap',2^16,'mat_attempts_max',12,'mat_retained_max',10,'mat_cap',2^20,'mat_temp_peak_extra',2^20,'log_attempts_max',4,'log_retained_max',3,'log_cap',2^21,'source_proof_max',2,'source_cap',2^20,'git_trace_max',2,'git_trace_cap',2^20,'history_proof_max',2,'history_cap',2^17,'history_trace_max',2,'history_trace_cap',2^20,'session_cap',2^21,'stage_cap',24*2^20,'manifest_reserved_bytes',2^18,'stage_retained_max',156,'raw_cap',64*2^20,'archive_cap',512*2^20,'disk_reserve',224*2^20));
 rec.attestation=input('Fresh independent session, no competing heavy task, unused R3-Q0 authorization? Type T004_UNUSED_CONFIRMED: ','s'); assert(strcmp(rec.attestation,'T004_UNUSED_CONFIRMED'));
 assert(fresh(sessionFn('capture'))&&bytes(stage)<=7*2^20&&isequaln(pub('hash',rec.git_pre.path),rec.git_pre)&&isequaln(pub('hash',rec.history_trace_pre.path),rec.history_trace_pre)&&isequaln(pub('hash',rec.history_pre.path),rec.history_pre)&&isequaln(pub('hash',rec.source_pre.path),rec.source_pre)); markers(hist,marker,false);
 assert(java.io.File(marker).createNewFile(),'R3:Consumed','Exclusive marker failed'); rec.consumed=true; rec.marker=pub('hash',marker); assert(rec.marker.bytes==0&&rec.marker.crc32==0);
 rec.status='STARTED'; emit('STARTED.json',rec);
 phase='q0_suite'; suite=n0_fast_nlp_native_v1_r3_q0_suite(pub,ch,raw); rec.suite=suite.receipt;
 rec.status='Q0_CHECKS_RECORDED';
catch E
 rec.error_id=E.identifier; rec.error_message=E.message(1:min(end,1024)); rec.failure_phase=phase; disp(getReport(E,'extended','hyperlinks','off'));
 if rec.consumed, rec.status='Q0_STOP_PARTIAL'; else, rec.status='STOP_NOT_INVOKED'; end
 if ~isempty(pub)&&~isempty(ch)
  try, rec.error=ch.sized('runtime_error.json',errorData(E),2^18); catch W, rec.secondary_error_id=W.identifier; end
  try
   rec.trace_disposition_pre=gate('trace_disposition',pub,stage,{'history_trace_pre.json','git_source_pre.json'},E,struct2cell(rec));
  catch W, rec.trace_inspection_secondary_id=W.identifier; end
 end
end
try
 path(initial.path); cd(initial.cwd); rehash; restored=sessionFn('capture');
 assert(sessionFn('equal',initial,restored)&&fresh(restored),'R3:Q0Cleanup','Q0 session or CasADi residency mismatch');
 if ~isempty(pub), rec.session_restored=ch.sized('session_restored.json',restored,2^21); end
 cleanupOK=true;
catch E
 rec.cleanup_error_id=E.identifier; rec.status='Q0_CLEANUP_HOLD';
 if ~isfield(rec,'error_id'), rec.error_id=E.identifier; rec.error_message=E.message(1:min(end,1024)); rec.failure_phase='session_cleanup'; end
end
if ~isempty(pre)&&~isempty(hist)
 try
  phase='history_post'; [h2,rec.history_trace_post]=historyFn(pub,root,ch.sized,'history_trace_post.json'); phase='git_source_post'; [p2,rec.git_post]=gate('source',pub,repo,head,releaseMain,manifestSHA,token,h2,ch.sized,'git_source_post.json');
  phase='post_identity_recheck'; assert(strcmp(rec.git_pre.sha256,rec.git_post.sha256)&&strcmp(rec.history_trace_pre.sha256,rec.history_trace_post.sha256));
  assert(isequaln(h2,hist)&&isequaln(pre,p2)); markers(h2,marker,rec.consumed);
  rec.history_post=ch.sized('history_post.json',h2,2^17); rec.source_post=ch.sized('source_post.json',p2,2^20);
  assert(strcmp(rec.history_pre.sha256,rec.history_post.sha256)&&strcmp(rec.source_pre.sha256,rec.source_post.sha256));
  if rec.consumed, assert(isequaln(pub('hash',marker),rec.marker)); end
  identityOK=true;
 catch E
  rec.identity_error_id=E.identifier; rec.identity_error_message=E.message(1:min(end,1024)); rec.post_failure_phase=phase; rec.status='Q0_IDENTITY_HOLD';
  if ~isfield(rec,'error_id'), rec.error_id=E.identifier; rec.error_message=E.message(1:min(end,1024)); rec.failure_phase=phase; end
  try
   report=getReport(E,'extended','hyperlinks','off'); rec.post_error_context=report(1:min(numel(report),4096));
  catch W, rec.post_error_context_secondary_id=W.identifier; end
  try
   rec.trace_disposition_post=gate('trace_disposition',pub,stage,{'history_trace_post.json','git_source_post.json'},E,struct2cell(rec));
  catch W, rec.trace_inspection_post_secondary_id=W.identifier; end
 end
end
rec.cleanup_pass=cleanupOK; rec.identity_pass=identityOK; rec.utc_end=utc();
if strcmp(rec.status,'Q0_CHECKS_RECORDED')&&cleanupOK&&identityOK&&rec.consumed&&~isempty(suite), rec.status='Q0_RECORDED_PENDING_SA'; end
final=struct('status',rec.status,'attempt',attempt);
try
 assert(~isempty(pub),'R3:NoPublication','Q0 publisher unavailable');
 % The terminal records checks, not acceptance. Q0_RETURN is emitted only
 % after actual nested archive and final restoration/readback checks.
 if strcmp(rec.status,'Q0_RECORDED_PENDING_SA'), rec.resources=ch.summary(); end
 term=ch.sized('terminal.json',rec,2^18); assert(bytes(stage)<=24*2^20-2^18);
 if strcmp(rec.status,'Q0_RECORDED_PENDING_SA')
  z=ch.summary(); assert(z.json_attempts==139&&z.mat_attempts==12&&z.log_attempts==4&&z.overflow_count==1&&z.retained_count==138&&z.json_attempts==rec.resources.json_attempts+1&&z.retained_count==rec.resources.retained_count+1,'R3:Q0Counts','Exact Q0 resource inventory mismatch');
  assert(isequal(sort(z.retained_names(:)),sort([rec.resources.retained_names(:);{'terminal.json'}])));
 end
 % Frozen archive writes one manifest after exact prospective reservation.
 d=dir(fullfile(stage,'*')); d=d(~ismember({d.name},{'.','..'})); assert(~any([d.isdir])&&numel(d)<=155);
 ids=cell(1,numel(d)); for j=1:numel(d), ids{j}=pub('hash',fullfile(stage,d(j).name)); end
 assert(numel(unicode2native([jsonencode(ids,'PrettyPrint',true) newline],'UTF-8'))<=2^18&&bytes(stage)+2^18<=24*2^20);
 sa=pub('archive',stage,fullfile(attempt,'stage.zip'),{'terminal.json'}); assert(sa.bytes<=28*2^20); verifyZip(pub,stage,sa); assert(bytes(stage)<=24*2^20);
 os=write(pub,outer,'terminal.json',struct('status',rec.status,'stage_terminal',term,'stage_archive',sa,'cleanup_pass',cleanupOK,'identity_pass',identityOK),2^18);
 oa=pub('archive',outer,fullfile(attempt,'outer.zip'),{'terminal.json'}); assert(oa.bytes<=3*2^20); verifyZip(pub,outer,oa);
 if strcmp(rec.status,'Q0_RECORDED_PENDING_SA'), rec.resources_final=z; end
 rec.stage_archive=sa; rec.outer_archive=oa; rec.stage_terminal=term; rec.outer_terminal=os;
 result=write(pub,attempt,'Q0_RESULT.json',rec,2^18);
 launcherInputs=cell(3,1); ln={'launcher_session_initial.json','launcher_preflight.json','launcher_entry_intent.json'};
 for k=1:3, launcherInputs{k}=pub('hash',fullfile(attempt,ln{k})); assert(launcherInputs{k}.bytes<=2^21); end
 for item=[{result,sa,oa,pub('hash',[sa.path '.sha256']),pub('hash',[oa.path '.sha256'])} launcherInputs(:)']
  a=item{1}; [~,bn,ext]=fileparts(a.path); b=readfile(a.path,28*2^20); copy=pub('bytes',fullfile(bundle,[bn ext]),b); assert(copy.bytes==a.bytes&&copy.crc32==a.crc32&&strcmp(copy.sha256,a.sha256));
 end
 assert(bytes(bundle)<=36*2^20);
 arc=pub('archive',bundle,[attempt '.zip'],{'Q0_RESULT.json','stage.zip','outer.zip','launcher_session_initial.json','launcher_preflight.json','launcher_entry_intent.json'}); assert(arc.bytes<=40*2^20); verifyZip(pub,bundle,arc);
 if cleanupOK, assert(sessionFn('equal',initial,sessionFn('capture'))&&fresh(sessionFn('capture'))); end
 % All original + temporary + copies and verification directories are
 % accounted for separately; no claim of hard peak-memory cap.
 assert(bytes(stage)+bytes(outer)+bytes(bundle)<=64*2^20&&bytes(attempt)+arc.bytes+bytes([arc.path '.verify'])+3*2^20<=224*2^20);
 assert(rawBytes(attempt)+3*2^20<=64*2^20);
 ret=struct('status',rec.status,'head',head,'manifest_sha256',manifestSHA,'token',token,'pid',rec.pid,'consumed',rec.consumed,'retry_count',0,'cleanup_pass',cleanupOK,'identity_pass',identityOK,'postpublication_checks_completed',true,'result',result,'archive',arc);
 if rec.consumed, ret.marker=rec.marker; end
 rid=write(pub,attempt,'Q0_RETURN.json',ret,2^18);
 final=struct('status',rec.status,'attempt',attempt,'return_receipt',rid,'archive',arc); completed=true;
catch E
 final.status='Q0_PUBLICATION_HOLD'; final.error_id=E.identifier; disp(getReport(E,'extended','hyperlinks','off'));
 if ~isempty(pub), try, write(pub,attempt,'Q0_PUBLICATION_HOLD.json',struct('status',final.status,'first_status',rec.status,'first_error',rec,'publication_error',errorData(E)),2^18); catch W, fprintf(2,'PRIMARY=%s SECONDARY=%s\n',E.identifier,W.identifier); end; end
end
fprintf('R3_Q0_FINAL=%s\nEVIDENCE=%s\nNO_RETRY\n',final.status,attempt);
if completed, fprintf('RETURN_SHA=%s\nARCHIVE_SHA=%s\n',final.return_receipt.sha256,final.archive.sha256); end
end
function ok=fresh(s)
ok=s.absent&&s.residency_paths_valid&&s.capture_warning_unchanged&&isempty(s.inmem_m)&&isempty(s.inmem_mex)&&isempty(s.inmem_class)&&isempty(s.warning)&&isempty(s.warning_id)&&isempty(s.handles)&&strcmp(s.diary,'off');
end
function markers(h,new,consumed)
folder=fileparts(new); names=h.marker_names(:);
if consumed, [~,n,x]=fileparts(new); names{end+1}=[n x]; end
d=dir(fullfile(folder,'CONSUMED_*.marker')); assert(~any([d.isdir])&&all([d.bytes]==0)&&isequal(sort({d.name}'),sort(names)));
if ~consumed, assert(~isfile(new)&&~isfolder(new)); end
end
function v=pureParser(repo,pub,gate)
[spec]=gate('parser_specs',pub); v=cell(14,1);
for j=1:14
 p=fullfile(repo,strrep(spec{j}.path,'/','\')); [~,name]=fileparts(p);
 actual=which(name); a=nargin(name); assert(strcmpi(actual,p)&&a==spec{j}.arity,'R3:Q0Parser','Pure helper parser/path mismatch: %s',name);
 v{j}=struct('id',j,'name',name,'path',actual,'arity',a,'identity',pub('hash',p),'pass',true);
end
end
function id=write(pub,folder,name,obj,cap)
assert(numel(unicode2native([jsonencode(obj,'PrettyPrint',true) newline],'UTF-8'))<=cap,'R3:ReceiptBound','Receipt exceeds cap');
id=pub('json',fullfile(folder,name),obj); assert(id.bytes<=cap&&isequaln(pub('hash',id.path),id));
end
function verifyZip(pub,folder,a)
assert(isequaln(pub('hash',a.path),a)&&strcmp(strtrim(fileread([a.path '.sha256'])),a.sha256));
m=pub('readjson',fullfile(folder,'archive_manifest.json')); if isstruct(m), m=num2cell(m); end
 dd=dir(fullfile(folder,'*')); dd=dd(~ismember({dd.name},{'.','..'})); vv=dir(fullfile([a.path '.verify'],'*')); vv=vv(~ismember({vv.name},{'.','..'})); assert(~any([dd.isdir])&&~any([vv.isdir])&&numel(dd)==numel(m)+1&&isequal(sort({dd.name}),sort({vv.name})));
for k=1:numel(m)
 x=m{k}; assert(isequaln(pub('hash',x.path),x)); [~,n,e]=fileparts(x.path); y=pub('hash',fullfile([a.path '.verify'],[n e])); assert(x.bytes==y.bytes&&x.crc32==y.crc32&&strcmp(x.sha256,y.sha256));
end
x=pub('hash',fullfile(folder,'archive_manifest.json')); y=pub('hash',fullfile([a.path '.verify'],'archive_manifest.json')); assert(x.bytes==y.bytes&&x.crc32==y.crc32&&strcmp(x.sha256,y.sha256));
end
function n=bytes(d), x=dir(fullfile(d,'**','*')); x=x(~[x.isdir]); n=sum([x.bytes]); end
function b=readfile(p,cap)
d=dir(p); assert(isscalar(d)&&d.bytes<=cap); f=fopen(p,'rb'); assert(f>=0); own=onCleanup(@()fclose(f)); [b,n]=fread(f,d.bytes,'*uint8'); [~,er]=ferror(f); assert(n==d.bytes&&er==0); clear own
end
function v=errorData(E), v=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack); end
function v=canon(p), v=char(java.io.File(p).getCanonicalPath()); end
function v=utc(), v=char(datetime('now','TimeZone','UTC')); end
function n=rawBytes(d)
a=dir(fullfile(d,'**','*')); a=a(~[a.isdir]); n=0;
for k=1:numel(a), if ~contains(a(k).folder,'.zip.verify')&&~endsWith(a(k).name,'.zip'), n=n+a(k).bytes; end; end
end

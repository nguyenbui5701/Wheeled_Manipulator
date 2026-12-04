function final=n0_fast_nlp_native_v1_r3_q0_entry(repo,head,releaseMain,manifestSHA,approval,attempt,sessionFn)
% Q0 is a distinct one-use pure MATLAB infrastructure stage. No CasADi calls.
token='SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_GO'; sourceMain='8912c246c66e10bc2646cd5fd24f3d10abf58d31';
assert(strcmp(approval,token)&&~strcmp(releaseMain,sourceMain)&&~isempty(regexp(releaseMain,'^[0-9a-f]{40}$','once'))&&~isempty(regexp(head,'^[0-9a-f]{40}$','once'))&&~isempty(regexp(manifestSHA,'^[0-9a-f]{64}$','once')),'R3:Held','Separate exact Q0 release required');
root='D:\dktn\Results\T004'; assert(isfolder(root)&&strcmpi(canon(root),root)&&isfolder(repo)&&strcmpi(canon(repo),repo)&&strcmp(fileparts(attempt),root)&&strcmpi(canon(attempt),attempt)&&startsWith(attempt,[root '\FAST_Q5B_NLP_NATIVE_V1_R3_Q0_']));
assert(strcmpi([mfilename('fullpath') '.m'],fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r3_q0_entry.m')));
sf=functions(sessionFn); assert(strcmp(sf.function,'n0_fast_nlp_native_v1_r1_session')&&strcmpi(sf.file,fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r1_session.m')));
initial=sessionFn('capture'); stage=fullfile(attempt,'stage'); outer=fullfile(attempt,'outer'); bundle=fullfile(attempt,'bundle');
assert(java.io.File(stage).mkdir()&&java.io.File(outer).mkdir()&&java.io.File(bundle).mkdir());
marker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_' head '.marker']);
rec=struct('status','STOP_NOT_INVOKED','head',head,'main',releaseMain,'manifest_sha256',manifestSHA,'token',token,'pid',feature('getpid'),'attempt',attempt,'repo',repo,'matlab',version,'os',system_dependent('getos'),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0,'consumed',false,'actual_casadi_calls',0,'actual_graph_calls',0,'actual_optimizer_calls',0,'actual_trajectories',0,'truth_access',0,'candidate_application',0,'utc_start',utc());
pub=[]; historyFn=[]; gate=[]; pre=[]; hist=[]; suite=[]; identityOK=false; cleanupOK=false; completed=false;
try
 assert(ispc&&strcmp(computer('arch'),'win64')&&strcmp(version('-release'),'2023b')&&contains(version,'23.2.0.2515942')&&usejava('jvm'));
 assert(~any(rec.pid==[23672 9880 13616 4520 21964 22908 6392 19732 7660 2180 12236 11868 10600 2756 13636 17340 23048 9740])&&fresh(initial));
 [~,mem]=memory; rec.ram=mem.PhysicalMemory.Available; rec.disk=double(java.io.File(root).getUsableSpace()); assert(rec.ram>=2*2^30&&rec.disk>=2e9);
 addpath(fullfile(repo,'Source','experiments','T004','fast'),'-begin'); addpath(fullfile(repo,'Source','controllers','nmpc','fast'),'-begin'); rehash;
 assert(strcmpi(which('n0_fast_pub'),fullfile(repo,'Source','experiments','T004','fast','n0_fast_pub.m'))&&strcmpi(which('n0_fast_nlp_native_v1_r3_q0_suite'),fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r3_q0_suite.m')));
 pub=@n0_fast_pub; historyFn=@n0_fast_nlp_native_v1_r3_history; gate=@n0_fast_nlp_native_v1_r3_q0_gate;
 ch=n0_fast_nlp_native_v1_r3_channel(pub,stage); emit=ch.emit;
 rec.session_initial=write(pub,stage,'session_initial.json',initial,2^21);
 hist=historyFn(pub,root); pre=gate('source',pub,repo,head,releaseMain,manifestSHA,token,hist);
 rec.history_pre=write(pub,stage,'history_pre.json',hist,2^17); rec.source_pre=write(pub,stage,'source_pre.json',pre,2^20);
 markers(hist,marker,false);
 raw=pub('hash',fullfile(root,'FAST_Q5B_NLP_NATIVE_V1_R1_7f7bd408-a471-4ed7-a725-212ae9e98cf0','stage','fixture_native_0_inventory_raw.json'));
 assert(raw.bytes==977&&strcmp(raw.sha256,'2d9785dccc4f9b3f381a596c7a446f4be948daa06a792cb80baa53f46f8d0b1d'));
 q=pub('readjson',raw.path); assert(isequal(q.char_codes,double(n0_fast_nlp_native_v1_r3_decoder('matrix'))));
 rec.parser=emit('q0_parser.json',pureParser(repo)); % only pure MATLAB source
 rec.wrapper_audit=emit('wrapper_readonly.json',struct('rows',{wrappers(pub,hist,emit)},'count',10,'actual_api_called',false)); % no MEX or CasADi API
 rec.size_plan=emit('size_plan.json',struct('routine_json_max',100,'routine_json_cap',2^16,'mat_max',3,'mat_cap',2^20,'mat_temp_peak_extra',2^20,'log_max',2,'log_cap',2^21,'source_proof_max',2,'source_cap',2^20,'history_proof_max',2,'history_cap',2^17,'session_cap',2^21,'stage_cap',24*2^20,'raw_cap',64*2^20,'archive_cap',512*2^20,'disk_reserve',224*2^20));
 rec.attestation=input('Fresh independent session, no competing heavy task, unused R3-Q0 authorization? Type T004_UNUSED_CONFIRMED: ','s'); assert(strcmp(rec.attestation,'T004_UNUSED_CONFIRMED'));
 assert(fresh(sessionFn('capture'))&&bytes(stage)<=6*2^20); markers(hist,marker,false);
 assert(java.io.File(marker).createNewFile(),'R3:Consumed','Exclusive marker failed'); rec.consumed=true; rec.marker=pub('hash',marker); assert(rec.marker.bytes==0&&rec.marker.crc32==0);
 rec.status='STARTED'; emit('STARTED.json',rec);
 suite=n0_fast_nlp_native_v1_r3_q0_suite(pub,stage,raw); rec.suite=suite.receipt;
 rec.status='Q0_CHECKS_RECORDED';
catch E
 rec.error_id=E.identifier; rec.error_message=E.message; disp(getReport(E,'extended','hyperlinks','off'));
 if rec.consumed, rec.status='Q0_STOP_PARTIAL'; else, rec.status='STOP_NOT_INVOKED'; end
 if ~isempty(pub), try, rec.error=write(pub,stage,'runtime_error.json',errorData(E),2^18); catch W, rec.secondary_error_id=W.identifier; end; end
end
try
 path(initial.path); cd(initial.cwd); rehash; restored=sessionFn('capture');
 assert(sessionFn('equal',initial,restored)&&fresh(restored),'R3:Q0Cleanup','Q0 session or CasADi residency mismatch');
 if ~isempty(pub), rec.session_restored=write(pub,stage,'session_restored.json',restored,2^21); end
 cleanupOK=true;
catch E
 rec.cleanup_error_id=E.identifier; rec.status='Q0_CLEANUP_HOLD';
end
if ~isempty(pre)&&~isempty(hist)
 try
  h2=historyFn(pub,root); p2=gate('source',pub,repo,head,releaseMain,manifestSHA,token,h2);
  assert(isequaln(h2,hist)&&isequaln(pre,p2)); markers(h2,marker,rec.consumed);
  rec.history_post=write(pub,stage,'history_post.json',h2,2^17); rec.source_post=write(pub,stage,'source_post.json',p2,2^20);
  assert(strcmp(rec.history_pre.sha256,rec.history_post.sha256)&&strcmp(rec.source_pre.sha256,rec.source_post.sha256));
  if rec.consumed, assert(isequaln(pub('hash',marker),rec.marker)); end
  identityOK=true;
 catch E
  rec.identity_error_id=E.identifier; rec.status='Q0_IDENTITY_HOLD';
 end
end
rec.cleanup_pass=cleanupOK; rec.identity_pass=identityOK; rec.utc_end=utc();
if strcmp(rec.status,'Q0_CHECKS_RECORDED')&&cleanupOK&&identityOK&&rec.consumed&&~isempty(suite), rec.status='Q0_RECORDED_PENDING_SA'; end
final=struct('status',rec.status,'attempt',attempt);
try
 assert(~isempty(pub),'R3:NoPublication','Q0 publisher unavailable');
 % The terminal records checks, not acceptance. Q0_RETURN is emitted only
 % after actual nested archive and final restoration/readback checks.
 term=write(pub,stage,'terminal.json',rec,2^18); assert(bytes(stage)<=24*2^20);
 sa=pub('archive',stage,fullfile(attempt,'stage.zip'),{'terminal.json'}); assert(sa.bytes<=28*2^20); verifyZip(pub,stage,sa);
 os=write(pub,outer,'terminal.json',struct('status',rec.status,'stage_terminal',term,'stage_archive',sa,'cleanup_pass',cleanupOK,'identity_pass',identityOK),2^18);
 oa=pub('archive',outer,fullfile(attempt,'outer.zip'),{'terminal.json'}); assert(oa.bytes<=3*2^20); verifyZip(pub,outer,oa);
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
 assert(bytes(stage)+bytes(outer)+bytes(bundle)<=64*2^20&&bytes(attempt)+arc.bytes+bytes([arc.path '.verify'])<=224*2^20);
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
function v=pureParser(repo)
e='Source/experiments/T004/fast/'; c='Source/controllers/nmpc/fast/';
n='n0_fast_nlp_native_v1_r3_';
paths={[e 'n0_fast_pub.m'],[e 'n0_fast_nlp_native_v1_r1_session.m'],[c 'n0_fast_nlp_native_v1_r2_inventory.m'],[e n 'typed.m'],[e n 'decoder.m'],[e n 'io.m'],[e n 'first.m'],[e n 'schema.m'],[e n 'channel.m'],[e n 'history.m'],[e n 'q0_gate.m'],[e n 'q0_suite.m'],[e n 'q0_verify.m'],[e n 'q0_entry.m']};
arity=[-2 -2 2 2 -2 -6 4 -2 2 2 -3 3 3 7]; v=cell(14,1);
for j=1:14
 p=fullfile(repo,strrep(paths{j},'/','\')); [~,name]=fileparts(p);
 actual=which(name); a=nargin(name); assert(strcmpi(actual,p)&&a==arity(j),'R3:Q0Parser','Pure helper parser/path mismatch: %s',name);
 v{j}=struct('name',name,'path',actual,'arity',a,'pass',true);
end
end
function v=wrappers(pub,h,emit)
d=pub('readjson',h.proof_pre{3}.path); if iscell(d), d=[d{:}]; end
names={'Function.m','Sparsity.m','Callback.m','DM.m','MX.m','nlpsol.m','CasadiMeta.m','has_nlpsol.m','SharedObject.m','casadiMEX.mexw64'};
selectors={{'get_function','name_in','name_out','class_name','mx_in','stats','n_in','n_out','sparsity_in','sparsity_out','call'},{'is_equal','size1','size2','nnz','upper','dense','is_triu'},{'Callback','construct','eval','get_n_in','get_n_out','get_name_in','get_name_out','get_sparsity_in','get_sparsity_out'},{'DM','full','sparsity'},{'MX','sym','sparsity'},{'nlpsol'},{'version'},{'has_nlpsol'},{'class_name','name'},{}};
v=cell(size(names));
for k=1:numel(names)
 n=names{k}; idx=find(endsWith({d.path},['\' n],'IgnoreCase',true)); assert(isscalar(idx),'R3:WrapperInventory','Missing/ambiguous pinned wrapper');
 id=pub('hash',d(idx).path); assert(isequaln(id,d(idx)));
 row=struct('name',n,'identity',id,'actual_api_called',false,'source_signature_lines',{{}},'selectors',{selectors{k}},'complete',true);
 if endsWith(n,'.m')
  assert(id.bytes<=2^20); ls=splitlines(string(fileread(id.path))); hit=false(size(ls));
  for j=1:numel(selectors{k})
   pat=['^\s*function\b.*\b' selectors{k}{j} '\s*\('];
   hit=hit|~cellfun(@isempty,regexp(cellstr(ls),pat,'once'));
  end
  ix=find(hit); row.matches=numel(ix);
  if numel(ix)<=32&&all(strlength(ls(ix))<=512)
   entries=cell(numel(ix),1);
   for j=1:numel(ix), entries{j}=struct('line',ix(j),'text',char(ls(ix(j)))); end
   row.source_signature_lines=entries;
  else, row.complete=false; row.reason='BOUNDED_SIGNATURE_METADATA_ONLY'; end
  row.actual_return_types_verified=false;
 end
 v{k}=emit(sprintf('wrapper_%02d.json',k),row);
end
end
function id=write(pub,folder,name,obj,cap)
assert(numel(unicode2native([jsonencode(obj,'PrettyPrint',true) newline],'UTF-8'))<=cap,'R3:ReceiptBound','Receipt exceeds cap');
id=pub('json',fullfile(folder,name),obj); assert(id.bytes<=cap&&isequaln(pub('hash',id.path),id));
end
function verifyZip(pub,folder,a)
assert(isequaln(pub('hash',a.path),a)&&strcmp(strtrim(fileread([a.path '.sha256'])),a.sha256));
m=pub('readjson',fullfile(folder,'archive_manifest.json')); if isstruct(m), m=num2cell(m); end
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

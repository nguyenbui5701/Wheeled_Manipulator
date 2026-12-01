function final=n0_fast_q5b_entry(repo,head,mainHead,manifestSHA,token,zipPath,casRoot,attempt,initial)
% No symbolic objects owned by this frame. Only one separately admitted worker.
assert(strcmp(token,'SA_T004_FAST_Q5B_GO')&&~isempty(regexp(head,'^[0-9a-f]{40}$','once'))&&~isempty(regexp(mainHead,'^[0-9a-f]{40}$','once')),'FASTQ5:Held','Exact release required');
root='D:\dktn\Results\T004'; backend='N0_FAST_A_AD_SQP_V1';
assert(strcmpi(canonical(root),root)&&strcmp(fileparts(attempt),root)&&strcmpi(canonical(attempt),attempt)&&isfolder(attempt)&&startsWith(attempt,[root '\FAST_Q5B_']));
pub=@n0_fast_pub;
stage=fullfile(attempt,'stage'); outer=fullfile(attempt,'outer');
assert(java.io.File(stage).mkdir()&&java.io.File(outer).mkdir());
marker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5B_' head '.marker']);
rec=struct('status','STOP_NOT_INVOKED','backend',backend,'head',head,'main',mainHead,'token',token,'attempt',attempt,'repo',repo,'pid',feature('getpid'),'matlab',version,'os',system_dependent('getos'),'initial',initial,'utc_start',utc(),'local_start',char(datetime('now','TimeZone','local')),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0,'consumed',false,'function_called',false,'function_returned',false,'marker',marker,'trajectory_limit',1,'wrapper_limit',100,'substep_limit',500);
lt=datetime('now','TimeZone','local'); rec.timezone=char(lt.TimeZone); rec.utc_offset=char(tzoffset(lt));
rec.command=sprintf('n0_fast_q5b_entry(''%s'',''%s'',''%s'',''%s'',''%s'',''%s'',''%s'',''%s'',initial)',repo,head,mainHead,manifestSHA,token,zipPath,casRoot,attempt);
rec.entry_session=session(); ready=false; integrity=false; final=struct('status','STOP_NOT_INVOKED','attempt',attempt);
diary(fullfile(stage,'preflight.log')); diary on;
try
 assert(ispc&&strcmp(computer('arch'),'win64')&&strcmp(version('-release'),'2023b')&&contains(version,'23.2.0.2515942')&&usejava('jvm')&&license('test','Optimization_Toolbox')&&~any(rec.pid==[23672 9880 13616 4520 21964 22908 6392 19732 7660]));
 clean(initial); clean(session()); assert(isequal(initial.handles,sort(fopen('all'))));
 [lm,lx,lc]=inmem('-completenames'); loaded=[string(lm(:));string(lx(:));string(lc(:))]; assert(~any(contains(lower(loaded),'casadi'))&&isempty(which('casadi.Function')));
 rec.resources=resources(root);
 rec.source_pre=sourceProof(pub,repo,head,mainHead,manifestSHA,stage); sm=rec.source_pre.contract;
 rec.history_pre=historyProof(pub,root,sm,head,false,stage);
 dirs={'Source/model','Source/reference','Source/metrics','Source/controllers/nmpc','Source/experiments/T004','Source/controllers/nmpc/fast','Source/experiments/T004/fast'};
 for k=1:numel(dirs), addpath(fullfile(repo,dirs{k}),'-begin'); end
 rehash;
 names=cellstr(string(sm.parser_names)); names=names(:).'; rec.parser=cell(22,1);
 expectedNames={'n0_fast_q5b_entry','n0_fast_q5b_run','n0_fast_pub','n0_fast_dependency','n0_fast_graph','n0_fast_cache','n0_fast_solve','n0_verify_solution','n0_warm_start','n0_config','n0_options','n0_admission','n0_predict','wmm_config','wmm_truth','wmm_matrices','wmm_reference','wmm_bound','t004_observe','t004_metrics','t004_plot','t004_io'};
 assert(isequal(names,expectedNames)&&isequal(sm.parser_arities(:).',[9,3,-2,3,2,4,5,9,1,0,0,5,5,1,5,2,1,1,3,-3,3,-2]),'FASTQ5:ParserContract','Wrong ordered parser manifest');
 for k=1:22
  ix=find(endsWith(string({rec.source_pre.rows.path}),['/' names{k} '.m']));
  row=struct('index',k,'name',names{k},'expected_path','','expected_nargin',sm.parser_arities(k),'actual_path','','actual_nargin',[],'path_match',false,'arity_match',false,'status','FAIL','failure_detail','','query_error',[]);
  if isscalar(ix), row.expected_path=fullfile(repo,strrep(rec.source_pre.rows(ix).path,'/','\')); end
  try
   row.actual_path=which(names{k}); row.actual_nargin=nargin(names{k});
   row.path_match=isscalar(ix)&&strcmpi(row.actual_path,row.expected_path);
   row.arity_match=isequal(row.actual_nargin,row.expected_nargin);
   if row.path_match&&row.arity_match, row.status='PASS'; else, row.failure_detail=sprintf('Expected path "%s" nargin=%d; actual path "%s" nargin=%d; inventory matches=%d',row.expected_path,row.expected_nargin,row.actual_path,row.actual_nargin,numel(ix)); end
  catch P
   row.query_error=err(P); row.failure_detail=P.message;
  end
  rec.parser{k}=row;
  pub('json',fullfile(stage,sprintf('parser_%02d.json',k)),row);
  assert(strcmp(row.status,'PASS'),'FASTQ5:Parser','%s: %s',names{k},row.failure_detail);
 end
 rec.parser_pass_count=sum(cellfun(@(v)strcmp(v.status,'PASS'),rec.parser)); assert(rec.parser_pass_count==22);
 fw=which('fmincon'); assert(startsWith(lower(fw),lower([matlabroot '\']))); rec.fmincon=fw; rec.optimization=ver('optim');
 rec.dependency_before=session();
 dm=pub('hash',fullfile(repo,'Results','T004','FAST_A','DEPENDENCY_MANIFEST.json')); assert(strcmp(dm.sha256,sm.dependency_sha256));
 dep=pub('readjson',dm.path);
 schemaGate(pub,stage,'dependency_manifest',dep,'dependency',1,'');
 rec.dependency=n0_fast_dependency(zipPath,casRoot,dep); % frozen small API probe only
 schemaGate(pub,stage,'dependency_files',rec.dependency.files,'identity',2698,casRoot);
 schemaGate(pub,stage,'dependency_archive',rec.dependency.archive,'identity',1,fileparts(zipPath));
 assert(rec.dependency.member_count==2698&&strcmp(rec.dependency.archive.path,zipPath)&&strcmp(rec.dependency.root,casRoot));
 sn=dir(fullfile(stage,'schema_*.json')); assert(numel(sn)==sm.schema_receipt_count&&sm.schema_receipt_count==33,'FASTQ5:SchemaReceipt','Incomplete schema receipt inventory');
 rec.schema_receipts=cell(numel(sn),1);
 for k=1:numel(sn)
  sr=pub('readjson',fullfile(stage,sn(k).name)); assert(strcmp(sr.status,'PASS'));
  rec.schema_receipts{k}=pub('hash',fullfile(stage,sn(k).name));
 end
 rec.schema_pass=true;
 rec.dependency_unwound=session(); clean(rec.dependency_unwound);
 assert(isequal(rec.dependency_before.handles,rec.dependency_unwound.handles)&&strcmp(rec.dependency_before.cwd,rec.dependency_unwound.cwd)&&startsWith(lower(rec.dependency_unwound.casadi_function),lower([casRoot '\'])));
 pub('json',fullfile(stage,'dependency_receipt.json'),rec.dependency);
 pub('json',fullfile(stage,'source_pre.json'),rec.source_pre.rows);
 rec.attestation=input('Fresh independent MATLAB, no competing heavy work, unused FAST-Q5b authorization? Type T004_UNUSED_CONFIRMED: ','s');
 assert(strcmp(rec.attestation,'T004_UNUSED_CONFIRMED'));
 resources(root); assert(isequaln(sourceProof(pub,repo,head,mainHead,manifestSHA),rec.source_pre)&&isequaln(historyProof(pub,root,sm,head,false),rec.history_pre));
 clean(session()); assert(isequal(initial.handles,sort(fopen('all')))&&~isfile(marker));
 rec.status='PREFLIGHT_PASS'; ready=true;
catch E
 rec.preflight_error=err(E); disp(rec.preflight_error.report);
end
diary off; rec.preflight_end=session();
ready=ready&&isClean(rec.preflight_end)&&isempty(warningLines(fullfile(stage,'preflight.log')))&&isequal(initial.handles,rec.preflight_end.handles);
if ~ready, rec.status='STOP_NOT_INVOKED'; end
pub('json',fullfile(stage,'preflight.json'),rec);
if ready
 diary(fullfile(stage,'runtime.log')); diary on;
 try
  resources(root); assert(isequaln(historyProof(pub,root,sm,head,false),rec.history_pre)); checkRefs(repo,head,mainHead); clean(session());
  assert(rec.schema_pass&&rec.parser_pass_count==22); verifyIDs(pub,rec.schema_receipts);
  assert(java.io.File(marker).createNewFile(),'FASTQ5:Consumed','Authorization already consumed');
  rec.consumed=true; rec.marker_identity=pub('hash',marker); rec.status='STARTED';
  pub('json',fullfile(stage,'STARTED.json'),struct('head',head,'main',mainHead,'token',token,'marker',rec.marker_identity,'backend',backend,'pid',rec.pid,'retry_count',0));
  rec.worker_before=session(); rec.function_called=true;
  pub('json',fullfile(stage,'invocation_started.json'),struct('worker_before',rec.worker_before,'trajectory_limit',1,'wrapper_limit',100,'retry_count',0));
  c=n0_fast_q5b_run(stage,token,marker);
  rec.function_returned=true;
  assert(t004_io('bit_equal',c,c),'FASTQ5:Plain','Non-plain result escaped worker');
  rec.case_terminal=pub('hash',fullfile(stage,'case_terminal.json'));
  rec.case_summary=struct('status',c.status,'derived_status',c.derived_status,'accepted_ticks',c.accepted_ticks,'accepted_steps',c.accepted_steps,'wrapper_attempts',c.wrapper_attempts,'confirmed_optimizer_calls',c.confirmed_optimizer_calls,'unknown_optimizer_calls',c.unknown_optimizer_calls,'graph_builds',c.graph_builds,'graph_id',c.graph_id,'early_gate',c.early_gate,'last_hash',c.last_hash);
  rec.status='CASE_HOLD';
  if strcmp(c.mode,'PAPER_OPPOSING')&&strcmp(c.status,'FULL_HORIZON_RECORDED_PENDING_SA')&&strcmp(c.derived_status,'RECORDED_PENDING_SA')&&c.accepted_ticks==100&&c.accepted_steps==500&&c.confirmed_optimizer_calls==100&&c.unknown_optimizer_calls==0
   rec.status='FAST_Q5B_RECORDED_PENDING_SA';
  end
 catch E
  rec.runtime_error=err(E); disp(rec.runtime_error.report); rec.status='FUNCTION_EXCEPTION_HOLD'; if ~rec.consumed, rec.status='STOP_NOT_INVOKED'; end
 end
 rec.worker_unwound=session(); diary off;
 if ~isfield(rec,'worker_before')||~isClean(rec.worker_unwound)||~sameSession(rec.worker_before,rec.worker_unwound)||isempty(rec.worker_unwound.casadi_function)||~isempty(warningLines(fullfile(stage,'runtime.log')))
  if rec.consumed, rec.status='LIFECYCLE_OR_WARNING_HOLD'; else, rec.status='STOP_NOT_INVOKED'; end
 end
end
% Worker has returned or unwound before restoring Path/CWD, even on exception.
diary(fullfile(stage,'cleanup.log')); diary on;
rec.before_restore=session();
try
 if isfield(rec,'source_pre')
  rec.source_post=sourceProof(pub,repo,head,mainHead,manifestSHA);
  pub('json',fullfile(stage,'source_post.json'),rec.source_post.rows);
  assert(isequaln(rec.source_pre,rec.source_post));
 end
 if isfield(rec,'history_pre')
  rec.history_post=historyProof(pub,root,sm,head,rec.consumed); assert(isequaln(rec.history_pre,rec.history_post));
 end
 if isfield(rec,'dependency'), verifyIDs(pub,rec.dependency.files); verifyIDs(pub,rec.dependency.archive); end
 integrity=ready&&rec.consumed;
catch E
 rec.integrity_error=err(E); disp(rec.integrity_error.report); if rec.consumed, rec.status='INTEGRITY_HOLD'; end
end
rec.pre_restore=session();
try, path(initial.path); cd(initial.cwd); catch E, rec.restore_error=err(E); disp(rec.restore_error.report); end
rec.after_restore=session(); diary off;
rec.cleanup_pass=isClean(rec.before_restore)&&isClean(rec.pre_restore)&&isClean(rec.after_restore)&&sameSession(initial,rec.after_restore)&&isempty(rec.after_restore.casadi_function)&&isempty(which('n0_fast_pub'))&&isempty(warningLines(fullfile(stage,'cleanup.log')))&&~isfield(rec,'restore_error');
if ~rec.cleanup_pass&&rec.consumed, rec.status='LIFECYCLE_OR_WARNING_HOLD'; end
if ~rec.consumed, rec.status='STOP_NOT_INVOKED'; end
rec.integrity=integrity; rec.marker_present=isfile(marker); rec.utc_end=utc();
% Post-restore publication uses only qualified captured generic FAST-PUB actions.
try
 st=pub('json',fullfile(stage,'terminal.json'),rec);
 pack=fullfile(attempt,'stage_packaging.log'); diary(pack); diary on; fprintf('===== FAST-Q5b STAGE PACKAGING =====\n');
 req={'preflight.log','preflight.json','cleanup.log','terminal.json'};
 if rec.consumed
  req=[req {'STARTED.json','runtime.log','source_pre.json','dependency_receipt.json'}];
  for k=1:22, req{end+1}=sprintf('parser_%02d.json',k); end
  sn=dir(fullfile(stage,'schema_*.json')); assert(rec.schema_pass&&numel(sn)==sm.schema_receipt_count);
  req=[req {sn.name}];
 end
 if strcmp(rec.status,'FAST_Q5B_RECORDED_PENDING_SA')
  req=[req {'invocation_started.json','graph_intent.json','graph_live.json','case_config.json','initial_node.mat','early_gate_20_ticks.json','case_terminal.json','accepted_grid.mat','control_intervals.mat','tracking.png','bounds.png','torque.png','cost.png','source_post.json'}];
  for k=0:99, req=[req {sprintf('tick_%06d.mat',k),sprintf('commit_%06d.json',k),sprintf('solve_intent_%06d.json',k)}]; end %#ok<AGROW>
 end
 sa=pub('archive',stage,[stage '.zip'],req); ss=pub('hash',[stage '.zip.sha256']); fprintf('STAGE_ARCHIVE=%s SHA256=%s\n',sa.path,sa.sha256); diary off;
 sid=pub('hash',pack); sd=struct('status',rec.status,'terminal',st,'archive',sa,'sidecar',ss,'packaging_log',sid,'consumed',rec.consumed,'retry_count',0,'session',session());
 if ~isClean(sd.session)||~sameSession(initial,sd.session)||~isempty(warningLines(pack)), sd.status='PACKAGING_WARNING_OR_OWNERSHIP_HOLD'; end
 if strcmp(sd.status,'FAST_Q5B_RECORDED_PENDING_SA'), assert(rec.integrity&&rec.cleanup_pass); end
 sdi=pub('json',fullfile(attempt,'stage_final_disposition.json'),sd);
 ot=struct('status',sd.status,'head',head,'main',mainHead,'token',token,'backend',backend,'pid',rec.pid,'initial',initial,'after_restore',session(),'stage_disposition',sdi,'stage',sd,'retry_count',0,'consumed',rec.consumed,'utc_end',utc());
 otid=pub('json',fullfile(outer,'terminal.json'),ot);
 op=fullfile(attempt,'outer_packaging.log'); diary(op); diary on; fprintf('===== FAST-Q5b OUTER PACKAGING =====\n');
 oa=pub('archive',outer,[outer '.zip'],{'terminal.json'}); os=pub('hash',[outer '.zip.sha256']); fprintf('OUTER_ARCHIVE=%s SHA256=%s\n',oa.path,oa.sha256); diary off;
 opid=pub('hash',op); final=struct('status',sd.status,'attempt',attempt,'stage_disposition',sdi,'outer_terminal',otid,'outer_archive',oa,'outer_sidecar',os,'outer_packaging_log',opid,'session',session(),'retry_count',0,'consumed',rec.consumed);
 if ~isClean(final.session)||~sameSession(initial,final.session)||~isempty(warningLines(op)), final.status='PACKAGING_WARNING_OR_OWNERSHIP_HOLD'; end
 fd=pub('json',fullfile(attempt,'FAST_Q5B_final_disposition.json'),final);
 verifyIDs(pub,{st,sa,ss,sid,sdi,otid,oa,os,opid,fd});
 assert(strcmp(strtrim(fileread(ss.path)),sa.sha256)&&strcmp(strtrim(fileread(os.path)),oa.sha256));
 assert(isequaln(pub('readjson',sdi.path),jsondecode(jsonencode(sd)))&&isequaln(pub('readjson',fd.path),jsondecode(jsonencode(final))));
 if isfield(rec,'case_terminal'), verifyIDs(pub,rec.case_terminal); end
 if isfield(rec,'schema_receipts'), verifyIDs(pub,rec.schema_receipts); end
 if isfield(rec,'source_pre'), assert(isequaln(sourceProof(pub,repo,head,mainHead,manifestSHA),rec.source_pre)); end
 if isfield(rec,'history_pre'), assert(isequaln(historyProof(pub,root,sm,head,rec.consumed),rec.history_pre)); end
 if isfield(rec,'dependency'), verifyIDs(pub,rec.dependency.files); verifyIDs(pub,rec.dependency.archive); end
 if rec.consumed, verifyIDs(pub,rec.marker_identity); end
 clean(session()); assert(sameSession(initial,session())&&isempty(which('n0_fast_pub'))&&isempty(which('casadi.Function')));
 completion=struct('status',final.status,'final_disposition',fd,'stage_disposition',sdi,'outer_archive',oa,'session',session(),'postpublication_checks_completed',true,'retry_count',0,'utc',utc());
 cid=pub('json',fullfile(attempt,'POST_PUBLICATION_COMPLETION.json'),completion); verifyIDs(pub,cid);
 assert(isequaln(pub('readjson',cid.path),jsondecode(jsonencode(completion))));
 clean(session()); assert(sameSession(initial,session()));
 final.completion=cid; fprintf('FAST_Q5B_FINAL=%s\nEVIDENCE=%s\nPOST_PUBLICATION_SHA=%s\nNO_RETRY\n',final.status,attempt,cid.sha256);
catch E
 diary off; final.status='PUBLICATION_HOLD'; if isfile(fullfile(attempt,'FAST_Q5B_final_disposition.json')), final.status='POST_PUBLICATION_HOLD'; end
 final.error=err(E); final.consumed=rec.consumed; final.retry_count=0; disp(final.error.report);
 pub('failure',fullfile(attempt,[final.status '.json']),final);
 fprintf('FAST_Q5B_FINAL=%s\nEVIDENCE=%s\nNO_RETRY\n',final.status,attempt);
end
end

function p=historyProof(pub,root,sm,head,consumed,stage)
if nargin<6, stage=''; end
% Accepted FAST-PUB raw pins anchor prior recorded identities; rehash actual originals.
p=struct(); p.fast_pub=pinRows(pub,root,sm.fast_pub_pins,'pin_bytes');
b=fullfile(root,sm.fast_pub_base); rm=pub('readjson',fullfile(b,'recovery','recovery_manifest.json')); ft=pub('readjson',fullfile(b,'FAST_PUB_final_disposition.json')); ot=pub('readjson',fullfile(b,'outer','terminal.json'));
assert(strcmp(ft.status,'FAST_PUB_RECORDED_PENDING_SA')&&ft.consumed&&strcmp(ot.status,ft.status)&&ot.consumed&&strcmp(rm.original_outer_status,'OUTER_PUBLICATION_HOLD')&&~rm.original_runtime_publication_pass);
assert(strcmp(rm.provenance.head,sm.fast_pub_parent)&&strcmp(rm.provenance.token,'SA_T004_FAST_PUB_GO')&&rm.provenance.pid==22908);
hp=rm.provenance.history_pre;
assert(isequaln(hp,ot.history_post)&&numel(hp.history)==53&&numel(hp.originals)==12&&numel(hp.historical_markers)==3);
schemaGate(pub,stage,'history_prior',hp.history,'identity',53,root);
schemaGate(pub,stage,'history_originals',hp.originals,'identity',12,root);
schemaGate(pub,stage,'history_markers',hp.historical_markers,'identity',3,root);
schemaGate(pub,stage,'history_outer_raw',hp.raw_outer_inventory,'identity',7,root);
schemaGate(pub,stage,'history_stage_members',hp.stage_zip_members,'zipmember',19,'');
p.prior=verifyIDs(pub,hp.history); p.originals=pinRows(pub,root,sm.r2_originals,'pin_crc'); verifyIDs(pub,hp.originals);
p.q12=pinRows(pub,root,sm.q12_pins,'pin_sha');
rows=schemaGate(pub,stage,'recovery_mapping',rm.mapping,'mapping',12,root);
copyPaths=cell(12,1);
for k=1:12, copyPaths{k}=rows(k).copy.path; absolutePath(copyPaths{k},fullfile(b,'recovery')); end
assert(numel(unique(lower(string(copyPaths))))==12,'FASTQ5:SchemaDuplicate','Duplicate recovered copy path');
p.copies=cell(12,1);
for k=1:12
 a=rows(k).original; c=rows(k).copy; assert(a.bytes==c.bytes&&a.crc32==c.crc32&&strcmp(a.sha256,c.sha256));
 verifyIDs(pub,a); p.copies{k}=verifyIDs(pub,c);
end
fn={'terminal','archive','sidecar','packaging_log','recovery_disposition','fixture_disposition'};
on={'recovery_archive','recovery_sidecar','fixture_archive','fixture_sidecar','recovery_manifest','fixture_receipt','publication_log'};
fi=cellfun(@(n)ft.(n),fn,'UniformOutput',false); oi=cellfun(@(n)ot.(n),on,'UniformOutput',false);
schemaGate(pub,stage,'history_final_identities',fi,'identity',6,root);
schemaGate(pub,stage,'history_outer_identities',oi,'identity',7,root);
verifyIDs(pub,fi); verifyIDs(pub,oi);
p.pub_sidecars=cell(3,1);
for k=1:3
 names={'recovery','fixture','outer'}; f=fullfile(b,[names{k} '.zip']); a=pub('hash',f); si=pub('hash',[f '.sha256']);
 assert(strcmp(strtrim(fileread(si.path)),a.sha256)); p.pub_sidecars{k}=si;
end
p.original_outer_inventory=verifyIDs(pub,hp.raw_outer_inventory); opt=hp.observed_outer_siblings;
schemaGate(pub,stage,'history_optional_siblings',opt,'optional',7,root);
if isstruct(opt), opt=num2cell(opt); end
for k=1:numel(opt)
 v=opt{k};
 if strcmp(v.classification,'ABSENT'), assert(~isfile(v.path)&&~isfolder(v.path));
 elseif strcmp(v.classification,'MANUAL_TRANSPORT_NOT_RUNTIME_PUBLICATION'), verifyIDs(pub,v.identity);
 else, error('FASTQ5:History','Unsupported historical inventory');
 end
end
p.optional=opt;
folder=fullfile(root,'FAST_A'); names=cellstr(string(sm.closed_markers)); names=names(:).'; expected=names;
if consumed, expected{end+1}=['CONSUMED_FAST_Q5B_' head '.marker']; end
d=dir(fullfile(folder,'CONSUMED_*.marker')); assert(isequal(sort({d.name}),sort(expected))&&~any([d.isdir])&&all([d.bytes]==0),'FASTQ5:Marker','Marker inventory differs');
p.markers=cell(numel(names),1);
for k=1:numel(names), a=pub('hash',fullfile(folder,names{k})); assert(a.bytes==0&&strcmp(a.sha256,sm.empty_sha256)); p.markers{k}=a; end
if consumed, a=pub('hash',fullfile(folder,expected{end})); assert(a.bytes==0&&strcmp(a.sha256,sm.empty_sha256)); end
p.original_outer_status='OUTER_PUBLICATION_HOLD'; p.original_runtime_publication_pass=false;
% Both retired authorizations must stay absent, never fabricate consumed markers.
for k=1:2
 retired=fullfile(folder,sm.retired_authorizations(k).marker);
 assert(~isfile(retired)&&~isfolder(retired),'FASTQ5:RetiredMarker','Unexpected retired marker');
end
p.retired_markers_absent=true;
p.q5a_stop=stopProof(pub,root,sm.stop_pins,sm.stop_base,sm.stop_verify_raw_indices,21,8,sm.retired_authorizations(1));
p.q5a_r1_stop=stopProof(pub,root,sm.r1_stop_pins,sm.r1_stop_base,sm.r1_stop_verify_raw_indices,20,7,sm.retired_authorizations(2));
p.q5a_stop_status='STOP_NOT_INVOKED'; p.q5a_r1_stop_status='STOP_NOT_INVOKED';
p.q5a_actual=q5aProof(pub,root,sm,stage);
end
function q=q5aProof(pub,root,sm,stage)
% Read-only evidence: bind exact archived bytes and actual raw/verify files, not transport.
d=fullfile(root,sm.q5a_base); absolutePath(d,root);
p=pinRows(pub,root,sm.q5a_pins,'pin_bytes'); verifyIDs(pub,sm.q5a_marker);
stageRows=pub('readjson',fullfile(d,'stage','archive_manifest.json'));
outerRows=pub('readjson',fullfile(d,'outer','archive_manifest.json'));
a=schemaGate(pub,stage,'q5a_stage_manifest',stageRows,'identity',373,fullfile(d,'stage'));
b=schemaGate(pub,stage,'q5a_outer_manifest',outerRows,'identity',1,fullfile(d,'outer'));
q=struct('count',0,'raw_count',0,'full_aggregate','','raw_aggregate','','archive_members',0,'pins',{p},'marker',sm.q5a_marker);
receipt=struct('collection','q5a_inventory','expected_count',765,'expected_raw_count',389,'expected_full',sm.q5a_full_aggregate,'expected_raw',sm.q5a_raw_aggregate,'status','FAIL','failure_detail','');
try
 files=dir(fullfile(d,'**','*')); files=files(~[files.isdir]); rel=cell(numel(files),1); ids=cell(numel(files),1);
 for k=1:numel(files)
  f=fullfile(files(k).folder,files(k).name); absolutePath(f,d);
  n=strrep(f(numel(d)+2:end),'\','/'); relativePath(n,d); assert(all(double(n)>=33&double(n)<=126));
  rel{k}=n; ids{k}=pub('hash',f);
 end
 assert(numel(unique(lower(string(rel))))==numel(rel));
 % Explicit ASCII POSIX path sorting (not locale collation).
 [~,ix]=sortrows(double(char(rel))); rel=rel(ix); ids=ids(ix);
 raw=~startsWith(rel,'stage.zip.verify/')&~startsWith(rel,'outer.zip.verify/');
 q.count=numel(rel); q.raw_count=sum(raw);
 q.full_aggregate=inventoryDigest(rel,ids);
 q.raw_aggregate=inventoryDigest(rel(raw),ids(raw));
 assert(q.count==765&&q.raw_count==389&&strcmp(q.full_aggregate,sm.q5a_full_aggregate)&&strcmp(q.raw_aggregate,sm.q5a_raw_aggregate),'FASTQ5:Q5aAggregate','Accepted Q5a inventory changed');
 q.archive_members=archiveReconcile(d,'stage',a,rel,ids)+archiveReconcile(d,'outer',b,rel,ids);
 assert(q.archive_members==376);
 st=pub('readjson',fullfile(d,'stage','terminal.json'));
 ct=pub('readjson',fullfile(d,'stage','case_terminal.json'));
 early=pub('readjson',fullfile(d,'stage','early_gate_20_ticks.json'));
 ot=pub('readjson',fullfile(d,'outer','terminal.json'));
 fd=pub('readjson',fullfile(d,'FAST_Q5A_final_disposition.json'));
 pc=pub('readjson',fullfile(d,'POST_PUBLICATION_COMPLETION.json'));
 lr=pub('readjson',fullfile(d,'LAUNCHER_RETURN.json'));
 assert(strcmp(st.status,'FAST_Q5A_RECORDED_PENDING_SA')&&strcmp(st.head,sm.parent)&&strcmp(st.main,'16f718b6b63e773f47a01b07b5bacb4b81cbf3f3')&&strcmp(st.token,'SA_T004_FAST_Q5A_R2_GO')&&st.pid==7660&&st.consumed&&st.marker_present&&st.function_called&&st.function_returned&&st.integrity&&st.cleanup_pass&&st.retry_count==0);
 assert(isequaln(st.marker_identity,sm.q5a_marker)&&isequaln(st.source_pre,st.source_post)&&isequaln(st.history_pre,st.history_post)&&st.schema_pass&&numel(st.schema_receipts)==29&&st.parser_pass_count==22);
 assert(strcmp(ct.mode,'ZERO')&&strcmp(ct.status,'FULL_HORIZON_RECORDED_PENDING_SA')&&strcmp(ct.derived_status,'RECORDED_PENDING_SA')&&ct.accepted_ticks==100&&ct.accepted_steps==500&&ct.graph_builds==1&&ct.confirmed_optimizer_calls==100&&ct.unknown_optimizer_calls==0&&ct.metric.violations==0&&ct.metric.min_margin>=0);
 assert(strcmp(early.status,'PASS')&&early.ticks==20&&early.steps==100&&strcmp(early.fast_accounting.graph_id,ct.graph_id)&&strcmp(ct.last_hash,sm.q5a_last_hash)&&strcmp(ct.graph_id,sm.q5a_graph_id));
 assert(strcmp(ot.status,st.status)&&strcmp(ot.head,st.head)&&strcmp(ot.main,st.main)&&strcmp(ot.token,st.token)&&ot.pid==st.pid&&ot.consumed&&ot.retry_count==0);
 assert(strcmp(fd.status,st.status)&&fd.consumed&&fd.retry_count==0&&strcmp(pc.status,st.status)&&pc.postpublication_checks_completed&&pc.retry_count==0&&strcmp(lr.status,st.status)&&strcmp(lr.head,st.head)&&strcmp(lr.main,st.main)&&strcmp(lr.token,st.token)&&lr.pid==st.pid&&lr.entry_called&&lr.entry_returned&&lr.retry_count==0);
 verifyIDs(pub,{st.case_terminal,ct.early_gate,pc.final_disposition,lr.result.completion,fd.stage_disposition,fd.outer_terminal,fd.outer_archive,fd.outer_sidecar});
 q.status=st.status; q.last_hash=ct.last_hash; q.graph_id=ct.graph_id;
 receipt.status='PASS';
catch E
 receipt.failure_detail=E.message; receipt.failure_id=E.identifier;
end
receipt.actual_count=q.count; receipt.actual_raw_count=q.raw_count; receipt.actual_full=q.full_aggregate; receipt.actual_raw=q.raw_aggregate; receipt.actual_archive_members=q.archive_members;
if ~isempty(stage), pub('json',fullfile(stage,'schema_q5a_inventory.json'),receipt); end
assert(strcmp(receipt.status,'PASS'),'FASTQ5:Q5aEvidence','%s',receipt.failure_detail);
end
function s=inventoryDigest(rel,ids)
md=java.security.MessageDigest.getInstance('SHA-256');
for k=1:numel(rel)
 a=ids{k}; line=sprintf('%s\t%.0f\t%s\n',rel{k},a.bytes,a.sha256);
 raw=unicode2native(line,'UTF-8'); md.update(typecast(raw(:),'int8'));
end
s=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[]));
end
function n=archiveReconcile(d,kind,rows,rel,ids)
% Archive SHA pinned; reconcile member names/size/CRC with raw and verify.
prefix=[kind '/']; vp=[kind '.zip.verify/']; rawRoot=fullfile(d,kind);
names=cell(1,numel(rows)+1);
for k=1:numel(rows)
 [~,name,ext]=fileparts(rows(k).path); names{k}=[name ext];
 assert(strcmp(rows(k).path,fullfile(rawRoot,names{k})));
 ix=find(strcmp(rel,[prefix names{k}])); assert(isscalar(ix)&&isequaln(ids{ix},rows(k)));
end
names{end}='archive_manifest.json'; assert(numel(unique(names))==numel(names));
assert(sum(startsWith(rel,prefix))==numel(names)&&sum(startsWith(rel,vp))==numel(names));
j=java.util.zip.ZipFile(fullfile(d,[kind '.zip'])); own=onCleanup(@()j.close()); en=j.entries(); seen={};
while en.hasMoreElements()
 v=en.nextElement(); name=char(v.getName());
 assert(any(strcmp(names,name))&&~v.isDirectory()&&~any(strcmp(seen,name)));
 i=find(strcmp(rel,[prefix name])); k=find(strcmp(rel,[vp name])); assert(isscalar(i)&&isscalar(k));
 a=ids{i}; b=ids{k};
 assert(a.bytes==b.bytes&&a.crc32==b.crc32&&strcmp(a.sha256,b.sha256)&&a.bytes==double(v.getSize())&&a.crc32==double(v.getCrc()));
 seen{end+1}=name;
end
n=numel(seen); assert(n==numel(names)); clear own
i=find(strcmp(rel,[kind '.zip'])); assert(isscalar(i)&&strcmp(strtrim(fileread(fullfile(d,[kind '.zip.sha256']))),ids{i}.sha256));
end
function q=pinRows(pub,root,pins,kind)
pins=checkedRows(pins,kind,numel(pins),root); q=cell(numel(pins),1);
for k=1:numel(pins)
 e=pins(k); f=fullfile(root,e.path); assert(strcmpi(canonical(f),f)&&startsWith(lower(f),[lower(root) '\']));
 a=pub('hash',f); assert(strcmp(a.sha256,e.sha256),'FASTQ5:HistoricalPin','Mismatch %s',f);
 if isfield(e,'bytes'), assert(a.bytes==e.bytes); end
 if isfield(e,'crc32'), assert(a.crc32==e.crc32); end
 q{k}=a;
end
end
function q=verifyIDs(pub,p)
if isempty(p), q={}; return; end
p=checkedRows(p,'identity',numel(p),'D:\dktn'); q=cell(numel(p),1);
for k=1:numel(p), e=p(k); a=pub('hash',e.path); assert(isequaln(a,e),'FASTQ5:Identity','Identity mismatch %s',e.path); q{k}=a; end
end
function p=stopProof(pub,root,pins,base,indices,nRaw,nVerify,retired)
assert(numel(pins)==nRaw+nVerify);
p=pinRows(pub,root,pins,'pin_bytes');
for k=1:nVerify
 a=p{indices(k)}; b=p{nRaw+k};
 assert(a.bytes==b.bytes&&a.crc32==b.crc32&&strcmp(a.sha256,b.sha256),'FASTQ5:STOPCopy','STOP verification copy changed');
end
d=fullfile(root,base);
st=pub('readjson',fullfile(d,'stage','terminal.json')); fd=pub('readjson',fullfile(d,'FAST_Q5A_final_disposition.json')); lr=pub('readjson',fullfile(d,'LAUNCHER_RETURN.json'));
assert(strcmp(st.status,'STOP_NOT_INVOKED')&&strcmp(st.head,retired.head)&&strcmp(st.main,retired.main)&&strcmp(st.token,retired.token)&&st.pid==retired.pid&&~st.consumed&&~st.marker_present&&~st.function_called&&~st.function_returned&&st.retry_count==0);
assert(strcmp(fd.status,st.status)&&strcmp(lr.status,st.status)&&lr.entry_called&&lr.entry_returned&&~fd.consumed&&lr.retry_count==0);
end
function a=schemaGate(pub,stage,label,x,kind,n,root)
% Diagnostic receipts remain separate from deterministic pre/post equality objects.
if isempty(stage), a=checkedRows(x,kind,n,root); return; end
q=struct('collection',label,'expected_kind',kind,'expected_count',n,'expected_fields',{schemaFields(kind)},'expected_shape','scalar or vector of scalar rows; optional union is discriminated','actual_class',class(x),'actual_size',size(x),'actual_count',numel(x),'actual_rows',{{}},'status','FAIL','failure_detail','');
try
 q.actual_rows=describeRows(x); a=checkedRows(x,kind,n,root); q.status='PASS';
catch E
 q.failure_detail=E.message; q.failure_id=E.identifier;
end
pub('json',fullfile(stage,['schema_' label '.json']),q);
assert(strcmp(q.status,'PASS'),'FASTQ5:Schema','%s: %s',label,q.failure_detail);
end
function d=describeRows(x)
d={}; keys={};
if ~(isstruct(x)||iscell(x)), return; end
for k=1:numel(x)
 if iscell(x), v=x{k}; else, v=x(k); end
 if isstruct(v)&&isscalar(v)
  f=sort(fieldnames(v)); types=cell(size(f)); shapes=cell(size(f));
  for j=1:numel(f), z=v.(f{j}); types{j}=class(z); shapes{j}=size(z); end
 else, f={}; types={class(v)}; shapes={size(v)}; end
 key=jsonencode({f,types,cellfun(@(z)numel(z),shapes)});
 ix=find(strcmp(keys,key));
 if isempty(ix), keys{end+1}=key; d{end+1}=struct('fields',{f},'types',{types},'first_shape',{shapes},'count',1,'first_index',k);
 else, d{ix}.count=d{ix}.count+1; end
end
end
function f=schemaFields(kind)
switch kind
 case 'preserved', f={'path','blob','mode'};
 case 'payload', f={'path','blob','sha256','bytes'};
 case 'change', f={'path','previous_blob','mode'};
 case 'pin_bytes', f={'path','bytes','sha256'};
 case 'pin_crc', f={'path','bytes','sha256','crc32'};
 case 'pin_sha', f={'path','sha256'};
 case 'identity', f={'path','bytes','sha256','crc32','mtime'};
 case 'mapping', f={'original_relative','original','copy'};
 case 'zipmember', f={'name','bytes','sha256','crc32'};
 case 'optional', f={'path','classification','identity (manual transport only)'};
 case 'signature', f={'index','name','path','signature','nargin','blob'};
 case 'retired', f={'token','status','head','main','pid','marker'};
 case 'dependency', f={'version','platform','matlab','release','asset_api','download','asset_id','bytes','sha256','digest_provenance','license','compatibility','docs','no_auto_install','global_path_change'};
 case 'textvector', f={'char row'};
 case 'intvector', f={'finite integer double'};
 otherwise, error('FASTQ5:SchemaKind','Unknown schema %s',kind);
end
end
function a=checkedRows(x,kind,n,root)
assert(numel(x)==n&&(isvector(x)||isscalar(x))&&n>0,'FASTQ5:SchemaShape','%s expected vector count %d, actual %s %s',kind,n,class(x),mat2str(size(x)));
if strcmp(kind,'intvector')
 assert(isa(x,'double')&&isreal(x)&&all(isfinite(x(:)))&&all(x(:)==fix(x(:))),'FASTQ5:SchemaType','Expected integer vector');
 a=x; return
end
if strcmp(kind,'textvector')
 assert(iscell(x),'FASTQ5:SchemaType','Expected text cell vector');
 for k=1:n, textScalar(x{k}); end
 assert(numel(unique(x(:)))==n,'FASTQ5:SchemaDuplicate','Duplicate text row'); a=x; return
end
assert(isstruct(x)||iscell(x),'FASTQ5:SchemaType','%s expected scalar structs',kind);
a=[]; paths=cell(n,1); optional=strcmp(kind,'optional'); manual=0;
for k=1:n
 try
  if iscell(x), v=x{k}; else, v=x(k); end
  assert(isstruct(v)&&isscalar(v),'FASTQ5:SchemaRow','Expected scalar structure');
  fields=schemaFields(kind);
  if optional
   assert(isfield(v,'classification')); textScalar(v.classification);
   if strcmp(v.classification,'ABSENT'), fields={'path','classification'};
   elseif strcmp(v.classification,'MANUAL_TRANSPORT_NOT_RUNTIME_PUBLICATION'), fields={'path','classification','identity'}; manual=manual+1;
   else, error('FASTQ5:SchemaVariant','Unexpected optional classification'); end
  end
  assert(isequal(sort(fieldnames(v)),sort(fields(:))),'FASTQ5:SchemaFields','Expected {%s}; actual {%s}',strjoin(fields,','),strjoin(fieldnames(v),','));
  for j=1:numel(fields)
   key=fields{j}; z=v.(key);
   switch key
    case {'bytes','crc32','asset_id','index','pid'}, integer(z,0,flintmax); if strcmp(key,'crc32'), integer(z,0,2^32-1); end
    case {'nargin','old_nargin'}, integer(z,-100,100);
    case 'mtime', assert(isa(z,'double')&&isscalar(z)&&isreal(z)&&isfinite(z)&&z>0);
    case 'sha256', hashText(z,64);
    case {'blob','base_blob','r1_blob','r2_blob','previous_blob','head','main'}, hashText(z,40);
    case {'no_auto_install','global_path_change'}, assert(islogical(z)&&isscalar(z));
    case {'original','copy','identity'}, checkedRows(z,'identity',1,root);
    otherwise, textScalar(z);
   end
  end
  if isfield(v,'path')
   if any(strcmp(kind,{'identity','optional'})), absolutePath(v.path,root);
   else, relativePath(v.path,root); end
   paths{k}=lower(strrep(v.path,'/','\'));
  elseif strcmp(kind,'mapping')
   relativePath(v.original_relative,root);
   assert(strcmpi(v.original.path,fullfile(root,v.original_relative)));
   paths{k}=lower(v.original_relative);
  elseif strcmp(kind,'zipmember'), relativePath(v.name,''); paths{k}=lower(v.name);
  elseif strcmp(kind,'retired'), relativePath(v.marker,''); paths{k}=lower(v.marker);
  end
  if isfield(v,'mode'), assert(strcmp(v.mode,'100644')||strcmp(v.mode,'100755')); end
  if optional
   if isfield(v,'identity'), assert(strcmp(v.path,v.identity.path)); end
  else
   % Assign only after exact validation. Never concatenate externally decoded cells.
   if k==1, a=repmat(v,1,n); else, a(k)=orderfields(v,a(1)); end
  end
 catch E
  error('FASTQ5:SchemaRow','%s row %d: %s',kind,k,E.message);
 end
end
if ~all(cellfun(@isempty,paths)), assert(all(~cellfun(@isempty,paths))&&numel(unique(paths))==n,'FASTQ5:SchemaDuplicate','Duplicate or empty path in %s',kind); end
if optional, assert(manual==1&&n==7,'FASTQ5:SchemaVariant','Expected one manual transport and six ABSENT'); a=x; end
end
function textScalar(x)
assert(ischar(x)&&isrow(x)&&~isempty(x)&&~any(double(x)<32),'FASTQ5:SchemaText','Expected nonempty scalar character row');
end
function hashText(x,n)
textScalar(x); assert(numel(x)==n&&~isempty(regexp(x,'^[0-9a-f]+$','once')),'FASTQ5:SchemaHash','Invalid hash format');
end
function integer(x,lo,hi)
assert(isa(x,'double')&&isreal(x)&&isscalar(x)&&isfinite(x)&&x==fix(x)&&x>=lo&&x<=hi,'FASTQ5:SchemaInteger','Invalid bounded integer');
end
function relativePath(p,root)
textScalar(p); s=strrep(p,'\','/');
assert(~startsWith(s,'/')&&~contains(s,':')&&~contains(s,'"')&&~any(ismember(strsplit(s,'/'),{'','.','..'})),'FASTQ5:SchemaPath','Unsafe relative path %s',p);
if ~isempty(root), f=fullfile(root,strrep(s,'/','\')); absolutePath(f,root); end
end
function absolutePath(p,root)
textScalar(p); assert(~isempty(root)&&startsWith(lower(p),[lower(root) '\'])&&strcmpi(canonical(p),p)&&~contains(p,'"'),'FASTQ5:SchemaPath','Path not canonical/contained: %s',p);
end
function manifestAudit(pub,stage,sm,repo)
root='D:\dktn\Results\T004';
spec={'preserved','preserved',116,repo;'added','payload',3,repo;'fast_pub_pins','pin_bytes',14,root;'r2_originals','pin_crc',12,root;'q12_pins','pin_sha',14,root;'closed_markers','textvector',5,'';'parser_names','textvector',22,'';'parser_arities','intvector',22,'';'parser_signatures','signature',22,repo;'stop_pins','pin_bytes',29,root;'stop_verify_raw_indices','intvector',8,'';'r1_stop_pins','pin_bytes',27,root;'r1_stop_verify_raw_indices','intvector',7,'';'excluded_pids','intvector',9,'';'retired_authorizations','retired',2,'';'q5a_pins','pin_bytes',7,root;'q5a_marker','identity',1,fullfile(root,'FAST_A')};
for k=1:size(spec,1)
 name=spec{k,1};
 if ~isfield(sm,name)
  q=struct('collection',name,'expected_kind',spec{k,2},'expected_count',spec{k,3},'actual_count',0,'status','FAIL','failure_detail','Missing manifest collection');
  if ~isempty(stage), pub('json',fullfile(stage,['schema_manifest_' name '.json']),q); end
  error('FASTQ5:SchemaMissing','Missing manifest collection %s',name);
 end
 schemaGate(pub,stage,['manifest_' name],sm.(name),spec{k,2},spec{k,3},spec{k,4});
end
q=struct('collection','manifest_cross','expected','120 total, 116 preserved, 3 payloads; exact parser vector and STOP copy indices; five markers; Q5a accepted pins','status','FAIL','failure_detail','');
try
 q.actual_count=sm.final_tree_count; q.actual_arities=sm.parser_arities; q.actual_stop_indices=sm.stop_verify_raw_indices; q.actual_r1_indices=sm.r1_stop_verify_raw_indices;
 assert(sm.final_tree_count==120&&sm.stop_original_count==21&&sm.stop_verify_count==8&&sm.r1_stop_original_count==20&&sm.r1_stop_verify_count==7);
 assert(strcmp(sm.backend,'N0_FAST_A_AD_SQP_V1')&&strcmp(sm.mode,'PAPER_OPPOSING')&&sm.T==5&&sm.ticks==100&&sm.substeps==500&&sm.early_ticks==20&&sm.early_substeps==100);
 assert(isequal(sm.parser_arities(:).',[9,3,-2,3,2,4,5,9,1,0,0,5,5,1,5,2,1,1,3,-3,3,-2]));
 assert(isequal(sm.excluded_pids(:).',[23672 9880 13616 4520 21964 22908 6392 19732 7660]));
 assert(isequal([sm.parser_signatures.index],1:22)&&isequal({sm.parser_signatures.name},sm.parser_names(:).')&&isequal([sm.parser_signatures.nargin],sm.parser_arities(:).'));
 assert(numel(unique([{sm.preserved.path},{sm.added.path},{sm.self_excluded}]))==120);
 assert(strcmp(sm.q5a_authorization_status,'CLOSED_CONSUMED')&&sm.q5a_count==765&&sm.q5a_raw_count==389);
 assert(strcmp(sm.closed_markers{end},'CONSUMED_FAST_Q5A_R2_46baa260c3fd00537c83846abbefd9b5673628a9.marker'));
 assert(strcmp(sm.q5a_marker.path,fullfile(root,'FAST_A',sm.closed_markers{end}))&&sm.q5a_marker.bytes==0&&sm.q5a_marker.crc32==0&&strcmp(sm.q5a_marker.sha256,sm.empty_sha256));
 hashText(sm.q5a_full_aggregate,64); hashText(sm.q5a_raw_aggregate,64);
 assert(isequal({sm.retired_authorizations.token},{'SA_T004_FAST_Q5A_GO','SA_T004_FAST_Q5A_R1_GO'})&&all(strcmp({sm.retired_authorizations.status},'CLOSED_UNCONSUMED_NO_REUSE')));
 assert(isequal([sm.retired_authorizations.pid],[6392 19732]));
 checkCopyIndices(sm.stop_pins,sm.stop_verify_raw_indices,21,8,sm.stop_base);
 checkCopyIndices(sm.r1_stop_pins,sm.r1_stop_verify_raw_indices,20,7,sm.r1_stop_base);
 q.status='PASS';
catch E, q.failure_detail=E.message; q.failure_id=E.identifier; end
if ~isempty(stage), pub('json',fullfile(stage,'schema_manifest_cross.json'),q); end
assert(strcmp(q.status,'PASS'),'FASTQ5:SchemaCross','%s',q.failure_detail);
end
function checkCopyIndices(p,idx,n,m,base)
assert(numel(idx)==m&&all(idx>=1&idx<=n)&&numel(unique(idx))==m&&numel(p)==n+m);
for k=1:m
 a=p(idx(k)); b=p(n+k);
 assert(startsWith(a.path,[base '\'])&&startsWith(b.path,[base '\']));
 prefix=[base '\']; suffix=a.path(numel(prefix)+1:end);
 if startsWith(suffix,'stage\'), expected=[prefix 'stage.zip.verify\' suffix(7:end)];
 elseif startsWith(suffix,'outer\'), expected=[prefix 'outer.zip.verify\' suffix(7:end)];
 else, error('FASTQ5:SchemaCopy','Not a nested raw path'); end
 assert(strcmp(b.path,expected)&&a.bytes==b.bytes&&strcmp(a.sha256,b.sha256));
end
end
function a=resources(root)
[~,m]=memory; a=struct('ram',m.PhysicalMemory.Available,'disk',double(java.io.File(root).getUsableSpace()));
assert(a.ram>=2*2^30&&a.disk>=2e9,'FASTQ5:Resources','Insufficient resources');
end
function s=session()
[w,wi]=lastwarn; s=struct('path',path,'cwd',pwd,'handles',sort(fopen('all')),'warning',w,'warning_id',wi,'casadi_function',which('casadi.Function'));
end
function ok=isClean(s), ok=isempty(s.warning)&&isempty(s.warning_id); end
function clean(s), assert(isClean(s),'FASTQ5:Warning','Unexpected warning: %s %s',s.warning_id,s.warning); end
function ok=sameSession(a,b), ok=strcmp(a.path,b.path)&&strcmp(a.cwd,b.cwd)&&isequal(a.handles,b.handles); end
function p=canonical(p), p=char(java.io.File(p).getCanonicalPath()); end
function s=utc(), s=char(datetime('now','TimeZone','UTC')); end
function e=err(E), e=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack); end
function w=warningLines(f), w=regexp(fileread(f),'(?mi)^\s*warning\s*:.*$','match'); end
function v=git(repo,cmd)
[rc,v]=system(sprintf('git -C "%s" %s 2>&1',repo,cmd)); assert(rc==0,'FASTQ5:Git','%s',v); v=strtrim(v);
end
function refs=checkRefs(repo,head,mainHead)
refs=git(repo,'ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'); lines=splitlines(string(refs));
assert(any(lines==string(sprintf('%s\trefs/heads/main',mainHead)))&&any(lines==string(sprintf('%s\trefs/heads/task/t004-nominal-nmpc',head))));
end
function q=sourceProof(pub,repo,head,mainHead,manifestSHA,stage)
if nargin<6, stage=''; end
assert(strcmpi(canonical(repo),repo));
assert(strcmp(git(repo,'rev-parse HEAD'),head)&&isempty(git(repo,'status --porcelain --untracked-files=all')));
[rc,v]=system(sprintf('git -C "%s" symbolic-ref -q HEAD',repo)); assert(rc==1&&isempty(strtrim(v)));
assert(strcmp(git(repo,'remote get-url origin'),'https://github.com/nguyenbui5701/Wheeled_Manipulator.git')&&strcmp(git(repo,'config --local --get core.autocrlf'),'false'));
refs=git(repo,'ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'); lines=splitlines(string(refs));
assert(any(lines==string(sprintf('%s\trefs/heads/main',mainHead)))&&any(lines==string(sprintf('%s\trefs/heads/task/t004-nominal-nmpc',head))));
assert(~strcmp(mainHead,'13de3f2df164fac78070e28d5497ad96f563b428'),'FASTPUB:Held','Source-only release');
task=git(repo,sprintf('show %s:Task/T004.md',mainHead));
assert(contains(task,head)&&contains(task,'GO ONLY SA_T004_FAST_Q5B_GO'),'FASTPUB:Held','Exact separate SA release missing');
oldManifest=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_MANIFEST.json')); assert(strcmp(oldManifest.sha256,'2e00f80717a55e50d311e453a71c7871ea7ebd71c80842695d399ead0f6700fa'));
r1Manifest=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_R1_MANIFEST.json')); assert(strcmp(r1Manifest.sha256,'1cad85cec45b83ddd7758c70a0b4a14f0fda82d37fae22337789feb7ba6ff8bd'));
r2Manifest=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_R2_MANIFEST.json')); assert(strcmp(r2Manifest.sha256,'5ced0e70a72d8cacd8c43b6bbe5b70bcdc4ddfa1cf4b1477eb950231f8d8fe3b'));
m=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5B_MANIFEST.json')); assert(strcmp(m.sha256,manifestSHA));
sm=pub('readjson',m.path); assert(strcmp(sm.parent,'46baa260c3fd00537c83846abbefd9b5673628a9')&&strcmp(sm.proposed_token,'SA_T004_FAST_Q5B_GO')&&strcmp(sm.runtime,'PROPOSED_HELD'));
manifestAudit(pub,stage,sm,repo);
paths=cellstr(splitlines(string(git(repo,'ls-files')))); assert(numel(paths)==sm.final_tree_count&&numel(unique(paths))==numel(paths));
qrows=cell(numel(paths),1);
for k=1:numel(paths)
 p=paths{k}; relativePath(p,repo); f=fullfile(repo,strrep(p,'/','\')); a=pub('hash',f);
 b=git(repo,sprintf('rev-parse "HEAD:%s"',p)); assert(strcmp(git(repo,sprintf('hash-object --no-filters -- "%s"',p)),b));
 qrows{k}=struct('path',p,'blob',b,'bytes',a.bytes,'sha256',a.sha256);
end
% Internally constructed qrows have identical explicit fields (not decoded).
qrows=[qrows{:}]; old=checkedRows(sm.preserved,'preserved',116,repo); added=checkedRows(sm.added,'payload',3,repo);
assert(numel(qrows)==120);
assert(numel(unique([{old.path},{added.path},{sm.self_excluded}]))==numel(qrows));
for k=1:numel(old)
 e=old(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.blob)&&strcmp(git(repo,sprintf('rev-parse "%s:%s"',sm.parent,e.path)),e.blob));
 mode=git(repo,sprintf('ls-files --stage -- "%s"',e.path)); assert(startsWith(mode,[e.mode ' ' e.blob ' 0' char(9)]));
end
for k=1:numel(added)
 e=added(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.blob)&&strcmp(qrows(i).sha256,e.sha256)&&qrows(i).bytes==e.bytes);
end
newPaths=[{added.path},{sm.self_excluded}];
for k=1:numel(newPaths)
 i=find(strcmp({qrows.path},newPaths{k})); assert(isscalar(i));
 mode=git(repo,sprintf('ls-files --stage -- "%s"',newPaths{k})); assert(startsWith(mode,['100644 ' qrows(i).blob ' 0' char(9)]));
end
for k=1:22
 e=sm.parser_signatures(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.blob));
end
q=struct('manifest',m,'original_q5a_manifest',oldManifest,'original_r1_manifest',r1Manifest,'original_r2_manifest',r2Manifest,'refs',refs,'rows',qrows,'contract',sm);
end

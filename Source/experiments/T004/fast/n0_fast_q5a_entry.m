function final=n0_fast_q5a_entry(repo,head,mainHead,manifestSHA,token,zipPath,casRoot,attempt,initial)
% No symbolic objects owned by this frame. Only one separately admitted worker.
assert(strcmp(token,'SA_T004_FAST_Q5A_R1_GO')&&~isempty(regexp(head,'^[0-9a-f]{40}$','once'))&&~isempty(regexp(mainHead,'^[0-9a-f]{40}$','once')),'FASTQ5:Held','Exact release required');
root='D:\dktn\Results\T004'; backend='N0_FAST_A_AD_SQP_V1';
assert(strcmpi(canonical(root),root)&&strcmp(fileparts(attempt),root)&&strcmpi(canonical(attempt),attempt)&&isfolder(attempt)&&startsWith(attempt,[root '\FAST_Q5A_R1_']));
pub=@n0_fast_pub;
stage=fullfile(attempt,'stage'); outer=fullfile(attempt,'outer');
assert(java.io.File(stage).mkdir()&&java.io.File(outer).mkdir());
marker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5A_R1_' head '.marker']);
rec=struct('status','STOP_NOT_INVOKED','backend',backend,'head',head,'main',mainHead,'token',token,'attempt',attempt,'repo',repo,'pid',feature('getpid'),'matlab',version,'os',system_dependent('getos'),'initial',initial,'utc_start',utc(),'local_start',char(datetime('now','TimeZone','local')),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0,'consumed',false,'function_called',false,'function_returned',false,'marker',marker,'trajectory_limit',1,'wrapper_limit',100,'substep_limit',500);
lt=datetime('now','TimeZone','local'); rec.timezone=char(lt.TimeZone); rec.utc_offset=char(tzoffset(lt));
rec.command=sprintf('n0_fast_q5a_entry(''%s'',''%s'',''%s'',''%s'',''%s'',''%s'',''%s'',''%s'',initial)',repo,head,mainHead,manifestSHA,token,zipPath,casRoot,attempt);
rec.entry_session=session(); ready=false; integrity=false; final=struct('status','STOP_NOT_INVOKED','attempt',attempt);
diary(fullfile(stage,'preflight.log')); diary on;
try
 assert(ispc&&strcmp(computer('arch'),'win64')&&strcmp(version('-release'),'2023b')&&contains(version,'23.2.0.2515942')&&usejava('jvm')&&license('test','Optimization_Toolbox')&&~any(rec.pid==[23672 9880 13616 4520 21964 22908 6392]));
 clean(initial); clean(session()); assert(isequal(initial.handles,sort(fopen('all'))));
 [lm,lx,lc]=inmem('-completenames'); loaded=[string(lm(:));string(lx(:));string(lc(:))]; assert(~any(contains(lower(loaded),'casadi'))&&isempty(which('casadi.Function')));
 rec.resources=resources(root);
 rec.source_pre=sourceProof(pub,repo,head,mainHead,manifestSHA); sm=rec.source_pre.contract;
 rec.history_pre=historyProof(pub,root,sm,head,false);
 dirs={'Source/model','Source/reference','Source/metrics','Source/controllers/nmpc','Source/experiments/T004','Source/controllers/nmpc/fast','Source/experiments/T004/fast'};
 for k=1:numel(dirs), addpath(fullfile(repo,dirs{k}),'-begin'); end
 rehash;
 names=cellstr(string(sm.parser_names)); names=names(:).'; rec.parser=cell(22,1);
 expectedNames={'n0_fast_q5a_entry','n0_fast_q5a_run','n0_fast_pub','n0_fast_dependency','n0_fast_graph','n0_fast_cache','n0_fast_solve','n0_verify_solution','n0_warm_start','n0_config','n0_options','n0_admission','n0_predict','wmm_config','wmm_truth','wmm_matrices','wmm_reference','wmm_bound','t004_observe','t004_metrics','t004_plot','t004_io'};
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
 rec.dependency=n0_fast_dependency(zipPath,casRoot,pub('readjson',dm.path)); % frozen small API probe only
 rec.dependency_unwound=session(); clean(rec.dependency_unwound);
 assert(isequal(rec.dependency_before.handles,rec.dependency_unwound.handles)&&strcmp(rec.dependency_before.cwd,rec.dependency_unwound.cwd)&&startsWith(lower(rec.dependency_unwound.casadi_function),lower([casRoot '\'])));
 pub('json',fullfile(stage,'dependency_receipt.json'),rec.dependency);
 pub('json',fullfile(stage,'source_pre.json'),rec.source_pre.rows);
 rec.attestation=input('Fresh independent MATLAB, no competing heavy work, unused FAST-Q5a authorization? Type T004_UNUSED_CONFIRMED: ','s');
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
  assert(java.io.File(marker).createNewFile(),'FASTQ5:Consumed','Authorization already consumed');
  rec.consumed=true; rec.marker_identity=pub('hash',marker); rec.status='STARTED';
  pub('json',fullfile(stage,'STARTED.json'),struct('head',head,'main',mainHead,'token',token,'marker',rec.marker_identity,'backend',backend,'pid',rec.pid,'retry_count',0));
  rec.worker_before=session(); rec.function_called=true;
  pub('json',fullfile(stage,'invocation_started.json'),struct('worker_before',rec.worker_before,'trajectory_limit',1,'wrapper_limit',100,'retry_count',0));
  c=n0_fast_q5a_run(stage,token,marker);
  rec.function_returned=true;
  assert(t004_io('bit_equal',c,c),'FASTQ5:Plain','Non-plain result escaped worker');
  rec.case_terminal=pub('hash',fullfile(stage,'case_terminal.json'));
  rec.case_summary=struct('status',c.status,'derived_status',c.derived_status,'accepted_ticks',c.accepted_ticks,'accepted_steps',c.accepted_steps,'wrapper_attempts',c.wrapper_attempts,'confirmed_optimizer_calls',c.confirmed_optimizer_calls,'unknown_optimizer_calls',c.unknown_optimizer_calls,'graph_builds',c.graph_builds,'graph_id',c.graph_id,'early_gate',c.early_gate,'last_hash',c.last_hash);
  rec.status='CASE_HOLD';
  if strcmp(c.status,'FULL_HORIZON_RECORDED_PENDING_SA')&&strcmp(c.derived_status,'RECORDED_PENDING_SA')&&c.accepted_ticks==100&&c.accepted_steps==500&&c.confirmed_optimizer_calls==100&&c.unknown_optimizer_calls==0
   rec.status='FAST_Q5A_RECORDED_PENDING_SA';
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
 pack=fullfile(attempt,'stage_packaging.log'); diary(pack); diary on; fprintf('===== FAST-Q5a STAGE PACKAGING =====\n');
 req={'preflight.log','preflight.json','cleanup.log','terminal.json'};
 if rec.consumed, req=[req {'STARTED.json','runtime.log','source_pre.json','dependency_receipt.json'}]; for k=1:22, req{end+1}=sprintf('parser_%02d.json',k); end; end
 if strcmp(rec.status,'FAST_Q5A_RECORDED_PENDING_SA')
  req=[req {'invocation_started.json','graph_intent.json','graph_live.json','case_config.json','initial_node.mat','early_gate_20_ticks.json','case_terminal.json','accepted_grid.mat','control_intervals.mat','tracking.png','bounds.png','torque.png','cost.png','source_post.json'}];
  for k=0:99, req=[req {sprintf('tick_%06d.mat',k),sprintf('commit_%06d.json',k),sprintf('solve_intent_%06d.json',k)}]; end %#ok<AGROW>
 end
 sa=pub('archive',stage,[stage '.zip'],req); ss=pub('hash',[stage '.zip.sha256']); fprintf('STAGE_ARCHIVE=%s SHA256=%s\n',sa.path,sa.sha256); diary off;
 sid=pub('hash',pack); sd=struct('status',rec.status,'terminal',st,'archive',sa,'sidecar',ss,'packaging_log',sid,'consumed',rec.consumed,'retry_count',0,'session',session());
 if ~isClean(sd.session)||~sameSession(initial,sd.session)||~isempty(warningLines(pack)), sd.status='PACKAGING_WARNING_OR_OWNERSHIP_HOLD'; end
 if strcmp(sd.status,'FAST_Q5A_RECORDED_PENDING_SA'), assert(rec.integrity&&rec.cleanup_pass); end
 sdi=pub('json',fullfile(attempt,'stage_final_disposition.json'),sd);
 ot=struct('status',sd.status,'head',head,'main',mainHead,'token',token,'backend',backend,'pid',rec.pid,'initial',initial,'after_restore',session(),'stage_disposition',sdi,'stage',sd,'retry_count',0,'consumed',rec.consumed,'utc_end',utc());
 otid=pub('json',fullfile(outer,'terminal.json'),ot);
 op=fullfile(attempt,'outer_packaging.log'); diary(op); diary on; fprintf('===== FAST-Q5a OUTER PACKAGING =====\n');
 oa=pub('archive',outer,[outer '.zip'],{'terminal.json'}); os=pub('hash',[outer '.zip.sha256']); fprintf('OUTER_ARCHIVE=%s SHA256=%s\n',oa.path,oa.sha256); diary off;
 opid=pub('hash',op); final=struct('status',sd.status,'attempt',attempt,'stage_disposition',sdi,'outer_terminal',otid,'outer_archive',oa,'outer_sidecar',os,'outer_packaging_log',opid,'session',session(),'retry_count',0,'consumed',rec.consumed);
 if ~isClean(final.session)||~sameSession(initial,final.session)||~isempty(warningLines(op)), final.status='PACKAGING_WARNING_OR_OWNERSHIP_HOLD'; end
 fd=pub('json',fullfile(attempt,'FAST_Q5A_final_disposition.json'),final);
 verifyIDs(pub,{st,sa,ss,sid,sdi,otid,oa,os,opid,fd});
 assert(strcmp(strtrim(fileread(ss.path)),sa.sha256)&&strcmp(strtrim(fileread(os.path)),oa.sha256));
 assert(isequaln(pub('readjson',sdi.path),jsondecode(jsonencode(sd)))&&isequaln(pub('readjson',fd.path),jsondecode(jsonencode(final))));
 if isfield(rec,'case_terminal'), verifyIDs(pub,rec.case_terminal); end
 if isfield(rec,'source_pre'), assert(isequaln(sourceProof(pub,repo,head,mainHead,manifestSHA),rec.source_pre)); end
 if isfield(rec,'history_pre'), assert(isequaln(historyProof(pub,root,sm,head,rec.consumed),rec.history_pre)); end
 if isfield(rec,'dependency'), verifyIDs(pub,rec.dependency.files); verifyIDs(pub,rec.dependency.archive); end
 if rec.consumed, verifyIDs(pub,rec.marker_identity); end
 clean(session()); assert(sameSession(initial,session())&&isempty(which('n0_fast_pub'))&&isempty(which('casadi.Function')));
 completion=struct('status',final.status,'final_disposition',fd,'stage_disposition',sdi,'outer_archive',oa,'session',session(),'postpublication_checks_completed',true,'retry_count',0,'utc',utc());
 cid=pub('json',fullfile(attempt,'POST_PUBLICATION_COMPLETION.json'),completion); verifyIDs(pub,cid);
 assert(isequaln(pub('readjson',cid.path),jsondecode(jsonencode(completion))));
 clean(session()); assert(sameSession(initial,session()));
 final.completion=cid; fprintf('FAST_Q5A_FINAL=%s\nEVIDENCE=%s\nPOST_PUBLICATION_SHA=%s\nNO_RETRY\n',final.status,attempt,cid.sha256);
catch E
 diary off; final.status='PUBLICATION_HOLD'; if isfile(fullfile(attempt,'FAST_Q5A_final_disposition.json')), final.status='POST_PUBLICATION_HOLD'; end
 final.error=err(E); final.consumed=rec.consumed; final.retry_count=0; disp(final.error.report);
 pub('failure',fullfile(attempt,[final.status '.json']),final);
 fprintf('FAST_Q5A_FINAL=%s\nEVIDENCE=%s\nNO_RETRY\n',final.status,attempt);
end
end

function p=historyProof(pub,root,sm,head,consumed)
% Accepted FAST-PUB raw pins anchor prior recorded identities; rehash actual originals.
p=struct(); p.fast_pub=pinRows(pub,root,sm.fast_pub_pins);
b=fullfile(root,sm.fast_pub_base); rm=pub('readjson',fullfile(b,'recovery','recovery_manifest.json')); ft=pub('readjson',fullfile(b,'FAST_PUB_final_disposition.json')); ot=pub('readjson',fullfile(b,'outer','terminal.json'));
assert(strcmp(ft.status,'FAST_PUB_RECORDED_PENDING_SA')&&ft.consumed&&strcmp(ot.status,ft.status)&&ot.consumed&&strcmp(rm.original_outer_status,'OUTER_PUBLICATION_HOLD')&&~rm.original_runtime_publication_pass);
assert(strcmp(rm.provenance.head,sm.fast_pub_parent)&&strcmp(rm.provenance.token,'SA_T004_FAST_PUB_GO')&&rm.provenance.pid==22908);
hp=rm.provenance.history_pre;
assert(isequaln(hp,ot.history_post)&&numel(hp.history)==53&&numel(hp.originals)==12&&numel(hp.historical_markers)==3);
p.prior=verifyIDs(pub,hp.history); p.originals=pinRows(pub,root,sm.r2_originals); verifyIDs(pub,hp.originals);
p.q12=pinRows(pub,root,sm.q12_pins);
rows=structRows(rm.mapping); assert(numel(rows)==12);
p.copies=cell(12,1);
for k=1:12
 a=rows(k).original; c=rows(k).copy; assert(a.bytes==c.bytes&&a.crc32==c.crc32&&strcmp(a.sha256,c.sha256));
 verifyIDs(pub,a); p.copies{k}=verifyIDs(pub,c);
end
verifyIDs(pub,ft.terminal); verifyIDs(pub,ft.archive); verifyIDs(pub,ft.sidecar); verifyIDs(pub,ft.packaging_log);
verifyIDs(pub,ft.recovery_disposition); verifyIDs(pub,ft.fixture_disposition);
for n={'recovery_archive','recovery_sidecar','fixture_archive','fixture_sidecar','recovery_manifest','fixture_receipt','publication_log'}
 verifyIDs(pub,ot.(n{1}));
end
p.pub_sidecars=cell(3,1);
for k=1:3
 names={'recovery','fixture','outer'}; f=fullfile(b,[names{k} '.zip']); a=pub('hash',f); si=pub('hash',[f '.sha256']);
 assert(strcmp(strtrim(fileread(si.path)),a.sha256)); p.pub_sidecars{k}=si;
end
p.original_outer_inventory=verifyIDs(pub,hp.raw_outer_inventory); opt=hp.observed_outer_siblings;
if isstruct(opt), opt=num2cell(opt); end
for k=1:numel(opt)
 v=opt{k};
 if strcmp(v.classification,'ABSENT'), assert(~isfile(v.path)&&~isfolder(v.path));
 elseif isfield(v,'identity'), verifyIDs(pub,v.identity);
 elseif isfield(v,'members'), verifyIDs(pub,v.members);
 else, error('FASTQ5:History','Unsupported historical inventory');
 end
end
p.optional=opt;
folder=fullfile(root,'FAST_A'); names=cellstr(string(sm.closed_markers)); names=names(:).'; expected=names;
if consumed, expected{end+1}=['CONSUMED_FAST_Q5A_R1_' head '.marker']; end
d=dir(fullfile(folder,'CONSUMED_*.marker')); assert(isequal(sort({d.name}),sort(expected))&&~any([d.isdir])&&all([d.bytes]==0),'FASTQ5:Marker','Marker inventory differs');
p.markers=cell(numel(names),1);
for k=1:numel(names), a=pub('hash',fullfile(folder,names{k})); assert(a.bytes==0&&strcmp(a.sha256,sm.empty_sha256)); p.markers{k}=a; end
if consumed, a=pub('hash',fullfile(folder,expected{end})); assert(a.bytes==0&&strcmp(a.sha256,sm.empty_sha256)); end
p.original_outer_status='OUTER_PUBLICATION_HOLD'; p.original_runtime_publication_pass=false;
% Retired unconsumed Q5a authorization is not represented by a fabricated marker.
retired=fullfile(folder,['CONSUMED_FAST_Q5A_' sm.parent '.marker']);
assert(~isfile(retired)&&~isfolder(retired),'FASTQ5:RetiredMarker','Unexpected retired marker');
p.retired_marker_absent=true;
assert(numel(sm.stop_pins)==29&&sm.stop_original_count==21&&sm.stop_verify_count==8);
p.q5a_stop=pinRows(pub,root,sm.stop_pins);
% Exact SHA and length pins bind both raw and verify copies to accepted nested ZIPs.
for k=1:8
 a=p.q5a_stop{sm.stop_verify_raw_indices(k)}; b=p.q5a_stop{21+k};
 assert(a.bytes==b.bytes&&a.crc32==b.crc32&&strcmp(a.sha256,b.sha256),'FASTQ5:STOPCopy','Original STOP verification copy changed');
end
stopDir=fullfile(root,sm.stop_base);
st=pub('readjson',fullfile(stopDir,'stage','terminal.json'));
fd=pub('readjson',fullfile(stopDir,'FAST_Q5A_final_disposition.json'));
lr=pub('readjson',fullfile(stopDir,'LAUNCHER_RETURN.json'));
assert(strcmp(st.status,'STOP_NOT_INVOKED')&&strcmp(st.head,sm.parent)&&strcmp(st.token,'SA_T004_FAST_Q5A_GO')&&st.pid==6392&&~st.consumed&&~st.marker_present&&~st.function_called&&~st.function_returned&&st.retry_count==0);
assert(strcmp(fd.status,st.status)&&strcmp(lr.status,st.status)&&lr.entry_called&&lr.entry_returned);
p.q5a_stop_status=st.status;
end
function q=pinRows(pub,root,pins)
pins=structRows(pins); q=cell(numel(pins),1);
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
p=structRows(p); q=cell(numel(p),1);
for k=1:numel(p), e=p(k); a=pub('hash',e.path); assert(isequaln(a,e),'FASTQ5:Identity','Identity mismatch %s',e.path); q{k}=a; end
end
function a=structRows(x)
if iscell(x), a=[x{:}]; else, a=x; end
assert(isstruct(a));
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
function q=sourceProof(pub,repo,head,mainHead,manifestSHA)
assert(strcmpi(canonical(repo),repo));
assert(strcmp(git(repo,'rev-parse HEAD'),head)&&isempty(git(repo,'status --porcelain --untracked-files=all')));
[rc,v]=system(sprintf('git -C "%s" symbolic-ref -q HEAD',repo)); assert(rc==1&&isempty(strtrim(v)));
assert(strcmp(git(repo,'remote get-url origin'),'https://github.com/nguyenbui5701/Wheeled_Manipulator.git')&&strcmp(git(repo,'config --local --get core.autocrlf'),'false'));
refs=git(repo,'ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'); lines=splitlines(string(refs));
assert(any(lines==string(sprintf('%s\trefs/heads/main',mainHead)))&&any(lines==string(sprintf('%s\trefs/heads/task/t004-nominal-nmpc',head))));
assert(~strcmp(mainHead,'61b876a74f3040a23522bf36f3dc8d96777270c9'),'FASTPUB:Held','Source-only release');
task=git(repo,sprintf('show %s:Task/T004.md',mainHead));
assert(contains(task,head)&&contains(task,'GO ONLY SA_T004_FAST_Q5A_R1_GO'),'FASTPUB:Held','Exact separate SA release missing');
oldManifest=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_MANIFEST.json')); assert(strcmp(oldManifest.sha256,'2e00f80717a55e50d311e453a71c7871ea7ebd71c80842695d399ead0f6700fa'));
m=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_R1_MANIFEST.json')); assert(strcmp(m.sha256,manifestSHA));
sm=pub('readjson',m.path); assert(strcmp(sm.parent,'5fa7079c9618b90f4598bcf524ff540f2bbb9dc4')&&strcmp(sm.proposed_token,'SA_T004_FAST_Q5A_R1_GO')&&strcmp(sm.runtime,'PROPOSED_HELD'));
paths=cellstr(splitlines(string(git(repo,'ls-files')))); assert(numel(paths)==sm.final_tree_count&&numel(unique(paths))==numel(paths));
qrows=cell(numel(paths),1);
for k=1:numel(paths)
 p=paths{k}; f=fullfile(repo,strrep(p,'/','\')); a=pub('hash',f);
 b=git(repo,sprintf('rev-parse "HEAD:%s"',p)); assert(strcmp(git(repo,sprintf('hash-object --no-filters -- "%s"',p)),b));
 qrows{k}=struct('path',p,'blob',b,'bytes',a.bytes,'sha256',a.sha256);
end
qrows=[qrows{:}]; old=structRows(sm.preserved); added=structRows(sm.added);
assert(numel(old)==110&&numel(added)==3&&numel(qrows)==110+numel(added)+1);
assert(numel(unique([{old.path},{added.path},{sm.self_excluded}]))==numel(qrows));
for k=1:numel(old)
 e=old(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.blob)&&strcmp(git(repo,sprintf('rev-parse "%s:%s"',sm.parent,e.path)),e.blob));
end
for k=1:numel(added)
 e=added(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.blob)&&strcmp(qrows(i).sha256,e.sha256)&&qrows(i).bytes==e.bytes);
end
q=struct('manifest',m,'original_q5a_manifest',oldManifest,'refs',refs,'rows',qrows,'contract',sm);
end

function result=t004_entry(repo,head,manifestSHA,fixtureSHA,cluster,token,priorPath,priorSHA,g3Path,g3SHA)
% Distinct one-use cluster entry. Caller must use separately SA-released exact command.
spec=t004_clusters(cluster);
assert(strcmp(token,spec.token),'T004:Held','Runtime authorization held');
assert(ispc&&usejava('jvm')&&strcmp(version('-release'),'2023b')&&contains(version,'23.2.0.2515942'),'T004:Runtime','Expected R2023b U7 Windows');
root='D:\dktn\Results\T004'; canon=@(x)char(java.io.File(x).getCanonicalPath());
assert(strcmpi(canon(root),root)&&strcmpi(canon(repo),canon(pwd))&&~startsWith([root filesep],[canon(repo) filesep],'IgnoreCase',true));
if ~isfolder(root), [ok,msg]=mkdir(root); assert(ok,'%s',msg); end
folder=fullfile(root,cluster); if ~isfolder(folder), [ok,msg]=mkdir(folder); assert(ok,'%s',msg); end
assert(strcmpi(canon(folder),folder));
out=fullfile(folder,['preflight_' char(java.util.UUID.randomUUID())]); assert(java.io.File(out).mkdir());
marker=fullfile(folder,['CONSUMED_' cluster '_' head '.marker']);
rec=struct('status','STOP_NOT_INVOKED','cluster',cluster,'token',token,'head',head,'attempt',out,'marker',marker,'consumed',false,'function_called',false,'function_returned',false,'retry_count',0,'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','G3','HOLD','G4','NOT_RUN','utc_start',utc());
lt=datetime('now','TimeZone','local'); rec.local_start=char(lt); rec.timezone=char(lt.TimeZone); rec.utc_offset=char(tzoffset(lt)); rec.matlab=version; rec.os=system_dependent('getos'); rec.cwd=pwd; rec.pid=feature('getpid');
diary(fullfile(out,'preflight.log')); diary on; lastwarn(''); source=[]; ready=false; safe=true;
try
 assert(isempty(dir(fullfile(folder,'CONSUMED_*.marker'))),'T004:Consumed','Previous cluster attempt consumed');
 assert(~isfile(marker));
 [~,mem]=memory; rec.available_ram=mem.PhysicalMemory.Available; rec.free_disk=double(java.io.File(folder).getUsableSpace());
 fprintf('RESOURCE_RAM=%g FREE_DISK=%g PID=%d\n',rec.available_ram,rec.free_disk,rec.pid);
 assert(rec.available_ram>=spec.min_ram&&rec.free_disk>=spec.min_free,'T004:Resources','Insufficient resources before consumption');
 rec.handles_before=sort(fopen('all'));
 rec.source_manifest=t004_io('hash',fullfile(repo,'Results','T004','SOURCE_MANIFEST.json')); assert(strcmp(rec.source_manifest.sha256,manifestSHA));
 rec.fixture_manifest=t004_io('hash',fullfile(repo,'Results','T004','FIXTURE_MANIFEST.json')); assert(strcmp(rec.fixture_manifest.sha256,fixtureSHA));
 manifest=t004_io('readjson',rec.fixture_manifest.path); sm=t004_io('readjson',rec.source_manifest.path);
 assert(isstruct(manifest)&&isscalar(manifest)&&isstruct(sm)&&isscalar(sm)&&isstruct(sm.sources)&&numel(sm.model_pins)==9&&iscell(manifest.Q1)&&iscell(manifest.Q2)&&iscell(manifest.Q3)&&numel(manifest.Q1)==8&&numel(manifest.Q2)==6&&numel(manifest.Q3)==3&&strcmp(manifest.config,'N0_DEV_V1'));
 assert(strcmp(sm.ordered_ids_sha256,'ecc9d934919ed98923e93e1431f09cbec70ed9b730c56423ce1843e907aa204d'));
 assert(strcmp(sm.fixture_manifest_sha256,fixtureSHA));
 source=sourceCheck(repo,head,sm); t004_io('json',fullfile(out,'source_pre.json'),source);
 if strcmp(cluster,'Q3')
  rec.q12=t004_q34_gate(repo,source,sm,manifest,priorPath,priorSHA);
  assert(rec.pid~=rec.q12.old_pid,'T004:FreshSession','Use fresh MATLAB process for Q3');
  t004_io('json',fullfile(out,'q12_carry_forward.json'),rec.q12);
 else
  a=t004_io('hash',priorPath); assert(strcmp(a.sha256,priorSHA)); prior=t004_io('readjson',priorPath);
  assert(strcmp(prior.cluster,spec.prereq)&&strcmp(prior.head,head)&&strcmp(prior.status,'RECORDED_PENDING_SA')&&isequal(prior.archive_ok,true)&&isequal(prior.integrity,true)&&isequal(prior.shared_safe,true)&&isequal(prior.consumed,true),'T004:Prerequisite','Prior stage not admissible');
  assert(isequaln(t004_io('hash',prior.archive.path),prior.archive)&&isequaln(t004_io('hash',prior.terminal.path),prior.terminal)&&isequaln(t004_io('hash',prior.sidecar.path),prior.sidecar)&&strcmp(strtrim(fileread(prior.sidecar.path)),prior.archive.sha256)&&isequaln(t004_io('hash',prior.packaging_log.path),prior.packaging_log)&&isempty(prior.warning_lines)&&isempty(prior.last_warning));
  pt=t004_io('readjson',prior.terminal.path);
  assert(strcmp(pt.head,head)&&pt.consumed&&pt.marker_present&&pt.function_called&&pt.function_returned&&pt.integrity&&pt.retry_count==0&&pt.pid~=rec.pid&&isfile(pt.marker),'T004:FreshSession','Prior provenance or fresh process mismatch');
  assert(isequaln(t004_io('readjson',fullfile(prior.attempt,'source_pre.json')),t004_io('readjson',fullfile(prior.attempt,'source_post.json'))));
  if strcmp(cluster,'Q5a')
   pb=t004_io('readjson',fullfile(prior.attempt,'body_terminal.json')); assert(pt.fixture_count==3&&pb.count==3&&strcmp(pb.status,'FIXTURES_RECORDED_PENDING_SA'));
   rows=pb.fixtures; if isstruct(rows), rows=num2cell(rows); end
   for z=1:3, assert(strcmp(rows{z}.id,manifest.Q3{z})&&strcmp(rows{z}.status,'PASS')); end
  else
   pb=t004_io('readjson',fullfile(prior.attempt,'body_terminal.json')); eg=t004_io('readjson',fullfile(prior.attempt,'early_gate_20_ticks.json'));
   assert(strcmp(pb.status,'FULL_HORIZON_RECORDED_PENDING_SA')&&strcmp(pb.derived_status,'RECORDED_PENDING_SA')&&pb.accepted_ticks==100&&pb.accepted_steps==500&&strcmp(eg.status,'PASS')&&eg.ticks==20&&eg.steps==100);
  end
  if isfield(pt,'prior_pid'), assert(rec.pid~=pt.prior_pid,'T004:FreshSession','Do not reuse earlier runtime process'); end
  rec.prior=a; rec.prior_pid=pt.pid;
 end
 if startsWith(cluster,'Q6')
  assert(~isempty(g3Path)&&~isempty(g3SHA),'T004:G3','Separate pinned SA G3 disposition required');
  g=t004_io('hash',g3Path); assert(strcmp(g.sha256,g3SHA)); gd=t004_io('readjson',g3Path); assert(isstruct(gd)&&isscalar(gd));
  assert(isfield(gd,'allow_T004_Q6')&&isequal(gd.allow_T004_Q6,true)&&strcmp(gd.head,head),'T004:G3','Explicit SA Q6 disposition required'); rec.g3_disposition=g;
 end
 att=input(sprintf('Confirm unused %s, no competing heavy MATLAB session: type T004_UNUSED_CONFIRMED: ',cluster),'s');
 assert(strcmp(att,'T004_UNUSED_CONFIRMED'),'T004:Attestation','Admission not confirmed'); rec.attestation=att;
 % Check resources again immediately before one-use marker. No runtime on preflight failure.
 [~,mem]=memory; rec.available_ram_at_admission=mem.PhysicalMemory.Available; rec.free_disk_at_admission=double(java.io.File(folder).getUsableSpace());
 assert(rec.available_ram_at_admission>=spec.min_ram&&rec.free_disk_at_admission>=spec.min_free,'T004:Resources','Resources fell below gate');
 rec.status='PREFLIGHT_PASS'; ready=true;
catch E
 rec.error_id=E.identifier; rec.error=getReport(E,'extended','hyperlinks','off'); rec.stack=E.stack; disp(rec.error);
end
diary off;
rec.preflight_warnings=regexp(fileread(fullfile(out,'preflight.log')),'(?mi)^\s*warning\s*:.*$','match');
[rec.preflight_lastwarn,rec.preflight_warning_id]=lastwarn;
if ~isempty(rec.preflight_warnings)||~isempty(rec.preflight_lastwarn), ready=false; safe=false; rec.status='STOP_NOT_INVOKED'; end
t004_io('json',fullfile(out,'preflight.json'),rec);
if ready
 try
  % Publish admission before marker, then immutable STARTED before function call.
  assert(java.io.File(marker).createNewFile(),'T004:Consumed','Authorization consumed');
  rec.consumed=true; rec.status='STARTED'; t004_io('json',fullfile(out,'STARTED.json'),rec);
  diary(fullfile(out,'runtime.log')); diary on; lastwarn('');
  rec.function_called=true; t004_io('json',fullfile(out,'invocation_started.json'),rec);
  if strcmp(cluster,'Q3')
   body=t004_fixtures(cluster,out,manifest);
   if strcmp(body.status,'FIXTURES_RECORDED_PENDING_SA'), rec.status='RECORDED_PENDING_SA'; else, rec.status='FIXTURE_HOLD'; end
   rec.fixture_count=body.count;
  else
   body=t004_run_case(out,cluster,spec.mode,spec.T,token);
   if strcmp(body.status,'FULL_HORIZON_RECORDED_PENDING_SA')&&strcmp(body.derived_status,'RECORDED_PENDING_SA'), rec.status='RECORDED_PENDING_SA'; elseif strcmp(body.status,'FULL_HORIZON_RECORDED_PENDING_SA'), rec.status='DERIVED_HOLD'; else, rec.status='SIMULATION_HOLD'; end
  end
  rec.function_returned=true; rec.body_status=body.status;
  t004_io('json',fullfile(out,'body_terminal.json'),body);
 catch E
  rec.status='FUNCTION_EXCEPTION_HOLD'; rec.error_id=E.identifier; rec.error=getReport(E,'extended','hyperlinks','off'); rec.stack=E.stack; disp(rec.error);
 end
 try
  after=sourceCheck(repo,head,sm); t004_io('json',fullfile(out,'source_post.json'),after);
  if isfield(rec,'q12'), hist=t004_q34_gate(repo,after,sm,manifest,priorPath,priorSHA); assert(isequaln(hist,rec.q12),'T004:HistoricalMutation','Q12 carry-forward identity changed'); end
  if isfield(rec,'prior'), assert(isequaln(t004_io('hash',priorPath),rec.prior)); end
  rec.handles_after=sort(fopen('all')); rec.integrity=isequal(source,after)&&isequal(rec.handles_before,rec.handles_after)&&isequal(rec.source_manifest,t004_io('hash',rec.source_manifest.path))&&isequal(rec.fixture_manifest,t004_io('hash',rec.fixture_manifest.path));
  assert(rec.integrity,'T004:Integrity','Source or file ownership changed');
  [~,mem]=memory; rec.available_ram_post=mem.PhysicalMemory.Available; rec.free_disk_post=double(java.io.File(folder).getUsableSpace());
 catch E
  rec.integrity=false; rec.status='INTEGRITY_HOLD'; rec.post_error=getReport(E,'extended','hyperlinks','off'); safe=false; disp(rec.post_error);
 end
 diary off
 if isfile(fullfile(out,'runtime.log'))
  rec.warning_lines=regexp(fileread(fullfile(out,'runtime.log')),'(?mi)^\s*warning\s*:.*$','match');
  if ~isempty(rec.warning_lines), rec.status='WARNING_HOLD'; safe=false; end
 end
else, rec.integrity=false;
end
rec.utc_end=utc(); rec.marker_present=isfile(marker);
terminal=t004_io('json',fullfile(out,'terminal.json'),rec);
result=struct('cluster',cluster,'head',head,'status',rec.status,'terminal',terminal,'archive_ok',false,'integrity',rec.integrity,'shared_safe',safe,'attempt',out,'consumed',rec.consumed);
packlog=[out '_packaging.log']; diary(packlog); diary on; lastwarn(''); fprintf('===== T004 STAGE PACKAGING =====\n');
try
 before=sort(fopen('all'));
 required={'terminal.json','preflight.json','preflight.log'};
 if rec.consumed, required{end+1}='STARTED.json'; end
 if rec.function_called, required=[required {'invocation_started.json','runtime.log','source_pre.json'}]; end
 if rec.function_returned, required{end+1}='body_terminal.json'; end
 if strcmp(rec.status,'RECORDED_PENDING_SA')
  required=[required {'source_pre.json','source_post.json','STARTED.json','invocation_started.json','body_terminal.json','runtime.log'}];
  if strcmp(cluster,'Q3')
   required=[required {'q12_carry_forward.json','q34_bit_fixture.mat','q34_journal_fixture.json','q34_malformed_reports.mat','single_solve.mat'}];
   for j=1:3, required{end+1}=sprintf('fixture_%02d_%s.json',j,manifest.Q3{j}); end
  else
   required=[required {'case_config.json','initial_node.mat','accepted_grid.mat','control_intervals.mat','case_terminal.json','tracking.png','bounds.png','torque.png','cost.png'}];
   if strcmp(cluster,'Q5a'), required{end+1}='early_gate_20_ticks.json'; end
   for j=0:round(spec.T/.05)-1, required{end+1}=sprintf('tick_%06d.mat',j); required{end+1}=sprintf('commit_%06d.json',j); end
  end
 end
 result.archive=t004_io('archive',out,[out '.zip'],required); result.sidecar=t004_io('hash',[out '.zip.sha256']);
 assert(strcmp(strtrim(fileread(result.sidecar.path)),result.archive.sha256));
 result.archive_ok=true;
 fprintf('ARCHIVE_VERIFIED=%s SHA256=%s\n',result.archive.path,result.archive.sha256);
 assert(isequal(before,sort(fopen('all'))),'T004:Ownership','Packaging handle mismatch');
catch E
 result.status='PACKAGING_HOLD'; result.error=getReport(E,'extended','hyperlinks','off'); result.error_id=E.identifier; result.archive_ok=false; disp(result.error);
end
diary off
if exist('before','var')&&~isequal(before,sort(fopen('all'))), result.shared_safe=false; result.status='PACKAGING_OWNERSHIP_HOLD'; result.archive_ok=false; end
result.packaging_log=t004_io('hash',packlog); result.warning_lines=regexp(fileread(packlog),'(?mi)^\s*warning\s*:.*$','match');
[result.last_warning,result.last_warning_id]=lastwarn;
if ~isempty(result.warning_lines)||~isempty(result.last_warning), result.status='PACKAGING_WARNING_HOLD'; result.shared_safe=false; result.archive_ok=false; end
result.disposition_path=[out '_final_disposition.json']; did=t004_io('json',result.disposition_path,result);
assert(isequaln(t004_io('hash',did.path),did)&&isequaln(t004_io('readjson',did.path),jsondecode(jsonencode(result))));
assert(isequaln(t004_io('hash',result.terminal.path),result.terminal)&&isequaln(t004_io('hash',result.packaging_log.path),result.packaging_log));
if result.archive_ok, assert(isequaln(t004_io('hash',result.archive.path),result.archive)&&isequaln(t004_io('hash',result.sidecar.path),result.sidecar)); end
fprintf('POST_PUBLICATION_EXISTENCE_IDENTITY_VERIFIED=%s\n',did.sha256);
fprintf('%s FINAL=%s CONSUMED=%d EVIDENCE=%s\n',cluster,result.status,rec.consumed,out);
end
function q=sourceCheck(repo,head,sm)
[rc,x]=system('git rev-parse HEAD 2>&1'); assert(rc==0&&strcmp(strtrim(x),head),'T004:Git','HEAD rc=%d %s',rc,x);
[rc,x]=system('git symbolic-ref -q HEAD'); assert(rc==1&&isempty(strtrim(x)));
[rc,x]=system('git status --porcelain --untracked-files=all 2>&1'); assert(rc==0&&isempty(strtrim(x)),'T004:Git','Status rc=%d %s',rc,x);
[rc,x]=system('git ls-files 2>&1'); assert(rc==0,'T004:Git','ls-files rc=%d %s',rc,x); paths=splitlines(string(strtrim(x)));
assert(numel(paths)==sm.final_tree_count); q=cell(numel(paths),1);
for k=1:numel(paths)
 n=char(paths(k)); [rc,a]=system(sprintf('git rev-parse "HEAD:%s" 2>&1',n)); assert(rc==0,'T004:Git','%s rc=%d %s',n,rc,a);
 [rc,b]=system(sprintf('git hash-object --no-filters -- "%s" 2>&1',n)); assert(rc==0&&strcmp(strtrim(a),strtrim(b)),'T004:Git','%s rc=%d %s',n,rc,b);
 id=t004_io('hash',fullfile(repo,n)); q{k}=struct('path',n,'blob',strtrim(a),'sha256',id.sha256,'bytes',id.bytes);
 if endsWith(n,'.m')&&any(startsWith(n,{'Source/model/','Source/reference/','Source/controllers/nmpc/','Source/experiments/T004/','Source/metrics/','Tests/controllers/T004/'}))
  [~,name]=fileparts(n); w=which(name); assert(~isempty(w)&&strcmpi(char(java.io.File(w).getCanonicalPath()),char(java.io.File(fullfile(repo,n)).getCanonicalPath())),'T004:Path','Wrong path %s',n); q{k}.which=w;
 end
end
for k=1:numel(sm.sources)
 v=sm.sources(k); assert(any(cellfun(@(z)strcmp(z.path,v.path)&&strcmp(z.blob,v.blob)&&strcmp(z.sha256,v.sha256)&&z.bytes==v.bytes,q)),'T004:Manifest','Mismatch %s',v.path);
end
for k=1:numel(sm.model_pins)
 v=sm.model_pins(k); assert(any(cellfun(@(z)strcmp(z.path,v.path)&&strcmp(z.blob,v.blob),q)),'T004:ModelPin','Mismatch %s',v.path);
end
end
function s=utc()
s=char(datetime('now','TimeZone','UTC','Format','yyyy-MM-dd HH:mm:ss.SSS'));
end

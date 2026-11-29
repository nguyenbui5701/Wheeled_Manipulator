function result=n0_fast_entry(repo,head,mainHead,manifestSHA,token,zipPath,casRoot)
% R2 lifecycle-only one-use entry. Closed R1 benchmark cannot be invoked here.
assert(strcmp(token,'SA_T004_FAST_A_R2_LIFECYCLE_GO')&&~isempty(regexp(head,'^[0-9a-f]{40}$','once'))&&~isempty(regexp(mainHead,'^[0-9a-f]{40}$','once')),'FAST:Held','Await distinct exact SA release');
root='D:\dktn\Results\T004'; folder=fullfile(root,'FAST_A');
assert(isfolder(root)&&strcmpi(char(java.io.File(root).getCanonicalPath()),root));
if ~isfolder(folder), assert(java.io.File(folder).mkdir()); end
assert(strcmpi(char(java.io.File(folder).getCanonicalPath()),folder));
out=fullfile(folder,['lifecycle_R2_' char(java.util.UUID.randomUUID())]); assert(java.io.File(out).mkdir());
marker=fullfile(folder,['CONSUMED_FAST_A_R2_LIFECYCLE_' head '.marker']);
originalPath=path; originalCwd=pwd; restore=onCleanup(@()restoreSession(originalPath,originalCwd)); % fallback only: this scope owns no CasADi handles
handles=sort(fopen('all'));
rec=struct('backend','N0_FAST_A_AD_SQP_V1','head',head,'main',mainHead,'token',token,'status','STOP_NOT_INVOKED','retry_count',0,'consumed',false,'function_called',false,'function_returned',false,'marker',marker,'attempt',out,'utc_start',utc(),'local_start',char(datetime('now','TimeZone','local')),'matlab',version,'os',system_dependent('getos'),'pid',feature('getpid'),'initial_cwd',pwd,'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','handles_before',handles,'actual_fast_solve_calls',0,'actual_original_solve_calls',0,'trajectory_count',0);
lt=datetime('now','TimeZone','local'); rec.timezone=char(lt.TimeZone); rec.utc_offset=char(tzoffset(lt));
diary(fullfile(out,'preflight.log')); diary on; rec.initial=snapshot();
ready=false; safe=false; integrity=false;
try
 assert(ispc&&strcmp(computer('arch'),'win64')&&strcmp(version('-release'),'2023b')&&contains(version,'23.2.0.2515942')&&usejava('jvm')&&license('test','Optimization_Toolbox'));
 assert(~any(rec.pid==[23672 9880 13616 4520]),'FAST:FreshSession','Fresh independent MATLAB process required');
 assert(clean(rec.initial)&&strcmpi(which('t004_io'),fullfile(repo,'Source','experiments','T004','t004_io.m')));
 [lm,lx,lc]=inmem('-completenames'); loaded=[string(lm(:));string(lx(:));string(lc(:))];
 rec.preloaded_casadi=cellstr(loaded(contains(lower(loaded),'casadi')));
 assert(isempty(rec.preloaded_casadi)&&~any(strcmpi(strsplit(path,pathsep),casRoot)),'FAST:FreshSession','CasADi already loaded or on path');
 rec.historical_marker=historyMarker(folder,head,false);
 [~,mem]=memory; rec.available_ram=mem.PhysicalMemory.Available; rec.free_disk=double(java.io.File(folder).getUsableSpace());
 assert(rec.available_ram>=2*2^30&&rec.free_disk>=2e9,'FAST:Resources','Insufficient resources');
 assert(strcmpi(char(java.io.File(repo).getCanonicalPath()),repo)); cd(repo); rec.cwd=pwd;
 assert(strcmpi(git('git rev-parse --show-toplevel'),strrep(repo,'\','/')));
 assert(strcmp(git('git remote get-url origin'),'https://github.com/nguyenbui5701/Wheeled_Manipulator.git'));
 assert(strcmp(git('git config --local --get core.autocrlf'),'false'));
 refs=git('git ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'); checkRefs(refs,mainHead,head); rec.remote_refs=refs;
 pre=sourceCheck(repo,head); rec.source_pre=pre;
 manifest=t004_io('hash',fullfile(repo,'Results','T004','FAST_A','SOURCE_MANIFEST.json')); assert(strcmp(manifest.sha256,manifestSHA));
 sm=t004_io('readjson',manifest.path); assert(strcmp(sm.backend,rec.backend)&&numel(pre)==sm.final_tree_count&&numel(sm.preserved)==94);
 assert(strcmp(sm.parent,'737a4b682cc130dad5f3dc56cccfe76ff25b4b97')&&strcmp(sm.q3_reference_head,'4a9f80cc402d6e800135480d3ebad0b6ae9eaf9e')&&strcmp(sm.proposed_token,token));
 assert(strcmp(sm.runtime,'PROPOSED_HELD')&&isequal(sm.r2.fixtures(:),{'NORMAL_EXIT';'CONTROLLED_EXCEPTION'}));
 % The source-only manifest is HELD; an exact separate main release must name head+token.
 releaseCheck(repo,mainHead,head,token);
 rec.failed_pins=failedEvidence(root,sm); rec.r1_pins=pinRows(root,sm.r2_evidence,23);
 rec.stop_pins=stopEvidence(root);
 t004_io('json',fullfile(out,'r1_evidence_receipt.json'),struct('pins',{rec.r1_pins},'stop',{rec.stop_pins}));
 t004_io('json',fullfile(out,'failed_evidence_receipt.json'),struct('historical_marker',rec.historical_marker,'pins',{rec.failed_pins},'parent',sm.parent,'q3_reference_head',sm.q3_reference_head));
 for j=1:numel(sm.preserved)
  e=sm.preserved(j); k=find(cellfun(@(z)strcmp(z.path,e.path),pre)); assert(isscalar(k)&&strcmp(pre{k}.blob,e.blob)&&strcmp(git(sprintf('git rev-parse "%s:%s"',sm.parent,e.path)),e.blob)&&strcmp(git(sprintf('git rev-parse "%s:%s"',sm.q3_reference_head,e.path)),e.blob));
 end
 for j=1:numel(sm.added)
  e=sm.added(j); k=find(cellfun(@(z)strcmp(z.path,e.path),pre)); assert(isscalar(k)&&strcmp(pre{k}.blob,e.blob)&&strcmp(pre{k}.sha256,e.sha256)&&pre{k}.bytes==e.bytes);
 end
 assert(numel(pre)==94+numel(sm.added)+1); rec.source_manifest=manifest;
 dirs={'Source/model','Source/reference','Source/controllers/nmpc','Source/experiments/T004','Source/controllers/nmpc/fast','Source/experiments/T004/fast','Tests/controllers/T004/fast'};
 % Restore only session-local path at exit. No savepath, no installation.
 for j=1:numel(dirs), addpath(fullfile(repo,dirs{j}),'-begin'); end
 rehash;
 names={'n0_fast_entry','n0_fast_dependency','n0_fast_graph','n0_fast_cache','n0_fast_solve','n0_fast_benchmark','n0_verify_solution','n0_cost','n0_constraints','n0_predict','wmm_step','wmm_reduced','t004_io'};
 arities=[7 3 2 4 5 7 9 6 5 5 4 3 -2]; rec.parser=cell(numel(names),1);
 for j=1:numel(names)
  k=find(cellfun(@(z)endsWith(z.path,['/' names{j} '.m']),pre)); assert(isscalar(k));
  expected=fullfile(repo,strrep(pre{k}.path,'/','\')); w=which(names{j});
  assert(strcmpi(w,expected)&&nargin(names{j})==arities(j),'FAST:Parser','Wrong path or arity %s',names{j});
  rec.parser{j}=struct('function',names{j},'path',w,'nargin',arities(j));
 end
 depPath=fullfile(repo,'Results','T004','FAST_A','DEPENDENCY_MANIFEST.json'); fixPath=fullfile(repo,'Results','T004','FAST_A','FIXTURE_MANIFEST.json');
 di=t004_io('hash',depPath); fi=t004_io('hash',fixPath);
 assert(strcmp(di.sha256,sm.dependency_sha256)&&strcmp(fi.sha256,sm.fixture_sha256));
 dep=t004_io('readjson',depPath); % old scientific fixture manifest is identity-checked only
 % Require actual accepted Q3 archives and dispositions unchanged; never rerun original solver.
 q3=fullfile(root,'Q3','preflight_b1f4d34f-1193-40a3-9b5e-169dfe4de22c');
 outer=fullfile(root,'Q34_R1_Q3_outer_38b9a0f6-a863-4f21-a411-317bd589971c');
 pins={ [q3 '.zip'],'8055f297f7d961298682bb287ee3c99ba5c66b8acda1f120b8b727a4b1ce5e0d'; [q3 '_final_disposition.json'],'1bac13000be4c5e280af2a71fc024f18b88d24135c926d1b56351a25847497dc'; fullfile(q3,'terminal.json'),'c77b5ca895700479adbf05f89fc334ee67f72f31296c0189aeab892d8e848089'; [outer '.zip'],'2f6c091fcfb3ba749c32f27eb96c423bdc34f0b3448bd1842047089527227f04'; [outer '_final_disposition.json'],'1b7f6d7ae5c8cc5943dd73f9a4becfe6bd72d2f702a88c9af62c29edc66a7a44'; fullfile(outer,'terminal.json'),'21a39691449688bcde08ed44d368d8933ac3bcf0681fa531210f13f0af9412fb'; fullfile(q3,'source_pre.json'),'9c4605cc7a15afeb92640baeed95c78f6b75b30b559054efae76d06ee88d3868'; fullfile(q3,'single_solve.mat'),'dd886f1e8f00707b3bc5e49ee41140c0c3ec5d2623e47d64b1fa3c4d21450722'};
 rec.q3_pins=cell(size(pins,1),1);
 for j=1:size(pins,1), q=t004_io('hash',pins{j,1}); assert(strcmp(q.sha256,pins{j,2}),'FAST:Q3Pin','Q3 evidence mismatch'); rec.q3_pins{j}=q; end
 qd=t004_io('readjson',pins{2,1}); qt=t004_io('readjson',pins{3,1}); ot=t004_io('readjson',pins{6,1});
 assert(strcmp(qd.status,'RECORDED_PENDING_SA')&&qd.archive_ok&&qd.integrity&&qd.shared_safe&&qd.consumed&&isequaln(ot.stage,qd)&&strcmp(qt.head,sm.q3_reference_head)&&qt.pid==9880&&qt.consumed&&qt.marker_present&&qt.function_called&&qt.function_returned&&qt.retry_count==0);
 rec.q_markers=cell(3,1); qi=0;
 for cl={'Q1_REMAINDER_R1','Q2_R1','Q3'}
  d=dir(fullfile(root,cl{1},'CONSUMED_*.marker')); assert(isscalar(d));
  old='124eca1d0f7cd8fe4d0e02716b4b36c4dfe2ce06'; if strcmp(cl{1},'Q3'), old=sm.q3_reference_head; end
  assert(strcmp(d.name,['CONSUMED_' cl{1} '_' old '.marker'])&&~d.isdir&&d.bytes==0); qi=qi+1; rec.q_markers{qi}=t004_io('hash',fullfile(d.folder,d.name));
 end
 % Dependency verification owns its own symbolic temporaries; caller retains only plain receipt.
 basePath=path; baseCwd=pwd; rec.dependency_before=snapshot();
 rec.dependency=n0_fast_dependency(zipPath,casRoot,dep);
 rec.dependency_unwound=snapshot(); % dependency path still valid here
 assert(clean(rec.dependency_unwound)&&isequal(rec.dependency_before.handles,rec.dependency_unwound.handles));
 assert(casOnPath(casRoot)&&startsWith(lower(which('casadi.Function')),lower([casRoot '\'])));
 restoreSession(basePath,baseCwd); rec.dependency_restored=snapshot();
 assert(clean(rec.dependency_restored)&&sameSession(rec.dependency_before,rec.dependency_restored)&&~casOnPath(casRoot));
 t004_io('json',fullfile(out,'dependency_receipt.json'),rec.dependency);
 t004_io('json',fullfile(out,'source_pre.json'),pre);
 rec.fmincon=which('fmincon'); assert(startsWith(lower(rec.fmincon),lower([matlabroot '\']))); rec.optimization=ver('optim');
 rec.attestation=input('Fresh process, no competing heavy MATLAB, unused R2 lifecycle authorization? Type T004_UNUSED_CONFIRMED: ','s');
 assert(strcmp(rec.attestation,'T004_UNUSED_CONFIRMED'),'FAST:Attestation','Admission not confirmed');
 [~,mem]=memory; assert(mem.PhysicalMemory.Available>=2*2^30&&double(java.io.File(folder).getUsableSpace())>=2e9);
 checkRefs(git('git ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'),mainHead,head);
 assert(isequaln(historyMarker(folder,head,false),rec.historical_marker));
 checkHistorical(root,sm,rec); assert(clean(snapshot())&&isequal(handles,sort(fopen('all'))));
 rec.status='PREFLIGHT_PASS'; ready=true; safe=true;
catch E
 rec.preflight_error=exceptionRecord(E); disp(rec.preflight_error.report);
end
rec.preflight_exit=snapshot(); fprintf('FAST_PREFLIGHT=%s\n',rec.status); diary off;
rec.preflight_warning_lines=warningLines(fullfile(out,'preflight.log'));
if ~clean(rec.preflight_exit)||~isempty(rec.preflight_warning_lines)||~isequal(handles,rec.preflight_exit.handles), ready=false; safe=false; end
if ~ready, rec.status='STOP_NOT_INVOKED'; end
t004_io('json',fullfile(out,'preflight.json'),rec);
if ready
 diary(fullfile(out,'runtime.log')); diary on;
 try
  checkRefs(git('git ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'),mainHead,head);
  assert(isequaln(historyMarker(folder,head,false),rec.historical_marker)); checkHistorical(root,sm,rec);
  assert(clean(snapshot())&&sameSession(rec.dependency_restored,snapshot()));
  assert(java.io.File(marker).createNewFile(),'FAST:Consumed','Authorization already consumed');
  rec.consumed=true; rec.status='STARTED'; t004_io('json',fullfile(out,'STARTED.json'),rec);
  rec.function_called=true; rec.fixtures={};
  t004_io('json',fullfile(out,'invocation_started.json'),rec);
  ids={'NORMAL_EXIT','CONTROLLED_EXCEPTION'};
  for j=1:2
   row=lifecycleFixture(ids{j},casRoot,out,rec);
   rec.fixtures{end+1}=row; %#ok<AGROW>
   if ~strcmp(row.status,'PASS'), break; end
  end
  rec.function_returned=true;
  rec.status='LIFECYCLE_HOLD';
  if numel(rec.fixtures)==2&&all(cellfun(@(v)strcmp(v.status,'PASS'),rec.fixtures))
   rec.status='LIFECYCLE_RECORDED_PENDING_SA';
  end
 catch E
  rec.runtime_error=exceptionRecord(E); disp(rec.runtime_error.report);
  rec.status='FUNCTION_EXCEPTION_HOLD'; if ~rec.consumed, rec.status='STOP_NOT_INVOKED'; end
 end
 rec.runtime_exit=snapshot(); diary off;
 rec.runtime_warning_lines=warningLines(fullfile(out,'runtime.log'));
 if ~clean(rec.runtime_exit)||~isempty(rec.runtime_warning_lines), safe=false; if rec.consumed, rec.status='LIFECYCLE_HOLD'; end; end
end
% No symbolic object or closure escapes lifecycleFixture/worker. Check provenance before restoration.
diary(fullfile(out,'cleanup.log')); diary on;
rec.before_restore=snapshot();
try
 if isfield(rec,'source_pre')
  cd(repo); post=sourceCheck(repo,head); t004_io('json',fullfile(out,'source_post.json'),post);
  assert(isequaln(rec.source_pre,post));
  checkRefs(git('git ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'),mainHead,head);
 end
 if isfield(rec,'historical_marker'), assert(isequaln(historyMarker(folder,head,rec.consumed),rec.historical_marker)); end
 if isfield(rec,'r1_pins'), assert(isequaln(pinRows(root,sm.r2_evidence,23),rec.r1_pins)); end
 if isfield(rec,'stop_pins'), assert(isequaln(stopEvidence(root),rec.stop_pins)); end
 if isfield(rec,'failed_pins'), assert(isequaln(failedEvidence(root,sm),rec.failed_pins)); end
 if isfield(rec,'q3_pins'), checkIdentities(rec.q3_pins); end
 if isfield(rec,'q_markers'), checkIdentities(rec.q_markers); end
 if isfield(rec,'dependency')
  assert(isequaln(t004_io('hash',rec.dependency.archive.path),rec.dependency.archive)); checkIdentities(rec.dependency.files);
 end
 integrity=ready&&rec.consumed;
catch E
 rec.integrity_error=exceptionRecord(E); disp(rec.integrity_error.report); safe=false;
 if rec.consumed, rec.status='INTEGRITY_HOLD'; else, rec.status='STOP_NOT_INVOKED'; end
end
rec.pre_restore=snapshot();
% Fallback onCleanup is explicitly destroyed before any terminal/disposition, not after it.
try
 clear restore
catch E
 rec.restore_error=exceptionRecord(E); disp(rec.restore_error.report);
end
rec.after_restore=snapshot(); diary off;
rec.cleanup_warning_lines=warningLines(fullfile(out,'cleanup.log'));
rec.cleanup_pass=clean(rec.before_restore)&&clean(rec.pre_restore)&&clean(rec.after_restore)&&...
 sameSession(rec.initial,rec.after_restore)&&isempty(rec.cleanup_warning_lines)&&~isfield(rec,'restore_error');
if ~rec.cleanup_pass
 safe=false; if rec.consumed, rec.status='LIFECYCLE_HOLD'; else, rec.status='STOP_NOT_INVOKED'; end
end
if ~rec.consumed, rec.status='STOP_NOT_INVOKED'; end
rec.marker_present=isfile(marker); rec.integrity=integrity; rec.handles_after=sort(fopen('all')); rec.utc_end=utc();
terminal=t004_io('json',fullfile(out,'terminal.json'),rec);
result=struct('backend',rec.backend,'head',head,'status',rec.status,'attempt',out,'terminal',terminal,'archive_ok',false,'integrity',integrity,'shared_safe',safe,'consumed',rec.consumed,'retry_count',0);
pack=[out '_packaging.log']; diary(pack); diary on;
result.before_packaging=snapshot(); fprintf('===== FAST R2 STAGE PACKAGING =====\n');
try
 required={'terminal.json','preflight.json','preflight.log','cleanup.log'};
 if rec.consumed, required=[required {'STARTED.json','invocation_started.json','runtime.log','source_pre.json','source_post.json','dependency_receipt.json','r1_evidence_receipt.json','failed_evidence_receipt.json'}]; end
 if strcmp(rec.status,'LIFECYCLE_RECORDED_PENDING_SA'), required=[required {'NORMAL_EXIT_started.json','NORMAL_EXIT_live.json','NORMAL_EXIT.json','CONTROLLED_EXCEPTION_started.json','CONTROLLED_EXCEPTION_live.json','CONTROLLED_EXCEPTION.json'}]; end
 result.archive=t004_io('archive',out,[out '.zip'],required);
 result.sidecar=t004_io('hash',[out '.zip.sha256']);
 assert(strcmp(strtrim(fileread(result.sidecar.path)),result.archive.sha256)); result.archive_ok=true;
 fprintf('ARCHIVE_VERIFIED=%s SHA256=%s\n',result.archive.path,result.archive.sha256);
catch E
 result.status='PACKAGING_HOLD'; result.error=exceptionRecord(E); disp(result.error.report);
end
diary off; result.after_packaging=snapshot(); result.packaging_log=t004_io('hash',pack);
result.warning_lines=warningLines(pack);
if ~clean(result.before_packaging)||~clean(result.after_packaging)||~sameSession(rec.initial,result.after_packaging)||~isempty(result.warning_lines)
 result.status='PACKAGING_WARNING_OR_OWNERSHIP_HOLD'; result.archive_ok=false; result.shared_safe=false;
end
result.disposition_path=[out '_final_disposition.json']; did=t004_io('json',result.disposition_path,result);
try
 assert(isequaln(t004_io('readjson',did.path),jsondecode(jsonencode(result)))&&isequaln(t004_io('hash',did.path),did)&&isequaln(t004_io('hash',terminal.path),terminal)&&isequaln(t004_io('hash',pack),result.packaging_log));
 if isfield(result,'archive'), assert(isequaln(t004_io('hash',result.archive.path),result.archive)); end
 if isfield(result,'sidecar'), assert(isequaln(t004_io('hash',result.sidecar.path),result.sidecar)); end
 if isfield(rec,'historical_marker'), assert(isequaln(historyMarker(folder,head,rec.consumed),rec.historical_marker)); end
 if isfield(rec,'r1_pins'), checkIdentities(rec.r1_pins); end
 if isfield(rec,'failed_pins'), checkIdentities(rec.failed_pins); end
 if isfield(rec,'stop_pins'), assert(isequaln(stopEvidence(root),rec.stop_pins)); end
 if isfield(rec,'q3_pins'), checkIdentities(rec.q3_pins); end
 if isfield(rec,'q_markers'), checkIdentities(rec.q_markers); end
 assert(clean(snapshot())&&sameSession(rec.initial,snapshot()));
 fprintf('FAST_R2_FINAL=%s CONSUMED=%d EVIDENCE=%s\nPOST_PUBLICATION_SHA=%s\nNO_RETRY\n',result.status,result.consumed,out,did.sha256);
catch E
 t004_io('json',[out '_post_publication_hold.json'],struct('status','POST_PUBLICATION_HOLD','error',exceptionRecord(E),'disposition',did,'retry_count',0)); rethrow(E)
end
end

function row=lifecycleFixture(id,casRoot,out,rec)
% Same caller/worker path for both exits; no handle or graph in return or exception evidence.
assert(any(strcmp(id,{'NORMAL_EXIT','CONTROLLED_EXCEPTION'})));
row=struct('id',id,'status','HOLD','graph_instance',char(java.util.UUID.randomUUID()),'before',snapshot(),'actual_fast_solve_calls',0,'actual_original_solve_calls',0,'actual_fmincon_calls',0,'trajectory_count',0);
row.binding=struct('head',rec.head,'main',rec.main,'token',rec.token,'attempt',out,'pid',rec.pid,'graph_instance',row.graph_instance);
clock=tic;
t004_io('json',fullfile(out,[id '_started.json']),row);
try
 assert(clean(row.before)&&~casOnPath(casRoot));
 addpath(casRoot,'-begin'); rehash;
 row.worker_before=snapshot(); assert(clean(row.worker_before)&&casOnPath(casRoot)&&startsWith(lower(which('casadi.Function')),lower([casRoot '\'])));
 try
  row.detail=lifecycleWorker(id,out,row.binding);
  row.worker_returned=true;
 catch E
  row.worker_returned=false; row.original_exception=exceptionRecord(E); disp(row.original_exception.report);
 end
 % This executes after worker frame destruction, with dependency path still present.
 row.worker_unwound=snapshot();
 row.live_receipt=t004_io('hash',fullfile(out,[id '_live.json']));
 live=t004_io('readjson',row.live_receipt.path);
 row.live=live;
 expected=strcmp(id,'NORMAL_EXIT')&&row.worker_returned;
 if strcmp(id,'CONTROLLED_EXCEPTION')&&~row.worker_returned
  expected=strcmp(row.original_exception.id,'FAST:R2ControlledException')&&strcmp(row.original_exception.message,'R2 controlled exception after live graph/cache');
 end
 row.worker_pass=expected&&isequaln(live.binding,jsondecode(jsonencode(row.binding)))&&...
  live.graph_constructed&&live.closure_constructed&&live.cache_evaluated&&clean(row.worker_unwound)&&...
  sameSession(row.worker_before,row.worker_unwound)&&casOnPath(casRoot);
 if row.worker_returned, row.worker_pass=row.worker_pass&&isequaln(live,jsondecode(jsonencode(row.detail))); end
catch E
 row.fixture_error=exceptionRecord(E); disp(row.fixture_error.report);
end
row.before_restore=snapshot();
try
 restoreSession(row.before.path,row.before.cwd);
catch E
 row.restore_error=exceptionRecord(E); disp(row.restore_error.report);
end
row.after_restore=snapshot(); row.elapsed_s=toc(clock);
if isfield(row,'worker_pass')&&row.worker_pass&&clean(row.before_restore)&&clean(row.after_restore)&&...
 sameSession(row.before,row.after_restore)&&~casOnPath(casRoot)&&~isfield(row,'restore_error')&&~isfield(row,'fixture_error')
 row.status='PASS';
end
t004_io('json',fullfile(out,[id '.json']),row);
fprintf('R2_FIXTURE=%s STATUS=%s\n',id,row.status);
end

function detail=lifecycleWorker(id,out,binding)
% Sole owner of graph, cache closures and any CasADi Function/SX/MX/DM.
% No nested function captures this frame; only plain MATLAB data returned.
p=wmm_config('PAPER_FULLTRACK'); cfg=n0_config();
g=n0_fast_graph(p,cfg);
api=n0_fast_cache(g,0,p.x0,zeros(4,1));
q=api.evaluate(zeros(80,1)); stats=api.stats();
assert(isnumeric(q.J)&&isscalar(q.J)&&isfinite(q.J)&&stats.rollouts==1);
detail=struct('binding',binding,'graph_constructed',true,'closure_constructed',true,'cache_evaluated',true,...
 'graph_build_s',g.build_s,'stats',stats,'objective',q.J,'graph_class',class(g.eval),'closure_class',class(api.evaluate));
assert(t004_io('bit_equal',detail,detail),'FAST:PlainReceipt','Non-plain worker receipt');
t004_io('json',fullfile(out,[id '_live.json']),detail);
if strcmp(id,'CONTROLLED_EXCEPTION')
 error('FAST:R2ControlledException','R2 controlled exception after live graph/cache');
end
% Normal return and exception unwind both leave dependency path unchanged.
end

function q=snapshot()
[w,wi]=lastwarn;
q=struct('warning',w,'warning_id',wi,'handles',sort(fopen('all')),'path',path,'cwd',pwd,'casadi_function',which('casadi.Function'),'utc',utc());
end
function ok=clean(q), ok=isempty(q.warning)&&isempty(q.warning_id); end
function ok=sameSession(a,b), ok=strcmp(a.path,b.path)&&strcmp(a.cwd,b.cwd)&&isequal(a.handles,b.handles); end
function ok=casOnPath(casRoot), ok=any(strcmpi(strsplit(path,pathsep),casRoot)); end
function e=exceptionRecord(E), e=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack); end
function w=warningLines(p), w=regexp(fileread(p),'(?mi)^\s*warning\s*:.*$','match'); end
function checkIdentities(p)
for k=1:numel(p), q=p{k}; assert(isequaln(t004_io('hash',q.path),q),'FAST:EvidenceMutation','Historical artifact changed'); end
end
function checkHistorical(root,sm,rec)
assert(isequaln(failedEvidence(root,sm),rec.failed_pins)&&isequaln(pinRows(root,sm.r2_evidence,23),rec.r1_pins)&&isequaln(stopEvidence(root),rec.stop_pins));
checkIdentities(rec.q3_pins); checkIdentities(rec.q_markers);
end
function proof=pinRows(root,p,n)
assert(numel(p)==n&&numel(unique({p.path}))==n);
proof=cell(numel(p),1);
for k=1:numel(p)
 f=fullfile(root,p(k).path); q=t004_io('hash',f);
 assert(strcmp(q.path,f)&&strcmp(q.sha256,p(k).sha256),'FAST:R1Evidence','R1 artifact changed: %s',p(k).path); proof{k}=q;
end
end
function proof=stopEvidence(root)
base=fullfile(root,'FAST_A_R1_outer_3dbaf79c-0502-48e9-9135-d2125dae7696');
proof=cell(2,1); names={'STOP_NOT_INVOKED.json','outer_preflight.log'};
for k=1:2
 f=fullfile(base,names{k});
 if isfile(f), proof{k}=t004_io('hash',f); else, proof{k}=struct('path',f,'status','NOT_PRESENT'); end
end
end
function releaseCheck(repo,mainHead,head,token)
% A valid 40-hex main is not enough: reject source-only authorization.
% SA must explicitly name the exact corrected head and distinct token in a later Task release.
assert(~strcmp(mainHead,'8aa09d51598a720b45ea30c53a0f11a7236a4d18'),'FAST:Held','Source-only authorization');
assert(strcmpi(pwd,repo));
task=git(sprintf('git show %s:Task/T004.md',mainHead));
assert(contains(task,head)&&contains(task,token)&&contains(task,'GO ONLY SA_T004_FAST_A_R2_LIFECYCLE_GO'),'FAST:Held','Distinct SA runtime release absent');
end
function q=sourceCheck(repo,head)
assert(strcmp(git('git rev-parse HEAD'),head)&&isempty(git('git status --porcelain --untracked-files=all')));
[rc,v]=system('git symbolic-ref -q HEAD'); assert(rc==1&&isempty(strtrim(v)));
paths=splitlines(string(git('git ls-files'))); q=cell(numel(paths),1);
for k=1:numel(paths)
 p=char(paths(k)); f=fullfile(repo,strrep(p,'/','\'));
 assert(strcmpi(char(java.io.File(f).getCanonicalPath()),f));
 b=git(sprintf('git rev-parse "HEAD:%s"',p)); assert(strcmp(git(sprintf('git hash-object --no-filters -- "%s"',p)),b));
 v=t004_io('hash',f); q{k}=struct('path',p,'blob',b,'sha256',v.sha256,'bytes',v.bytes);
end
end
function s=git(cmd)
[rc,s]=system([cmd ' 2>&1']); assert(rc==0,'FAST:Git','%s',s); s=strtrim(s);
end
function checkRefs(s,m,h)
r=splitlines(string(s)); assert(any(r==string(sprintf('%s\trefs/heads/main',m)))&&any(r==string(sprintf('%s\trefs/heads/task/t004-nominal-nmpc',h))));
end
function s=utc(), s=char(datetime('now','TimeZone','UTC')); end
function restoreSession(p,c), path(p); cd(c); end
function id=historyMarker(folder,head,consumed)
old={'CONSUMED_FAST_A_BENCH_8eb156c8015b79ac667c328f3dbf3142ddb6a940.marker','CONSUMED_FAST_A_R1_BENCH_737a4b682cc130dad5f3dc56cccfe76ff25b4b97.marker'};
expected=old;
if consumed, expected{end+1}=['CONSUMED_FAST_A_R2_LIFECYCLE_' head '.marker']; end
d=dir(fullfile(folder,'CONSUMED_*.marker'));
assert(isequal(sort({d.name}),sort(expected))&&~any([d.isdir])&&all([d.bytes]==0),'FAST:Consumed','Unexpected, missing or nonempty marker');
id=cell(2,1);
for k=1:2
 f=fullfile(folder,old{k}); id{k}=t004_io('hash',f);
 assert(strcmp(id{k}.path,f)&&id{k}.bytes==0&&strcmp(id{k}.sha256,'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'));
end
end
function proof=failedEvidence(root,sm)
% Exact Section18 byte pins. No original failed file is opened for writing.
p=sm.failed_evidence; assert(numel(p)==15); proof=cell(numel(p),1);
for j=1:numel(p)
 f=fullfile(root,p(j).path); id=t004_io('hash',f);
 assert(strcmp(id.path,f)&&strcmp(id.sha256,p(j).sha256),'FAST:FailedEvidence','Historical failed artifact changed: %s',p(j).path); proof{j}=id;
end
stage=fullfile(root,sm.failed_stage); outer=fullfile(root,sm.failed_outer);
d=t004_io('readjson',[stage '_final_disposition.json']); o=t004_io('readjson',fullfile(outer,'terminal.json')); t=t004_io('readjson',fullfile(stage,'terminal.json'));
b=t004_io('readjson',fullfile(stage,'body_terminal.json')); g=t004_io('readjson',fullfile(stage,'fixture_01_API_GRAPH_CACHE.json'));
assert(strcmp(d.status,'HOLD')&&d.archive_ok&&d.integrity&&d.shared_safe&&d.consumed&&isequaln(o.stage,d));
assert(strcmp(t.head,sm.failed_head)&&strcmp(t.token,'SA_T004_FAST_A_BENCH_GO')&&t.pid==13616&&t.consumed&&t.marker_present&&t.function_called&&t.function_returned&&t.retry_count==0);
assert(strcmp(b.status,'HOLD')&&b.actual_fast_solve_calls==0&&b.actual_original_solve_calls==0&&b.trajectory_count==0&&numel(b.groups)==1);
bg=b.groups; if iscell(bg), bg=bg{1}; end
assert(isequaln(bg,g)&&strcmp(g.id,'API_GRAPH_CACHE')&&strcmp(g.status,'HOLD')&&strcmp(g.error_id,'MATLAB:undefinedVarOrClass')&&contains(g.error,'casadi.solve'));
assert(isequaln(t004_io('readjson',fullfile(stage,'source_pre.json')),t004_io('readjson',fullfile(stage,'source_post.json'))));
end

function result=n0_fast_entry(repo,head,mainHead,manifestSHA,token,zipPath,casRoot)
% Exact-source one-use FAST benchmark; no Q12/Q3 or trajectory routes.
assert(strcmp(token,'SA_T004_FAST_A_BENCH_GO')&&~isempty(regexp(head,'^[0-9a-f]{40}$','once'))&&~isempty(regexp(mainHead,'^[0-9a-f]{40}$','once')),'FAST:Held','Await distinct exact SA release');
root='D:\dktn\Results\T004'; folder=fullfile(root,'FAST_A');
assert(isfolder(root)&&strcmpi(char(java.io.File(root).getCanonicalPath()),root));
if ~isfolder(folder), assert(java.io.File(folder).mkdir()); end
assert(strcmpi(char(java.io.File(folder).getCanonicalPath()),folder));
out=fullfile(folder,['bench_' char(java.util.UUID.randomUUID())]); assert(java.io.File(out).mkdir());
marker=fullfile(folder,['CONSUMED_FAST_A_BENCH_' head '.marker']);
originalPath=path; originalCwd=pwd; restore=onCleanup(@()restoreSession(originalPath,originalCwd));
handles=sort(fopen('all'));
rec=struct('backend','N0_FAST_A_AD_SQP_V1','head',head,'main',mainHead,'token',token,'status','STOP_NOT_INVOKED','retry_count',0,'consumed',false,'function_called',false,'function_returned',false,'marker',marker,'attempt',out,'utc_start',utc(),'local_start',char(datetime('now','TimeZone','local')),'matlab',version,'os',system_dependent('getos'),'pid',feature('getpid'),'initial_cwd',pwd,'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','handles_before',handles);
lt=datetime('now','TimeZone','local'); rec.timezone=char(lt.TimeZone); rec.utc_offset=char(tzoffset(lt));
diary(fullfile(out,'preflight.log')); diary on; lastwarn('');
ready=false; safe=false; integrity=false;
try
 assert(ispc&&strcmp(computer('arch'),'win64')&&strcmp(version('-release'),'2023b')&&contains(version,'23.2.0.2515942')&&usejava('jvm')&&license('test','Optimization_Toolbox'));
 assert(~any(rec.pid==[23672 9880]),'FAST:FreshSession','Fresh independent MATLAB process required');
 assert(isempty(dir(fullfile(folder,'CONSUMED_*.marker'))),'FAST:Consumed','Existing FAST authorization marker');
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
 for j=1:numel(sm.preserved)
  e=sm.preserved(j); k=find(cellfun(@(z)strcmp(z.path,e.path),pre)); assert(isscalar(k)&&strcmp(pre{k}.blob,e.blob)&&strcmp(git(sprintf('git rev-parse "%s:%s"',sm.parent,e.path)),e.blob));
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
 arities=[7 3 2 4 5 4 9 6 5 5 4 3 -2]; rec.parser=cell(numel(names),1);
 for j=1:numel(names)
  k=find(cellfun(@(z)endsWith(z.path,['/' names{j} '.m']),pre)); assert(isscalar(k));
  expected=fullfile(repo,strrep(pre{k}.path,'/','\')); w=which(names{j});
  assert(strcmpi(w,expected)&&nargin(names{j})==arities(j),'FAST:Parser','Wrong path or arity %s',names{j});
  rec.parser{j}=struct('function',names{j},'path',w,'nargin',arities(j));
 end
 depPath=fullfile(repo,'Results','T004','FAST_A','DEPENDENCY_MANIFEST.json'); fixPath=fullfile(repo,'Results','T004','FAST_A','FIXTURE_MANIFEST.json');
 dep=t004_io('readjson',depPath); fixture=t004_io('readjson',fixPath);
 % Require actual accepted Q3 archives and dispositions unchanged; never rerun original solver.
 q3=fullfile(root,'Q3','preflight_b1f4d34f-1193-40a3-9b5e-169dfe4de22c');
 outer=fullfile(root,'Q34_R1_Q3_outer_38b9a0f6-a863-4f21-a411-317bd589971c');
 pins={ [q3 '.zip'],'8055f297f7d961298682bb287ee3c99ba5c66b8acda1f120b8b727a4b1ce5e0d'; [q3 '_final_disposition.json'],'1bac13000be4c5e280af2a71fc024f18b88d24135c926d1b56351a25847497dc'; fullfile(q3,'terminal.json'),'c77b5ca895700479adbf05f89fc334ee67f72f31296c0189aeab892d8e848089'; [outer '.zip'],'2f6c091fcfb3ba749c32f27eb96c423bdc34f0b3448bd1842047089527227f04'; [outer '_final_disposition.json'],'1b7f6d7ae5c8cc5943dd73f9a4becfe6bd72d2f702a88c9af62c29edc66a7a44'; fullfile(outer,'terminal.json'),'21a39691449688bcde08ed44d368d8933ac3bcf0681fa531210f13f0af9412fb'; fullfile(q3,'source_pre.json'),'9c4605cc7a15afeb92640baeed95c78f6b75b30b559054efae76d06ee88d3868'; fullfile(q3,'single_solve.mat'),'dd886f1e8f00707b3bc5e49ee41140c0c3ec5d2623e47d64b1fa3c4d21450722'};
 rec.q3_pins=cell(size(pins,1),1);
 for j=1:size(pins,1), q=t004_io('hash',pins{j,1}); assert(strcmp(q.sha256,pins{j,2}),'FAST:Q3Pin','Q3 evidence mismatch'); rec.q3_pins{j}=q; end
 qd=t004_io('readjson',pins{2,1}); qt=t004_io('readjson',pins{3,1}); ot=t004_io('readjson',pins{6,1});
 assert(strcmp(qd.status,'RECORDED_PENDING_SA')&&qd.archive_ok&&qd.integrity&&qd.shared_safe&&qd.consumed&&isequaln(ot.stage,qd)&&strcmp(qt.head,sm.parent)&&qt.pid==9880&&qt.consumed&&qt.marker_present&&qt.function_called&&qt.function_returned&&qt.retry_count==0);
 for cl={'Q1_REMAINDER_R1','Q2_R1','Q3'}
  d=dir(fullfile(root,cl{1},'CONSUMED_*.marker')); assert(isscalar(d));
  old='124eca1d0f7cd8fe4d0e02716b4b36c4dfe2ce06'; if strcmp(cl{1},'Q3'), old=sm.parent; end
  assert(strcmp(d.name,['CONSUMED_' cl{1} '_' old '.marker'])&&d.bytes==0);
 end
 a=load(pins{8,1},'payload'); stored=a.payload;
 assert(isequal(size(stored.z),[80 1])&&stored.accepted&&stored.verification.accepted&&all(isfinite(stored.z))&&all(abs(stored.z)<=60));
 % API and package verification before marker; no automatic install.
 rec.dependency=n0_fast_dependency(zipPath,casRoot,dep);
 assert(strcmpi(which('fmincon'),fullfile(matlabroot,'toolbox','optim','optim','fmincon.m'))||startsWith(lower(which('fmincon')),lower(matlabroot)),'FAST:Toolbox','Unexpected fmincon');
 rec.fmincon=which('fmincon'); rec.optimization=ver('optim');
 t004_io('json',fullfile(out,'dependency_receipt.json'),rec.dependency);
 t004_io('json',fullfile(out,'source_pre.json'),pre);
 rec.attestation=input('Fresh process, no competing heavy MATLAB, unused FAST authorization? Type T004_UNUSED_CONFIRMED: ','s');
 assert(strcmp(rec.attestation,'T004_UNUSED_CONFIRMED'),'FAST:Attestation','Admission not confirmed');
 [~,mem]=memory; assert(mem.PhysicalMemory.Available>=2*2^30&&double(java.io.File(folder).getUsableSpace())>=2e9);
 checkRefs(git('git ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'),mainHead,head);
 assert(isempty(dir(fullfile(folder,'CONSUMED_*.marker')))&&isequal(handles,sort(fopen('all'))));
 [w,wi]=lastwarn; assert(isempty(w)&&isempty(wi));
 rec.status='PREFLIGHT_PASS'; ready=true; safe=true;
catch E
 rec.error_id=E.identifier; rec.error=getReport(E,'extended','hyperlinks','off'); rec.stack=E.stack; disp(rec.error);
end
fprintf('FAST_PREFLIGHT=%s\n',rec.status); diary off;
[rec.preflight_warning,rec.preflight_warning_id]=lastwarn;
rec.preflight_warning_lines=regexp(fileread(fullfile(out,'preflight.log')),'(?mi)^\s*warning\s*:.*$','match');
if ~isempty(rec.preflight_warning)||~isempty(rec.preflight_warning_id)||~isempty(rec.preflight_warning_lines)||~isequal(handles,sort(fopen('all'))), ready=false; safe=false; end
if ~ready, rec.status='STOP_NOT_INVOKED'; end
t004_io('json',fullfile(out,'preflight.json'),rec);
if ready
 try
  assert(java.io.File(marker).createNewFile(),'FAST:Consumed','Authorization already consumed');
  rec.consumed=true; rec.status='STARTED'; t004_io('json',fullfile(out,'STARTED.json'),rec);
  diary(fullfile(out,'runtime.log')); diary on; lastwarn(''); fprintf('===== FAST-A BOUNDED BENCHMARK =====\n');
  rec.function_called=true; t004_io('json',fullfile(out,'invocation_started.json'),rec);
  body=n0_fast_benchmark(out,stored,fixture,rec.dependency); rec.function_returned=true;
  rec.status=body.status; rec.actual_fast_solve_calls=body.actual_fast_solve_calls;
  t004_io('json',fullfile(out,'body_terminal.json'),body);
 catch E
  rec.status='FUNCTION_EXCEPTION_HOLD'; rec.error_id=E.identifier; rec.error=getReport(E,'extended','hyperlinks','off'); rec.stack=E.stack; disp(rec.error);
 end
 diary off
 [rec.runtime_warning,rec.runtime_warning_id]=lastwarn;
 rec.runtime_warning_lines={};
 if isfile(fullfile(out,'runtime.log')), rec.runtime_warning_lines=regexp(fileread(fullfile(out,'runtime.log')),'(?mi)^\s*warning\s*:.*$','match'); end
 try
  post=sourceCheck(repo,head); t004_io('json',fullfile(out,'source_post.json'),post);
  assert(isequaln(pre,post)&&isequal(handles,sort(fopen('all'))));
  checkRefs(git('git ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'),mainHead,head);
  for j=1:numel(rec.q3_pins), q=rec.q3_pins{j}; assert(isequaln(t004_io('hash',q.path),q)); end
  assert(isequaln(t004_io('hash',rec.dependency.archive.path),rec.dependency.archive));
  for j=1:numel(rec.dependency.files), q=rec.dependency.files{j}; assert(isequaln(t004_io('hash',q.path),q)); end
  assert(isempty(rec.runtime_warning)&&isempty(rec.runtime_warning_id)&&isempty(rec.runtime_warning_lines));
  integrity=true;
 catch E
  rec.status='INTEGRITY_HOLD'; rec.post_error=getReport(E,'extended','hyperlinks','off'); safe=false;
 end
end
rec.marker_present=isfile(marker); rec.integrity=integrity; rec.handles_after=sort(fopen('all')); rec.utc_end=utc();
terminal=t004_io('json',fullfile(out,'terminal.json'),rec);
result=struct('backend',rec.backend,'head',head,'status',rec.status,'attempt',out,'terminal',terminal,'archive_ok',false,'integrity',integrity,'shared_safe',safe,'consumed',rec.consumed,'retry_count',0);
pack=[out '_packaging.log']; diary(pack); diary on; lastwarn(''); fprintf('===== FAST-A PACKAGING =====\n');
try
 required={'terminal.json','preflight.json','preflight.log'};
 if rec.consumed, required{end+1}='STARTED.json'; end
 if rec.function_called, required=[required {'runtime.log','invocation_started.json','source_pre.json','dependency_receipt.json'}]; end
 if rec.function_returned, required{end+1}='body_terminal.json'; end
 if any(strcmp(rec.status,{'BENCH_RECORDED_PENDING_SA','NUMERICAL_PASS_PRACTICAL_HOLD'}))
  required=[required {'source_post.json','equivalence_ad.mat','cold_solve.mat','warm_solve.mat'}];
  for j=1:4, required{end+1}=sprintf('fixture_%02d_%s.json',j,fixture.groups{j}); end
 end
 result.archive=t004_io('archive',out,[out '.zip'],required); result.sidecar=t004_io('hash',[out '.zip.sha256']);
 assert(strcmp(strtrim(fileread(result.sidecar.path)),result.archive.sha256)); result.archive_ok=true;
 fprintf('ARCHIVE_VERIFIED=%s SHA256=%s\n',result.archive.path,result.archive.sha256);
catch E
 result.status='PACKAGING_HOLD'; result.error=getReport(E,'extended','hyperlinks','off'); result.archive_ok=false; disp(result.error);
end
diary off; result.packaging_log=t004_io('hash',pack);
[result.last_warning,result.last_warning_id]=lastwarn;
result.warning_lines=regexp(fileread(pack),'(?mi)^\s*warning\s*:.*$','match'); result.handles_after=sort(fopen('all'));
if ~isempty(result.last_warning)||~isempty(result.last_warning_id)||~isempty(result.warning_lines)||~isequal(result.handles_after,handles), result.status='PACKAGING_WARNING_OR_OWNERSHIP_HOLD'; result.archive_ok=false; result.shared_safe=false; end
result.disposition_path=[out '_final_disposition.json']; did=t004_io('json',result.disposition_path,result);
try
 assert(isequaln(t004_io('readjson',did.path),jsondecode(jsonencode(result)))&&isequaln(t004_io('hash',did.path),did)&&isequaln(t004_io('hash',terminal.path),terminal)&&isequaln(t004_io('hash',pack),result.packaging_log));
 if result.archive_ok, assert(isequaln(t004_io('hash',result.archive.path),result.archive)&&isequaln(t004_io('hash',result.sidecar.path),result.sidecar)); end
 fprintf('FAST_FINAL=%s CONSUMED=%d EVIDENCE=%s\nPOST_PUBLICATION_SHA=%s\nNO_RETRY\n',result.status,result.consumed,out,did.sha256);
catch E
 t004_io('json',[out '_post_publication_hold.json'],struct('status','POST_PUBLICATION_HOLD','error',getReport(E,'extended','hyperlinks','off'),'disposition',did,'retry_count',0)); rethrow(E)
end
clear restore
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

function [v,traceId]=n0_fast_nlp_native_v1_r3_q0_gate(action,pub,varargin)
% Q0 evidence admission on unchanged exact source. Never invoke decoder
% computation during native R3; reconstruction/receipt verification only.
traceId=[];
switch action
 case 'trace_disposition'
  v=traceDisposition(pub,varargin{:});
 case 'source'
  [v,traceId]=sourceAudit(pub,varargin{:});
 case 'repo'
  [v,traceId]=repoAudit(pub,varargin{:});
 case 'git'
  [v,traceId]=singleGit(pub,varargin{:});
 case 'parser_specs'
  e='Source/experiments/T004/fast/'; c='Source/controllers/nmpc/fast/'; n='n0_fast_nlp_native_v1_r3_';
  paths={[e 'n0_fast_pub.m'],[e 'n0_fast_nlp_native_v1_r1_session.m'],[c 'n0_fast_nlp_native_v1_r2_inventory.m'],[e n 'typed.m'],[e n 'decoder.m'],[e n 'io.m'],[e n 'first.m'],[e n 'schema.m'],[e n 'channel.m'],[e n 'history.m'],[e n 'q0_gate.m'],[e n 'q0_suite.m'],[e n 'q0_verify.m'],[e n 'q0_entry.m']};
  arity=[-2 -2 2 2 -2 -6 4 -2 2 4 -3 3 3 7]; v=cell(14,1);
  for k=1:14, v{k}=struct('path',paths{k},'arity',arity(k)); end
 case 'session_pair'
  v=sessionPair(varargin{1},varargin{2},@n0_fast_nlp_native_v1_r1_session);
 case 'wrapper_rows'
  v=wrapperRows(pub,varargin{1});
 case 'admit'
  repo=varargin{1}; root=varargin{2}; head=varargin{3}; main=varargin{4}; ms=varargin{5}; source=varargin{6}; history=varargin{7}; writer=varargin{8};
  verifiedAdmission={};
  try
  [task,releaseId]=singleGit(pub,repo,['show ' main ':Task/T004.md'],0,'native_q0_release',writer,'git_q0_release.json',@(s)releaseOK(s,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_GO',head,ms));
  verifiedAdmission{end+1}=struct('name','git_q0_release.json','id',releaseId);
  sections=regexp(task,'(?m)^## ','split'); task=sections{end};
  % Future separate SA release binds exact accepted Q0 disposition.
  a=line(task,'R3_Q0_ATTEMPT','FAST_Q5B_NLP_NATIVE_V1_R3_Q0_C2_[0-9a-f-]{36}');
  retsha=line(task,'R3_Q0_RETURN_SHA256','[0-9a-f]{64}');
  launchsha=line(task,'R3_Q0_LAUNCHER_SHA256','[0-9a-f]{64}');
  zipsha=line(task,'R3_Q0_ARCHIVE_SHA256','[0-9a-f]{64}');
  pid=str2double(line(task,'R3_Q0_PID','[1-9][0-9]{0,9}'));
  accepted=line(task,'R3_Q0_ACCEPTED','[0-9a-f]{40} [0-9a-f]{64}');
  markerSHA=line(task,'R3_Q0_MARKER_SHA256','[0-9a-f]{64}');
  assert(strcmp(accepted,[head ' ' ms])&&pid~=feature('getpid')&&~any(pid==[23672 9880 13616 4520 21964 22908 6392 19732 7660 2180 12236 11868 10600 2756 13636 17340 23048 9740 16112 7780]));
  folder=fullfile(root,a); assert(strcmpi(char(java.io.File(folder).getCanonicalPath()),folder));
  ret=pub('hash',fullfile(folder,'Q0_RETURN.json')); arc=pub('hash',[folder '.zip']);
  assert(strcmp(ret.sha256,retsha)&&strcmp(arc.sha256,zipsha)&&arc.bytes<=512*2^20);
  lid=pub('hash',fullfile(folder,'LAUNCHER_RETURN.json')); assert(strcmp(lid.sha256,launchsha));
  lr=pub('readjson',lid.path); assert(strcmp(lr.status,'Q0_RECORDED_PENDING_SA')&&lr.entry_called&&lr.entry_returned&&lr.retry_count==0&&lr.pid==pid&&strcmp(lr.head,head)&&strcmp(lr.manifest_sha256,ms)&&isequaln(lr.result.return_receipt,ret)&&isequaln(lr.result.archive,arc));
  assert(isequaln(pub('hash',lr.return_session.path),lr.return_session));
  q=pub('readjson',ret.path); assert(strcmp(q.status,'Q0_RECORDED_PENDING_SA')&&q.postpublication_checks_completed&&q.cleanup_pass&&q.identity_pass&&q.pid==pid&&strcmp(q.head,head)&&strcmp(q.manifest_sha256,ms)&&strcmp(q.token,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_C2_GO')&&q.consumed&&q.retry_count==0&&isequaln(q.archive,arc));
  result=q.result; assert(strcmpi(result.path,fullfile(folder,'Q0_RESULT.json'))&&isequaln(pub('hash',result.path),result));
  rr=pub('readjson',result.path);
  assert(strcmp(rr.status,q.status)&&rr.pid==pid&&strcmp(rr.head,head)&&strcmp(rr.manifest_sha256,ms)&&rr.actual_casadi_calls==0&&rr.actual_graph_calls==0&&rr.actual_optimizer_calls==0&&rr.actual_trajectories==0&&rr.truth_access==0&&rr.candidate_application==0&&rr.cleanup_pass&&rr.identity_pass&&strcmp(rr.matlab,version)&&strcmp(rr.os,system_dependent('getos')));
  mark=rr.marker; assert(strcmpi(mark.path,fullfile(root,'FAST_A',['CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_C2_' head '.marker']))&&mark.bytes==0&&mark.crc32==0&&strcmp(mark.sha256,markerSHA)&&strcmp(markerSHA,'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855')&&isequaln(pub('hash',mark.path),mark));
  assert(isequaln(rr.marker,q.marker));
  assert(strcmpi(rr.suite.path,fullfile(folder,'stage','Q0_SUITE.json')));
  s=n0_fast_nlp_native_v1_r3_q0_verify(pub,rr.suite,source);
  assert(s.total_count==67&&strcmp(rr.repo,repo)&&strcmp(lr.repo,repo)&&strcmp(rr.attempt,folder)&&strcmp(lr.attempt,folder)&&rr.consumed&&rr.retry_count==0&&strcmp(rr.token,q.token)&&strcmp(lr.token,q.token)&&strcmp(lr.main,rr.main));
  assert(strcmp(lr.base,'27bcc301306c739b820d8e043ab08e3ad59980da')&&strcmp(rr.main,lr.main)&&~isempty(regexp(rr.main,'^[0-9a-f]{40}$','once')));
  [~,ancestorId]=singleGit(pub,repo,['merge-base --is-ancestor ' rr.main ' ' main],0,'q0_release_ancestor',writer,'git_q0_ancestor.json',@(s)isempty(s));
  verifiedAdmission{end+1}=struct('name','git_q0_ancestor.json','id',ancestorId);
  [~,historicalReleaseId]=singleGit(pub,repo,['show ' rr.main ':Task/T004.md'],0,'q0_exact_historical_release',writer,'git_q0_historical_release.json',@(s)releaseOK(s,q.token,head,ms));
  verifiedAdmission{end+1}=struct('name','git_q0_historical_release.json','id',historicalReleaseId);
  initial=linked(pub,lr.initial_session,fullfile(folder,'launcher_session_initial.json'));
  launchPre=linked(pub,lr.preflight,fullfile(folder,'launcher_preflight.json'));
  launchIntent=linked(pub,lr.entry_intent,fullfile(folder,'launcher_entry_intent.json'));
  restored=linked(pub,lr.return_session,fullfile(folder,'launcher_session_return.json'));
  assert(strcmp(launchPre.status,'PREFLIGHT_PASS')&&~launchPre.entry_called&&~launchPre.entry_returned&&launchIntent.entry_called&&~launchIntent.entry_returned&&isequaln(launchIntent.preflight,lr.preflight));
  for k={'head','base','main','token','repo','attempt','manifest_sha256','pid','matlab','os','initial_source','initial_session','git_checks'}
   f=k{1}; assert(isequaln(launchPre.(f),lr.(f))&&isequaln(launchIntent.(f),lr.(f)));
  end
  lc=rows(lr.git_checks); assert(ismember(numel(lc),[116 119])&&all(cellfun(@(x)x.pass&&x.rc==x.expected_rc,lc)),'R3:LauncherGitTrace','Launcher Git trace incomplete');
  li=cellfun(@(x)x.id,lc,'UniformOutput',false); assert(numel(unique(li))==numel(li)&&all(ismember({'head','parent_1','parent_2','parent_3','parent_4','parent_5','parent_6','parent_7','parent_8','detached','clean','origin','autocrlf','remote_refs','fetch','release'},li)));
  chain={head,'0355b0fbe66411a3e336d976f7038124620acd85','64e0e128cd7e146b05de41792f5927cfc88bc239','c1f519ca6d59800b4b00200b3e6180d916e40874','081b151b09b8a3d42114dcbdb08bfeddebfbb76a','b690407436a6d24928c5b69154df4a78d57620d1','f500612bc90d567fc8cd9ac90c602db432c18f21','6224c2873bf12e767a100e30796ea814fa6ab3f6','27bcc301306c739b820d8e043ab08e3ad59980da'};
  for j=1:8
   ix=find(strcmp(li,sprintf('parent_%d',j))); assert(isscalar(ix)&&strcmp(lc{ix}.parsed,[chain{j} ' ' chain{j+1}]));
  end
  session=linked(pub,rr.session_initial,fullfile(folder,'stage','session_initial.json'));
  after=linked(pub,rr.session_restored,fullfile(folder,'stage','session_restored.json'));
  sessionFn=@n0_fast_nlp_native_v1_r1_session;
  sh=functions(sessionFn); assert(strcmpi(sh.file,fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r1_session.m')));
  assert(sessionPair(initial,session,sessionFn)&&sessionPair(initial,restored,sessionFn)&&sessionPair(initial,after,sessionFn),'R3:Q0SessionProof','Q0 semantic session mismatch');
  p1=linked(pub,rr.source_pre,fullfile(folder,'stage','source_pre.json')); p2=linked(pub,rr.source_post,fullfile(folder,'stage','source_post.json'));
  gt1=linked(pub,rr.git_pre,fullfile(folder,'stage','git_source_pre.json')); gt2=linked(pub,rr.git_post,fullfile(folder,'stage','git_source_post.json'));
  assertTrace(gt1,head); assertTrace(gt2,head); assert(isequaln(gt1,gt2)&&strcmp(rr.git_pre.sha256,rr.git_post.sha256));
  h1=linked(pub,rr.history_pre,fullfile(folder,'stage','history_pre.json')); h2=linked(pub,rr.history_post,fullfile(folder,'stage','history_post.json'));
  ht1=linked(pub,rr.history_trace_pre,fullfile(folder,'stage','history_trace_pre.json')); ht2=linked(pub,rr.history_trace_post,fullfile(folder,'stage','history_trace_post.json'));
  assertHistoryTrace(ht1); assertHistoryTrace(ht2);
  assert(isequaln(ht1,ht2)&&strcmp(rr.history_trace_pre.sha256,rr.history_trace_post.sha256)&&rr.history_trace_pre.bytes<=2^20&&rr.history_trace_pre.bytes==history.history_trace.bytes&&strcmp(rr.history_trace_pre.sha256,history.history_trace.sha256)&&rr.history_trace_pre.crc32==history.history_trace.crc32);
  [nowSource,inheritSourceId]=n0_fast_nlp_native_v1_r3_q0_gate('source',pub,repo,head,main,ms,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_GO',history,writer,'git_q0_inherited_source.json');
  verifiedAdmission{end+1}=struct('name','git_q0_inherited_source.json','id',inheritSourceId);
  assert(isequaln(p1,p2)&&isequaln(p1,jsondecode(jsonencode(nowSource)))&&isequaln(h1,h2)&&isequaln(h1,jsondecode(jsonencode(history)))&&strcmp(rr.source_pre.sha256,rr.source_post.sha256)&&strcmp(rr.history_pre.sha256,rr.history_post.sha256));
  % All50 launcher pins independently compared to the current exact checkout.
  pins=rows(lr.initial_source); assert(numel(pins)==50); sr=rows(p1); sp=cellfun(@(x)x.path,sr,'UniformOutput',false); pinNames=cell(50,1);
  for k=1:50
   a=pins{k}; pinNames{k}=a.path; j=find(strcmp(sp,a.path)); assert(isscalar(j)); b=sr{j}; assert(strcmp(a.blob,b.blob)&&strcmp(a.sha256,b.identity.sha256)&&a.bytes==b.identity.bytes);
  end
  assert(numel(unique(pinNames))==50);
  % Exact 30 inherited launcher paths in original R2 launcher order.
  oldNames={'Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_ledger.m','Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_oracle.m','Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_guard.m','Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_cache.m','Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_build.m','Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_reconcile.m','Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_hessian.m','Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_status.m','Source/experiments/T004/fast/n0_fast_nlp_native_v1_invoke.m','Source/experiments/T004/fast/n0_fast_nlp_native_v1_qualify.m','Source/experiments/T004/fast/n0_fast_nlp_native_v1_offline_run.m','Source/experiments/T004/fast/n0_fast_nlp_native_v1_offline_entry.m','Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_READINESS.md','Source/experiments/T004/fast/n0_fast_pub.m','Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_MANIFEST.json','Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_r1_inventory.m','Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_r1_build.m','Source/experiments/T004/fast/n0_fast_nlp_native_v1_r1_session.m','Source/experiments/T004/fast/n0_fast_nlp_native_v1_r1_qualify.m','Source/experiments/T004/fast/n0_fast_nlp_native_v1_r1_offline_run.m','Source/experiments/T004/fast/n0_fast_nlp_native_v1_r1_offline_entry.m','Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_R1_READINESS.md','Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_R1_MANIFEST.json','Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_r2_inventory.m','Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_r2_build.m','Source/experiments/T004/fast/n0_fast_nlp_native_v1_r2_qualify.m','Source/experiments/T004/fast/n0_fast_nlp_native_v1_r2_offline_run.m','Source/experiments/T004/fast/n0_fast_nlp_native_v1_r2_offline_entry.m','Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_R2_READINESS.md','Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_R2_MANIFEST.json'};
  assert(isequal(pinNames(1:30),oldNames(:)));
  mf=pub('readjson',fullfile(repo,'Results','T004','FAST_A','FAST_Q5B_NLP_NATIVE_V1_R3_MANIFEST.json'));
  assert(isequal(pinNames(31:50),[cellfun(@(x)x.path,rows(mf.added),'UniformOutput',false);{mf.self_excluded}]));
  specs=n0_fast_nlp_native_v1_r3_q0_gate('parser_specs',pub); parser=rows(linked(pub,rr.parser,fullfile(folder,'stage','q0_parser.json')));
  assert(numel(parser)==14);
  for k=1:14
   a=parser{k}; p=fullfile(repo,strrep(specs{k}.path,'/','\')); [~,nm]=fileparts(p); assert(a.id==k&&strcmp(a.name,nm)&&strcmpi(a.path,p)&&a.arity==specs{k}.arity&&a.pass&&isequaln(pub('hash',p),a.identity));
  end
  wa=linked(pub,rr.wrapper_audit,fullfile(folder,'stage','wrapper_readonly.json')); wr=rows(wa.rows); expected=wrapperRows(pub,history); unresolved=0;
  assert(wa.count==10&&numel(wr)==10&&~wa.actual_api_called&&~wa.actual_return_types_verified&&strcmp(wa.host_binding,'UNVERIFIED_NATIVE_RUNTIME'));
  for k=1:10
   a=linked(pub,wr{k},fullfile(folder,'stage',sprintf('wrapper_%02d.json',k))); assert(isequaln(a,jsondecode(jsonencode(expected{k}))));
   unresolved=unresolved+a.unresolved_selectors;
  end
  assert(wa.unresolved_selectors==unresolved);
  % Explicit SA disposition for unresolved read-only signatures. No claim
  % that matching source signatures establish actual MATLAB API behavior.
  if unresolved>0
   decision=line(task,'R3_Q0_WRAPPER_DISPOSITION','[0-9a-f]{64} HOST_ONLY_UNCERTAINTIES_ACCEPTED');
   assert(strcmp(decision,[rr.wrapper_audit.sha256 ' HOST_ONLY_UNCERTAINTIES_ACCEPTED']));
  end
  started=pub('readjson',fullfile(folder,'stage','STARTED.json'));
  assert(strcmp(started.status,'STARTED')&&started.consumed&&isequaln(started.marker,mark)&&strcmp(started.head,head)&&started.pid==pid&&strcmp(started.manifest_sha256,ms)&&isequaln(started.parser,rr.parser)&&isequaln(started.wrapper_audit,rr.wrapper_audit)&&isequaln(started.git_pre,rr.git_pre)&&isequaln(started.history_trace_pre,rr.history_trace_pre));
  term=linked(pub,rr.stage_terminal,fullfile(folder,'stage','terminal.json'));
  ot=linked(pub,rr.outer_terminal,fullfile(folder,'outer','terminal.json'));
  assert(isequaln(term,rmfield(rr,{'resources_final','stage_archive','outer_archive','stage_terminal','outer_terminal'}))&&strcmp(ot.status,q.status)&&ot.cleanup_pass&&ot.identity_pass&&isequaln(ot.stage_terminal,rr.stage_terminal)&&isequaln(ot.stage_archive,rr.stage_archive));
  resources(pub,fullfile(folder,'stage'),rr.resources,rr.resources_final);
  assert(strcmpi(rr.stage_archive.path,fullfile(folder,'stage.zip'))&&strcmpi(rr.outer_archive.path,fullfile(folder,'outer.zip')));
  verifyArchive(pub,fullfile(folder,'stage'),rr.stage_archive,28*2^20);
  verifyArchive(pub,fullfile(folder,'outer'),rr.outer_archive,3*2^20);
  verifyArchive(pub,fullfile(folder,'bundle'),arc,40*2^20);
  copies={result,rr.stage_archive,rr.outer_archive,pub('hash',[rr.stage_archive.path '.sha256']),pub('hash',[rr.outer_archive.path '.sha256']),lr.initial_session,lr.preflight,lr.entry_intent};
  expectedNames=cell(8,1);
  for k=1:8
   a=copies{k}; [~,bn,ext]=fileparts(a.path); expectedNames{k}=[bn ext]; b=pub('hash',fullfile(folder,'bundle',expectedNames{k})); assert(same(a,b));
  end
  d=dir(fullfile(folder,'bundle','*')); d=d(~ismember({d.name},{'.','..'})); assert(~any([d.isdir])&&isequal(sort({d.name}'),sort([expectedNames;{'archive_manifest.json'}])));
  inv=inventory(pub,folder,arc,mark);
  v=struct('accepted',true,'decoder_count',24,'total_count',67,'replay',0,'pid',pid,'result',result,'return_receipt',ret,'launcher_return',lid,'archive',arc,'marker',mark,'decoder',s.decoder,'suite',rr.suite,'parser',rr.parser,'wrapper_audit',rr.wrapper_audit,'unresolved_selectors',unresolved,'identity_inventory',inv,'git_admission_traces',{{releaseId,ancestorId,historicalReleaseId,inheritSourceId}});
  catch E
   % Completed subtraces are no longer lost if vq is never assigned.
   % Only producer-returned, readback-verified links enter this in-memory list.
   for j=1:numel(verifiedAdmission)
    a=verifiedAdmission{j};
    try
     E=addCause(E,MException('R3:TracePassIdentity','%s|%s|%d',a.name,a.id.sha256,a.id.bytes));
    catch W
     % Do not replace the original admission exception if tagging fails.
     try, E=addCause(E,W); catch, end
    end
   end
   rethrow(E)
  end
 case 'recheck'
  v=varargin{1}; assert(isequaln(inventory(pub,fileparts(v.result.path),v.archive,v.marker),v.identity_inventory),'R3:Q0Mutation','Complete Q0 immutable inventory changed');
 otherwise, error('R3:Q0Gate','Unknown action');
end
end
function v=line(t,k,re)
x=regexp(t,['(?m)^' k ' (' re ')\r?$'],'tokens'); assert(numel(x)==1,'R3:Q0Release','Missing or ambiguous Q0 acceptance pin: %s',k); v=x{1}{1};
end
function v=rows(v), if isstruct(v), v=num2cell(v); end; assert(iscell(v)); v=v(:); end
function [v,id]=sourceAudit(pub,repo,head,main,ms,token,old,writer,name)
% One bounded trace per source pass, outside immutable source rows.
t=gitTrace(pub,repo,writer,name,2^20);
try
 base='27bcc301306c739b820d8e043ab08e3ad59980da';
 repoChecks(t,head,main,base,token,ms);
 t.scope('source:L7');
 mp='Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_R3_MANIFEST.json'; mid=pub('hash',fullfile(repo,strrep(mp,'/','\')));
 t.scope('source:L8');
 t.check('manifest_sha256',strcmp(mid.sha256,ms));
 t.scope('source:L9');
 sm=pub('readjson',mid.path);
 t.scope('source:L10');
 t.check('manifest_contract',strcmp(sm.parent,base)&&strcmp(sm.correction_parent,'0355b0fbe66411a3e336d976f7038124620acd85')&&strcmp(sm.self_excluded,mp)&&strcmp(sm.runtime,'PROPOSED_HELD')&&strcmp(sm.q0_token,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_C2_GO')&&strcmp(sm.proposed_token,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_GO')&&sm.active_runtime_tokens==0);
 t.scope('source:L11');
 p=rows(sm.preserved); a=rows(sm.added); rr=rows(pub('readjson',old.source_pre.path));
 t.scope('source:L12');
 t.check('manifest_counts',numel(p)==173&&numel(rr)==173&&numel(a)==19&&sm.final_tree_count==193);
 t.scope('source:L13');
 paths=cellstr(splitlines(string(t.run('tracked_paths','ls-files',0))));
 t.scope('source:L14');
 expected=[cellfun(@(x)x.path,p,'UniformOutput',false);cellfun(@(x)x.path,a,'UniformOutput',false);{mp}];
 t.scope('source:L15');
 t.check('tracked_paths_exact',numel(unique(expected))==193&&numel(paths)==193&&isequal(sort(expected(:)),sort(paths(:))));
 t.scope('source:L16');
 oldPaths=cellfun(@(x)x.path,rr,'UniformOutput',false); t.check('historical_unique',numel(unique(oldPaths))==173);
 t.scope('source:L17');
 v=cell(numel(expected),1);
 t.scope('source:L18');
 for k=1:numel(expected)
  t.scope('source:L19');
  n=expected{k}; key=sprintf('source_%03d_',k);
  t.scope('source:L20');
  t.check([key 'path'],~isempty(regexp(n,'^[A-Za-z0-9_. /-]+$','once'))&&~any(strcmp(strsplit(n,'/'),'..')));
  t.scope('source:L21');
  file=fullfile(repo,strrep(n,'/','\')); t.check([key 'canonical'],strcmpi(char(java.io.File(file).getCanonicalPath()),file)&&startsWith(lower(file),[lower(repo) '\']));
  t.scope('source:L22');
  b=t.run([key 'head_blob'],sprintf('rev-parse "HEAD:%s"',n),0);
  t.scope('source:L23');
  h=t.run([key 'disk_blob'],sprintf('hash-object --no-filters -- "%s"',file),0); t.check([key 'disk_match'],strcmp(h,b)); t.scope([key 'raw_hash']); id=pub('hash',file);
  if k<=173
   t.scope('source:L25');
   z=p{k}; j=find(strcmp(oldPaths,n)); t.check([key 'historical_path'],isscalar(j)); t.scope([key 'historical_row']); o=rr{j};
   t.scope('source:L26');
   t.check([key 'historical_identity'],strcmp(b,z.blob)&&strcmp(o.blob,z.blob)&&strcmp(o.mode,z.mode)&&id.bytes==o.identity.bytes&&id.crc32==o.identity.crc32&&strcmp(id.sha256,o.identity.sha256));
   t.scope('source:L27');
   br=t.run([key 'base_tree'],sprintf('ls-tree %s -- "%s"',base,n),0); t.check([key 'base_mode'],startsWith(br,[z.mode ' blob ' b char(9)]));
  elseif k<numel(expected)
   t.scope('source:L29');
   z=a{k-173}; t.check([key 'manifest_member'],strcmp(b,z.blob)&&id.bytes==z.bytes&&strcmp(id.sha256,z.sha256)&&strcmp(z.mode,'100644'));
  else
   t.scope('source:L31');
   z=struct('mode','100644'); t.check([key 'manifest_identity'],isequaln(id,mid));
  end
  t.scope('source:L33');
  ix=t.run([key 'index'],sprintf('ls-files --stage -- "%s"',n),0); t.check([key 'index_mode'],startsWith(ix,[z.mode ' ' b ' 0' char(9)]));
  v{k}=struct('path',n,'blob',b,'mode',z.mode,'identity',id);
 end
catch E
 E=t.failure(E); rethrow(E)
end
id=t.finish(true,'');
try, assertTrace(readTrace(pub,id),head); catch E, E=addCause(E,MException('R3:TraceValidation','%s',name)); rethrow(E); end
end
function [v,id]=repoAudit(pub,repo,head,main,base,token,ms,writer,name)
t=gitTrace(pub,repo,writer,name,2^16);
try, repoChecks(t,head,main,base,token,ms); catch E, E=t.failure(E); rethrow(E); end
v=true; id=t.finish(true,'');
end
function [v,id]=singleGit(pub,repo,cmd,rc,key,writer,name,predicate)
t=gitTrace(pub,repo,writer,name,2^16);
try, v=t.run(key,cmd,rc); t.scope([key '_predicate_evaluate']); t.check([key '_predicate'],predicate(v)); catch E, E=t.failure(E); rethrow(E); end
id=t.finish(true,'');
end
function repoChecks(t,head,main,base,token,ms)
t.scope('repo:L53');
t.check('literal_identities',all(cellfun(@(x)~isempty(regexp(x,'^[0-9a-f]{40}$','once')),{head,main,base}))&&~isempty(regexp(ms,'^[0-9a-f]{64}$','once')));
t.scope('repo:L54');
v=t.run('head','rev-parse HEAD',0); t.check('head_exact',strcmp(v,head));
t.scope('repo:L55');
chain={head,'0355b0fbe66411a3e336d976f7038124620acd85','64e0e128cd7e146b05de41792f5927cfc88bc239','c1f519ca6d59800b4b00200b3e6180d916e40874','081b151b09b8a3d42114dcbdb08bfeddebfbb76a','b690407436a6d24928c5b69154df4a78d57620d1','f500612bc90d567fc8cd9ac90c602db432c18f21','6224c2873bf12e767a100e30796ea814fa6ab3f6',base};
t.scope('repo:L56');
for k=1:8
 t.scope('repo:L57');
 key=sprintf('parent_%d',k); v=t.run(key,['rev-list --parents -n 1 ' chain{k}],0);
 t.scope('repo:L58');
 t.check([key '_exact'],strcmp(v,[chain{k} ' ' chain{k+1}]));
end
t.scope('repo:L60');
v=t.run('clean','status --porcelain --untracked-files=all',0); t.check('clean_exact',isempty(v));
t.scope('repo:L61');
v=t.run('detached','symbolic-ref -q HEAD',1); t.check('detached_exact',isempty(v));
t.scope('repo:L62');
v=t.run('autocrlf','config --local --get core.autocrlf',0); t.check('autocrlf_exact',strcmp(v,'false'));
t.scope('repo:L63');
v=t.run('origin','remote get-url origin',0); t.check('origin_exact',strcmp(v,'https://github.com/nguyenbui5701/Wheeled_Manipulator.git'));
t.scope('repo:L64');
refs={'main','task/t004-nominal-nmpc','task/t004-fast-q5b-fwi-v1','task/t004-fast-q5b-fwi-v2','task/t004-fast-q5b-fwi-v21','task/t004-fast-q5b-fwi-v22','task/t004-fast-q5b-nlp-native-v1','task/t004-fast-q5b-nlp-native-v1-r1','task/t004-fast-q5b-nlp-native-v1-r2','task/t004-fast-q5b-nlp-native-v1-r3'};
t.scope('repo:L65');
shas={main,'2de6f453504660ed0ab4f13ad771290fa78f4569','2f433af1c27670340bc18c3e19a8b1286a313a0f','4910c09184d8502c0d641275c5a62405f5ed19bc','9550d2e49f9746aca70da19856c391badefd9662','d4e6edb0d57ab5ae86c50a4ad46766dc2d7a5029','02aa5e3f1235d204858b68b633f5f34003186bbe','a123d292ff5e8d608ede298bb871219ccfe8b215',base,head};
t.scope('repo:L66');
fullRefs=strcat('refs/heads/',refs);
t.scope('repo:L67');
v=t.run('remote_refs',['ls-remote origin ' strjoin(fullRefs,' ')],0); lines=splitlines(string(v));
t.scope('repo:L68');
for k=1:10, t.check(['ref_' num2str(k)],sum(lines==string([shas{k} char(9) fullRefs{k}]))==1); end
t.scope('repo:L69');
v=t.run('release',['show ' main ':Task/T004.md'],0);
t.scope('repo:L70');
t.check('release_token_exact',releaseOK(v,token,head,ms));
end
function ok=releaseOK(v,token,head,ms)
% Exact complete approval lines, never a substring match to a retired token.
% Only the final Task section can authorize this exact source. Historical
% GO lines remain immutable but cannot be interpreted as active releases.
sections=regexp(v,'(?m)^## ','split'); active=sections{end}; l=splitlines(string(active));
ok=sum(l==string(['GO ONLY ' token]))==1&&sum(l==string(['OWNER_APPROVED_RUNTIME ' token]))==1&&contains(active,head)&&contains(active,ms);
end
function t=gitTrace(pub,repo,writer,name,cap)
events={}; checks={}; closed=false; active='git_start'; lastCompleted=''; failedPredicate='';
t=struct('run',@run,'check',@check,'finish',@finish,'failure',@failure,'scope',@scope);
 function scope(key), active=key; failedPredicate=''; end
 function v=run(key,cmd,want)
  scope([key '_safety']);
  check([key '_safe'],ischar(repo)&&isrow(repo)&&isempty(regexp(repo,'["%&|<>^!\r\n]','once'))&&ischar(cmd)&&isrow(cmd)&&isempty(regexp(cmd,'[%&|<>^!\r\n]','once')));
  scope([key '_system']); [rc,raw]=system(sprintf('git -C "%s" %s 2>&1',repo,cmd)); v=strtrim(raw);
  scope([key '_output_digest']); b=uint8(unicode2native(raw,'UTF-8')); md=java.security.MessageDigest.getInstance('SHA-256');
  if ~isempty(b), md.update(typecast(b(:),'int8')); end
  digest=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[]));
  % Only parsed hashes/known public identities, never raw stderr or task text.
  scope([key '_parse']); parsed=''; if rc==want
   if ~isempty(regexp(v,'^[0-9a-f]{40}( [0-9a-f]{40})?$','once'))||strcmp(v,'false')||strcmp(v,'https://github.com/nguyenbui5701/Wheeled_Manipulator.git'), parsed=v;
   elseif startsWith(cmd,'ls-remote ')&&numel(v)<=4096&&all(~cellfun('isempty',regexp(cellstr(splitlines(string(v))),'^[0-9a-f]{40}\trefs/heads/[A-Za-z0-9/_-]+$','once'))), parsed=v;
   elseif startsWith(cmd,'ls-tree ')||startsWith(cmd,'ls-files --stage '), m=regexp(v,'^[0-9]{6} (blob )?[0-9a-f]{40}( 0)?','match','once'); if ~isempty(m), parsed=m; end
   end
  end
  scope([key '_record']); events{end+1}=struct('id',key,'command',cmd,'rc',rc,'expected_rc',want,'output_bytes',numel(b),'output_sha256',digest,'parsed',parsed,'empty',isempty(v));
  check([key '_rc'],rc==want);
  check([key '_output_bound'],numel(b)<=2^20);
 end
 function check(key,ok)
  scope(['predicate_record:' key]); assert(numel(checks)<5000&&numel(events)<1000,'R3:GitTraceBound','Git trace row bound');
  checks{end+1}=struct('id',key,'pass',logical(ok)); active=['predicate:' key];
  if ~ok, failedPredicate=key; error('R3:GitPredicate','%s',key); end
  lastCompleted=key; scope('between_predicates');
 end
 function id=finish(pass,err)
  operation=active; predicate=failedPredicate; if pass, operation=''; predicate=''; end
  try
   assert(~closed); closed=true;
   x=struct('schema','R3_C2_GIT_TRACE_V2','pass',pass,'error_id',err,'failed_operation',operation,'failed_predicate',predicate,'last_completed_predicate',lastCompleted,'commands',{events},'checks',{checks});
   assert(numel(unicode2native([jsonencode(x,'PrettyPrint',true) newline],'UTF-8'))<=cap,'R3:GitTraceBound','Git trace byte bound');
   id=writer(name,x,cap);
  catch W
   W=addCause(W,MException('R3:TracePublication','%s',name)); rethrow(W)
  end
  try
   assert(isequaln(readTrace(pub,id),jsondecode(jsonencode(x))),'R3:GitTraceReadback','Trace readback differs');
  catch W
   W=addCause(W,MException('R3:TraceValidation','%s',name)); rethrow(W)
  end
 end
 function E=failure(E)
  E=addCause(E,MException('R3:TraceFailure','%s',name));
  try
   fid=finish(false,E.identifier); E=addCause(E,MException('R3:TraceIdentity','%s|%s|%d',name,fid.sha256,fid.bytes));
  catch W
   E=addCause(E,MException('R3:TraceSecondary','%s',name)); E=addCause(E,W);
   fprintf(2,'GIT_PRIMARY=%s GIT_TRACE_SECONDARY=%s\n',E.identifier,W.identifier);
  end
 end
end
function assertTrace(x,head)
assert(strcmp(x.schema,'R3_C2_GIT_TRACE_V2')&&x.pass&&isempty(x.error_id)&&isempty(x.failed_predicate)&&isempty(x.failed_operation)&&~isempty(x.last_completed_predicate));
c=rows(x.commands); k=rows(x.checks); assert(~isempty(c)&&~isempty(k)&&numel(c)<1000&&numel(k)<5000);
assert(all(cellfun(@(r)r.rc==r.expected_rc&&r.output_bytes<=2^20,c))&&all(cellfun(@(r)r.pass,k)));
ids=cellfun(@(r)r.id,c,'UniformOutput',false); assert(all(ismember({'head','parent_1','parent_2','parent_3','parent_4','parent_5','parent_6','parent_7','parent_8','clean','detached','autocrlf','origin','remote_refs','release','tracked_paths'},ids)));
assert(numel(c)==768&&numel(unique(ids))==768&&numel(k)==3645); % 16 repo/list commands + 193*3 + 173 base-tree
chain={head,'0355b0fbe66411a3e336d976f7038124620acd85','64e0e128cd7e146b05de41792f5927cfc88bc239','c1f519ca6d59800b4b00200b3e6180d916e40874','081b151b09b8a3d42114dcbdb08bfeddebfbb76a','b690407436a6d24928c5b69154df4a78d57620d1','f500612bc90d567fc8cd9ac90c602db432c18f21','6224c2873bf12e767a100e30796ea814fa6ab3f6','27bcc301306c739b820d8e043ab08e3ad59980da'};
assert(strcmp(c{1}.id,'head')&&strcmp(c{1}.parsed,head));
for j=1:8
 a=c{j+1}; assert(strcmp(a.id,sprintf('parent_%d',j))&&strcmp(a.command,['rev-list --parents -n 1 ' chain{j}])&&strcmp(a.parsed,[chain{j} ' ' chain{j+1}]));
end
ci=cellfun(@(r)r.id,k,'UniformOutput',false); assert(all(ismember({'head_exact','parent_1_exact','parent_2_exact','parent_3_exact','parent_4_exact','parent_5_exact','parent_6_exact','parent_7_exact','parent_8_exact','clean_exact','detached_exact','autocrlf_exact','origin_exact','release_token_exact','manifest_sha256','manifest_contract','manifest_counts','tracked_paths_exact'},ci)));
end
function assertHistoryTrace(x)
assert(strcmp(x.schema,'R3_C2_HISTORY_TRACE_V2')&&x.pass&&isempty(x.first_error_id)&&isempty(x.failed_predicate)&&isempty(x.failed_operation)&&~isempty(x.last_completed_predicate));
a=rows(x.checks); assert(~isempty(a)&&numel(a)<=1200&&all(cellfun(@(v)v.pass,a)));
ids=cellfun(@(v)v.id,a,'UniformOutput',false);
assert(all(ismember({'Q0_sibling_role','Q0_C1_sibling_role','Q0_marker_absence','Q0_C1_marker_absence','marker_unique','Q0_C1_launcher_session_return','Q0_generated_receipt_pin','Q0_C1_generated_receipt_pin'},ids)));
end
function x=readTrace(pub,id)
assert(isstruct(id)&&isscalar(id)&&ischar(id.path)&&id.bytes<=2^20&&isequaln(pub('hash',id.path),id),'R3:TraceReadbackIdentity','Trace identity mismatch');
x=pub('readjson',id.path); assert(isequaln(pub('hash',id.path),id),'R3:TraceReadbackMutation','Trace mutated during read');
end
function v=traceDisposition(pub,stage,names,E,known)
% Producer provenance is extracted before consulting any on-disk artifact.
% A missing pin and a mismatched pin are different states. Observed bytes
% alone never establish producer verification.
[producer,globalError]=producerPins(E,names);
v={};
for k=1:numel(names)
 name=names{k}; path=fullfile(stage,name);
 failure=tagged(E,'R3:TraceFailure',name); publication=tagged(E,'R3:TracePublication',name); validation=tagged(E,'R3:TraceValidation',name); secondary=tagged(E,'R3:TraceSecondary',name);
 row=struct('name',name,'disposition','NOT_RECORDED','identity',[],'producer_identity',[],'returned_identity',[],'observed_pass',[],'failure_operation','','failed_predicate','','recorded_error_id','','primary_error_id',E.identifier,'secondary_trace_failure',secondary,'inspection_error_id','','provenance_error','');
 try
  % Reconcile pins independently of whether the file exists. Reject a
  % malformed/conflicting producer tag even if disk content would match one.
  row.provenance_error=globalError; assert(isempty(globalError),'R3:ProducerTagInvalid','%s',globalError);
  pin=producer{k}; row.provenance_error=pin.error;
  assert(isempty(pin.error),'R3:ProducerTagInvalid','%s',pin.error); row.producer_identity=pin.identity;
  cap=traceCap(name); returned=returnedPin(known,path,cap); row.returned_identity=returned;
  producerBound=~isempty(pin.identity); returnedBound=~isempty(returned);
  if producerBound&&returnedBound
   assert(strcmp(pin.identity.sha256,returned.sha256)&&pin.identity.bytes==returned.bytes&&strcmp(pin.identity.kind,'PASS'),'R3:ProducerReturnedMismatch','Producer and returned provenance differ');
  end
  verified=producerBound||returnedBound;
  if ~isfile(path)
   if verified
    row.disposition='VALIDATION_FAILURE'; row.inspection_error_id='R3:VerifiedTraceMissing';
   elseif validation
    row.disposition='VALIDATION_FAILURE'; row.inspection_error_id='R3:TraceValidation';
   elseif publication||secondary
    row.disposition='PUBLICATION_FAILURE';
   elseif failure
    row.disposition='PARTIAL_NOT_RECORDED';
   else
    continue % Not reached/no trace evidence; do not invent a result.
   end
  else
   id=pub('hash',path); assert(strcmpi(id.path,path)&&id.bytes<=cap,'R3:ObservedTraceIdentity','Observed trace identity invalid');
   row.identity=id;
   if producerBound
    assert(strcmp(id.sha256,pin.identity.sha256)&&id.bytes==pin.identity.bytes,'R3:ProducerTraceMismatch','Verified producer trace changed');
   end
   if returnedBound
    assert(isequaln(returned,id),'R3:ReturnedTraceMismatch','Returned trace changed');
   end
   x=readTrace(pub,id);
   hist=startsWith(name,'history_trace_');
   if hist
    assert(strcmp(x.schema,'R3_C2_HISTORY_TRACE_V2')); err=x.first_error_id;
   else
    assert(strcmp(x.schema,'R3_C2_GIT_TRACE_V2')); err=x.error_id;
   end
   assert(islogical(x.pass)&&isscalar(x.pass)&&ischar(err)&&ischar(x.failed_operation)&&ischar(x.failed_predicate)&&ischar(x.last_completed_predicate));
   ck=rows(x.checks);
   assert(all(cellfun(@(a)isstruct(a)&&isscalar(a)&&islogical(a.pass)&&isscalar(a.pass)&&ischar(a.id),ck)));
   if x.pass
    assert(isempty(err)&&isempty(x.failed_operation)&&isempty(x.failed_predicate)&&~isempty(ck)&&all(cellfun(@(a)a.pass,ck)));
   else
    assert(~isempty(x.failed_operation));
    bad=ck(cellfun(@(a)~a.pass,ck)); assert(isempty(bad)||(numel(bad)==1&&strcmp(bad{1}.id,x.failed_predicate)));
   end
   row.observed_pass=x.pass; row.recorded_error_id=err; row.failure_operation=x.failed_operation; row.failed_predicate=x.failed_predicate;
   % Returned identities are only produced by successful calls. Failure
   % identity tags are only emitted after the producer's failure readback.
   if verified
    expectedPass=returnedBound||(producerBound&&strcmp(pin.identity.kind,'PASS'));
    assert(x.pass==expectedPass,'R3:TraceProvenanceContent','Verified trace disposition differs');
    if expectedPass
     assert(~failure,'R3:TraceProvenanceContent','PASS producer has failure tag');
    else
     assert(failure&&strcmp(err,E.identifier),'R3:TraceProvenanceContent','FAILED producer does not match primary error');
    end
   end
   if validation
    row.disposition='VALIDATION_FAILURE'; row.inspection_error_id='R3:TraceValidation';
   elseif verified
    if publication
     row.disposition='VALIDATION_FAILURE'; row.inspection_error_id='R3:TraceProvenanceContent';
    elseif x.pass
     row.disposition='PASS';
    else
     row.disposition='FAILED'; % secondary cause remains separately recorded
    end
   elseif publication||secondary
    row.disposition='PUBLICATION_FAILURE';
   elseif x.pass&&failure
    row.disposition='VALIDATION_FAILURE'; row.inspection_error_id='R3:TraceFailureContentMismatch';
   elseif x.pass
    row.disposition='UNVERIFIED_PASS'; % self-consistency is not producer provenance
   else
    row.disposition='PARTIAL_UNATTRIBUTED';
   end
  end
 catch W
  row.disposition='VALIDATION_FAILURE'; row.inspection_error_id=W.identifier;
 end
 v{end+1}=row;
end
end
function cap=traceCap(name)
cap=2^20;
if any(strcmp(name,{'git_native_initial.json','git_native_admission.json','git_q0_release.json','git_q0_ancestor.json','git_q0_historical_release.json'})), cap=2^16; end
end
function [pins,globalError]=producerPins(E,names)
% Unique name-specific claims, parsed independently of observed SHA/bytes.
% Both a failure producer and an intermediate successful admission producer
% may provide a verified claim. Duplicate tags (even identical) are invalid.
pins=cell(size(names)); for j=1:numel(names), pins{j}=struct('identity',[],'error',''); end
globalError=''; queue={E}; cursor=1;
while cursor<=numel(queue)
 if numel(queue)>128, globalError='PRODUCER_CAUSE_BOUND'; return; end
 e=queue{cursor}; cursor=cursor+1;
 if any(strcmp(e.identifier,{'R3:TraceIdentity','R3:TracePassIdentity'}))
  msg=e.message;
  if ~ischar(msg)||~isrow(msg)||isempty(msg)||numel(msg)>200
   globalError='MALFORMED_PRODUCER_TAG'; return
  end
  parts=strsplit(msg,'|','CollapseDelimiters',false);
  if isempty(parts), globalError='MALFORMED_PRODUCER_TAG'; return; end
  ix=find(strcmp(names,parts{1}));
  if ~isscalar(ix)
   globalError='UNKNOWN_PRODUCER_TAG_NAME'; return
  end
  p=pins{ix};
  if ~isempty(p.identity)||~isempty(p.error)
   p.identity=[]; p.error='DUPLICATE_OR_CONFLICTING_PRODUCER_TAG'; pins{ix}=p;
  elseif numel(parts)~=3||numel(parts{2})~=64||isempty(regexp(parts{2},'^[0-9a-f]{64}$','once'))||isempty(regexp(parts{3},'^[1-9][0-9]{0,6}$','once'))
   p.error='MALFORMED_PRODUCER_TAG'; pins{ix}=p;
  else
   nb=str2double(parts{3});
   if ~isfinite(nb)||nb<1||nb>traceCap(names{ix})||~strcmp(parts{3},sprintf('%d',nb))
    p.error='MALFORMED_PRODUCER_BYTES'; pins{ix}=p;
   else
    kind='FAILED'; if strcmp(e.identifier,'R3:TracePassIdentity'), kind='PASS'; end
    p.identity=struct('sha256',parts{2},'bytes',nb,'kind',kind); pins{ix}=p;
   end
  end
 end
 cc=e.cause;
 if numel(queue)+numel(cc)>128, globalError='PRODUCER_CAUSE_BOUND'; return; end
 queue=[queue(:);cc(:)]';
end
end
function a=returnedPin(known,path,cap)
% All matching caller-returned links must agree, not just the first.
a=[];
for k=1:numel(known)
 b=known{k};
 if isstruct(b)&&isscalar(b)&&isfield(b,'path')&&ischar(b.path)&&strcmpi(b.path,path)
  assert(all(isfield(b,{'path','sha256','bytes','crc32'}))&&ischar(b.sha256)&&isrow(b.sha256)&&numel(b.sha256)==64&&~isempty(regexp(b.sha256,'^[0-9a-f]{64}$','once'))&&isnumeric(b.bytes)&&isscalar(b.bytes)&&isreal(b.bytes)&&isfinite(b.bytes)&&b.bytes>=1&&b.bytes<=cap&&fix(b.bytes)==b.bytes&&isnumeric(b.crc32)&&isscalar(b.crc32)&&isreal(b.crc32)&&isfinite(b.crc32)&&b.crc32>=0&&b.crc32<=2^32-1&&fix(b.crc32)==b.crc32,'R3:ReturnedTraceIdentity','Malformed returned trace identity');
  if isempty(a), a=b; else, assert(isequaln(a,b),'R3:ReturnedTraceIdentity','Conflicting returned links'); end
 end
end
end
function ok=tagged(E,id,name)
ok=false; queue={E}; cursor=1;
while cursor<=numel(queue)
 e=queue{cursor}; cursor=cursor+1;
 if strcmp(e.identifier,id)&&strcmp(e.message,name), ok=true; return; end
 cc=e.cause; if numel(queue)+numel(cc)>128, return; end
 queue=[queue(:);cc(:)]';
end
end
function b=readMember(z,e,n)
assert(n>=0&&n<=64*2^20); ch=java.nio.channels.Channels.newChannel(z.getInputStream(e)); own=onCleanup(@()ch.close());
buf=java.nio.ByteBuffer.allocate(65536); b=zeros(n,1,'uint8'); pos=0;
while true
 k=ch.read(buf); if k<0, break; end
 assert(k>0&&pos+k<=n); x=typecast(buf.array(),'uint8'); b(pos+(1:k))=x(1:k); pos=pos+k; buf.clear();
end
assert(pos==n); clear own
end
function v=linked(pub,id,path)
assert(strcmpi(id.path,path)&&isequaln(pub('hash',path),id)); v=pub('readjson',path);
end
function ok=freshSession(s)
ok=s.absent&&s.residency_paths_valid&&s.capture_warning_unchanged&&isempty(s.inmem_m)&&isempty(s.inmem_mex)&&isempty(s.inmem_class)&&isempty(s.warning)&&isempty(s.warning_id)&&isempty(s.handles)&&strcmp(s.diary,'off')&&~s.unload_verified;
end
function v=wrapperRows(pub,h)
d=rows(pub('readjson',h.proof_pre{3}.path)); dp=cellfun(@(x)x.path,d,'UniformOutput',false);
names={'Function.m','Sparsity.m','Callback.m','DM.m','MX.m','nlpsol.m','CasadiMeta.m','has_nlpsol.m','SharedObject.m','casadiMEX.mexw64'};
selectors={{'get_function','name_in','name_out','class_name','mx_in','stats','n_in','n_out','sparsity_in','sparsity_out','call'},{'is_equal','size1','size2','nnz','upper','dense','is_triu'},{'Callback','construct','eval','get_n_in','get_n_out','get_name_in','get_name_out','get_sparsity_in','get_sparsity_out'},{'DM','full','sparsity'},{'MX','sym','sparsity'},{'nlpsol'},{'version'},{'has_nlpsol'},{'class_name','name'},{}};
v=cell(10,1);
for k=1:10
 name=names{k}; idx=find(endsWith(dp,['\' name],'IgnoreCase',true)); assert(isscalar(idx),'R3:WrapperInventory','Missing/ambiguous pinned wrapper');
 id=pub('hash',dp{idx}); assert(isequaln(id,d{idx})); ss=selectors{k}; items=cell(numel(ss),1); unresolved=0;
 row=struct('id',k,'name',name,'identity',id,'actual_api_called',false,'actual_return_types_verified',false,'selector_results',{{}},'unresolved_selectors',0,'classification','READ_ONLY_SIGNATURES','complete',false);
 if endsWith(name,'.m')
  assert(id.bytes<=2^20); lines=splitlines(string(fileread(id.path)));
  for j=1:numel(ss)
   pat=['^\s*function\b.*\b' ss{j} '\s*\(']; ix=find(~cellfun(@isempty,regexp(cellstr(lines),pat,'once')));
   z=struct('selector',ss{j},'match_count',numel(ix),'disposition','MATCHED','signatures',{{}});
   if isempty(ix), z.disposition='UNRESOLVED_NO_LOCAL_SIGNATURE';
   elseif numel(ix)>8||any(strlength(lines(ix))>512), z.disposition='UNRESOLVED_BOUNDED';
   else
    sig=cell(numel(ix),1); for i=1:numel(ix), sig{i}=struct('line',ix(i),'text',char(lines(ix(i)))); end; z.signatures=sig;
   end
   if ~strcmp(z.disposition,'MATCHED'), unresolved=unresolved+1; end; items{j}=z;
  end
  row.complete=unresolved==0;
 else, row.classification='BINARY_IDENTITY_ONLY_MEX_NOT_LOADED'; end
 row.selector_results=items; row.unresolved_selectors=unresolved; v{k}=row;
end
end
function resources(pub,stage,pre,fin)
assert(fin.json_attempts==139&&fin.mat_attempts==12&&fin.log_attempts==4&&fin.overflow_count==1&&fin.retained_count==138&&fin.temporary_count==0&&fin.stage_cap==24*2^20&&fin.manifest_reserved_bytes==2^18);
assert(pre.json_attempts==138&&pre.retained_count==137&&pre.mat_attempts==12&&pre.log_attempts==4&&pre.overflow_count==1&&pre.temporary_count==0);
ev=rows(fin.events); pev=rows(pre.events); assert(numel(ev)==155&&numel(pev)==154&&isequaln(ev(1:154),pev));
assert(strcmp(ev{end}.name,'terminal.json')&&strcmp(ev{end}.kind,'json')&&strcmp(ev{end}.status,'WRITTEN'));
names={}; rejected={}; kinds=cell(numel(ev),1); overflow=0;
for k=1:numel(ev)
 a=ev{k}; kinds{k}=a.kind; assert(any(strcmp(a.kind,{'json','frozen','mat','log'}))&&~isempty(regexp(a.name,'^[A-Za-z0-9_.-]+$','once')));
 if strcmp(a.status,'WRITTEN'), assert(isempty(a.error)); names{end+1}=a.name;
 else
  assert(strcmp(a.status,'REJECTED')&&~isempty(a.error)); rejected{end+1}=a.name;
  if strcmp(a.kind,'log')&&strcmp(a.error,'NATIVE:TranscriptBound'), names{end+1}=[a.name '_overflow.json']; overflow=overflow+1; end
 end
end
assert(sum(ismember(kinds,{'json','frozen'}))==139&&sum(strcmp(kinds,'mat'))==12&&sum(strcmp(kinds,'log'))==4&&overflow==1&&numel(rejected)==18&&numel(names)==138&&numel(unique(names))==138);
bad=cell(18,1); k=0;
for j=1:6, k=k+1; bad{k}=sprintf('Q0_J%02d_pub_bad.json',j); k=k+1; bad{k}=sprintf('Q0_J%02d_bad.json',j); end
bad(13:18)={'Q0_J07_overflow.json';'Q0_M02_overflow.mat';'Q0_L02.log';'Q0_F01_existing.json';'Q0_F02_fatal.json';'Q0_F03_raw.mat'};
assert(isequal(sort(rejected(:)),sort(bad)));
assert(isequal(sort(names(:)),sort(cellstr(string(fin.retained_names(:)))))&&isequal(sort(setdiff(names,{'terminal.json'})'),sort(cellstr(string(pre.retained_names(:))))));
d=dir(fullfile(stage,'*')); d=d(~ismember({d.name},{'.','..'})); assert(~any([d.isdir])&&numel(d)==139&&isequal(sort({d.name}'),sort([names(:);{'archive_manifest.json'}]))&&~any(endsWith({d.name},{'.partial','.work.mat','.partial.zip'})));
mf=pub('hash',fullfile(stage,'archive_manifest.json')); tr=pub('hash',fullfile(stage,'terminal.json'));
assert(mf.bytes<=2^18&&sum([d.bytes])<=24*2^20&&sum([d.bytes])-mf.bytes==fin.retained_bytes&&fin.retained_bytes-tr.bytes==pre.retained_bytes);
end
function verifyArchive(pub,folder,id,cap)
assert(isequaln(pub('hash',id.path),id)&&id.bytes<=cap&&strcmp(strtrim(fileread([id.path '.sha256'])),id.sha256));
mf=rows(pub('readjson',fullfile(folder,'archive_manifest.json'))); a=pub('hash',fullfile(folder,'archive_manifest.json')); mf{end+1}=a;
d=dir(fullfile(folder,'*')); d=d(~ismember({d.name},{'.','..'})); vd=dir(fullfile([id.path '.verify'],'*')); vd=vd(~ismember({vd.name},{'.','..'})); assert(~any([d.isdir])&&~any([vd.isdir])&&numel(d)==numel(mf)&&numel(vd)==numel(mf));
names=cell(numel(mf),1); z=java.util.zip.ZipFile(id.path); own=onCleanup(@()z.close());
for k=1:numel(mf)
 a=mf{k}; assert(strcmpi(fileparts(a.path),folder)&&isequaln(pub('hash',a.path),a)); [~,n,x]=fileparts(a.path); names{k}=[n x]; b=pub('hash',fullfile([id.path '.verify'],names{k})); assert(same(a,b));
 ze=z.getEntry(names{k}); assert(~isempty(ze)&&~ze.isDirectory()&&double(ze.getSize())==a.bytes&&double(ze.getCrc())==a.crc32);
 assert(strcmp(digest(readMember(z,ze,a.bytes)),a.sha256));
end
assert(numel(unique(names))==numel(names)&&isequal(sort(names),sort({d.name}'))&&isequal(sort(names),sort({vd.name}')));
en=z.entries(); seen={}; while en.hasMoreElements(), item=en.nextElement(); assert(~item.isDirectory()); seen{end+1}=char(item.getName()); end
assert(isequal(sort(seen(:)),sort(names))); clear own
end
function ok=same(a,b), ok=a.bytes==b.bytes&&a.crc32==b.crc32&&strcmp(a.sha256,b.sha256); end
function h=digest(b)
md=java.security.MessageDigest.getInstance('SHA-256'); if ~isempty(b), md.update(typecast(b(:),'int8')); end; h=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[]));
end
function v=inventory(pub,folder,arc,marker)
% Compact complete bounded identity proof, including every raw/verify
% file, launcher return, external archive/sidecar, marker and directory set.
expected={'stage','outer','bundle','stage.zip','stage.zip.sha256','stage.zip.verify','outer.zip','outer.zip.sha256','outer.zip.verify','Q0_RESULT.json','Q0_RETURN.json','launcher_session_initial.json','launcher_preflight.json','launcher_entry_intent.json','launcher_session_return.json','LAUNCHER_RETURN.json'};
top=dir(fullfile(folder,'*')); top=top(~ismember({top.name},{'.','..'})); assert(isequal(sort({top.name}),sort(expected)));
assert(strcmpi(arc.path,[folder '.zip'])&&isequaln(pub('hash',arc.path),arc)&&isequaln(pub('hash',marker.path),marker));
d=[dir(fullfile(folder,'**','*'));dir(fullfile([arc.path '.verify'],'**','*'))]; d=d(~ismember({d.name},{'.','..'})); assert(numel(d)<=512);
paths=cell(numel(d),1); for k=1:numel(d), paths{k}=fullfile(d(k).folder,d(k).name); end
assert(numel(unique(lower(string(paths))))==numel(paths)); [paths,order]=sort(paths); d=d(order); ids=cell(numel(d)+3,1); total=0; files=0;
for k=1:numel(d)
 p=paths{k}; assert(strcmpi(char(java.io.File(p).getCanonicalPath()),p));
 if d(k).isdir, ids{k}=struct('directory',p);
 else
  assert(~endsWith(p,{'.partial','.work.mat','.partial.zip'})); a=pub('hash',p); ids{k}=a; total=total+a.bytes; files=files+1;
 end
end
side=pub('hash',[arc.path '.sha256']); assert(strcmp(strtrim(fileread(side.path)),arc.sha256)); ids(end-2:end)={arc;side;marker}; total=total+arc.bytes+side.bytes;
assert(total<=224*2^20&&files<=500);
raw=unicode2native(jsonencode(ids),'UTF-8'); assert(numel(raw)<=2^19); v=struct('files',files+3,'directories',numel(d)-files,'bytes',total,'sha256',digest(raw));
end

function ok=sessionPair(a,b,sessionFn)
% Frozen R1 semantic equality deliberately excludes raw which() spelling.
% Fresh zero-residency remains mandatory for BOTH captures; linked raw
% receipt hashes remain exact and unchanged.
ok=freshSession(a)&&freshSession(b)&&sessionFn('equal',a,b);
end

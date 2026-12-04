function v=n0_fast_nlp_native_v1_r3_q0_gate(action,pub,varargin)
% Q0 evidence admission on unchanged exact source. Never invoke decoder
% computation during native R3; reconstruction/receipt verification only.
switch action
 case 'source'
  repo=varargin{1}; head=varargin{2}; main=varargin{3}; ms=varargin{4}; token=varargin{5}; old=varargin{6};
  base='27bcc301306c739b820d8e043ab08e3ad59980da';
  assert(strcmp(git(repo,'rev-parse HEAD'),head)&&strcmp(git(repo,'rev-parse HEAD^'),'f500612bc90d567fc8cd9ac90c602db432c18f21')&&strcmp(git(repo,'rev-parse HEAD^^^'),base)&&isempty(git(repo,'status --porcelain --untracked-files=all')));
  [rc,msg]=system(sprintf('git -C "%s" symbolic-ref -q HEAD',repo)); assert(rc==1&&isempty(strtrim(msg)));
  assert(strcmp(git(repo,'config --local --get core.autocrlf'),'false')&&strcmp(git(repo,'remote get-url origin'),'https://github.com/nguyenbui5701/Wheeled_Manipulator.git'));
  refs=splitlines(string(git(repo,'ls-remote origin refs/heads/main refs/heads/task/t004-fast-q5b-nlp-native-v1-r2 refs/heads/task/t004-fast-q5b-nlp-native-v1-r3')));
  assert(any(refs==string(sprintf('%s\trefs/heads/main',main)))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-nlp-native-v1-r2',base)))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-nlp-native-v1-r3',head))));
  task=git(repo,['show ' main ':Task/T004.md']);
  assert(contains(task,['GO ONLY ' token])&&contains(task,['OWNER_APPROVED_RUNTIME ' token])&&contains(task,head)&&contains(task,ms),'R3:Held','Exact release missing');
  mp='Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_R3_MANIFEST.json'; mid=pub('hash',fullfile(repo,strrep(mp,'/','\'))); assert(strcmp(mid.sha256,ms));
  sm=pub('readjson',mid.path); assert(strcmp(sm.parent,base)&&strcmp(sm.correction_parent,'f500612bc90d567fc8cd9ac90c602db432c18f21')&&strcmp(sm.self_excluded,mp)&&strcmp(sm.runtime,'PROPOSED_HELD'));
  p=rows(sm.preserved); a=rows(sm.added); rr=rows(pub('readjson',old.source_pre.path));
  assert(numel(p)==173&&numel(rr)==173&&sm.final_tree_count==173+numel(a)+1);
  paths=cellstr(splitlines(string(git(repo,'ls-files'))));
  expected=[cellfun(@(x)x.path,p,'UniformOutput',false);cellfun(@(x)x.path,a,'UniformOutput',false);{mp}];
  assert(numel(unique(expected))==sm.final_tree_count&&numel(paths)==sm.final_tree_count&&isequal(sort(expected(:)),sort(paths(:))));
  oldPaths=cellfun(@(x)x.path,rr,'UniformOutput',false); v=cell(numel(expected),1);
  for k=1:numel(expected)
   n=expected{k}; assert(~isempty(regexp(n,'^[A-Za-z0-9_. /-]+$','once'))&&~any(strcmp(strsplit(n,'/'),'..')));
   file=fullfile(repo,strrep(n,'/','\')); assert(strcmpi(char(java.io.File(file).getCanonicalPath()),file));
   b=git(repo,sprintf('rev-parse "HEAD:%s"',n)); assert(strcmp(git(repo,sprintf('hash-object --no-filters -- "%s"',file)),b)); id=pub('hash',file);
   if k<=173
    z=p{k}; j=find(strcmp(oldPaths,n)); assert(isscalar(j)); o=rr{j};
    assert(strcmp(b,z.blob)&&strcmp(o.blob,z.blob)&&strcmp(o.mode,z.mode)&&id.bytes==o.identity.bytes&&id.crc32==o.identity.crc32&&strcmp(id.sha256,o.identity.sha256));
    assert(startsWith(git(repo,sprintf('ls-tree %s -- "%s"',base,n)),[z.mode ' blob ' b char(9)]));
   elseif k<numel(expected)
    z=a{k-173}; assert(strcmp(b,z.blob)&&id.bytes==z.bytes&&strcmp(id.sha256,z.sha256)&&strcmp(z.mode,'100644'));
   else, z=struct('mode','100644'); assert(isequaln(id,mid)); end
   assert(startsWith(git(repo,sprintf('ls-files --stage -- "%s"',n)),[z.mode ' ' b ' 0' char(9)]));
   v{k}=struct('path',n,'blob',b,'mode',z.mode,'identity',id);
  end
 case 'parser_specs'
  e='Source/experiments/T004/fast/'; c='Source/controllers/nmpc/fast/'; n='n0_fast_nlp_native_v1_r3_';
  paths={[e 'n0_fast_pub.m'],[e 'n0_fast_nlp_native_v1_r1_session.m'],[c 'n0_fast_nlp_native_v1_r2_inventory.m'],[e n 'typed.m'],[e n 'decoder.m'],[e n 'io.m'],[e n 'first.m'],[e n 'schema.m'],[e n 'channel.m'],[e n 'history.m'],[e n 'q0_gate.m'],[e n 'q0_suite.m'],[e n 'q0_verify.m'],[e n 'q0_entry.m']};
  arity=[-2 -2 2 2 -2 -6 4 -2 2 2 -3 3 3 7]; v=cell(14,1);
  for k=1:14, v{k}=struct('path',paths{k},'arity',arity(k)); end
 case 'session_pair'
  v=sessionPair(varargin{1},varargin{2},@n0_fast_nlp_native_v1_r1_session);
 case 'wrapper_rows'
  v=wrapperRows(pub,varargin{1});
 case 'admit'
  repo=varargin{1}; root=varargin{2}; head=varargin{3}; main=varargin{4}; ms=varargin{5}; source=varargin{6}; history=varargin{7};
  task=git(repo,['show ' main ':Task/T004.md']);
  % Future separate SA release binds exact accepted Q0 disposition.
  a=line(task,'R3_Q0_ATTEMPT','FAST_Q5B_NLP_NATIVE_V1_R3_Q0_[0-9a-f-]{36}');
  retsha=line(task,'R3_Q0_RETURN_SHA256','[0-9a-f]{64}');
  launchsha=line(task,'R3_Q0_LAUNCHER_SHA256','[0-9a-f]{64}');
  zipsha=line(task,'R3_Q0_ARCHIVE_SHA256','[0-9a-f]{64}');
  pid=str2double(line(task,'R3_Q0_PID','[1-9][0-9]{0,9}'));
  accepted=line(task,'R3_Q0_ACCEPTED','[0-9a-f]{40} [0-9a-f]{64}');
  markerSHA=line(task,'R3_Q0_MARKER_SHA256','[0-9a-f]{64}');
  assert(strcmp(accepted,[head ' ' ms])&&pid~=feature('getpid')&&~any(pid==[23672 9880 13616 4520 21964 22908 6392 19732 7660 2180 12236 11868 10600 2756 13636 17340 23048 9740]));
  folder=fullfile(root,a); assert(strcmpi(char(java.io.File(folder).getCanonicalPath()),folder));
  ret=pub('hash',fullfile(folder,'Q0_RETURN.json')); arc=pub('hash',[folder '.zip']);
  assert(strcmp(ret.sha256,retsha)&&strcmp(arc.sha256,zipsha)&&arc.bytes<=512*2^20);
  lid=pub('hash',fullfile(folder,'LAUNCHER_RETURN.json')); assert(strcmp(lid.sha256,launchsha));
  lr=pub('readjson',lid.path); assert(strcmp(lr.status,'Q0_RECORDED_PENDING_SA')&&lr.entry_called&&lr.entry_returned&&lr.retry_count==0&&lr.pid==pid&&strcmp(lr.head,head)&&strcmp(lr.manifest_sha256,ms)&&isequaln(lr.result.return_receipt,ret)&&isequaln(lr.result.archive,arc));
  assert(isequaln(pub('hash',lr.return_session.path),lr.return_session));
  q=pub('readjson',ret.path); assert(strcmp(q.status,'Q0_RECORDED_PENDING_SA')&&q.postpublication_checks_completed&&q.cleanup_pass&&q.identity_pass&&q.pid==pid&&strcmp(q.head,head)&&strcmp(q.manifest_sha256,ms)&&strcmp(q.token,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_GO')&&q.consumed&&q.retry_count==0&&isequaln(q.archive,arc));
  result=q.result; assert(strcmpi(result.path,fullfile(folder,'Q0_RESULT.json'))&&isequaln(pub('hash',result.path),result));
  rr=pub('readjson',result.path);
  assert(strcmp(rr.status,q.status)&&rr.pid==pid&&strcmp(rr.head,head)&&strcmp(rr.manifest_sha256,ms)&&rr.actual_casadi_calls==0&&rr.actual_graph_calls==0&&rr.actual_optimizer_calls==0&&rr.actual_trajectories==0&&rr.truth_access==0&&rr.candidate_application==0&&rr.cleanup_pass&&rr.identity_pass&&strcmp(rr.matlab,version)&&strcmp(rr.os,system_dependent('getos')));
  mark=rr.marker; assert(strcmpi(mark.path,fullfile(root,'FAST_A',['CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_' head '.marker']))&&mark.bytes==0&&mark.crc32==0&&strcmp(mark.sha256,markerSHA)&&strcmp(markerSHA,'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855')&&isequaln(pub('hash',mark.path),mark));
  assert(isequaln(rr.marker,q.marker));
  assert(strcmpi(rr.suite.path,fullfile(folder,'stage','Q0_SUITE.json')));
  s=n0_fast_nlp_native_v1_r3_q0_verify(pub,rr.suite,source);
  assert(s.total_count==67&&strcmp(rr.repo,repo)&&strcmp(lr.repo,repo)&&strcmp(rr.attempt,folder)&&strcmp(lr.attempt,folder)&&rr.consumed&&rr.retry_count==0&&strcmp(rr.token,q.token)&&strcmp(lr.token,q.token)&&strcmp(lr.main,rr.main));
  assert(strcmp(lr.base,'27bcc301306c739b820d8e043ab08e3ad59980da')&&strcmp(rr.main,lr.main)&&~isempty(regexp(rr.main,'^[0-9a-f]{40}$','once')));
  [rc,~]=system(sprintf('git -C "%s" merge-base --is-ancestor %s %s',repo,rr.main,main)); assert(rc==0);
  qtask=git(repo,['show ' rr.main ':Task/T004.md']); assert(contains(qtask,['GO ONLY ' q.token])&&contains(qtask,['OWNER_APPROVED_RUNTIME ' q.token])&&contains(qtask,head)&&contains(qtask,ms));
  initial=linked(pub,lr.initial_session,fullfile(folder,'launcher_session_initial.json'));
  launchPre=linked(pub,lr.preflight,fullfile(folder,'launcher_preflight.json'));
  launchIntent=linked(pub,lr.entry_intent,fullfile(folder,'launcher_entry_intent.json'));
  restored=linked(pub,lr.return_session,fullfile(folder,'launcher_session_return.json'));
  assert(strcmp(launchPre.status,'PREFLIGHT_PASS')&&~launchPre.entry_called&&~launchPre.entry_returned&&launchIntent.entry_called&&~launchIntent.entry_returned&&isequaln(launchIntent.preflight,lr.preflight));
  for k={'head','base','main','token','repo','attempt','manifest_sha256','pid','matlab','os','initial_source','initial_session'}
   f=k{1}; assert(isequaln(launchPre.(f),lr.(f))&&isequaln(launchIntent.(f),lr.(f)));
  end
  session=linked(pub,rr.session_initial,fullfile(folder,'stage','session_initial.json'));
  after=linked(pub,rr.session_restored,fullfile(folder,'stage','session_restored.json'));
  sessionFn=@n0_fast_nlp_native_v1_r1_session;
  sh=functions(sessionFn); assert(strcmpi(sh.file,fullfile(repo,'Source','experiments','T004','fast','n0_fast_nlp_native_v1_r1_session.m')));
  assert(sessionPair(initial,session,sessionFn)&&sessionPair(initial,restored,sessionFn)&&sessionPair(initial,after,sessionFn),'R3:Q0SessionProof','Q0 semantic session mismatch');
  p1=linked(pub,rr.source_pre,fullfile(folder,'stage','source_pre.json')); p2=linked(pub,rr.source_post,fullfile(folder,'stage','source_post.json'));
  h1=linked(pub,rr.history_pre,fullfile(folder,'stage','history_pre.json')); h2=linked(pub,rr.history_post,fullfile(folder,'stage','history_post.json'));
  nowSource=n0_fast_nlp_native_v1_r3_q0_gate('source',pub,repo,head,main,ms,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_GO',history);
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
  assert(strcmp(started.status,'STARTED')&&started.consumed&&isequaln(started.marker,mark)&&strcmp(started.head,head)&&started.pid==pid&&strcmp(started.manifest_sha256,ms)&&isequaln(started.parser,rr.parser)&&isequaln(started.wrapper_audit,rr.wrapper_audit));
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
  v=struct('accepted',true,'decoder_count',24,'total_count',67,'replay',0,'pid',pid,'result',result,'return_receipt',ret,'launcher_return',lid,'archive',arc,'marker',mark,'decoder',s.decoder,'suite',rr.suite,'parser',rr.parser,'wrapper_audit',rr.wrapper_audit,'unresolved_selectors',unresolved,'identity_inventory',inv);
 case 'recheck'
  v=varargin{1}; assert(isequaln(inventory(pub,fileparts(v.result.path),v.archive,v.marker),v.identity_inventory),'R3:Q0Mutation','Complete Q0 immutable inventory changed');
 otherwise, error('R3:Q0Gate','Unknown action');
end
end
function v=line(t,k,re)
x=regexp(t,['(?m)^' k ' (' re ')\r?$'],'tokens'); assert(numel(x)==1,'R3:Q0Release','Missing or ambiguous Q0 acceptance pin: %s',k); v=x{1}{1};
end
function v=rows(v), if isstruct(v), v=num2cell(v); end; assert(iscell(v)); v=v(:); end
function v=git(repo,cmd)
[rc,v]=system(sprintf('git -C "%s" %s 2>&1',repo,cmd)); assert(rc==0,'R3:Git','%s',v); v=strtrim(v);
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
assert(fin.json_attempts==135&&fin.mat_attempts==12&&fin.log_attempts==4&&fin.overflow_count==1&&fin.retained_count==134&&fin.temporary_count==0&&fin.stage_cap==24*2^20&&fin.manifest_reserved_bytes==2^18);
assert(pre.json_attempts==134&&pre.retained_count==133&&pre.mat_attempts==12&&pre.log_attempts==4&&pre.overflow_count==1&&pre.temporary_count==0);
ev=rows(fin.events); pev=rows(pre.events); assert(numel(ev)==151&&numel(pev)==150&&isequaln(ev(1:150),pev));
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
assert(sum(ismember(kinds,{'json','frozen'}))==135&&sum(strcmp(kinds,'mat'))==12&&sum(strcmp(kinds,'log'))==4&&overflow==1&&numel(rejected)==18&&numel(names)==134&&numel(unique(names))==134);
bad=cell(18,1); k=0;
for j=1:6, k=k+1; bad{k}=sprintf('Q0_J%02d_pub_bad.json',j); k=k+1; bad{k}=sprintf('Q0_J%02d_bad.json',j); end
bad(13:18)={'Q0_J07_overflow.json';'Q0_M02_overflow.mat';'Q0_L02.log';'Q0_F01_existing.json';'Q0_F02_fatal.json';'Q0_F03_raw.mat'};
assert(isequal(sort(rejected(:)),sort(bad)));
assert(isequal(sort(names(:)),sort(cellstr(string(fin.retained_names(:)))))&&isequal(sort(setdiff(names,{'terminal.json'})'),sort(cellstr(string(pre.retained_names(:))))));
d=dir(fullfile(stage,'*')); d=d(~ismember({d.name},{'.','..'})); assert(~any([d.isdir])&&numel(d)==135&&isequal(sort({d.name}'),sort([names(:);{'archive_manifest.json'}]))&&~any(endsWith({d.name},{'.partial','.work.mat','.partial.zip'})));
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

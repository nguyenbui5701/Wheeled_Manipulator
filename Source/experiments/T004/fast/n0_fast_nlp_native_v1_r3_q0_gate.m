function v=n0_fast_nlp_native_v1_r3_q0_gate(action,pub,varargin)
% Q0 evidence admission on unchanged exact source. Never invoke decoder
% computation during native R3; reconstruction/receipt verification only.
switch action
 case 'source'
  repo=varargin{1}; head=varargin{2}; main=varargin{3}; ms=varargin{4}; token=varargin{5}; old=varargin{6};
  base='27bcc301306c739b820d8e043ab08e3ad59980da';
  assert(strcmp(git(repo,'rev-parse HEAD'),head)&&strcmp(git(repo,'rev-parse HEAD^'),base)&&isempty(git(repo,'status --porcelain --untracked-files=all')));
  [rc,msg]=system(sprintf('git -C "%s" symbolic-ref -q HEAD',repo)); assert(rc==1&&isempty(strtrim(msg)));
  assert(strcmp(git(repo,'config --local --get core.autocrlf'),'false')&&strcmp(git(repo,'remote get-url origin'),'https://github.com/nguyenbui5701/Wheeled_Manipulator.git'));
  refs=splitlines(string(git(repo,'ls-remote origin refs/heads/main refs/heads/task/t004-fast-q5b-nlp-native-v1-r2 refs/heads/task/t004-fast-q5b-nlp-native-v1-r3')));
  assert(any(refs==string(sprintf('%s\trefs/heads/main',main)))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-nlp-native-v1-r2',base)))&&any(refs==string(sprintf('%s\trefs/heads/task/t004-fast-q5b-nlp-native-v1-r3',head))));
  task=git(repo,['show ' main ':Task/T004.md']);
  assert(contains(task,['GO ONLY ' token])&&contains(task,['OWNER_APPROVED_RUNTIME ' token])&&contains(task,head)&&contains(task,ms),'R3:Held','Exact release missing');
  mp='Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_R3_MANIFEST.json'; mid=pub('hash',fullfile(repo,strrep(mp,'/','\'))); assert(strcmp(mid.sha256,ms));
  sm=pub('readjson',mid.path); assert(strcmp(sm.parent,base)&&strcmp(sm.self_excluded,mp)&&strcmp(sm.runtime,'PROPOSED_HELD'));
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
 case 'admit'
  repo=varargin{1}; root=varargin{2}; head=varargin{3}; main=varargin{4}; ms=varargin{5}; source=varargin{6};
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
  links={ret,arc,lid,lr.return_session,result,mark,rr.suite,s.decoder,rr.stage_archive,rr.outer_archive,rr.source_pre,rr.source_post,rr.history_pre,rr.history_post,rr.session_initial,rr.session_restored};
  for j=1:numel(links), assert(isequaln(pub('hash',links{j}.path),links{j})); end
  % Reconcile each raw stage/outer member and its archived verification copy.
  % Bind every receipt (including all24 decoder and32 other case outputs).
  for pair={ {'stage',rr.stage_archive},{'outer',rr.outer_archive} }
   nm=pair{1}{1}; archive=pair{1}{2}; dirpath=fullfile(folder,nm);
   mi=pub('hash',fullfile(dirpath,'archive_manifest.json')); mf=rows(pub('readjson',mi.path));
   d=dir(fullfile(dirpath,'*')); d=d(~[d.isdir]); assert(numel(d)==numel(mf)+1);
   for k=1:numel(mf)
    x=mf{k}; assert(strcmpi(fileparts(x.path),dirpath)&&isequaln(pub('hash',x.path),x)); [~,bn,ext]=fileparts(x.path); y=pub('hash',fullfile([archive.path '.verify'],[bn ext]));
    assert(x.bytes==y.bytes&&x.crc32==y.crc32&&strcmp(x.sha256,y.sha256)); links{end+1}=x; %#ok<AGROW>
   end
   links{end+1}=mi; %#ok<AGROW>
  end
  assert(strcmp(rr.source_pre.sha256,rr.source_post.sha256)&&strcmp(rr.history_pre.sha256,rr.history_post.sha256));
  % Verified bundle contains the exact Q0 result and nested archives.
  z=java.util.zip.ZipFile(arc.path); own=onCleanup(@()z.close());
  for item={result,rr.stage_archive,rr.outer_archive,lr.initial_session,lr.preflight,lr.entry_intent}
   id=item{1}; [~,bn,ext]=fileparts(id.path); ze=z.getEntry([bn ext]); assert(~isempty(ze)&&~ze.isDirectory()&&double(ze.getSize())==id.bytes&&double(ze.getCrc())==id.crc32);
   bytes=readMember(z,ze,id.bytes); md=java.security.MessageDigest.getInstance('SHA-256'); md.update(typecast(bytes(:),'int8')); h=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[])); assert(strcmp(h,id.sha256));
  end
  clear own
  v=struct('accepted',true,'decoder_count',24,'replay',0,'pid',pid,'result',result,'return_receipt',ret,'archive',arc,'marker',mark,'decoder',s.decoder,'suite',rr.suite,'links',{links});
 case 'recheck'
  v=varargin{1}; for j=1:numel(v.links), assert(isequaln(pub('hash',v.links{j}.path),v.links{j})); end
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

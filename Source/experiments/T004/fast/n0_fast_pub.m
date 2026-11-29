function out=n0_fast_pub(action,varargin)
% FAST-only plain JSON/ZIP publication. No recursive public calls; handle works without repo on path.
switch action
 case 'hash', out=identity(varargin{1});
 case 'readjson', out=readJSON(varargin{1});
 case 'json', out=writeJSON(varargin{1},varargin{2});
 case 'bytes', out=publishBytes(varargin{1},varargin{2});
 case 'archive', out=archive(varargin{:});
 case 'prepare', out=prepare(varargin{:});
 case 'run', out=runPublication(varargin{:});
 case 'failure', out=writeJSON(varargin{:});
 otherwise, error('FASTPUB:Action','Unknown publication action');
end
end

function q=readJSON(p)
q=decodeJSON(readBytes(p,8*2^20));
end
function q=writeJSON(dst,data)
plain(data);
raw=uint8(unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8'));
assert(numel(raw)<=8*2^20,'FASTPUB:JSONBound','JSON exceeds 8 MiB');
decoded=decodeJSON(raw);
q=publishBytes(dst,raw);
assert(isequaln(readJSON(dst),decoded),'FASTPUB:JSONSemantic','Published decode differs');
end
function q=publishBytes(dst,raw)
assert(isa(raw,'uint8')&&isreal(raw)&&(isvector(raw)||isempty(raw)));
assert(numel(raw)<=512*2^20,'FASTPUB:ByteBound','Payload too large');
assertNew(dst); tmp=[dst '.partial']; assertNew(tmp);
writeBytes(tmp,raw);
assert(isequal(readBytes(tmp,numel(raw)),raw(:)),'FASTPUB:WriteReadback','Partial byte mismatch');
before=identity(tmp); publish(tmp,dst); q=identity(dst);
assert(sameBytes(before,q)&&isequal(readBytes(dst,numel(raw)),raw(:)),'FASTPUB:PublishedBytes','Published bytes differ');
end
function plain(x)
% JSON-value semantics only (not MATLAB class/shape/bit-exact serialization).
% Reject objects, complex/sparse/nonfinite data, unsafe integer magnitude and missing strings.
if isstruct(x)
 assert(ndims(x)<=2,'FASTPUB:Plain','Unsupported struct rank'); f=fieldnames(x); for i=1:numel(x), for k=1:numel(f), plain(x(i).(f{k})); end; end
elseif iscell(x)
 assert(ndims(x)<=2,'FASTPUB:Plain','Unsupported cell rank'); for k=1:numel(x), plain(x{k}); end
elseif isnumeric(x)
 assert(isreal(x)&&~issparse(x)&&all(isfinite(x(:)))&&ndims(x)<=2,'FASTPUB:Plain','Unsupported numeric');
 if isinteger(x), assert(all(abs(double(x(:)))<flintmax),'FASTPUB:Plain','Unsafe integer magnitude'); end
elseif islogical(x)
 assert(~issparse(x)&&ndims(x)<=2,'FASTPUB:Plain','Unsupported logical');
elseif ischar(x)
 assert(isrow(x)||isempty(x),'FASTPUB:Plain','Char matrix unsupported');
elseif isstring(x)
 assert(~any(ismissing(x(:)))&&ndims(x)<=2,'FASTPUB:Plain','Missing string or unsupported rank');
else
 error('FASTPUB:Plain','Unsupported JSON input class %s',class(x));
end
end
function p=canonical(p)
p=char(java.io.File(p).getCanonicalPath());
end
function assertNew(p)
assert(strcmpi(canonical(p),p)&&isfolder(fileparts(p))&&~isfile(p)&&~isfolder(p),'FASTPUB:Exists','Noncanonical or existing output: %s',p);
end
function ok=sameBytes(a,b)
ok=a.bytes==b.bytes&&a.crc32==b.crc32&&strcmp(a.sha256,b.sha256);
end
function a=structRows(x)
if iscell(x), a=[x{:}]; else, a=x; end
assert(isstruct(a));
end
function s=utc(), s=char(datetime('now','TimeZone','UTC')); end
function s=session()
[w,wi]=lastwarn;
s=struct('path',path,'cwd',pwd,'handles',sort(fopen('all')),'warning',w,'warning_id',wi);
end
function clean(s)
assert(isempty(s.warning)&&isempty(s.warning_id),'FASTPUB:Warning','Unexpected warning: %s %s',s.warning_id,s.warning);
end
function sameSession(a,b)
clean(a); clean(b); assert(strcmp(a.path,b.path)&&strcmp(a.cwd,b.cwd)&&isequal(a.handles,b.handles),'FASTPUB:Session','Path/CWD/handle mismatch');
end
function noCasadi()
[lm,lx,lc]=inmem('-completenames'); loaded=[string(lm(:));string(lx(:));string(lc(:))];
assert(~any(contains(lower(loaded),'casadi'))&&isempty(which('casadi.Function')),'FASTPUB:Casadi','CasADi must not be loaded or resolvable');
end
function v=git(repo,cmd)
[rc,v]=system(sprintf('git -C "%s" %s 2>&1',repo,cmd)); assert(rc==0,'FASTPUB:Git','%s',v); v=strtrim(v);
end
function q=sourceProof(repo,head,mainHead,manifestSHA)
assert(strcmpi(canonical(repo),repo));
assert(strcmp(git(repo,'rev-parse HEAD'),head)&&isempty(git(repo,'status --porcelain --untracked-files=all')));
[rc,v]=system(sprintf('git -C "%s" symbolic-ref -q HEAD',repo)); assert(rc==1&&isempty(strtrim(v)));
assert(strcmp(git(repo,'remote get-url origin'),'https://github.com/nguyenbui5701/Wheeled_Manipulator.git')&&strcmp(git(repo,'config --local --get core.autocrlf'),'false'));
refs=git(repo,'ls-remote origin refs/heads/main refs/heads/task/t004-nominal-nmpc'); lines=splitlines(string(refs));
assert(any(lines==string(sprintf('%s\trefs/heads/main',mainHead)))&&any(lines==string(sprintf('%s\trefs/heads/task/t004-nominal-nmpc',head))));
assert(~strcmp(mainHead,'f1e758ee62a9c021b2495eb88a78eb3a3fc11d20'),'FASTPUB:Held','Source-only release');
task=git(repo,sprintf('show %s:Task/T004.md',mainHead));
assert(contains(task,head)&&contains(task,'GO ONLY SA_T004_FAST_PUB_GO'),'FASTPUB:Held','Exact separate SA release missing');
m=identity(fullfile(repo,'Results','T004','FAST_A','FAST_PUB_MANIFEST.json')); assert(strcmp(m.sha256,manifestSHA));
sm=readJSON(m.path); assert(strcmp(sm.parent,'d118d7f96300bab45efba52460b715ef168dff37')&&strcmp(sm.proposed_token,'SA_T004_FAST_PUB_GO')&&strcmp(sm.runtime,'PROPOSED_HELD'));
paths=cellstr(splitlines(string(git(repo,'ls-files')))); assert(numel(paths)==sm.final_tree_count&&numel(unique(paths))==numel(paths));
qrows=cell(numel(paths),1);
for k=1:numel(paths)
 p=paths{k}; f=fullfile(repo,strrep(p,'/','\')); a=identity(f);
 b=git(repo,sprintf('rev-parse "HEAD:%s"',p)); assert(strcmp(git(repo,sprintf('hash-object --no-filters -- "%s"',p)),b));
 qrows{k}=struct('path',p,'blob',b,'bytes',a.bytes,'sha256',a.sha256);
end
qrows=[qrows{:}]; old=structRows(sm.preserved); added=structRows(sm.added);
assert(numel(old)==105&&numel(added)==2&&numel(qrows)==105+numel(added)+1);
assert(numel(unique([{old.path},{added.path},{sm.self_excluded}]))==numel(qrows));
for k=1:numel(old)
 e=old(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.blob)&&strcmp(git(repo,sprintf('rev-parse "%s:%s"',sm.parent,e.path)),e.blob));
end
for k=1:numel(added)
 e=added(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.blob)&&strcmp(qrows(i).sha256,e.sha256)&&qrows(i).bytes==e.bytes);
end
q=struct('manifest',m,'refs',refs,'rows',qrows,'contract',sm);
end
function q=prepare(repo,head,mainHead,manifestSHA,token,root,attempt,initial)
assert(strcmp(token,'SA_T004_FAST_PUB_GO')&&~isempty(regexp(head,'^[0-9a-f]{40}$','once'))&&~isempty(regexp(mainHead,'^[0-9a-f]{40}$','once')),'FASTPUB:Held','Await exact SA release');
assert(ispc&&strcmp(computer('arch'),'win64')&&strcmp(version('-release'),'2023b')&&contains(version,'23.2.0.2515942')&&usejava('jvm')&&~any(feature('getpid')==[23672 9880 13616 4520 21964]));
clean(initial); clean(session()); noCasadi();
assert(strcmp(root,'D:\dktn\Results\T004')&&strcmpi(canonical(root),root)&&strcmp(fileparts(attempt),root)&&strcmpi(canonical(attempt),attempt)&&isfolder(attempt));
[~,mem]=memory; disk=double(java.io.File(root).getUsableSpace()); assert(mem.PhysicalMemory.Available>=2*2^30&&disk>=2e9);
assert(strcmpi(which('n0_fast_pub'),fullfile(repo,'Source','experiments','T004','fast','n0_fast_pub.m'))&&nargin('n0_fast_pub')==-2);
src=sourceProof(repo,head,mainHead,manifestSHA);
hist=historyProof(root,src.contract,head,false);
q=struct('head',head,'main',mainHead,'token',token,'repo',repo,'root',root,'attempt',attempt,'manifest_sha256',manifestSHA,'source_pre',src,'history_pre',hist,'initial',initial,'admission_session',session(),'pid',feature('getpid'),'matlab',version,'os',system_dependent('getos'),'architecture',computer('arch'),'utc_start',utc(),'local_start',char(datetime('now','TimeZone','local')),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','actual_casadi_initializations',0,'actual_graph_constructions',0,'actual_optimizer_calls',0,'trajectory_count',0,'retry_count',0,'consumed',false,'status','PREFLIGHT_PASS','ram_available',mem.PhysicalMemory.Available,'disk_available',disk,'command','captured n0_fast_pub handle: prepare then restore Path/CWD then run once');
lt=datetime('now','TimeZone','local'); q.timezone=char(lt.TimeZone); q.utc_offset=char(tzoffset(lt));
q.attestation=input('Fresh independent process, no competing heavy task, unused FAST-PUB authorization? Type T004_UNUSED_CONFIRMED: ','s');
assert(strcmp(q.attestation,'T004_UNUSED_CONFIRMED'),'FASTPUB:Attestation','Admission not confirmed');
clean(session()); assert(isequal(initial.handles,sort(fopen('all'))));
end

function p=historyProof(root,sm,head,consumed)
% Immutable original stage and outer raw files only; no write to history.
pins=structRows(sm.r2_originals); assert(numel(pins)==12);
orig=cell(numel(pins),1);
for k=1:numel(pins)
 e=pins(k); a=identity(fullfile(root,e.path)); assert(sameBytes(a,e),'FASTPUB:OriginalPin','Original mismatch: %s',e.path);
 orig{k}=a;
end
orig=[orig{:}];
stage=fullfile(root,sm.stage_base); outer=fullfile(root,sm.outer_base);
sd=readJSON([stage '_final_disposition.json']); st=readJSON(fullfile(stage,'terminal.json'));
ot=readJSON(fullfile(outer,'terminal.json')); oh=readJSON(fullfile(outer,'OUTER_PUBLICATION_HOLD.json'));
assert(strcmp(sd.status,'LIFECYCLE_RECORDED_PENDING_SA')&&sd.archive_ok&&sd.integrity&&sd.shared_safe&&sd.consumed&&sd.retry_count==0);
assert(strcmp(st.head,sm.parent)&&strcmp(st.main,sm.r2_release_main)&&strcmp(st.token,'SA_T004_FAST_A_R2_LIFECYCLE_GO')&&st.pid==21964&&st.consumed&&st.marker_present&&st.function_called&&st.function_returned&&st.retry_count==0&&st.cleanup_pass);
assert(st.actual_fast_solve_calls==0&&st.actual_original_solve_calls==0&&st.trajectory_count==0);
fs=st.fixtures; if isstruct(fs), fs=num2cell(fs); end
assert(iscell(fs)&&numel(fs)==2&&strcmp(fs{1}.id,'NORMAL_EXIT')&&strcmp(fs{2}.id,'CONTROLLED_EXCEPTION')&&strcmp(fs{1}.status,'PASS')&&strcmp(fs{2}.status,'PASS'));
assert(strcmp(oh.status,'OUTER_PUBLICATION_HOLD')&&isequaln(oh.receipt,ot)&&isequaln(ot.stage,sd)&&ot.cleanup_pass&&ot.pid==st.pid&&ot.entry_called&&ot.retry_count==0);
assert(contains(oh.error,'Undefined function ''t004_io''')&&contains(oh.error,'line 18'));
assert(strcmp(ot.head,st.head)&&strcmp(ot.main,st.main)&&strcmp(ot.approval,st.token));
assert(strcmp(ot.initial_path,ot.after_restore_path)&&strcmp(ot.initial_cwd,ot.after_restore_cwd)&&isequal(ot.handles_before,ot.after_restore_handles));
assert(strcmp(ot.entry_path,ot.stage_path)&&strcmp(ot.entry_cwd,ot.stage_cwd)&&isequal(ot.handles_before,ot.stage_handles)&&isequal(ot.handles_before,ot.before_restore_handles));
for n={'initial_warning','initial_warning_id','preflight_warning','preflight_warning_id','preflight_warning_lines','stage_warning','stage_warning_id','before_restore_warning','before_restore_warning_id','after_restore_warning','after_restore_warning_id','cleanup_warning_lines'}
 assert(isempty(ot.(n{1})),'FASTPUB:HistoricalWarning','Historical warning mismatch');
end
op=readJSON(fullfile(outer,'preflight.json')); oi=readJSON(fullfile(outer,'entry_intent.json'));
for n=fieldnames(op).'
 assert(isfield(oi,n{1})&&isequaln(op.(n{1}),oi.(n{1})));
end
for n=fieldnames(oi).'
 if any(strcmp(n{1},{'status','entry_called'})), continue; end
 assert(isfield(ot,n{1})&&isequaln(oi.(n{1}),ot.(n{1})));
end
assert(strcmp(op.status,'PREFLIGHT_PASS')&&strcmp(oi.status,'PREFLIGHT_PASS')&&~op.entry_called&&~oi.entry_called);
sp=structRows(st.source_pre); ob=structRows(ot.blobs); pp=structRows(sm.preserved);
assert(numel(sp)==105&&numel(ob)==105&&numel(pp)==105&&isequal({sp.path},{ob.path})&&isequal({sp.blob},{ob.blob}));
for k=1:numel(pp)
 i=find(strcmp({sp.path},pp(k).path)); assert(isscalar(i)&&strcmp(sp(i).blob,pp(k).blob));
end
hf=structRows(st.failed_pins); hr=structRows(st.r1_pins); ho=structRows(ot.history);
assert(isequaln(ho(:),[hf(:);hr(:)]));
hm=structRows(ot.old_markers); hs=structRows(st.historical_marker); assert(isequaln(hm(:),hs(:)));
checkRecorded(root,sd.terminal); checkRecorded(root,sd.archive); checkRecorded(root,sd.sidecar); checkRecorded(root,sd.packaging_log);
assert(strcmp(strtrim(char(readBytes([stage '.zip.sha256'],128).')),sd.archive.sha256));
zproof=verifyStageZip([stage '.zip'],fullfile(stage,'terminal.json'));
assert(strcmp(zproof{find(cellfun(@(v)strcmp(v.name,'source_pre.json'),zproof),1)}.sha256,sm.r2_source_receipt_sha256));
assert(strcmp(zproof{find(cellfun(@(v)strcmp(v.name,'source_post.json'),zproof),1)}.sha256,sm.r2_source_receipt_sha256));
history=cell(0,1);
for name={'failed_pins','r1_pins','q3_pins','q_markers','stop_pins','historical_marker'}
 v=structRows(st.(name{1}));
 for k=1:numel(v), history{end+1,1}=checkRecorded(root,v(k)); end %#ok<AGROW>
end
assert(numel(history)==15+23+8+3+2+2);
folder=fullfile(root,'FAST_A');
expected=cellstr(string(sm.closed_markers)); expected=expected(:).';
new=['CONSUMED_FAST_PUB_' head '.marker'];
allowed=expected; if consumed, allowed{end+1}=new; end
d=dir(fullfile(folder,'CONSUMED_*.marker')); assert(isequal(sort({d.name}),sort(allowed))&&~any([d.isdir])&&all([d.bytes]==0),'FASTPUB:Consumed','Unexpected marker inventory');
marks=cell(numel(expected),1);
for k=1:numel(expected), marks{k}=identity(fullfile(folder,expected{k})); assert(marks{k}.bytes==0&&strcmp(marks{k}.sha256,sm.empty_sha256)); end
if consumed, a=identity(fullfile(folder,new)); assert(a.bytes==0&&strcmp(a.sha256,sm.empty_sha256)); end
% Any unexpected raw member or optional outer publication sibling is recorded, never treated as a replacement.
raw=dir(fullfile(outer,'*')); raw=raw(~ismember({raw.name},{'.','..'})); assert(~any([raw.isdir]));
rawInventory=cell(numel(raw),1);
[~,order]=sort({raw.name}); raw=raw(order);
for k=1:numel(raw), rawInventory{k}=identity(fullfile(outer,raw(k).name)); end
opt={ [outer '.zip'],[outer '.zip.sha256'],[outer '_final_disposition.json'],[outer '_packaging.log'],[outer '_post_publication_hold.json'],[outer '.partial.zip'],[outer '.verify'] };
optional=cell(numel(opt),1);
for k=1:numel(opt)
 f=opt{k}; v=struct('path',f,'classification','ABSENT');
 if isfile(f)
  v.identity=identity(f); v.classification='OBSERVED_UNADJUDICATED_PRESERVED';
  if k==1&&strcmp(v.identity.sha256,sm.manual_transport_sha256), v.classification='MANUAL_TRANSPORT_NOT_RUNTIME_PUBLICATION'; end
 elseif isfolder(f)
  assert(strcmpi(canonical(f),f)); dd=dir(fullfile(f,'**','*')); dd=dd(~[dd.isdir]); members=cell(numel(dd),1);
  for j=1:numel(dd), members{j}=identity(fullfile(dd(j).folder,dd(j).name)); end
  v.classification='OBSERVED_DIRECTORY_PRESERVED'; v.members=members;
 end
 optional{k}=v;
end
p=struct('originals',orig,'history',{history},'historical_markers',{marks},'raw_outer_inventory',{rawInventory},'observed_outer_siblings',{optional},'stage_zip_members',{zproof},'original_stage_status',sd.status,'original_outer_status',oh.status,'original_outer_runtime_publication','NOT_ACCEPTED','manual_transport_sha256',sm.manual_transport_sha256);
end
function a=checkRecorded(root,e)
assert(startsWith(lower(e.path),[lower(root) '\'])&&strcmpi(canonical(e.path),e.path),'FASTPUB:HistoricalPath','Historical path outside root');
a=identity(e.path); assert(sameBytes(a,e),'FASTPUB:HistoryMutation','Historical identity mismatch: %s',e.path);
end
function q=verifyStageZip(z,terminal)
j=java.util.zip.ZipFile(z); own=onCleanup(@()j.close());
m=decodeJSON(memberBytes(j,'archive_manifest.json',8*2^20)); m=structRows(m);
assert(numel(m)==18); names=cell(1,numel(m)); q=cell(numel(m)+1,1);
for k=1:numel(m)
 e=m(k); parts=strsplit(e.path,'\'); n=parts{end}; names{k}=n;
 assert(~isempty(regexp(n,'^[A-Za-z0-9_.-]+$','once'))&&~any(strcmp(n,{'.','..','archive_manifest.json'})));
 b=memberBytes(j,n,8*2^20); a=byteIdentity(b);
 assert(sameBytes(a,e),'FASTPUB:StageMember','Member differs: %s',n); a.name=n; q{k}=a;
 if strcmp(n,'terminal.json'), assert(isequal(b,readBytes(terminal,8*2^20))); end
end
assert(numel(unique(lower(string(names))))==18&&any(strcmp(names,'terminal.json'))&&any(strcmp(names,'source_pre.json'))&&any(strcmp(names,'source_post.json')));
en=j.entries(); seen={};
while en.hasMoreElements()
 e=en.nextElement(); n=char(e.getName()); assert(~e.isDirectory()&&~any(strcmp(n,seen))&&any(strcmp(n,[names,{'archive_manifest.json'}]))); seen{end+1}=n;
end
assert(numel(seen)==19); b=memberBytes(j,'archive_manifest.json',8*2^20); a=byteIdentity(b); a.name='archive_manifest.json'; q{end}=a;
clear own
end
function b=memberBytes(j,n,limit)
e=j.getEntry(n); assert(~isempty(e)&&~e.isDirectory()&&double(e.getSize())>=0&&double(e.getSize())<=limit);
ch=java.nio.channels.Channels.newChannel(j.getInputStream(e)); own=onCleanup(@()ch.close());
buf=java.nio.ByteBuffer.allocate(65536); b=zeros(double(e.getSize()),1,'uint8'); pos=0;
while true
 nr=ch.read(buf); if nr<0, break; end
 assert(nr>0&&pos+nr<=numel(b)); tmp=typecast(buf.array(),'uint8'); b(pos+(1:nr))=tmp(1:nr); pos=pos+nr; buf.clear();
end
clear own
a=byteIdentity(b); assert(pos==numel(b)&&a.crc32==double(e.getCrc()));
end
function a=byteIdentity(b)
md=java.security.MessageDigest.getInstance('SHA-256'); c=java.util.zip.CRC32();
if ~isempty(b), s=typecast(b(:),'int8'); md.update(s,0,numel(s)); c.update(s,0,numel(s)); end
a=struct('bytes',numel(b),'sha256',lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[])),'crc32',double(c.getValue()));
end

function out=runPublication(q)
% Called ONCE through the previously captured handle, after restoring both path and CWD.
out=struct('status','STOP_NOT_INVOKED','attempt',q.attempt,'head',q.head,'main',q.main,'token',q.token,'retry_count',0,'consumed',false,'actual_casadi_initializations',0,'actual_graph_constructions',0,'actual_optimizer_calls',0,'trajectory_count',0);
rdir=fullfile(q.attempt,'recovery'); fdir=fullfile(q.attempt,'fixture'); odir=fullfile(q.attempt,'outer');
assert(strcmpi(canonical(q.attempt),q.attempt)&&strcmp(fileparts(q.attempt),q.root)&&isfolder(q.attempt));
for d={rdir,fdir,odir}, assertNew(d{1}); assert(java.io.File(d{1}).mkdir()); end
log=fullfile(odir,'publication.log'); diary(log); diary on;
try
 fprintf('===== FAST-PUB POST-RESTORE =====\n');
 sameSession(q.initial,session()); assert(isempty(which('n0_fast_pub')),'FASTPUB:Resolution','Public helper remains resolvable'); noCasadi();
 assert(q.pid==feature('getpid')&&strcmp(q.status,'PREFLIGHT_PASS')&&strcmp(q.attestation,'T004_UNUSED_CONFIRMED')&&strcmp(q.token,'SA_T004_FAST_PUB_GO'));
 [~,mem]=memory; assert(mem.PhysicalMemory.Available>=2*2^30&&double(java.io.File(q.root).getUsableSpace())>=2e9);
 assert(isequaln(sourceProof(q.repo,q.head,q.main,q.manifest_sha256),q.source_pre));
 sm=q.source_pre.contract; assert(isequaln(historyProof(q.root,sm,q.head,false),q.history_pre));
 sameSession(q.initial,session());
 marker=fullfile(q.root,'FAST_A',['CONSUMED_FAST_PUB_' q.head '.marker']);
 assertNew(marker); assert(java.io.File(marker).createNewFile(),'FASTPUB:Consumed','Marker already exists');
 out.consumed=true; out.marker=identity(marker); out.status='STARTED';
 writeJSON(fullfile(odir,'STARTED.json'),out);
 pre=q.history_pre.originals; mapping=cell(numel(pre),1);
 for k=1:numel(pre)
  a=pre(k); [~,n,x]=fileparts(a.path); dst=fullfile(rdir,sprintf('%02d_%s%s',k,n,x));
  b=publishBytes(dst,readBytes(a.path,8*2^20)); assert(sameBytes(a,b));
  mapping{k}=struct('original_relative',a.path(numel(q.root)+2:end),'original',a,'copy',b);
 end
 recovery=struct('status','RECOVERED_RAW_EVIDENCE_PENDING_SA','original_outer_status','OUTER_PUBLICATION_HOLD','original_runtime_publication_pass',false,'mapping',{mapping},'provenance',q,'session_after_restore',session(),'created_utc',utc(),'retry_count',0);
 out.recovery_manifest=writeJSON(fullfile(rdir,'recovery_manifest.json'),recovery);
 out.recovery_archive=archive(rdir,[rdir '.zip'],{'recovery_manifest.json'});
 out.recovery_sidecar=identity([rdir '.zip.sha256']); fprintf('RECOVERY_ARCHIVE=%s SHA256=%s\n',out.recovery_archive.path,out.recovery_archive.sha256);
 out.recovery_disposition=writeJSON(fullfile(q.attempt,'recovery_disposition.json'),struct('status',recovery.status,'original_outer_status',recovery.original_outer_status,'manifest',out.recovery_manifest,'archive',out.recovery_archive,'sidecar',out.recovery_sidecar,'retry_count',0));
 % One focused plain-data fixture, using the same local operations as recovery and future outer publication.
 before=session(); sameSession(q.initial,before);
 payload=struct('fixture','POST_RESTORE_PLAIN_DATA','nested',struct('flag',true,'value',-1.25,'text','FAST-PUB','items',{{'alpha',false,7}}),'samples',[1;2;3]);
 pd=writeJSON(fullfile(fdir,'fixture.json'),payload);
 got=readJSON(pd.path); assert(isequaln(got,decodeJSON(uint8(unicode2native(jsonencode(payload),'UTF-8'))))&&strcmp(got.fixture,'POST_RESTORE_PLAIN_DATA')&&got.nested.flag&&got.nested.value==-1.25&&strcmp(got.nested.text,'FAST-PUB')&&isequal(got.samples,[1;2;3])&&isequal(got.nested.items(:),{'alpha';false;7}),'FASTPUB:FixtureSemantic','Nested payload mismatch');
 refused=false;
 try, writeJSON(pd.path,payload); catch E, assert(strcmp(E.identifier,'FASTPUB:Exists')); refused=true; end
 assert(refused&&isequaln(identity(pd.path),pd),'FASTPUB:Overwrite','Existing fixture changed');
 after=session(); sameSession(before,after); assert(isempty(which('n0_fast_pub'))); noCasadi();
 row=struct('status','PASS','fixture','POST_RESTORE_PLAIN_DATA','before',before,'after',after,'public_helper_resolution',which('n0_fast_pub'),'overwrite_refused',refused,'data',pd,'actual_casadi_initializations',0,'actual_graph_constructions',0,'actual_optimizer_calls',0,'trajectory_count',0);
 out.fixture_receipt=writeJSON(fullfile(fdir,'fixture_receipt.json'),row);
 out.fixture_archive=archive(fdir,[fdir '.zip'],{'fixture.json','fixture_receipt.json'});
 out.fixture_sidecar=identity([fdir '.zip.sha256']); fprintf('FIXTURE_ARCHIVE=%s SHA256=%s\n',out.fixture_archive.path,out.fixture_archive.sha256);
 out.fixture_disposition=writeJSON(fullfile(q.attempt,'fixture_disposition.json'),struct('status','RECORDED_PENDING_SA','receipt',out.fixture_receipt,'archive',out.fixture_archive,'sidecar',out.fixture_sidecar,'retry_count',0));
 sameSession(q.initial,session()); noCasadi();
 out.source_post=sourceProof(q.repo,q.head,q.main,q.manifest_sha256); assert(isequaln(q.source_pre,out.source_post));
 out.history_post=historyProof(q.root,sm,q.head,true); assert(isequaln(q.history_pre,out.history_post));
 out.session_post=session(); sameSession(q.initial,out.session_post);
 checkPublished(out.recovery_archive,out.recovery_sidecar); checkPublished(out.fixture_archive,out.fixture_sidecar);
 for k=1:numel(mapping), a=mapping{k}; assert(isequaln(identity(a.copy.path),a.copy)&&isequaln(identity(a.original.path),a.original)); end
 for n={'recovery_manifest','recovery_disposition','fixture_receipt','fixture_disposition'}, a=out.(n{1}); assert(isequaln(identity(a.path),a)); end
 out.status='FAST_PUB_RECORDED_PENDING_SA'; out.utc_end=utc();
 fprintf('RECOVERY_AND_FIXTURE_RECORDED\n'); diary off;
 assert(isempty(regexp(char(readBytes(log,8*2^20).'),'(?mi)^\s*warning\s*:','once'))); sameSession(q.initial,session());
 out.publication_log=identity(log);
 terminal=writeJSON(fullfile(odir,'terminal.json'),out);
 pack=fullfile(q.attempt,'outer_packaging.log'); diary(pack); diary on; fprintf('===== FAST-PUB OUTER PACKAGING =====\n');
 oa=archive(odir,[odir '.zip'],{'STARTED.json','terminal.json','publication.log'}); os=identity([odir '.zip.sha256']);
 fprintf('OUTER_ARCHIVE=%s SHA256=%s\n',oa.path,oa.sha256); diary off;
 packID=identity(pack); assert(isempty(regexp(char(readBytes(pack,8*2^20).'),'(?mi)^\s*warning\s*:','once')));
 sameSession(q.initial,session()); noCasadi();
 final=struct('status',out.status,'terminal',terminal,'archive',oa,'sidecar',os,'packaging_log',packID,'recovery_disposition',out.recovery_disposition,'fixture_disposition',out.fixture_disposition,'original_outer_status','OUTER_PUBLICATION_HOLD','original_runtime_publication_pass',false,'session',session(),'consumed',true,'retry_count',0);
 fd=writeJSON(fullfile(q.attempt,'FAST_PUB_final_disposition.json'),final);
 assert(isequaln(identity(fd.path),fd)&&isequaln(readJSON(fd.path),decodeJSON(uint8(unicode2native(jsonencode(final),'UTF-8')))));
 checkPublished(oa,os); checkPublished(out.recovery_archive,out.recovery_sidecar); checkPublished(out.fixture_archive,out.fixture_sidecar);
 assert(isequaln(identity(terminal.path),terminal)&&isequaln(identity(log),out.publication_log)&&isequaln(identity(pack),packID));
 for n={'recovery_manifest','recovery_disposition','fixture_receipt','fixture_disposition'}, a=out.(n{1}); assert(isequaln(identity(a.path),a)); end
 assert(isequaln(identity(marker),out.marker)&&isequaln(historyProof(q.root,sm,q.head,true),q.history_pre)&&isequaln(sourceProof(q.repo,q.head,q.main,q.manifest_sha256),q.source_pre));
 sameSession(q.initial,session()); noCasadi();
 out.final_disposition=fd; out.outer_archive=oa; out.outer_sidecar=os; out.outer_packaging_log=packID;
 fprintf('FAST_PUB_FINAL=%s\nEVIDENCE=%s\nPOST_PUBLICATION_SHA=%s\nNO_RETRY\n',out.status,q.attempt,fd.sha256);
catch E
 diary off;
 out.error=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack);
 out.session_failure=session(); out.utc_end=utc();
 if out.consumed, out.status='FAST_PUB_HOLD'; else, out.status='STOP_NOT_INVOKED'; end
 if isfile(fullfile(q.attempt,'FAST_PUB_final_disposition.json')), out.status='POST_PUBLICATION_HOLD'; end
 disp(out.error.report);
 writeJSON(fullfile(q.attempt,[out.status '.json']),out);
 fprintf('FAST_PUB_FINAL=%s\nEVIDENCE=%s\nNO_RETRY\n',out.status,q.attempt);
end
end
function checkPublished(a,s)
assert(isequaln(identity(a.path),a)&&isequaln(identity(s.path),s)&&strcmp(strtrim(char(readBytes(s.path,128).')),a.sha256));
end
function closeOwned(fid,primary)
if nargin<2, primary=[]; end
failure=[];
try
 assert(ismember(fid,fopen('all')),'T004:Ownership','Handle not owned/open');
 assert(fclose(fid)==0,'T004:Close','Close failed');
catch E, failure=E;
end
if ~isempty(primary)
 if ~isempty(failure), primary=addCause(primary,failure); end
 rethrow(primary)
end
if ~isempty(failure), rethrow(failure); end
end
function writeBytes(file,bytes)
assertNew(file); assert(java.io.File(file).createNewFile(),'FASTPUB:Exists','Exclusive partial creation failed');
fid=fopen(file,'wb'); assert(fid>=0,'T004:Open','Cannot open output');
try
 n=fwrite(fid,bytes,'uint8'); [msg,err]=ferror(fid);
 assert(n==numel(bytes)&&err==0&&ftell(fid)==numel(bytes),'T004:Write','Write failed: %s',msg);
catch E, closeOwned(fid,E);
end
closeOwned(fid);
end
function value=decodeJSON(raw)
% Reject malformed UTF-8 before parsing; replacement characters cannot launder bytes.
b=double(raw(:)); lead=find(b>=194&b<=244); count=1+(b(lead)>=224)+(b(lead)>=240);
required=[lead+1;lead(count>=2)+2;lead(count==3)+3]; required=required(:);
assert(all(required<=numel(b))&&isequal(sort(required),find(b>=128&b<=191))&&~any(b==192|b==193|b>=245),'T004:UTF8','Invalid UTF-8 sequence');
j=lead(count>=2); second=b(j+1); first=b(j);
assert(~any((first==224&second<160)|(first==237&second>=160)|(first==240&second<144)|(first==244&second>=144)),'T004:UTF8','Invalid UTF-8 scalar');
text=native2unicode(raw(:)','UTF-8'); encoded=unicode2native(text,'UTF-8');
assert(isequal(uint8(encoded(:)),raw(:)),'T004:UTF8','Invalid UTF-8 roundtrip');
try, value=jsondecode(text); catch E, ex=MException('T004:JSONParse','JSON parse rejected'); ex=addCause(ex,E); throw(ex); end
end
function bytes=readBytes(file,limit)
assert(strcmpi(canonical(file),file),'FASTPUB:Canonical','Noncanonical read'); d=dir(file); assert(numel(d)==1&&~d.isdir&&d.bytes<=limit,'T004:ReadBound','Invalid file or size');
fid=fopen(file,'rb'); assert(fid>=0,'T004:Open','Cannot open input');
try
 assert(fseek(fid,0,'eof')==0&&ftell(fid)==d.bytes&&fseek(fid,0,'bof')==0,'T004:Read','Size mismatch');
 if d.bytes==0, bytes=zeros(0,1,'uint8'); else
  [bytes,n]=fread(fid,d.bytes,'*uint8'); [msg,err]=ferror(fid);
  assert(n==d.bytes&&err==0&&ftell(fid)==d.bytes,'T004:Read','Read failed: %s',msg);
 end
 assert(fseek(fid,0,'eof')==0&&ftell(fid)==d.bytes,'T004:Read','Size changed');
catch E, closeOwned(fid,E);
end
closeOwned(fid);
after=dir(file); assert(numel(after)==1&&after.bytes==d.bytes&&after.datenum==d.datenum,'T004:Mutation','Read source changed');
end
function q=identity(file)
assert(strcmpi(canonical(file),file),'FASTPUB:Canonical','Noncanonical input'); d=dir(file); assert(numel(d)==1&&~d.isdir&&d.bytes<=flintmax,'T004:Identity','Invalid file');
fid=fopen(file,'rb'); assert(fid>=0,'T004:Open','Cannot open file');
try
 md=java.security.MessageDigest.getInstance('SHA-256'); crc=java.util.zip.CRC32(); pos=0;
 assert(fseek(fid,0,'eof')==0&&ftell(fid)==d.bytes&&fseek(fid,0,'bof')==0);
 while pos<d.bytes
  n=min(1048576,d.bytes-pos); [b,count]=fread(fid,n,'*uint8'); [msg,err]=ferror(fid);
  assert(count==n&&err==0&&ftell(fid)==pos+n,'T004:Read','Identity read failed: %s',msg);
  signed=typecast(b(:),'int8'); md.update(signed,0,n); crc.update(signed,0,n); pos=pos+n;
 end
 assert(fseek(fid,0,'eof')==0&&ftell(fid)==d.bytes);
 hash=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[])); value=double(crc.getValue());
catch E, closeOwned(fid,E);
end
closeOwned(fid); after=dir(file); assert(numel(after)==1&&after.bytes==d.bytes&&after.datenum==d.datenum,'T004:Mutation','File changed');
q=struct('path',file,'bytes',d.bytes,'sha256',hash,'crc32',value,'mtime',d.datenum);
end
function publish(tmp,dst)
assertNew(dst); assert(isfile(tmp)&&strcmpi(canonical(tmp),tmp)&&strcmp(fileparts(tmp),fileparts(dst)),'T004:Publication','Invalid publication');
f=java.io.RandomAccessFile(tmp,'rw');
try, f.getFD().sync(); catch E, try, f.close(); catch C, E=addCause(E,C); end; rethrow(E); end
f.close();
opts=javaArray('java.nio.file.CopyOption',1); opts(1)=java.nio.file.StandardCopyOption.ATOMIC_MOVE;
java.nio.file.Files.move(java.io.File(tmp).toPath(),java.io.File(dst).toPath(),opts);
assert(~isfile(tmp)&&isfile(dst),'T004:Publication','Publication not completed');
end
function out=archive(root,z,varargin)
% All immediate regular files, no nested paths. Manifest is separate, never includes itself.
assert(isfolder(root)&&strcmpi(canonical(root),root)); assertNew(z); assertNew([z '.sha256']); assertNew([z '.partial.zip']); assertNew([z '.verify']);
d=dir(fullfile(root,'*')); d=d(~ismember({d.name},{'.','..'}));
if ~isempty(varargin)
 assert(~any([d.isdir]),'T004:ArchiveInventory','Unexpected nested runtime evidence');
 assert(all(ismember(varargin{1},{d.name})),'T004:ArchiveInventory','Missing required runtime artifact');
end
d=d(~[d.isdir]); names=sort({d.name});
for k=1:numel(names), assert(strcmpi(char(java.io.File(fullfile(root,names{k})).getCanonicalPath()),fullfile(root,names{k})),'T004:ArchivePath','Noncanonical input'); end
assert(~isempty(names)&&~any(strcmp(names,'archive_manifest.json'))&&numel(unique(lower(string(names))))==numel(names),'T004:ArchiveInventory','Invalid inventory');
assert(all(cellfun(@(n)~isempty(regexp(n,'^[A-Za-z0-9_.-]+$','once'))&&~any(strcmp(n,{'.','..'})),names)),'T004:ArchivePath','Unsafe archive name');
rows=cell(1,numel(names)); total=0;
for k=1:numel(names), rows{k}=identity(fullfile(root,names{k})); total=total+rows{k}.bytes; end
assert(total<=512*2^20,'T004:ArchiveBound','Archive payload too large');
manifest=writeJSON(fullfile(root,'archive_manifest.json'),rows);
names{end+1}='archive_manifest.json'; rows{end+1}=manifest;
tmp=[z '.partial.zip']; zip(tmp,names,root);
j=java.util.zip.ZipFile(tmp);
try
 en=j.entries(); seen={};
 while en.hasMoreElements()
  e=en.nextElement(); n=char(e.getName()); k=find(strcmp(n,names));
  assert(isscalar(k)&&~e.isDirectory()&&~any(strcmp(n,seen))&&double(e.getSize())==rows{k}.bytes&&double(e.getCrc())==rows{k}.crc32,'T004:ArchiveInventory','ZIP inventory/CRC mismatch'); seen{end+1}=n;
 end
 assert(numel(seen)==numel(names));
catch E, try, j.close(); catch C, E=addCause(E,C); end; rethrow(E); end
j.close();
verify=[z '.verify']; assert(java.io.File(verify).mkdir(),'T004:ArchivePath','Verify directory exists');
unzip(tmp,verify);
d=dir(fullfile(verify,'*')); d=d(~ismember({d.name},{'.','..'})); assert(~any([d.isdir])&&isequal(sort({d.name}),sort(names)));
for k=1:numel(names)
 a=identity(fullfile(verify,names{k})); assert(a.bytes==rows{k}.bytes&&a.crc32==rows{k}.crc32&&strcmp(a.sha256,rows{k}.sha256));
 assert(isequal(rows{k},identity(fullfile(root,names{k}))),'T004:Mutation','Archive source changed');
end
before=identity(tmp); publish(tmp,z); out=identity(z); assert(sameBytes(before,out));
publishBytes([z '.sha256'],uint8([out.sha256 newline]));
end

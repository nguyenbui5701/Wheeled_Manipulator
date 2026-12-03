function out=t004_io(action,varargin)
% Checked bounded binary I/O, immutable publication and flat archive. Private new directories only.
switch action
 case 'hash'
  out=identity(varargin{1});
 case 'readjson'
  raw=readBytes(varargin{1},8*2^20); out=decodeJSON(raw);
 case 'json'
  dst=varargin{1}; data=varargin{2};
  bytes=unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8');
  assert(numel(bytes)<=8*2^20,'T004:JSONBound','JSON exceeds 8 MiB');
  tmp=[dst '.partial']; assert(~isfile(tmp)&&~isfile(dst)&&~isfolder(dst),'T004:Exists','Existing evidence');
  writeBytes(tmp,bytes); raw=readBytes(tmp,8*2^20); assert(isequal(raw(:),bytes(:)),'T004:JSONBytes','JSON bytes differ');
  decoded=decodeJSON(raw); %#ok<NASGU> parse before publication
  before=identity(tmp); publish(tmp,dst);
  out=identity(dst); assert(strcmp(out.sha256,before.sha256)&&out.bytes==before.bytes);
  assert(isequal(readBytes(dst,8*2^20),raw),'T004:JSONBytes','Published JSON differs');
  assert(isequaln(t004_io('readjson',dst),decoded),'T004:JSONSemantic','Published decode differs');
 case 'journal'
  dst=varargin{1}; data=varargin{2}; validateJournal(data);
  out=t004_io('json',dst,data); decoded=t004_io('readjson',dst); validateJournal(decoded);
  assert(isequaln(decoded,data),'T004:JournalSemantic','Typed journal readback differs');
 case 'case_terminal'
  dst=varargin{1}; data=varargin{2}; validateCase(data);
  out=t004_io('json',dst,data); decoded=t004_io('readjson',dst); validateCase(decoded);
  assert(isequaln(decoded,jsondecode(jsonencode(data))),'T004:CaseSemantic','Case readback differs');
 case 'validate_journal'
  validateJournal(varargin{1}); out=true;
 case 'bit_equal'
  out=bitEqual(varargin{1},varargin{2});
 case 'mat'
  dst=varargin{1}; payload=varargin{2};
  assert(~isfile(dst)&&~isfile([dst '.partial']),'T004:Exists','Existing evidence');
  tmp=[dst '.partial']; save(tmp,'payload','-v7');
  a=load(tmp,'-mat','payload'); assert(bitEqual(payload,a.payload),'T004:MATReadback','MAT bit/class/shape differs');
  before=identity(tmp); publish(tmp,dst); out=identity(dst); assert(strcmp(before.sha256,out.sha256)&&before.bytes==out.bytes);
 case 'archive'
  out=archive(varargin{:});
 case 'bytes'
  dst=varargin{1}; bytes=varargin{2}; assert(isa(bytes,'uint8')); tmp=[dst '.partial'];
  assert(~isfile(dst)&&~isfile(tmp),'T004:Exists','Existing evidence');
  writeBytes(tmp,bytes); assert(isequal(readBytes(tmp,numel(bytes)),bytes(:)));
  before=identity(tmp); publish(tmp,dst); out=identity(dst); assert(strcmp(out.sha256,before.sha256)&&out.bytes==before.bytes);
 otherwise, error('T004:IOAction','Unknown action');
end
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
assert(~isfile(file)&&~isfolder(file),'T004:Exists','Existing file');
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
d=dir(file); assert(numel(d)==1&&~d.isdir&&d.bytes<=limit,'T004:ReadBound','Invalid file or size');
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
file=char(java.io.File(file).getCanonicalPath()); d=dir(file); assert(numel(d)==1&&~d.isdir&&d.bytes<=flintmax,'T004:Identity','Invalid file');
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
assert(isfile(tmp)&&~isfile(dst)&&~isfolder(dst)&&strcmp(fileparts(tmp),fileparts(dst)),'T004:Publication','Invalid publication');
f=java.io.RandomAccessFile(tmp,'rw');
try, f.getFD().sync(); catch E, try, f.close(); catch C, E=addCause(E,C); end; rethrow(E); end
f.close();
opts=javaArray('java.nio.file.CopyOption',1); opts(1)=java.nio.file.StandardCopyOption.ATOMIC_MOVE;
java.nio.file.Files.move(java.io.File(tmp).toPath(),java.io.File(dst).toPath(),opts);
assert(~isfile(tmp)&&isfile(dst),'T004:Publication','Publication not completed');
end
function out=archive(root,z,varargin)
% All immediate regular files, no nested paths. Manifest is separate, never includes itself.
assert(isfolder(root)&&isfolder(fileparts(z))&&~isfile(z)&&~isfile([z '.sha256'])&&~isfile([z '.partial.zip']),'T004:ArchivePath','Invalid archive destination');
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
manifest=t004_io('json',fullfile(root,'archive_manifest.json'),rows);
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
before=identity(tmp); publish(tmp,z); out=identity(z); assert(strcmp(before.sha256,out.sha256)&&before.bytes==out.bytes);
t004_io('bytes',[z '.sha256'],uint8([out.sha256 newline]));
end
function ok=bitEqual(a,b)
% Lossless MAT v7 readback: class, dimensions, signed zeros and NaN payload bits.
ok=strcmp(class(a),class(b))&&isequal(size(a),size(b))&&issparse(a)==issparse(b);
if ~ok, return; end
if isnumeric(a)
 if issparse(a)||isreal(a)~=isreal(b), ok=false; return; end
 if isreal(a), ok=isequal(typecast(a(:),'uint8'),typecast(b(:),'uint8'));
 else
  ok=isequal(typecast(real(a(:)),'uint8'),typecast(real(b(:)),'uint8'))&&isequal(typecast(imag(a(:)),'uint8'),typecast(imag(b(:)),'uint8'));
 end
elseif isstruct(a)
 f=fieldnames(a); ok=isequal(f,fieldnames(b));
 if ok
  for i=1:numel(a)
   for j=1:numel(f)
    if ~bitEqual(a(i).(f{j}),b(i).(f{j})), ok=false; return; end
   end
  end
 end
elseif iscell(a)
 for i=1:numel(a), if ~bitEqual(a{i},b{i}), ok=false; return; end, end
elseif islogical(a)||ischar(a)||isstring(a)
 ok=isequal(a,b);
else
 ok=false;
end
end
function validateJournal(q)
assert(isstruct(q)&&isscalar(q),'T004:JournalType','Journal must be scalar struct');
assert(isequal(sort(fieldnames(q)),sort({'tick';'previous_sha256';'mat';'rows';'completed_substeps';'phase';'accepted_steps';'accepted_ticks';'J';'interval'})),'T004:JournalType','Wrong journal fields');
for f={'tick','rows','completed_substeps','accepted_steps','accepted_ticks'}
 v=q.(f{1}); assert(isnumeric(v)&&isreal(v)&&isscalar(v)&&isfinite(v)&&v>=0&&v==fix(v),'T004:JournalType','Invalid count %s',f{1});
end
assert(q.rows<=26&&q.completed_substeps<=5&&q.accepted_ticks==q.tick+double(q.completed_substeps==5)&&q.accepted_steps==5*q.tick+q.completed_substeps&&(q.completed_substeps==0||q.rows>=1+5*q.completed_substeps)&&isnumeric(q.J)&&isscalar(q.J)&&isreal(q.J)&&isfinite(q.J)&&q.J>=0&&ischar(q.phase)&&isrow(q.phase),'T004:JournalType','Invalid journal values');
assert(ischar(q.previous_sha256)&&(strcmp(q.previous_sha256,'GENESIS')||~isempty(regexp(q.previous_sha256,'^[0-9a-f]{64}$','once'))),'T004:JournalType','Invalid chain identity');
assert(isstruct(q.mat)&&isscalar(q.mat)&&ischar(q.mat.path)&&ischar(q.mat.sha256)&&~isempty(regexp(q.mat.sha256,'^[0-9a-f]{64}$','once'))&&isnumeric(q.mat.bytes)&&isscalar(q.mat.bytes)&&isfinite(q.mat.bytes)&&q.mat.bytes>=0&&q.mat.bytes==fix(q.mat.bytes)&&isnumeric(q.mat.crc32)&&isscalar(q.mat.crc32)&&isfinite(q.mat.crc32)&&q.mat.crc32>=0&&q.mat.crc32<=2^32-1&&q.mat.crc32==fix(q.mat.crc32)&&isnumeric(q.mat.mtime)&&isscalar(q.mat.mtime)&&isfinite(q.mat.mtime),'T004:JournalType','Invalid MAT identity');
v=q.interval; assert(isstruct(v)&&isscalar(v)&&islogical(v.attempted)&&isscalar(v.attempted)&&isequal(v.tick,q.tick)&&isequal(v.completed_substeps,q.completed_substeps)&&strcmp(v.phase,q.phase),'T004:JournalType','Invalid interval');
u=v.applied; if isempty(u), u=v.command; end
expect=t004_metrics([],'interval',q.tick,v.command,u,v.attempted,q.completed_substeps,q.phase);
assert(isequaln(v,expect),'T004:JournalSemantic','Interval fields inconsistent');
end
function validateCase(q)
assert(isstruct(q)&&isscalar(q)&&any(strcmp(q.mode,{'ZERO','PAPER_OPPOSING'}))&&isnumeric(q.requested_T)&&isscalar(q.requested_T)&&q.requested_T==5,'T004:CaseType','Invalid case identity');
assert(any(strcmp(q.status,{'HOLD','FAILED_PARTIAL','FULL_HORIZON_RECORDED_PENDING_SA'}))&&any(strcmp(q.derived_status,{'HOLD','RECORDED_PENDING_SA'})),'T004:CaseType','Invalid case status');
for f={'accepted_ticks','accepted_steps','journal_count','control_interval_count','solver_count','admitted_commands'}
 v=q.(f{1}); assert(isnumeric(v)&&isreal(v)&&isscalar(v)&&isfinite(v)&&v>=0&&v==fix(v),'T004:CaseType','Invalid count');
end
assert(q.accepted_ticks<=100&&q.accepted_steps<=500&&q.accepted_ticks==floor(q.accepted_steps/5)&&q.journal_count==q.control_interval_count&&q.journal_count<=100&&q.solver_count<=q.journal_count&&q.admitted_commands<=q.solver_count);
assert(isstruct(q.metric)&&isscalar(q.metric)&&islogical(q.metric.full_horizon)&&isscalar(q.metric.full_horizon)&&q.metric.steps==q.accepted_steps&&q.metric.control_ticks<=q.admitted_commands&&q.metric.command_ticks==q.admitted_commands);
assert(isnumeric(q.metric.J)&&isscalar(q.metric.J)&&isfinite(q.metric.J)&&q.metric.J>=0&&isnumeric(q.metric.U2)&&isscalar(q.metric.U2)&&isfinite(q.metric.U2)&&q.metric.U2>=0);
if strcmp(q.status,'FULL_HORIZON_RECORDED_PENDING_SA')
 assert(q.accepted_ticks==100&&q.accepted_steps==500&&q.journal_count==100&&q.solver_count==100&&q.admitted_commands==100&&q.metric.full_horizon&&q.metric.violations==0&&isempty(q.failed_tick),'T004:CaseSemantic','Incomplete full horizon');
else
 assert(~isempty(q.failed_tick)&&~isempty(q.failed_phase),'T004:CaseSemantic','Missing failure location');
end
end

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
 case 'mat'
  dst=varargin{1}; payload=varargin{2};
  assert(~isfile(dst)&&~isfile([dst '.partial']),'T004:Exists','Existing evidence');
  tmp=[dst '.partial']; save(tmp,'payload','-v7');
  a=load(tmp,'-mat','payload'); assert(isequaln(payload,a.payload),'T004:MATReadback','MAT differs');
  before=identity(tmp); publish(tmp,dst); out=identity(dst); assert(strcmp(before.sha256,out.sha256)&&before.bytes==out.bytes);
 case 'archive'
  out=archive(varargin{1},varargin{2});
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
function out=archive(root,z)
% All immediate regular files, no nested paths. Manifest is separate, never includes itself.
assert(isfolder(root)&&isfolder(fileparts(z))&&~isfile(z)&&~isfile([z '.sha256'])&&~isfile([z '.partial.zip']),'T004:ArchivePath','Invalid archive destination');
d=dir(fullfile(root,'*')); d=d(~[d.isdir]); names=sort({d.name});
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

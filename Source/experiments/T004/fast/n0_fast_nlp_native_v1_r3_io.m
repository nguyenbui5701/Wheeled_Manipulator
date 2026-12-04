function id=n0_fast_nlp_native_v1_r3_io(action,pub,stage,name,obj,varargin)
% Same production boundary used by Q0 and native. No publisher weakening.
% Reserve before writes including temporary MAT + destination (2 copies).
assert(ischar(name)&&isrow(name)&&~isempty(regexp(name,'^[A-Za-z0-9_.-]+$','once'))&&~any(strcmp(name,{'.','..'})));
dst=fullfile(stage,name); assert(isfolder(stage)&&strcmpi(char(java.io.File(stage).getCanonicalPath()),stage));
switch action
 case 'reserve'
  room(stage,varargin{1}); id=[];
 case 'json'
  cap=2^16; if ~isempty(varargin), cap=varargin{1}; end
  assert(cap<=2^21); room(stage,cap);
  b=unicode2native([jsonencode(obj,'PrettyPrint',true) newline],'UTF-8'); assert(numel(b)<=cap,'R3:JSONBound','Receipt exceeds cap');
  id=pub('json',dst,obj); assert(id.bytes<=cap&&isequaln(pub('hash',dst),id));
 case 'mat'
  cap=2^20; room(stage,2*cap);
  % Uncompressed variable bytes bound before temporary file creation;
  % v7 file header/serialization overhead still checked, not hard peak RAM.
  payload=obj; w=whos('payload'); assert(w.bytes<=cap-2^16,'R3:MATBound','Payload exceeds conservative MAT input cap');
  tmp=[dst '.work.mat']; assert(~isfile(tmp)&&~isfolder(tmp)&&~isfile(dst)&&~isfolder(dst),'R3:MATExists','MAT target/temporary already exists');
  save(tmp,'payload','-v7'); a=pub('hash',tmp); assert(a.bytes<=cap,'R3:MATBound','MAT exceeds cap');
  v=load(tmp,'payload'); assert(isequaln(v.payload,payload),'R3:MATReadback','MAT mismatch');
  fid=fopen(tmp,'rb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); [bytes,k]=fread(fid,a.bytes,'*uint8'); [~,er]=ferror(fid); assert(k==a.bytes&&er==0); clear own
  id=pub('bytes',dst,bytes); assert(id.bytes==a.bytes&&id.crc32==a.crc32&&strcmp(id.sha256,a.sha256)); v=load(dst,'payload'); assert(isequaln(v.payload,payload)); delete(tmp);
 case 'log'
  b=uint8(unicode2native(obj,'UTF-8')); cap=2^21;
  if numel(b)>cap
   md=java.security.MessageDigest.getInstance('SHA-256'); md.update(typecast(b(:),'int8')); h=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[]));
   n0_fast_nlp_native_v1_r3_io('json',pub,stage,[name '_overflow.json'],struct('bytes',numel(b),'sha256',h,'full_transcript_published',false,'status','HOLD'));
   error('NATIVE:TranscriptBound','Native transcript exceeds cap');
  end
  room(stage,cap); id=pub('bytes',dst,b); assert(id.bytes==numel(b)&&isequaln(pub('hash',dst),id));
 otherwise, error('R3:IOAction','Unknown action');
end
end
function room(stage,add)
d=dir(fullfile(stage,'*')); d=d(~ismember({d.name},{'.','..'})); assert(~any([d.isdir]),'R3:StageShape','Nested stage payload');
cap=44*2^20; maxFiles=220;
if contains(fileparts(stage),'FAST_Q5B_NLP_NATIVE_V1_R3_Q0_'), cap=24*2^20-2^18; maxFiles=155; end
assert(sum([d.bytes])+add<=cap&&numel(d)<maxFiles,'R3:StageBound','Stage resource bound');
end

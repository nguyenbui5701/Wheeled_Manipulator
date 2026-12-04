function out=n0_fast_nlp_native_v1_r3_typed(action,x)
% Bounded lossless JSON envelope. Native input remains untouched.
switch action
 case 'exact', assert(iscell(x)&&numel(x)==2); out=exact(x{1},x{2},0);
 case 'pack'
  out=pack(x,0); assert(isequaln(x,unpack(out,0)),'R3:Roundtrip','Typed input mismatch');
 case 'unpack', out=unpack(x,0);
 case 'diagnostic'
  try
   a=pack(x,0); assert(isequaln(x,unpack(a,0)),'R3:Roundtrip','Typed diagnostic mismatch');
   out=struct('complete',true,'reason','','typed',a);
  catch E
   out=struct('complete',false,'reason',E.identifier,'class',class(x),'shape',[],'count',[],'shape_recorded',false);
   try
    dims=builtin('size',x); count=builtin('numel',x);
    if numel(dims)<=128, out.shape=dims; out.count=count; out.shape_recorded=true; end
   catch
   end
  end
 otherwise, error('R3:TypedAction','Unknown action');
end
end
function a=pack(x,depth)
assert(ischar(x)||isnumeric(x)||islogical(x)||isstring(x)||iscell(x),'R3:TypedType','Unsupported input class %s',class(x));
assert(depth<=4&&ndims(x)<=8&&numel(x)<=1024,'R3:TypedBound','Input bound');
a=struct('class',class(x),'shape',double(size(x)),'rank',ndims(x),'count',numel(x),'encoding','','values',[]);
if ischar(x)
 a.encoding='UTF16_COLUMN_MAJOR'; a.values=double(uint16(x(:)))';
elseif isnumeric(x)&&isreal(x)&&~issparse(x)&&any(strcmp(class(x),{'double','single','uint8','int8','uint16','int16','uint32','int32','uint64','int64'}))
 [~,~,endian]=computer; assert(strcmp(endian,'L'),'R3:TypedEndian','Expected little-endian host');
 a.encoding='NATIVE_LE_BYTES'; a.values=double(typecast(x(:),'uint8'))';
elseif islogical(x)&&~issparse(x)
 a.encoding='LOGICAL_COLUMN_MAJOR'; a.values=double(x(:))';
elseif isstring(x)||iscell(x)
 assert(numel(x)<=32,'R3:TypedBound','Container bound');
 a.encoding='CHILD_ENVELOPES'; v=cell(1,numel(x));
 for j=1:numel(x)
  if isstring(x), assert(~ismissing(x(j)),'R3:TypedType','Missing string'); y=char(x(j)); else, y=x{j}; end
  v{j}=pack(y,depth+1);
 end
 a.values=v;
else, error('R3:TypedType','Unsupported input class %s',class(x));
end
end
function x=unpack(a,depth)
assert(depth<=4&&isstruct(a)&&isscalar(a)&&all(isfield(a,{'class','shape','rank','count','encoding','values'})),'R3:TypedSchema','Invalid envelope');
s=double(a.shape(:)'); n=a.count;
assert(numel(s)>=2&&numel(s)<=8&&a.rank==numel(s)&&all(isfinite(s))&&all(s>=0)&&all(s==fix(s))&&prod(s)==n&&isscalar(n)&&n>=0&&n<=1024,'R3:TypedSchema','Invalid shape/count');
v=a.values;
switch a.encoding
 case 'UTF16_COLUMN_MAJOR'
  assert(strcmp(a.class,'char')); v=ints(v,65535,n); x=reshape(char(uint16(v)),s);
 case 'LOGICAL_COLUMN_MAJOR'
  assert(strcmp(a.class,'logical')); x=reshape(logical(ints(v,1,n)),s);
 case 'NATIVE_LE_BYTES'
  [~,~,endian]=computer; assert(strcmp(endian,'L'),'R3:TypedEndian','Expected little-endian host');
  types={'double','single','uint8','int8','uint16','int16','uint32','int32','uint64','int64'}; sizes=[8 4 1 1 2 2 4 4 8 8];
  j=find(strcmp(a.class,types)); assert(isscalar(j)); v=uint8(ints(v,255,n*sizes(j))); x=reshape(typecast(v,a.class),s);
 case 'CHILD_ENVELOPES'
  assert(n<=32&&any(strcmp(a.class,{'cell','string'})));
  if isstruct(v), v=num2cell(v); elseif isempty(v), v={}; end
  assert(iscell(v)&&numel(v)==n);
  if strcmp(a.class,'cell'), x=cell(s); else, x=strings(s); end
  for j=1:n
   y=unpack(v{j},depth+1);
   if iscell(x), x{j}=y; else, assert(ischar(y)&&(isrow(y)||isempty(y))); x(j)=string(y); end
  end
 otherwise, error('R3:TypedSchema','Unknown encoding');
end
assert(strcmp(class(x),a.class)&&isequal(size(x),s)&&ndims(x)==a.rank&&numel(x)==n,'R3:TypedSchema','Reconstruction mismatch');
end
function v=ints(v,maxval,n)
assert(isnumeric(v)&&isreal(v)&&~issparse(v)&&numel(v)==n&&all(isfinite(v(:)))&&all(v(:)>=0&v(:)<=maxval&v(:)==fix(v(:))),'R3:TypedSchema','Invalid code units');
v=double(v(:)');
end
function ok=exact(a,b,depth)
% Lossless comparison for stored plain MATLAB types. No coercion of class,
% shape, numeric bits or signed zero; bounded nesting, no object dispatch.
ok=depth<=16&&strcmp(class(a),class(b))&&isequal(size(a),size(b));
if ~ok, return; end
if isnumeric(a)
 ok=isreal(a)&&isreal(b)&&~issparse(a)&&~issparse(b);
 if ok, ok=isequal(typecast(a(:),'uint8'),typecast(b(:),'uint8')); end
elseif islogical(a)||ischar(a)||isstring(a)
 ok=isequaln(a,b);
elseif iscell(a)
 for k=1:numel(a), if ~exact(a{k},b{k},depth+1), ok=false; return; end; end
elseif isstruct(a)
 f=sort(fieldnames(a)); ok=isequal(f,sort(fieldnames(b))); if ~ok, return; end
 for k=1:numel(a), for j=1:numel(f), if ~exact(a(k).(f{j}),b(k).(f{j}),depth+1), ok=false; return; end; end; end
else, ok=false;
end
end

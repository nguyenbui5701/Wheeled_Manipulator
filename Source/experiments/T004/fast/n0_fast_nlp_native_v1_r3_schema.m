function out=n0_fast_nlp_native_v1_r3_schema(action,varargin)
switch action
 case 'inventory'
  actual=varargin{1}; expected=varargin{2}; emit=varargin{3}; prefix=varargin{4};
  [~,v]=n0_fast_nlp_native_v1_r2_inventory(actual,expected);
  d=n0_fast_nlp_native_v1_r3_typed('diagnostic',actual);
  raw=struct('schema','R3_INVENTORY_V1','input',d,'expected',{expected});
  if v.valid
   assert(d.complete); ri=emit([prefix '_inventory_raw.json'],raw);
   checkRaw(ri,actual,true); ni=emit([prefix '_inventory_normalized.json'],v);
   nv=n0_fast_pub('readjson',ni.path); assert(isequaln(n0_fast_pub('hash',ni.path),ni)&&nv.valid);
  else
   primary=MException('NATIVE:Inventory','Exact five-oracle inventory required');
   % Write raw and normalized independently. Invalid textual names may
   % themselves be unpublishable; keep the first rejection authoritative.
   try, ri=emit([prefix '_inventory_raw.json'],raw); checkRaw(ri,actual,d.complete); catch W, n0_fast_nlp_native_v1_r3_first(emit,[prefix '_inventory_raw_failure.json'],primary,W.identifier); end
   try, emit([prefix '_inventory_normalized.json'],v); catch W, n0_fast_nlp_native_v1_r3_first(emit,[prefix '_inventory_normalized_failure.json'],primary,W.identifier); end
   throw(primary);
  end
  out=v;
 case 'registration'
  row=varargin{1};
  out=isstruct(row)&&isscalar(row)&&ischar(row.name)&&isrow(row.name)&&ischar(row.type)&&isrow(row.type)&&strcmp(row.name,row.requested)&&strcmp(row.type,'CallbackInternal')&&validCount(row.n_in)&&validCount(row.n_out)&&row.n_in==row.expected_n_in&&row.n_out==row.expected_n_out&&numel(row.input)==row.n_in&&numel(row.output)==row.n_out&&all(cellfun(@(x)islogical(x.exact)&&isscalar(x.exact)&&x.exact,row.input))&&all(cellfun(@(x)islogical(x.exact)&&isscalar(x.exact)&&x.exact,row.output));
 case 'return'
  ret=varargin{1}; nx=varargin{2}; ng=varargin{3};
  out=isstruct(ret)&&isscalar(ret)&&isequal(sort(fieldnames(ret)),sort({'x';'f';'g';'lam_x';'lam_g'}));
  if out, out=shape(ret.x,nx)&&shape(ret.f,1)&&shape(ret.g,ng)&&shape(ret.lam_x,nx)&&shape(ret.lam_g,ng); end
 case 'stats'
  s=varargin{1}; out=isstruct(s)&&isscalar(s);
  names={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
  if ~out, return; end
  for k=1:5
   for prefix={'n_call_','t_wall_','t_proc_'}
    key=[prefix{1} names{k}]; if ~isfield(s,key), out=false; return; end
    x=s.(key); out=out&&isnumeric(x)&&isreal(x)&&isscalar(x)&&isfinite(x)&&x>=0;
    if out&&strcmp(prefix{1},'n_call_'), out=x==fix(x); end
    if ~out, return; end
   end
  end
  f=fieldnames(s); out=~any(startsWith(f,'n_call_nlp_')&~ismember(f,strcat('n_call_',names)));
 case 'ledger'
  v=varargin{1}; out=all(v.T==v.A+v.R)&&all(v.A==v.success+v.failed)&&sum(v.A)<=20000;
 case 'terminal'
  v=varargin{1}; out=isstruct(v)&&isscalar(v)&&ischar(v.status)&&isrow(v.status)&&islogical(v.cleanup_pass)&&isscalar(v.cleanup_pass)&&islogical(v.post_identity_pass)&&isscalar(v.post_identity_pass)&&v.retry_count==0;
 otherwise, error('R3:SchemaAction','Unknown action');
end
end
function ok=validCount(x), ok=isnumeric(x)&&isreal(x)&&isscalar(x)&&isfinite(x)&&x>=0&&x==fix(x); end
function ok=shape(x,n), ok=isa(x,'double')&&isreal(x)&&~issparse(x)&&isequal(size(x),[n 1])&&all(isfinite(x(:))); end
function checkRaw(id,actual,complete)
assert(isequaln(n0_fast_pub('hash',id.path),id)); r=n0_fast_pub('readjson',id.path);
assert(r.input.complete==complete);
if complete, x=n0_fast_nlp_native_v1_r3_typed('unpack',r.input.typed); assert(isequaln(x,actual),'R3:InventoryRoundtrip','Raw inventory reconstruction mismatch'); end
end

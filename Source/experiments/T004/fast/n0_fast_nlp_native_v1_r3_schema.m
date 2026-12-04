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
  out=registrationValid(varargin{1});
 case 'publish'
  emit=varargin{1}; name=varargin{2}; value=varargin{3};
  out=emit(name,value);
  assert(isequaln(n0_fast_pub('hash',out.path),out)&&isequaln(n0_fast_pub('readjson',out.path),jsondecode(jsonencode(value))),'R3:PayloadReadback','Full payload readback mismatch');
 case 'projection'
  out=projectionGate(varargin{1},varargin{2},@n0_fast_nlp_native_v1_r3_typed);
 case 'reconcile'
  ledger=varargin{1}; stats=varargin{2}; pre=varargin{3};
  [ok,a]=n0_fast_nlp_native_v1_reconcile(ledger,stats);
  a.ledger_phase='POST_RECONCILE';
  if ~pre.fatal&&a.ledger.fatal, a.transition='RECONCILE_HOLD'; else, a.transition='UNCHANGED'; end
  assert(accountReadback(jsondecode(jsonencode(a)),stats,pre),'R3:AccountingPhase','Reconcile snapshot contract mismatch');
  out=struct('ok',ok,'account',a);
 case 'account_readback'
  out=accountReadback(varargin{1},varargin{2},varargin{3});
 case 'diagnostic'
  out=diagnostics(varargin{:});
 case 'registration_readback'
  row=varargin{1}; if numel(varargin)==2, typed=varargin{2}; else, typed=@n0_fast_nlp_native_v1_r3_typed; end; out=registrationReadback(row,typed);
 case {'verify_projection','projection_readback'}
  pub=varargin{1}; raw=varargin{2}; account=varargin{3}; log=varargin{4}; id=varargin{5};
  for z={raw,account,log,id}, v=z{1}; assert(isequaln(pub('hash',v.path),v)); end
  if numel(varargin)==6, typed=varargin{6}; else, typed=@n0_fast_nlp_native_v1_r3_typed; end
  v=load(raw.path,'payload'); p=v.payload; gate=projectionGate(p.stats,p.projection,typed);
  d=pub('readjson',id.path); a=pub('readjson',account.path);
  assert(isequaln(gate,p.projection.gate)&&isequaln(d.projection,jsondecode(jsonencode(gate)))&&isequaln(d.raw,raw)&&isequaln(d.account,account)&&isequaln(d.log,log),'R3:StatsProjectionEvidence','Projection raw/receipt mismatch');
  assert(strcmp(p.ledger_phase,'POST_CALL_PRE_RECONCILE')&&accountReadback(a,p.stats,p.ledger),'R3:AccountReadback','Raw statistics/account/ledger phase mismatch');
  dExpected=diagnostics(fileread(log.path),p.warning,p.warning_id,a.ledger,p.diagnostic_prefix);
  assert(isequaln(d.diagnostic,jsondecode(jsonencode(dExpected))),'R3:DiagnosticReadback','Diagnostic payload/log mismatch');
  if ~isfield(p,'classification'), [~,nm]=fileparts(id.path); assert(strcmp(nm,[p.diagnostic_prefix '_diagnostics'])); end
  out=gate.pass&&a.stats_known&&a.counts_match&&all(a.fields_present(:))&&strcmp(a.transition,'UNCHANGED');
  if strcmp(action,'verify_projection'), assert(out,'R3:StatsProjectionAdmission','Mandatory independent statistics proof failed'); end
 case 'return'
  ret=varargin{1}; nx=varargin{2}; ng=varargin{3};
  out=isstruct(ret)&&isscalar(ret)&&isequal(sort(fieldnames(ret)),sort({'x';'f';'g';'lam_x';'lam_g'}));
  if out, out=shape(ret.x,nx)&&shape(ret.f,1)&&shape(ret.g,ng)&&shape(ret.lam_x,nx)&&shape(ret.lam_g,ng); end
 case 'stats'
  out=statsValid(varargin{1});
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
function v=errorSummary(e)
v=struct('present',~isempty(e),'id','','message','');
if v.present, v.id=e.id; v.message=e.message; end
end
function ok=registrationReadback(r,typed)
% JSON container shape is not authoritative; typed diagnostic envelopes are.
if isstruct(r.input), r.input=num2cell(r.input); end
if isstruct(r.output), r.output=num2cell(r.output); end
if isstruct(r.raw_arity), r.raw_arity=num2cell(r.raw_arity); end
ok=registrationValid(r);
if ~ok, return; end
ok=typed('exact',{decode(r.raw_name,typed),r.name})&&typed('exact',{decode(r.raw_type,typed),r.type})&&numel(r.raw_arity)==4;
counts=[r.n_in r.n_out r.expected_n_in r.expected_n_out];
for k=1:4, x=decode(r.raw_arity{k},typed); ok=ok&&isnumeric(x)&&isscalar(x)&&double(x)==counts(k); end
for group={r.input,r.output}
 a=group{1};
 for k=1:numel(a)
  v=a{k}; dims=decode(v.raw_dims,typed); count=decode(v.raw_nnz,typed);
  ok=ok&&typed('exact',{decode(v.raw_name,typed),v.name})&&typed('exact',{decode(v.raw_expected,typed),v.expected_name})&&isequaln(decode(v.raw_equal,typed),true)&&isequal(double(dims(:)),double(v.size(:)))&&isnumeric(count)&&isscalar(count)&&double(count)==v.nnz&&strcmp(v.name,v.expected_name);
 end
end
end
function x=decode(v,typed)
assert(v.complete); x=typed('unpack',v.typed);
end

function out=registrationValid(row)
out=isstruct(row)&&isscalar(row)&&ischar(row.name)&&isrow(row.name)&&ischar(row.type)&&isrow(row.type)&&strcmp(row.name,row.requested)&&strcmp(row.type,'CallbackInternal')&&validCount(row.n_in)&&validCount(row.n_out)&&row.n_in==row.expected_n_in&&row.n_out==row.expected_n_out&&numel(row.input)==row.n_in&&numel(row.output)==row.n_out&&all(cellfun(@(x)islogical(x.exact)&&isscalar(x.exact)&&x.exact,row.input))&&all(cellfun(@(x)islogical(x.exact)&&isscalar(x.exact)&&x.exact,row.output));
end
function out=projectionGate(stats,p,typed)

  % Independent of ledger.fatal: an expected latch cannot bypass this gate.
  flags={'native_read','forwarded_read','equal'};
  assert(isstruct(p)&&isscalar(p)&&all(isfield(p,[flags {'native_error','forwarded_error','equality_error','forwarded'}])));
  for k=1:3, assert(islogical(p.(flags{k}))&&isscalar(p.(flags{k}))); end
  validNative=p.native_read&&statsValid(stats);
  validForwarded=p.forwarded_read&&statsValid(p.forwarded);
  exact=false; comparisonError=[];
  if validNative&&validForwarded&&isempty(p.equality_error), try, exact=typed('exact',{stats,p.forwarded}); catch E, comparisonError=struct('id',E.identifier,'message',E.message); end; end
  out=struct('native_read',p.native_read,'forwarded_read',p.forwarded_read,'reported_equal',p.equal,'exact_equal',exact,'native_schema',validNative,'forwarded_schema',validForwarded,'native_error',errorSummary(p.native_error),'forwarded_error',errorSummary(p.forwarded_error),'equality_error',errorSummary(p.equality_error),'comparison_error',errorSummary(comparisonError),'pass',false);
  out.pass=validNative&&validForwarded&&p.equal&&exact&&isempty(p.native_error)&&isempty(p.forwarded_error)&&isempty(p.equality_error)&&isempty(comparisonError);
end
function out=accountReadback(a,stats,v)

  names={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'}; calls=zeros(1,5); wall=calls; cpu=calls; present=false(5,3); known=true;
  for k=1:5
   keys={['n_call_' names{k}],['t_wall_' names{k}],['t_proc_' names{k}]};
   for j=1:3
    if ~isstruct(stats)||~isfield(stats,keys{j}), known=false; continue; end
    x=stats.(keys{j});
    if ~isnumeric(x)||~isreal(x)||~isscalar(x)||~isfinite(x)||x<0, known=false; continue; end
    present(k,j)=true;
    if j==1, calls(k)=x; known=known&&x==fix(x); elseif j==2, wall(k)=x; else, cpu(k)=x; end
   end
  end
  extra=fieldnames(stats); extra=extra(startsWith(extra,'n_call_nlp_')&~ismember(extra,strcat('n_call_',names)));
  out=isequal(a.fields_present,present)&&isequal(a.native_calls(:),calls(:))&&isequal(a.native_wall_s(:),wall(:))&&isequal(a.native_cpu_s(:),cpu(:))&&a.stats_known==known&&a.counts_match==(known&&isequal(calls(:),v.T(:)))&&a.eligible==(known&&isempty(extra)&&v.eligible&&isequal(calls(:),v.T(:)))&&isequal(sort(cellstr(string(a.unexpected_paths(:)))),sort(cellstr(string(extra(:)))))&&phaseMatch(v,a.ledger,a.eligible,a.ledger_phase,a.transition);
end
function out=statsValid(s)
out=isstruct(s)&&isscalar(s);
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
end
function d=diagnostics(s,w,wi,L,prefix)
% Diagnostic classification only: never clear/suppress warnings or relax
% existing gates. Full transcript remains the source of truth.
lines=splitlines(string(s)); hit=contains(lower(lines),["warning","failed","nan detected","inf detected","error in"]);
known=false(size(lines));
if strcmp(prefix,'fixture_native_1')&&L.fatal&&strcmp(L.reason,'NATIVE:FixtureTrial')
 known=hit&contains(lines,["NATIVE:FixtureTrial","Controlled failure at first noninitial trial","Native request refused: LATCHED","NATIVE:Refused"]);
end
d=struct('controlled_fault',strcmp(prefix,'fixture_native_1')&&L.fatal&&strcmp(L.reason,'NATIVE:FixtureTrial'),'diagnostic_lines',sum(hit),'known_fault_lines',sum(known),'unclassified_lines',sum(hit&~known),'unclassified_warning_lines',sum(contains(lower(lines),'warning')&~known),'requires_sa_warning_disposition',any(contains(lower(lines),'warning')&~known),'warning',w,'warning_id',wi,'policy_changed',false);
end

function ok=phaseMatch(pre,post,eligible,phase,transition)
% JSON accounts preserve actual clock samples. Compare every non-time
% field after the frozen JSON representation, except the sole documented
% reconcile-induced negative transition. No clock/reset/guard changes.
ok=false;
if ~strcmp(phase,'POST_RECONCILE')||~snapshotValid(pre)||~snapshotValid(post), return; end
if post.elapsed_s<pre.elapsed_s, return; end
expected=pre;
if ~eligible&&~pre.fatal
 if ~strcmp(transition,'RECONCILE_HOLD'), return; end
 expected.fatal=true; expected.reason='ACCOUNTING_OR_NATIVE_STATUS_HOLD'; expected.eligible=false;
 expected.first=struct('reason',expected.reason,'oracle',0,'T',pre.T,'A',pre.A,'R',pre.R,'success',pre.success,'failed',pre.failed);
else
 if ~strcmp(transition,'UNCHANGED'), return; end
end
% No elapsed sample is discarded or overwritten in evidence. Only the
% comparison excludes this explicitly independently sampled clock field.
ok=isequaln(rmfield(post,'elapsed_s'),rmfield(jsondecode(jsonencode(expected)),'elapsed_s'));
end
function ok=snapshotValid(v)
ok=false; fields={'T','A','R','success','failed','fatal','reason','first','started','elapsed_s','reconciled','eligible'};
if ~isstruct(v)||~isscalar(v)||~isequal(sort(fieldnames(v)),sort(fields(:))), return; end
for k=1:5
 x=v.(fields{k}); if ~isa(x,'double')||~isreal(x)||~isvector(x)||numel(x)~=5||any(~isfinite(x(:))|x(:)<0|x(:)~=fix(x(:))), return; end
end
for f={'fatal','started','reconciled','eligible'}
 x=v.(f{1}); if ~islogical(x)||~isscalar(x), return; end
end
if ~isa(v.elapsed_s,'double')||~isreal(v.elapsed_s)||~isscalar(v.elapsed_s)||~isfinite(v.elapsed_s)||v.elapsed_s<0||(~v.started&&v.elapsed_s~=0), return; end
if ~ischar(v.reason)||(~isrow(v.reason)&&~isempty(v.reason)), return; end
if v.fatal
 f=v.first; keys={'reason','oracle','T','A','R','success','failed'};
 if isempty(v.reason)||~isstruct(f)||~isscalar(f)||~isequal(sort(fieldnames(f)),sort(keys(:)))||~strcmp(f.reason,v.reason)||~validCount(f.oracle)||f.oracle>5, return; end
 for k=1:5
  x=f.(fields{k}); y=v.(fields{k}); if ~isa(x,'double')||~isreal(x)||~isvector(x)||numel(x)~=5||any(~isfinite(x(:))|x(:)<0|x(:)~=fix(x(:))|x(:)>y(:)), return; end
 end
else
 if ~isempty(v.reason)||~isempty(v.first), return; end
end
reconciled=all(v.T(:)==v.A(:)+v.R(:))&&all(v.A(:)==v.success(:)+v.failed(:))&&sum(v.A)<=20000;
ok=v.reconciled==reconciled&&v.eligible==(reconciled&&sum(v.T)<=20000&&sum(v.R)==0&&~v.fatal&&v.started);
end

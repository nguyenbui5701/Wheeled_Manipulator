function proof=n0_fast_nlp_native_v1_r2_qualify(emit,raw,logwrite,history)
% Inherited accepted direct evidence, focused representation fixtures and exactly two previously unexecuted native invocations.
import casadi.*
proof=struct('direct',false,'convex',false,'failure',false,'native_invocations',0,'plugin_line','');
% Accepted direct suite is reused solely as pinned historical evidence.
% No guard/ledger/status/Hessian numerical direct fixture replay.
assert(history.direct_pass&&history.direct_count==20);
proof.direct=true; proof.direct_receipt=emit('fixture_direct_inherited.json',struct('source',history.direct,'count',20,'pass',true,'actual_replayed',0,'original_head',history.head));
% Inherit accepted R1 8 inventory + 9 session receipts (no replay).
assert(history.inventory_count==8&&history.session_count==9);
proof.inherited=emit('fixture_r1_inherited.json',struct('inventory',history.inventory,'session',history.session,'inventory_count',8,'session_count',9,'actual_replayed',0,'pass',true));
% Exact 5x10 raw historical uint16 code units, not reconstructed names.
expected={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
M=uint16([110 108 112 95 102 0 0 0 0 0;110 108 112 95 103 0 0 0 0 0;110 108 112 95 103 114 97 100 95 102;110 108 112 95 104 101 115 115 95 108;110 108 112 95 106 97 99 95 103 0]);
assert(isequal(history.matrix,M)&&sum(M(:)==0)==11);
A=char(M); S=M; S(S==0)=32;
cases={A,char(S),A([5 4 3 2 1],:)};
v=M; v(1,6:10)=32; cases{end+1}=char(v);
v=M; v(3,5)=0; cases{end+1}=char(v);
v=M; v(1,8)=65; cases{end+1}=char(v);
v=M; v(3,5)=32; cases{end+1}=char(v);
v=M; v(1,10)=32; cases{end+1}=char(v);
v=M; v(1,:)=0; cases{end+1}=char(v);
v=M; v(1,:)=32; cases{end+1}=char(v);
v=M; v(1,1)=0; cases{end+1}=char(v);
v=M; v(1,1)=32; cases{end+1}=char(v);
v=M; v(1,5)=113; cases{end+1}=char(v);
cases{end+1}=A([1 1 3 4 5],:);
cases{end+1}=A(1:4,:);
cases{end+1}=[A;A(1,:)];
cases{end+1}=reshape(A,1,[]);
cases{end+1}=M; cases{end+1}=string(expected); cases{end+1}=expected;
cases{end+1}=repmat(A,4,1); cases{end+1}=cat(3,A,A); cases{end+1}='';
v=M; v(3,10)=10; cases{end+1}=char(v);
ids={'D01_ACTUAL_NUL','D02_ASCII_SUFFIX','D03_REORDER','D04_PER_ROW_STYLE','D05_EMBED_NUL_VALID_TAIL','D06_NUL_NONPAD_TAIL','D07_EMBED_SPACE','D08_MIXED_SUFFIX','D09_BLANK_NUL','D10_BLANK_SPACE','D11_LEADING_NUL','D12_LEADING_SPACE','D13_UNKNOWN','D14_DUPLICATE','D15_MISSING','D16_EXTRA','D17_FLATTEN','D18_NUMERIC','D19_STRING','D20_CELL','D21_OVERSIZE','D22_3D','D23_EMPTY','D24_NEWLINE'};
want=[true true true true false(1,20)];
assert(numel(cases)==24&&numel(ids)==24);
results=cell(24,1);
for k=1:24
 x=cases{k}; [~,v]=n0_fast_nlp_native_v1_r2_inventory(x,expected);
 results{k}=struct('id',ids{k},'expected',want(k),'result',v,'input_class',class(x),'input_size',size(x),'char_codes',[]);
 if ischar(x), results{k}.char_codes=uint16(x); end
end
proof.decoder=emit('fixture_decoder_regression.json',struct('source',history.raw,'matrix',M,'ids',{ids},'results',{results},'count',24,'pass',all(cellfun(@(x)x.result.valid==x.expected,results))));
assert(all(cellfun(@(x)x.result.valid==x.expected,results)),'NATIVE:DecoderRegression','Focused decoder regression failed');
z=MX.sym('z',2,1); p=MX.sym('p',1,1); sig=MX.sym('sig'); lam=MX.sym('lam');
J=(z(1)-p)^2+(z(2)-2)^2; c=z(1)+z(2)-1;
F=Function('fixture_ad',{z,p},{J,c,gradient(J,z),jacobian(c,z)});
H=Function('fixture_h',{z,p,sig,lam},{hessian(sig*J+lam*c,z)});
% Exact symbolic fixture construction retained; numeric D01 was already accepted.
for fail=0:1
 prefix=sprintf('fixture_native_%d',fail);
 L=n0_fast_nlp_native_v1_ledger(emit,prefix); count=0; provider=@evaluate;
 emit([prefix '_build_intent.json'],struct('attempt',1,'controlled_failure',logical(fail)));
 bt=tic; [solver,owners,registration,options]=n0_fast_nlp_native_v1_r2_build(2,1,1,provider,H,L,emit,prefix);
 try
  emit([prefix '_build_done.json'],struct('registration',{registration},'options',options,'build_s',toc(bt)));
  proof.native_invocations=proof.native_invocations+1;
  r=n0_fast_nlp_native_v1_invoke(solver,owners,L,[0;0],1,[-60;-60],[60;60],-inf,0,emit,raw,logwrite,prefix);
 catch E, clear solver; clear owners; emit([prefix '_ownership_failure.json'],struct('solver_cleared_before_owners',true,'unload_verified',false,'error',E.identifier)); rethrow(E); end
 % Destroy the solver before its dependent original callback owners.
 clear solver; clear owners;
 emit([prefix '_ownership_cleared.json'],struct('solver_cleared_before_owners',true,'unload_verified',false));
 if fail==0
  assert(isfield(r.stats,'iter_count')&&isnumeric(r.stats.iter_count)&&isreal(r.stats.iter_count)&&isscalar(r.stats.iter_count)&&isfinite(r.stats.iter_count)&&r.stats.iter_count==fix(r.stats.iter_count)&&r.stats.iter_count>=0&&r.stats.iter_count<=100);
  assert(isfield(r.stats,'iterations')&&isfield(r.stats.iterations,'obj')&&numel(r.stats.iterations.obj)>=1&&numel(r.stats.iterations.obj)<=101);
  assert(r.acceptable_account&&r.adapter_flag==1&&all(r.account.ledger.T>0)&&r.hessian_attempts>0&&r.hessian_attempts==r.hessian_success&&count==sum(r.account.ledger.A));
  v=r.return; assert(norm(v.x-[0;1],inf)<=1e-5&&abs(v.f-2)<=1e-5&&abs(v.g)<=1e-8&&abs(v.lam_g-2)<=1e-5);
  line=regexp(r.log_text,'(?mi)This is Ipopt version\s+[^,\r\n]+,\s+running with linear solver\s+MUMPS[^\r\n]*','match','once');
  assert(~isempty(line),'NATIVE:PluginVersion','Native IPOPT/MUMPS version banner missing');
  proof.plugin_line=line; proof.convex=true;
 else
  v=L.snapshot(); assert(L.fatal&&strcmp(L.reason,'NATIVE:FixtureTrial')&&~r.acceptable_account&&count>=2&&count==sum(L.A)&&v.reconciled&&any(L.failed>0)&&r.account.stats_known&&r.account.counts_match);
  % Refusal/latched recovery cannot be accepted even if solver reports success.
  proof.failure=true;
 end
 emit([prefix '_qualified.json'],struct('pass',true,'guard_work',count,'ledger',L.snapshot(),'return_raw',r.raw,'account',r.account_receipt,'log',r.transcript));
 % All native diagnostic text captured; no silent MATLAB warning clearing.
 assert(isempty(r.warning)&&isempty(r.warning_id));
 clear provider L
end
assert(proof.direct&&proof.convex&&proof.failure&&proof.native_invocations==2);
proof.receipt=emit('qualification_done.json',proof);
 function q=evaluate(zz,pp)
  count=count+1;
  assert(isa(zz,'double')&&isreal(zz)&&isequal(size(zz),[2 1])&&all(isfinite(zz))&&isequal(pp,1));
  if fail==1&&~isequal(typecast(zz,'uint64'),typecast([0;0],'uint64'))
   error('NATIVE:FixtureTrial','Controlled failure at first noninitial trial');
  end
  [j,c0,gr,gc]=F(zz,pp); q=struct('J',full(j),'c',full(c0),'grad',full(gr),'GC',full(gc)');
 end
end

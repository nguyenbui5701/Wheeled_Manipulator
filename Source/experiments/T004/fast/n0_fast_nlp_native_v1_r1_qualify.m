function proof=n0_fast_nlp_native_v1_r1_qualify(emit,raw,logwrite,history)
% Inherited accepted direct evidence, focused representation fixtures and exactly two previously unexecuted native invocations.
import casadi.*
proof=struct('direct',false,'convex',false,'failure',false,'native_invocations',0,'plugin_line','');
% Accepted direct suite is reused solely as pinned historical evidence.
% No guard/ledger/status/Hessian numerical direct fixture replay.
assert(history.direct_pass&&history.direct_count==20);
proof.direct=true; proof.direct_receipt=emit('fixture_direct_inherited.json',struct('source',history.direct,'count',20,'pass',true,'actual_replayed',0,'original_head',history.head));
% Focused pure representation compatibility fixtures; no optimizer calls.
expected={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
cases={char(expected),char(expected([5 2 1 4 3])),char(expected(1:4)),char([expected {'nlp_grad'}]),char(expected([1 2 3 4 4])),reshape(char(expected),1,[]),char([expected(1:4) {' nlp_hess_l'}]),string(expected)};
want=[true true false false false false false false];
results=cell(1,numel(cases));
for k=1:numel(cases)
 [~,v]=n0_fast_nlp_native_v1_r1_inventory(cases{k},expected);
 results{k}=struct('id',k,'expected',want(k),'result',v);
end
emit('fixture_inventory_compatibility.json',struct('results',{results},'count',numel(cases)));
assert(all(cellfun(@(x)x.result.valid==x.expected,results)));
% Focused pure session representation fixtures, not actual path mutation.
a=struct('path','P','cwd','C','handles',[],'warning','','warning_id','','diary','off','absent',true,'residency_paths_valid',true,'capture_warning_unchanged',true);
b=a; b.absent=false; c=a; c.path='LEAK'; d=a; d.residency_paths_valid=false; v=a; v.warning='LEAK';
sf=@n0_fast_nlp_native_v1_r1_session;
checks=[sf('absence','') sf('absence','Not on MATLAB path') ~sf('absence','C:\fake\Function.m') ~sf('absence',{'Not on MATLAB path','C:\fake\Function.m'}) sf('equal',a,a) ~sf('equal',a,b) ~sf('equal',a,c) ~sf('equal',a,d) ~sf('equal',a,v)];
emit('fixture_session_compatibility.json',struct('count',numel(checks),'checks',checks,'pass',all(checks)));
assert(all(checks));
z=MX.sym('z',2,1); p=MX.sym('p',1,1); sig=MX.sym('sig'); lam=MX.sym('lam');
J=(z(1)-p)^2+(z(2)-2)^2; c=z(1)+z(2)-1;
F=Function('fixture_ad',{z,p},{J,c,gradient(J,z),jacobian(c,z)});
H=Function('fixture_h',{z,p,sig,lam},{hessian(sig*J+lam*c,z)});
% Exact symbolic fixture construction retained; numeric D01 was already accepted.
for fail=0:1
 prefix=sprintf('fixture_native_%d',fail);
 L=n0_fast_nlp_native_v1_ledger(emit,prefix); count=0; provider=@evaluate;
 emit([prefix '_build_intent.json'],struct('attempt',1,'controlled_failure',logical(fail)));
 bt=tic; [solver,owners,registration,options]=n0_fast_nlp_native_v1_r1_build(2,1,1,provider,H,L,emit,prefix);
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

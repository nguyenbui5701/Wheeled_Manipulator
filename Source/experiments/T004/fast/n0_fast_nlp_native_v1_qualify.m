function proof=n0_fast_nlp_native_v1_qualify(emit,raw,logwrite)
% Fixed direct synthetic fixtures and exactly two tiny IPOPT invocations.
import casadi.*
proof=struct('direct',false,'convex',false,'failure',false,'native_invocations',0,'plugin_line','');
ids={}; 
mass=repmat(reshape(eye(4),16,1),1,421);
a={0,zeros(160,1),zeros(80,1),zeros(160,80),zeros(9,21),zeros(4,21),zeros(4,21),mass,zeros(9,900)};
n0_fast_nlp_native_v1_guard(a{:}); ids{end+1}='G01_VALID';
for k=1:4
 b=a;
 switch k
  case 1, b{1}=NaN; expected='FAST:Nonfinite';
  case 2, b{8}(2,421)=1; expected='FAST:Mass';
  case 3, b{8}(1,421)=-1; expected='FAST:Mass';
  case 4, b{9}(9,900)=Inf; expected='FAST:Nonfinite';
 end
 caught=false; try, n0_fast_nlp_native_v1_guard(b{:}); catch E, caught=strcmp(E.identifier,expected); end
 assert(caught); ids{end+1}=sprintf('G%02d_REJECT',k+1);
end
% Ledger-only boundary fixture: no graph, derivative, cache or optimizer.
L=n0_fast_nlp_native_v1_ledger(emit,'fixture_boundary'); L.start();
for k=1:19999, L.enter(1); L.complete(1); end
v=L.snapshot(); assert(sum(L.T)==19999&&v.eligible); ids{end+1}='L19999';
L.enter(2); L.complete(2); v=L.snapshot(); assert(sum(L.A)==20000&&v.eligible); ids{end+1}='L20000';
refused(L,3); assert(sum(L.T)==20001&&sum(L.A)==20000&&sum(L.R)==1&&L.fatal&&strcmp(L.reason,'BUDGET_EXHAUSTED')); ids{end+1}='L20001';
refused(L,4); v=L.snapshot(); assert(sum(L.T)==20002&&sum(L.R)==2&&v.reconciled&&~v.eligible); ids{end+1}='L_POST_LATCH';
caught=false; try, L.checkLive(); catch E, caught=strcmp(E.identifier,'NATIVE:Latched'); end
assert(caught); ids{end+1}='L_NO_FINAL_DIAG';
L=n0_fast_nlp_native_v1_ledger(emit,'fixture_exception'); L.start(); L.enter(5); L.fail(5,MException('NATIVE:SyntheticException','synthetic admitted exception')); refused(L,1);
v=L.snapshot(); assert(L.fatal&&L.failed(5)==1&&L.R(1)==1&&v.reconciled); ids{end+1}='L_ADMITTED_EXCEPTION';
L=n0_fast_nlp_native_v1_ledger(emit,'fixture_mismatch'); L.start(); L.enter(1); L.complete(1);
st=struct(); names={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
for k=1:5, st.(['n_call_' names{k}])=0; st.(['t_wall_' names{k}])=0; st.(['t_proc_' names{k}])=0; end
[ok,~]=n0_fast_nlp_native_v1_reconcile(L,st); assert(~ok&&L.fatal); ids{end+1}='L_MISMATCH';
assert(n0_fast_nlp_native_v1_status(struct('success',true,'return_status','Solve_Succeeded'))==1); ids{end+1}='S_SUCCESS';
for name={'Solved_To_Acceptable_Level','Feasible_Point_Found','Maximum_Iterations_Exceeded','Invalid_Number_Detected'}
 assert(n0_fast_nlp_native_v1_status(struct('success',true,'return_status',name{1}))==0); ids{end+1}=['S_' name{1}];
end
assert(n0_fast_nlp_native_v1_status(struct('success',false,'return_status','Solve_Succeeded'))==0); ids{end+1}='S_FALSE_SUCCESS';
assert(all(abs([60;-60])<=60)&&~all(abs([60+eps(60);-60])<=60)); ids{end+1}='BOX_EXACT';
z=MX.sym('z',2,1); p=MX.sym('p',1,1); sig=MX.sym('sig'); lam=MX.sym('lam');
J=(z(1)-p)^2+(z(2)-2)^2; c=z(1)+z(2)-1;
F=Function('fixture_ad',{z,p},{J,c,gradient(J,z),jacobian(c,z)});
H=Function('fixture_h',{z,p,sig,lam},{hessian(sig*J+lam*c,z)});
assert(isequal(full(H([0;0],1,1,2)),2*eye(2))); ids{end+1}='D01_EXACT_HESSIAN';
assert(numel(ids)==20); proof.direct=true; proof.direct_receipt=emit('fixture_direct_done.json',struct('ids',{ids},'count',numel(ids),'pass',true));
for fail=0:1
 prefix=sprintf('fixture_native_%d',fail);
 L=n0_fast_nlp_native_v1_ledger(emit,prefix); count=0; provider=@evaluate;
 emit([prefix '_build_intent.json'],struct('attempt',1,'controlled_failure',logical(fail)));
 bt=tic; [solver,owners,registration,options]=n0_fast_nlp_native_v1_build(2,1,1,provider,H,L);
 emit([prefix '_build_done.json'],struct('registration',{registration},'options',options,'build_s',toc(bt)));
 proof.native_invocations=proof.native_invocations+1;
 try
  r=n0_fast_nlp_native_v1_invoke(solver,owners,L,[0;0],1,[-60;-60],[60;60],-inf,0,emit,raw,logwrite,prefix);
 catch E, clear solver; clear owners; rethrow(E); end
 % Destroy the solver before its dependent original callback owners.
 clear solver; clear owners;
 if fail==0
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
function refused(L,k)
caught=false; try, L.enter(k); catch E, caught=strcmp(E.identifier,'NATIVE:Refused'); end
assert(caught);
end

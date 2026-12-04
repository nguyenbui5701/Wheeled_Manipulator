function proof=n0_fast_nlp_native_v1_r3_qualify(emit,raw,logwrite,history,channel)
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
% Q0 was separately accepted on this exact source. No decoder replay.
assert(history.q0.accepted&&history.q0.decoder_count==24&&history.q0.total_count==67&&history.q0.replay==0);
proof.decoder=history.q0.decoder;
proof.q0=emit('fixture_q0_inherited.json',struct('source',history.q0.result,'archive',history.q0.archive,'marker',history.q0.marker,'decoder',history.q0.decoder,'count',24,'total_count',67,'suite',history.q0.suite,'parser',history.q0.parser,'wrapper_audit',history.q0.wrapper_audit,'launcher_return',history.q0.launcher_return,'identity_inventory',history.q0.identity_inventory,'actual_replayed',0,'pass',true));
z=MX.sym('z',2,1); p=MX.sym('p',1,1); sig=MX.sym('sig'); lam=MX.sym('lam');
J=(z(1)-p)^2+(z(2)-2)^2; c=z(1)+z(2)-1;
F=Function('fixture_ad',{z,p},{J,c,gradient(J,z),jacobian(c,z)});
H=Function('fixture_h',{z,p,sig,lam},{hessian(sig*J+lam*c,z)});
% Exact symbolic fixture construction retained; numeric D01 was already accepted.
for fail=0:1
 prefix=sprintf('fixture_native_%d',fail);
 L=n0_fast_nlp_native_v1_ledger(emit,prefix); count=0; provider=@evaluate;
 emit([prefix '_build_intent.json'],struct('attempt',1,'controlled_failure',logical(fail)));
 bt=tic; [solver,owners,registration,options]=n0_fast_nlp_native_v1_r3_build(2,1,1,provider,H,L,emit,prefix);
 try
  emit([prefix '_build_done.json'],struct('registration',{registration},'options',options,'build_s',toc(bt)));
  proof.native_invocations=proof.native_invocations+1;
  r=n0_fast_nlp_native_v1_r3_invoke(solver,owners,L,[0;0],1,[-60;-60],[60;60],-inf,0,emit,raw,logwrite,prefix,channel);
 catch E, clear solver; clear owners; n0_fast_nlp_native_v1_r3_first(emit,[prefix '_ownership_failure.json'],E,struct('solver_cleared_before_owners',true,'unload_verified',false,'ledger',L.snapshot())); rethrow(E); end
 % Destroy the solver before its dependent original callback owners.
 clear solver; clear owners;
 pf=channel.fault();
 try
 emit([prefix '_ownership_cleared.json'],struct('solver_cleared_before_owners',true,'unload_verified',false));
 assert(r.projection.gate.pass&&n0_fast_nlp_native_v1_r3_schema('verify_projection',@n0_fast_pub,r.raw,r.account_receipt,r.transcript,r.diagnostic_receipt),'R3:StatsProjectionFixture','Mandatory projection gate failed');
 if fail==0
  assert(isfield(r.stats,'iter_count')&&isnumeric(r.stats.iter_count)&&isreal(r.stats.iter_count)&&isscalar(r.stats.iter_count)&&isfinite(r.stats.iter_count)&&r.stats.iter_count==fix(r.stats.iter_count)&&r.stats.iter_count>=0&&r.stats.iter_count<=100);
  assert(isfield(r.stats,'iterations')&&isfield(r.stats.iterations,'obj')&&numel(r.stats.iterations.obj)>=1&&numel(r.stats.iterations.obj)<=101);
  assert(r.acceptable_account&&r.adapter_flag==1&&all(r.account.ledger.T>0)&&r.hessian_attempts>0&&r.hessian_attempts==r.hessian_success&&count==sum(r.account.ledger.A));
  v=r.return; assert(norm(v.x-[0;1],inf)<=1e-5&&abs(v.f-2)<=1e-5&&abs(v.g)<=1e-8&&abs(v.lam_g-2)<=1e-5);
  line=regexp(r.log_text,'(?mi)This is Ipopt version\s+[^,\r\n]+,\s+running with linear solver\s+MUMPS[^\r\n]*','match','once');
  assert(~isempty(line),'NATIVE:PluginVersion','Native IPOPT/MUMPS version banner missing');
  proof.plugin_line=line;
 else
  v=L.snapshot(); assert(L.fatal&&strcmp(L.reason,'NATIVE:FixtureTrial')&&~r.acceptable_account&&count>=2&&count==sum(L.A)&&v.reconciled&&any(L.failed>0)&&r.account.stats_known&&r.account.counts_match);
  % Refusal/latched recovery cannot be accepted even if solver reports success.
  % Negative native result is not a positive solver result.
 end
 % No PASS before final mandatory warning/ownership/publication gates.
  pf=channel.fault(); assert(~pf.present&&isempty(r.warning)&&isempty(r.warning_id)&&~r.diagnostic_classification.requires_sa_warning_disposition,'NATIVE:FixturePublicationOrWarning','Fixture warning/fatal-publication or unknown native warning: separate SA disposition required');
  emit([prefix '_qualified.json'],struct('pass',true,'guard_work',count,'ledger',L.snapshot(),'return_raw',r.raw,'account',r.account_receipt,'log',r.transcript,'diagnostic',r.diagnostic_receipt));
  if fail==0, proof.convex=true; else, proof.failure=true; end
 catch E
  n0_fast_nlp_native_v1_r3_first(emit,[prefix '_qualification_rejected.json'],E,struct('ledger',L.snapshot(),'warning',r.warning,'warning_id',r.warning_id,'fatal_publication',pf));
  rethrow(E)
 end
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

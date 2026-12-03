# FAST-Q5a consolidated source readiness — PROPOSED_HELD
Read Rules v1.4, Design Sections16,20–27 and Task at b5ed559c9e05990321b31446321c11760669e867; SA review6103778235. Immediate parent 6bf657f24d8a0ab73cec9156b7fdec493c028f41. Add four paths only: Source/experiments/T004/fast/n0_fast_q5a_run.m (nargin3), Source/experiments/T004/fast/n0_fast_q5a_entry.m (nargin9), Results/T004/FAST_A/FAST_Q5A_MANIFEST.json, Results/T004/FAST_A/FAST_Q5A_READINESS.md. All108 existing files unchanged. No MATLAB/Octave, no local clone or actual parser/runtime claim. Actual optimizer/trajectory NOT_RUN. Historical FAST-PUB scoped acceptance and original OUTER_PUBLICATION_HOLD unchanged.
## Execution-path audit
- Explicit N0_FAST_A_AD_SQP_V1 only. Single graph owned by worker for whole case, one build and one solver site; per-solve cache context, original accepted shifted warm-start, independent strict original verifier. Same nominal p and separate original ZERO truth pTruth. Same physical RK4 stages/nodes, observation, raw66 columns, intervals, attempted vs completed metrics, U2/DU2/J/E2, original plot functions. No new BLF scalar/cost: original constraint margin and boundary observations remain the gate. No fallback or tuning.
- Durable graph intent/live and solve intent before each wrapper, per-tick typed bit-exact MAT keeps full frozen solver return, output/exitflag/iterations/funcCount, independent verification/prediction, callback counters, preparation/solver/verifier/E2E timing, original state/reference/torque/D/RHS raw and margin. wall_s present finite nonnegative confirms invocation-path evidence; absent UNKNOWN. Interrupted intent without commit is unresolved, not a zero call or accepted interval. Controller timing measured around wrapper, excludes evidence I/O/plant, separate graph setup; p50/p95/max/deadline misses diagnostic only. Original committed() recomputes ordered hash chain, raw MAT/interval and J/U2/DU2, extra independent fastCommitted checks identity, counts, previous accepted warm-start and causal x/uPrev.
- One continuous ZERO5s, 100 ticks/500 accepted RK4 steps, original early predicate at k19 plus confirmed20/no unknown/graph continuity. Same x/previous/uPrev/metric/graph after gate; no second 1s case. Failure stops, partial evidence retained. Unexpected IO/typed journal/plot errors HOLD; not silently converted to success. Full100/500, original full horizon and no violations, nonnegative margin, all invocation counts reconcile. No new time cutoff/real-time claim.
- SourceProof based on accepted FAST-PUB source contract, exact raw blobs, 108 preserved and3 payload pins, manifest self excluded, full112, exact refs/task/release, fresh R2023b U7, resource and unused attestation, no preloaded/resolvable CasADi, four old marker allowlist. 14 Section26 actual FAST-PUB file pins; accepted recovery manifest anchors 53 earlier actual identity receipts, 12 R2 raw pins and Q12 carry14 pins, previous markers and optional original outer siblings. All actual local files rehashed before/after; no old write. Old Q12/3 gates carried without replay. Exact pinned dependency archive/extraction via frozen n0_fast_dependency small API probe, not scientific fixture/graph/optimizer; record its member identities and rehash after. New marker only after admission, before sole worker.
- Worker normal/exception unwind while CasADi available; outer frame has no symbolic handles, result bit_equal plain guard. Stage raw typed MAT/journal written while original paths available; after Path/CWD restore use captured generic FAST-PUB json/hash/archive/failure, no t004_io named recursion or re-addpath. Stage/outer metadata links typed raw data rather than serializing solver objects/nonfinite values through generic JSON. Warnings and handles compared; generic 8MiB JSON / 512MiB archive bounds, no truncation; actual payload size not measured, bound or I/O failure HOLD. Required full stage inventory (100 MAT+100 journals+100 intents and plots/receipts); archive member SHA/CRC/size checked by qualified helper. Separate stage/outer dispositions/sidecars and durable completion receipt AFTER postpublication checks; launcher return separately. If publication fails preserve partial/HOLD. Atomic publication single authorized writer assumption; no native memory leak proof. No actual optimizer or trajectory; no Q3/Q12/G2/FD/equivalence/benchmark/lifecycle/PUB replay, Q5b/Q6/T005 or T003/merge. G3 HOLD, G4 NOT_RUN, T005 HELD.
- Parser arities derived from actual frozen first-line signatures: n0_fast_q5a_entry:9, n0_fast_q5a_run:3, n0_fast_pub:-2, n0_fast_dependency:3, n0_fast_graph:2, n0_fast_cache:4, n0_fast_solve:5, n0_verify_solution:9, n0_warm_start:1, n0_config:0, n0_options:0, n0_admission:5, n0_predict:5, wmm_config:1, wmm_truth:5, wmm_matrices:1, wmm_reference:1, wmm_bound:1, t004_observe:2, t004_metrics:-3, t004_plot:3, t004_io:-2. Actual runtime parser check required.
## Focused static assertions (source text, not MATLAB)
- PASS — physical RK4/metrics block exact
- PASS — original row/quant/committed exact
- PASS — one symbolic graph build
- PASS — one FAST solve call site
- PASS — no reference solver call
- PASS — one worker invocation site
- PASS — one new marker creation site
- PASS — original early predicate retained
- PASS — early invocation count
- PASS — final invocation count
- PASS — warm-start update preserved
- PASS — typed MAT and journal path
- PASS — original plot
- PASS — restore before archive
- PASS — no named recursive helper call
- PASS — generic helper only
- PASS — completion after final checks
- PASS — source and history rechecked
- PASS — all PUB pins
- PASS — all R2 pins
- PASS — Q12 carry pins
- PASS — exact parser inventory
- PASS — old markers
Original runner SHA256 c85ebb76d8fa8d20bb0e88b3ce6d2aa16a1b9ee632c70bdc647b3dab67822095. Below is normalized comparison captured from generation; reverse11 substitutions and remove added two functions recovers original bytes.
# Normalized runner logic comparison
Original frozen blob 222824e41556fa0d3979964f6305fbd23dd96186. Eleven anchored substitutions below; inverse substitutions plus removal of added fastCommitted/timingSummary functions recovered exact original UTF-8 text. Physical RK4 block and original local row/quant/committed exact. Static only, not MATLAB run.
## 1
Before:
```matlab
function result=t004_run_case(out,cluster,mode,T,authorization)
% Each call is one complete independent diagnostic/evaluation; never resumes.
spec=t004_clusters(cluster); assert(strcmp(authorization,spec.token)&&any(strcmp(spec.kind,{'Q5a','Q5b'}))&&strcmp(mode,spec.mode)&&T==spec.T,'T004:Held','Case not authorized');
```
After:
```matlab
function result=n0_fast_q5a_run(out,authorization,marker)
% Sole symbolic worker. One graph; no symbolic object or closure escapes.
assert(strcmp(authorization,'SA_T004_FAST_Q5A_GO')&&isfile(marker),'FASTQ5:Held','Consumed admission required');
cluster='Q5a'; mode='ZERO'; T=5; backend='N0_FAST_A_AD_SQP_V1';
```
## 2
Before:
```matlab
cfg=n0_config(); p=wmm_config('PAPER_FULLTRACK'); pTruth=p; x=p.x0; previous=[]; uPrev=zeros(4,1);
```
After:
```matlab
cfg=n0_config(); p=wmm_config('PAPER_FULLTRACK'); pTruth=wmm_config('PAPER_FULLTRACK'); x=p.x0; previous=[]; uPrev=zeros(4,1);
assert(cfg.Ts==.05&&cfg.hPlant==.01&&cfg.Np==20&&cfg.substeps==5&&isequal(p,pTruth));
graphID=char(java.util.UUID.randomUUID()); graphClock=tic;
t004_io('json',fullfile(out,'graph_intent.json'),struct('backend',backend,'graph_id',graphID,'graph_build_attempts',1));
g=n0_fast_graph(p,cfg); graphSetup=toc(graphClock); assert(strcmp(g.id,backend));
t004_io('json',fullfile(out,'graph_live.json'),struct('backend',backend,'graph_id',graphID,'graph_builds',1,'graph_build_s',g.build_s,'graph_setup_s',graphSetup));
```
## 3
Before:
```matlab
nTiming=0; acceptedTicks=0; lastHash='GENESIS';
```
After:
```matlab
nTiming=0; acceptedTicks=0; lastHash='GENESIS'; wrapperAttempts=0; knownCalls=0; unknownCalls=0; e2e=zeros(100,1); nE2E=0;
```
## 4
Before:
```matlab
'cluster',cluster,'mode',mode,'T',T,'cfg',cfg,'p',p,'columns'
```
After:
```matlab
'cluster',cluster,'backend',backend,'graph_id',graphID,'mode',mode,'T',T,'cfg',cfg,'p',p,'pTruth',pTruth,'columns'
```
## 5
Before:
```matlab
attempted=false;
 try
  solve=n0_solve(tk,x,uPrev,p,cfg,previous);
```
After:
```matlab
attempted=false;
 diag=struct('backend',backend,'graph_id',graphID,'tick',k,'invocation','UNKNOWN','wrapper_attempt',1,'controller_s',[],'prepare_s',[],'solver_s',[],'verification_s',[],'solver_e2e_s',[],'x',x,'uPrev',uPrev);
 t004_io('json',fullfile(out,sprintf('solve_intent_%06d.json',k)),diag);
 wrapperAttempts=wrapperAttempts+1; controllerClock=tic;
 try
  solve=n0_fast_solve(g,tk,x,uPrev,previous);
  diag.controller_s=toc(controllerClock); nE2E=nE2E+1; e2e(nE2E)=diag.controller_s;
  diag.prepare_s=solve.prepare_s; diag.solver_s=solve.wall_s; diag.verification_s=solve.verification_s; diag.solver_e2e_s=solve.end_to_end_s;
  if isnumeric(solve.wall_s)&&isscalar(solve.wall_s)&&isfinite(solve.wall_s)&&solve.wall_s>=0, diag.invocation='CONFIRMED'; end
  assert(strcmp(solve.backend,backend),'FASTQ5:Backend','Unexpected solver backend');
```
## 6
Before:
```matlab
if ~stop&&tickCompleted==5, acceptedTicks=acceptedTicks+1; previous=solve.z; uPrev=u; phase='COMPLETE'; end
```
After:
```matlab
if ~stop&&tickCompleted==5, acceptedTicks=acceptedTicks+1; previous=solve.z; uPrev=u; phase='COMPLETE'; end
 if isempty(diag.controller_s), diag.controller_s=toc(controllerClock); nE2E=nE2E+1; e2e(nE2E)=diag.controller_s; end
 if strcmp(diag.invocation,'CONFIRMED'), knownCalls=knownCalls+1; else, unknownCalls=unknownCalls+1; end
```
## 7
Before:
```matlab
'exception',err,'interval',interval);
```
After:
```matlab
'exception',err,'interval',interval,'fast_diagnostics',diag);
```
## 8
Before:
```matlab
fprintf('%s tick=%d steps=%d phase=%s\n',cluster,k,metric.steps,phase);
```
After:
```matlab
fprintf('%s %s tick=%d steps=%d phase=%s invocation=%s controller_s=%.6f\n',cluster,backend,k,metric.steps,phase,diag.invocation,diag.controller_s);
```
## 9
Before:
```matlab
[msg,wid]=lastwarn; assert(isempty(msg)&&isempty(wid));
   early.status='PASS';
```
After:
```matlab
[msg,wid]=lastwarn; assert(isempty(msg)&&isempty(wid));
   early.fast_accounting=fastCommitted(out,graphID,20);
   assert(wrapperAttempts==20&&knownCalls==20&&unknownCalls==0&&early.fast_accounting.confirmed==20&&early.fast_accounting.unknown==0&&nE2E==20);
   early.status='PASS';
```
## 10
Before:
```matlab
result.journal_count=numel(I);
```
After:
```matlab
result.fast_accounting=fastCommitted(out,graphID,numel(I));
assert(result.fast_accounting.confirmed==knownCalls&&result.fast_accounting.unknown==unknownCalls&&result.fast_accounting.attempts==wrapperAttempts);
result.backend=backend; result.graph_id=graphID; result.graph_builds=1; result.graph_build_s=g.build_s; result.graph_setup_s=graphSetup;
result.wrapper_attempts=wrapperAttempts; result.confirmed_optimizer_calls=knownCalls; result.unknown_optimizer_calls=unknownCalls;
result.controller_timing=timingSummary(e2e(1:nE2E),cfg.Ts);
result.journal_count=numel(I);
```
## 11
Before:
```matlab
if metric.full_horizon&&isempty(result.failed_tick)&&ticks==round(T/cfg.Ts)&&steps==round(T/cfg.hPlant)&&metric.violations==0, result.status='FULL_HORIZON_RECORDED_PENDING_SA'; end
```
After:
```matlab
if metric.full_horizon&&isempty(result.failed_tick)&&ticks==round(T/cfg.Ts)&&steps==round(T/cfg.hPlant)&&metric.violations==0
 assert(wrapperAttempts==100&&knownCalls==100&&unknownCalls==0&&nE2E==100&&metric.min_margin>=0&&metric.command_ticks==100&&metric.control_ticks==100&&metric.attempted_ticks==100);
 [msg,wid]=lastwarn; assert(isempty(msg)&&isempty(wid),'FASTQ5:Warning','Unexpected final warning');
 result.status='FULL_HORIZON_RECORDED_PENDING_SA';
end
```

# FWI-V1 source-only readiness — PROPOSED_HELD
Owner material approval / SA GO #7347441551; Rules v1.5, Design §42, Task at da899c3c7f6641a0ead3ebc10c14a19c81d1ca7a. Frozen parent 2de6f453504660ed0ab4f13ad771290fa78f4569; original120 preserved, exactly six additive paths. Variant N0_FAST_A_AD_SQP_FWI_V1, graph N0_FAST_A_AD_SQP_V1. No actual MATLAB, graph, predictor, optimizer or trajectory execution; actual runtime NOT_RUN. No convergence, robust feasibility, full-horizon or matched comparator claim.
## Mathematical/causal implementation
Immutable cache; original n0_warm_start; strict feasible signed c<=0 incl zero plus box valid returns bit-identical without SVD/trial. A permits only one evaluation; if not feasible or scalar mismatch stop before B. V=c>0, F=abs(z)<60, B=GC'(V,F) via transpose, b=c(V). Economy SVD k=min(size(B)), explicit square S(1:k,1:k) before diag to handle one-row/column MATLAB vector ambiguity. lambda=max(1e-8,1e-3*sigmaMax), regularized direction, exact-bound coordinates zero; whole-vector trust20Nm scaling; finite negative slope; positive alphaBox, .99 fraction; six fixed steps. No projection, clipping, pinv, normal equations or second optimizer. First strict feasible or joint Armijo1e-4 and nonincrease v; reuse accepted q, no re-evaluation. Empty F/zero spectrum/non-descent/line search/budget HOLD; nonfinite/API/guard STOP. 8 rounds*6 trials+initial=49 max; A1+B49=50; 8 SVD; 2 independent scalar predictors, one fmincon only after B graph and scalar strict feasible. Every initializer request/SVD/scalar/solver/graph-build has unique durable intent before call; skipped bounds recorded separate; exception keeps partial, no retry. Raw q contains z,J,c,GC,grad,state,X,dX, merit, identity and stats; scalar predictor agreement state/X/dX/ref/dref/kb, signed c, five objective terms and residual <=1e-10 scaled infinity. No fake positive flag. Same immutable graph/cache transferred to B solver, exact frozen options/AD flags/box and reportCheck; assertion verifies MaxIterations100 and MaxFunctionEvaluations20000. Return raw solver before verifier, frozen n0_verify_solution untouched, status and confirmed-return/unknown/never-called distinct. No command application or return u. Init vs solver cache deltas, graph and cache setup, verification and wall time separately retained. B uses tick0 accepted z/torque and tick1 measured state/guess only; hashes/loads pinned failed MAT as struct but never references rejected z or future actual data; no D/E seed, truth access or actual trajectory. Nominal cache admission and nominal RK4 only. Future matched comparisons must apply identical FWI or stay segregated. Prior Q5a/Q5b/FA1 immutable; no repeat/recovery.
## Source and admission
120 preserved rows path/blob/mode; five payload rows path/blob/mode/sha256/bytes; manifest self-excluded. Clean detached126, exact parent and all three remote refs, Task token/head/manifestSHA release; original120 raw SHA/bytes from pinned Q5b terminal and base Git mode, exact added paths via manifest and Git blob. 15 prior input pins (14 numerical/intent/journal/case plus Q5b provenance), 11 FA1 receipt pins including original publication HOLD, preflight, source/dependency/input/marker pre/post and consumption. Read-only identity checks, not historical requalification or recovery. FA1 original1288 aggregate from accepted audit 3a746afa872731368d8f781d5dd838858bcf708592db89f3c1437a7acdb4ff8c remains immutable; no repeat full archive audit. Dependency ZIP+2698 file identity/inventory from exact old Q5b receipt; metadata/path only, no API polynomial probe. Seven markers and two retired absent, PID12236 and all previous excluded. Exact 21 parser paths/arity with durable receipts before assertion, link verification before atomic marker; source/inputs/dependency/FA1/markers pre/post equality.
## Static checks
- PASS reportCheck exact suffix
- PASS options/AD flag assignments identical
- PASS option report exact
- PASS one fmincon site
- PASS one graph/cache construction site each
- PASS one initializer scalar site
- PASS no direct truth/old runner/old solver/rejected z
- PASS graph intent before call
- PASS SVD intent before call
- PASS scalar intent before call
- PASS solver intent before call
- PASS A gate and B-only solver
- PASS wide economy SVD dimensions
- PASS signed/free indices
- PASS constants
- PASS joint merit and first accept
- PASS no center reevaluation
- PASS nested budgets
- PASS strict scalar gate
- PASS compact session identity links
- PASS manifest schema counts
- PASS marker before worker
- PASS 7 historical markers/PID exclusion
- PASS 21 parser paths and exact audited arities
- PASS fixture strict feasible signed zero
- PASS fixture wide one-row analytic SVD
- PASS fixture fixed exact bounds
- PASS fixture whole-vector trust scaling
- PASS fixture fraction to box
- PASS fixture reject v worsening
- PASS fixture feasible override
- PASS fixture zero spectrum
- PASS fixture empty free
- PASS fixture non-descent
- PASS fixture budget
- PASS fixture extra request denied
- Synthetic arithmetic: strict feasible signed zero — c=[-0,0,-1], identity branch
- Synthetic arithmetic: wide one-row analytic SVD — B=[2,0],b=1,lambda=0.002,d1=-0.49999950000050003,phiTrial=4.999989999403552e-13
- Synthetic arithmetic: fixed exact bounds — F=[3,4]
- Synthetic arithmetic: whole-vector trust scaling — [40,-10] -> [20,-5]
- Synthetic arithmetic: fraction to box — alpha=.0495, trial59.99
- Synthetic arithmetic: reject v worsening — phi decreases, v increases
- Synthetic arithmetic: feasible override — strict feasible overrides failed merit
- Synthetic arithmetic: zero spectrum — HOLD
- Synthetic arithmetic: empty free — HOLD
- Synthetic arithmetic: non-descent — HOLD
- Synthetic arithmetic: budget — A1+B49,8 SVD
- Synthetic arithmetic: extra request denied — 50th B request prohibited
These are source/lexical checks and independent analytic fixture arithmetic, not actual MATLAB parse or execution of initializer/model. Parser signatures read from exact frozen source and new blobs in two batches before this commit; runner subsequent change only receipt cap.
## Parser contract
- Source/controllers/nmpc/fast/n0_fast_graph.m: nargin 2
- Source/controllers/nmpc/fast/n0_fast_cache.m: nargin 4
- Source/controllers/nmpc/n0_predict.m: nargin 5
- Source/controllers/nmpc/n0_config.m: nargin 0
- Source/controllers/nmpc/n0_admission.m: nargin 5
- Source/model/wmm_config.m: nargin 1
- Source/model/wmm_matrices.m: nargin 2
- Source/model/wmm_validate.m: nargin 1
- Source/model/wmm_step.m: nargin 4
- Source/model/wmm_reduced.m: nargin 3
- Source/model/wmm_rhs.m: nargin 4
- Source/reference/wmm_reference.m: nargin 1
- Source/reference/wmm_bound.m: nargin 1
- Source/experiments/T004/fast/n0_fast_pub.m: nargin -2
- Source/controllers/nmpc/n0_options.m: nargin 0
- Source/controllers/nmpc/n0_warm_start.m: nargin 1
- Source/controllers/nmpc/n0_verify_solution.m: nargin 9
- Source/controllers/nmpc/fast/n0_fast_fwi_init.m: nargin 6
- Source/controllers/nmpc/fast/n0_fast_fwi_solve.m: nargin 5
- Source/experiments/T004/fast/n0_fast_fwi_offline_entry.m: nargin 6
- Source/experiments/T004/fast/n0_fast_fwi_offline_run.m: nargin 4
## Publication and bounds
Frozen checked MAT/JSON/ZIP helper. Graph raw J1,c160,GC80x160,grad80,state9x21,X/dX4x21 and z80/merit ~109KiB numeric payload; each capped512KiB, max50 =25MiB. Two initializer result/two scalar/two solver MAT <=512KiB each =3MiB; fixed cases<=128KiB. Fixed-dimensional worker receipts <=16KiB, checked before writes; graph100, SVD16, trial48 plus cases/solver/scalar/cache; <3MiB for <=192 routine worker receipts. Proof pre/post caps per receipt source1MiB, dependency2MiB, input128KiB, FA1 128KiB, markers64KiB, total<=6.625MiB. Four stage sessions plus outer, entry return and launcher each<=2MiB; full path/cwd/handles/warnings in immutable individual receipts, compact terminals contain identity links, no full path duplication. Before consumption checks initial/admission receipt bounds and compact preflight <=128KiB; compact terminal<=256KiB; separate errors<=2MiB. Raw checks at55/57/58/60MiB, reserve4MiB for launcher, final64MiB excluding archives/verify copies. Structured size bound enforced per-file and aggregate; logs/errors/manifests sizes host dependent, actual complete size NOT_RUN, failed caps preserve partial. Frozen archive512MiB/JSON8MiB. Full cleanup compares restored session including warning/handles, outer/entry/launcher return identity chain, checked stage/outer archive SHA/CRC/size/verify and completion. Old FA1 terminal NOT recreated. Scope failure STOP/HOLD, no automatic retry.
## Delivery
Separate branch against frozen task branch, no main or old source edits. One proposed HELD exact-head launcher in PR submission (avoids self hash/commit circularity). SA_T004_FAST_Q5B_FWI_OFFLINE_V1_GO PROPOSED_HELD. No MATLAB actual checks or new graph/predictor calls. Actual compatibility/algorithm convergence, post-session sizes and full publication await reviewed runtime. Q6/G4/T005 HELD; no T003 mutation or merge.

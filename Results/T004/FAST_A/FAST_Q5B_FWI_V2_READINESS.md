# FWI-V2 source-only readiness / PROPOSED_HELD
Rules v1.5; Design §45, Task, exact main 8bd0e26dc7838ebd64f0667e0a48c99514ab1f6d, SA GO #7349163022. V1 parent 2f433af1c27670340bc18c3e19a8b1286a313a0f; frozen baseline 2de6f453504660ed0ab4f13ad771290fa78f4569. Variant N0_FAST_A_AD_SQP_FWI_V2; immutable original graph N0_FAST_A_AD_SQP_V1. Preserve126, add6 only. No MATLAB, graph, predictor, QP, SQP or actual trajectory run. All actual checks NOT_RUN.
## Mathematical contract
All160 rows in M=20*GC'/1 and a=(c+1e-4)/1. Fixed Jscale=max(1,abs(q0.J)). QP1 81 variables, 1e-6 I, linear slack objective, [M,-1], b=-a, bounds [lo;0]/[hi;s0]; algebraic zero-direction witness, not x0. QP1 admitted before computing shat=max(0,a+M*p1), sbar=min(s0,shat+1e-7), exact no-worsening inequalities. QP2 80 variables with normalized AD gradient, H2=(20^2/Jscale)*2*(.005 I+.02 E'E)+.01 I, E lower block bidiagonal I4/-I4, symmetric SPD by Cholesky. No full NLP Hessian claim. Exact trust/torque box; no clipping, no QP1 fallback. Frozen quadprog interior-point-convex, 100 iterations, 1e-9 constraint, 1e-8 optimality, x0=[], no warm-start object; raw problem/return/exception, intent before call; confirm return or unknown; only exitflag1 plus iteration and independent objective/residual gate. KKT diagnostics only, report optional fields explicitly. All raw outputs retained before admission, ordinary failed flag/residual/objective HOLD, invalid shape/nonfinite/exception STOP. d=20*p2; require nonzero and predicted reduction at full step. Fixed6 steps; nonlinear strict feasible or actual reduction >=.1 predicted and nonincrease phi; all old/new/cured row indices; exact box, no projection. No reevaluation center, no tuning. Interior target only for QP; strict actual graph and independent scalar c<=0 required, original five objective components and state/X/dX/ref/bounds/residual tolerance1e-10 retained from V1. A bit-identical shift1 graph/1 scalar/no QP or SQP. B49 graph/16 QP/1 scalar max, one frozen SQP only after strict admission. V2 solve byte identical after function/variant reverse normalization. Original options100/20000, reportCheck and strict positive-exitflag verifier immutable. No rejected D or V1 terminal candidate use; V1 candidate files hashed only, not loaded. No actual trajectories/truth/application. QP overhead additional optimizer, not equal-compute claim. Report initializer/QP/solver/verification timing, callback counters separately; no real-time or convergence guarantee.
## Admission/provenance
Original126 source path/blob/mode and raw identities from V1 source_pre pinned by exact terminal; verify source_post equality and linked 5 proof pairs. Original15 input/11 FA1 pins and 12 V1 §44 artifact identities, V1 stage/outer ZIPs and completion/return pins; V1 transport 4159919 bytes SHA256 68924e0f88b3f72e158cca71b5edf23d2dc07d24467c7ff666da09d0d4b05362,279-member aggregate 94a3ca9bae7bda2e5406fbf156e40698a190a9ab3d9d04b839222562b5aab42d accepted historical audit, not repeat full transport qualification. No requirement to copy manually created transport ZIP to host; check pinned original stage/outer archives and receipt links on host. Eight exact markers, both retired absent, PID11868/prior excluded. CasADi2698 files+ZIP, original pinned dependency identity. Fresh exact detached132, V1 parent, remote main/base/V1/V2 refs, distinct Task token/head/manifest SHA; pre/post proof equality, exclusive marker before worker. 21 source parser arities (17 unchanged V1 parser declarations; four new verified; actual parser receipts before marker). API preflight checks canonical MATLAB quadprog/optimoptions/fmincon paths and exact QP options construction/readback before marker, no solver probe. Static API reference: https://www.mathworks.com/help/optim/ug/quadprog.html (call syntax, 5 outputs, options, exitflag, multipliers); version-specific actual R2023b U7 behavior NOT_RUN. 
## Prospective evidence size
Graph raw 50*256KiB=12.5MiB; QP problem MAT <=320KiB and mutually exclusive return/exception <=192KiB, max16 pairs=8MiB; QP2 dense H/M/Htorque arrays total 204800 bytes plus vectors/context/metadata, QP1 H/A 156168 bytes plus vectors/context/metadata, uncompressed dimension estimates only, actual file cap enforced. Six remaining numerical MAT files <=512KiB each=3MiB (two init, two scalar, two solver); fixed cases already in current. Worker routine JSON<=16KiB, <=260 records reserved=4.0625MiB (graph100, QP intent/returned/done48, trials48, slack/direction16, build/cache/cases/scalar/solver/verifier/init result <48); raw stage worker cap44MiB checked before writes. Post proof <=3.4375MiB; five future sessions <=10MiB, overhead12MiB for logs/terminal/errors/manifests/other. Exact reserve 55574528 bytes (53MiB), current measured before marker must fit remainder 11534336 bytes; separate stage reservation before marker and per-write checks. Existing staged raw cap55/57/58/60MiB and launcher64MiB, compact terminal256KiB, per session2MiB, JSON8MiB and ZIP512MiB unchanged. Lossless typed MAT roundtrip, immutable hash-linked receipts and original checked archive workflow. Unexpected excessive log/output/exception sizes can cause HOLD; no guarantee of full publication; actual host sizes and APIs unverified. Partial evidence preserved. No historical qualification.
## Static audit
- PASS V1 solve exact except function and variant
- PASS one quadprog and one fmincon call site
- PASS one graph/cache/scalar call site each
- PASS full normalized 160 rows
- PASS QP1 exact constants and bounds
- PASS QP2 exact slack cap and curvature
- PASS options exact constructor preflight and invocation
- PASS strict QP admission, not flag 2
- PASS KKT signs and complementarity diagnostic only
- PASS durable QP problem then intent then call then raw return
- PASS both stage failures stop without fallback
- PASS nonlinear progress, exact box and first accepted
- PASS bounded calls and no A QP
- PASS A pass-through and B solver gate
- PASS no old runner, truth, rejected seed or V1 result load
- PASS source132, eight old markers, previous exclusions
- PASS V1 twelve pinned artifacts
- PASS QP cap and preflight reserve
- PASS marker after size/API proof
- PASS parser21 unchanged arity vector
- PASS new parser Source/controllers/nmpc/fast/n0_fast_fwi_v2_init.m
- PASS new parser Source/controllers/nmpc/fast/n0_fast_fwi_v2_solve.m
- PASS new parser Source/experiments/T004/fast/n0_fast_fwi_v2_offline_entry.m
- PASS new parser Source/experiments/T004/fast/n0_fast_fwi_v2_offline_run.m
- PASS fixture normalization and all-row slack witness
- PASS fixture initially feasible row can block objective step
- PASS fixture slack cap protects progress
- PASS fixture worsened slack rejected
- PASS fixture exact bound coordinates movable inward
- PASS fixture curvature quadratic identity
- PASS fixture PD ridge lower bound
- PASS fixture QP objective and primal independent
- PASS fixture flags 0,2 rejected
- PASS fixture residual above tolerance rejected
- PASS fixture objective mismatch rejected
- PASS fixture failure paths
- PASS fixture actual reduction gate
- PASS fixture worsening phi rejected
- PASS fixture strict nonlinear feasible overrides
- PASS fixture budget exact
- PASS fixture prospective raw limit
- normalization and all-row slack witness: a=0.4001,-0.0099, M=-0.4,0.4, s0=0.4001, shat=0.2001, sbar=0.2001001
- initially feasible row can block objective step: second row included; violated-only would omit
- slack cap protects progress: exact frozen cap
- worsened slack rejected: QP1 no-progress hold
- exact bound coordinates movable inward: +60 p=[-1,0], -60 p=[0,1]
- curvature quadratic identity: direct quadratic 1.6152000000000009, difference-form 1.6152
- PD ridge lower bound: H2 >= .01 I (Htorque SPD)
- QP objective and primal independent: H=2 f=-1 y=.5 gives -0.25 and residual0
- flags 0,2 rejected: only flag1
- residual above tolerance rejected: no tolerance enlargement
- objective mismatch rejected: no tolerance enlargement
- failure paths: both stop before any trial if respective QP fails
- actual reduction gate: accept
- worsening phi rejected: even when v improves
- strict nonlinear feasible overrides: no interior eta in final gate
- budget exact: A1 B49 QP16
- prospective raw limit: reserve 55574528, current allowance 11534336
All synthetic arithmetic/lexical checks only, no optimizer calls including synthetic QP. V1 parser declarations previously accepted, no new execution.
## Parser contract
- Source/controllers/nmpc/fast/n0_fast_graph.m: 2
- Source/controllers/nmpc/fast/n0_fast_cache.m: 4
- Source/controllers/nmpc/n0_predict.m: 5
- Source/controllers/nmpc/n0_config.m: 0
- Source/controllers/nmpc/n0_admission.m: 5
- Source/model/wmm_config.m: 1
- Source/model/wmm_matrices.m: 2
- Source/model/wmm_validate.m: 1
- Source/model/wmm_step.m: 4
- Source/model/wmm_reduced.m: 3
- Source/model/wmm_rhs.m: 4
- Source/reference/wmm_reference.m: 1
- Source/reference/wmm_bound.m: 1
- Source/experiments/T004/fast/n0_fast_pub.m: -2
- Source/controllers/nmpc/n0_options.m: 0
- Source/controllers/nmpc/n0_warm_start.m: 1
- Source/controllers/nmpc/n0_verify_solution.m: 9
- Source/controllers/nmpc/fast/n0_fast_fwi_v2_init.m: 6
- Source/controllers/nmpc/fast/n0_fast_fwi_v2_solve.m: 5
- Source/experiments/T004/fast/n0_fast_fwi_v2_offline_entry.m: 6
- Source/experiments/T004/fast/n0_fast_fwi_v2_offline_run.m: 4
## Disposition
Original Q5a ACTUAL_PASS_SCOPED, Q5b SCIENTIFIC_HOLD, FA1 NUMERICAL_PASS_SCOPED/ORIGINAL_PUBLICATION_HOLD, V1 INFRASTRUCTURE_PASS_SCOPED/A_PASSTHROUGH_PASS/B_RESTORATION_HOLD/CLOSED_CONSUMED immutable. No repeat, no D or V1 seed, no Q6/T003/merge. SA_T004_FAST_Q5B_FWI_OFFLINE_V2_GO PROPOSED_HELD; exact-head proposed block in separate PR comment. Actual offline and later continuous5s HELD; SA independently reviews under delegation. G3 HOLD/G4 NOT_RUN/T005 HELD.

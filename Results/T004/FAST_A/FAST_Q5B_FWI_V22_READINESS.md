# FWI-V2.2 source-only readiness — PROPOSED_HELD
Rules v1.5, Design §51, Task at 519532549a9779fcb14d797f4e735f62c063637b, SA GO #7352544122. Exact parent 9550d2e49f9746aca70da19856c391badefd9662; preserve138/138 original path/blob/mode; six additive paths only. Actual MATLAB/graph/predictor/QP/SQP NOT_RUN. No active token. New N0_FAST_A_AD_SQP_FWI_V22; graph N0_FAST_A_AD_SQP_V1.
## Focused numerical delta
V21 restoration equations, slack cap, QP body and six-trial nonlinear acceptance exact. Added only accepted-round/admitted-QP counters, current accepted graph raw identity, graph/scalar gate, explicit initialization type, downstream B admission and status/telemetry. B normal exhaustion only: 8 accepted rounds, 16 admitted QPs, still positive v, no earlier HOLD. Gate v0>0 phi0>0 J0>0; 0<v<=min(.1,.1*v0), 0<=phi<=.01*phi0, 0<=J<=.25*J0, finite double and exact torque box. Invalid negative/nonfinite arithmetic structural STOP; ordinary failure FWI_BOUNDED_ADMISSION_HOLD. One scalar predictor of admitted final center, signed constraint and original nine discrepancy checks<=1e-10; independent same thresholds using graph initial baselines, positive scalar violation classification; no extra initial scalar. Scalar disagreement or threshold/classification fail FWI_SCALAR_HOLD. Strict path unchanged numerical criteria, A bit-identical pass-through; bounded admission never feasible, restoration FWI_BUDGET_HOLD retained. Gate receipts hash-link initial and accepted graph MAT and scalar MAT. B pass alias means initializer admission only, distinct strict flag/type. Solver B-only one invocation after gate evidence, same options/reportCheck/verifier. Accepted bounded SQP status FWI_EXPLORATORY_OFFLINE_RECORDED_PENDING_SA only after same positive publication checks and exact16 QP ledger. No candidate application or truth/trajectory; no historical terminal seed, no fallback/retry. Final strict verifier unchanged. Known-state exploratory thresholds chosen after V21 observation: not blinded, no matched comparison, no realtime or robustness claim. Continuous runtime separate material decision.
## Reverse proof
Reverse exact local edits then reverse variant names/token yields complete V21 initializer/solver/runner bytes. SHA256: {"initializer":"450059bcf445a55d8ffe2aca62fa196fa07669b69751b30ad8b051ecea9b1692","solver":"9cee4d9f6cf51d960a3511c09e5e3913dcc6c511272325009912102b06a5166f","runner":"34dbc04b1d0fd791a571f0678d7779419ca126a6e0b79827609a3af0fd2abc7d","qp_body":"7722aad3ce5553925ae206c9a1b124b728357a7e092e17a41529e6ceaa4af507","frozen_solver":"9d4c3da2bb62f268387bec1317e54751bc20996c1da4456333abdc484fc11c44"}. QP body, restoration arithmetic/line search and frozen SQP/reportCheck/verification path byte equality checked independently. Entry changes scoped to provenance, new positive status and linked receipt validation; publication helper tail and QP API preflight byte-identical. Full source diff available from new vs old file. Parser21 unchanged arities, four new declarations checked; actual API/parser NOT_RUN.
## Provenance
Original V21 515 members, transport7888530 SHA256 f5e6281cd06f5c77088ceb0a4c0a8f9fc0f68bc02108268c5088dfe4bfd0d6bd, aggregate8967937d0018478383462e921bb2067ba17b09f22193c16443b2d4e965e8449b, nonverify265 aggregate5248790d2b887c65f6542da33bea18f2b549b77d51357df7ee3fc0c136454c90. §50 12 pins +14 linked proof receipts, source138 via V21 pre/post, prior15+11+12+13 pins and all links; 10 markers, PID2756 and earlier exclusions, both retired absent. Hash-only V21 historical candidate/graph files, no load. Six remote refs, exact release/main/manifest, same-session parser/API/resources/ownership/attestation. Historical V21 FWI_RESTORATION_HOLD/CLOSED_CONSUMED preserved. Actual host verification NOT_RUN.
## Size proof
Total 55574528 bytes (53MiB) unchanged; graph50*256KiB, QP16*(320+192)KiB, six MATs*512KiB, worker JSON worst-case 237 <=260*16KiB (100 graph,48 QP,8 slack,8 directions,48 trials,4 scalar,4 result allowance,4 gate,2 graph build,4 cache,2 case,5 solver/verifier); 4 new gates, no new MAT files. Existing per-write caps and stage44MiB, terminal256KiB/session2MiB/raw64MiB, JSON8MiB/archive512MiB retained. New v21 pre/post proof <=128KiB each; pre measured, post +128KiB from overhead, 3866624 post reserve and12320768 overhead. Same prospective gate measured current+53MiB<=64MiB. Host actual sizes and errors may cause HOLD; no guarantee. Full publication checks for strict and exploratory pending-SA, launcher must require completion for both.
## Focused static checks
- PASS initializer exact reverse after named edits
- PASS solver exact reverse after admission/telemetry edits
- PASS runner exact reverse after admission/telemetry edits
- PASS restoration QP math and line search equations unchanged
- PASS QP call body exact
- PASS one predictor call site and no extra graph/QP
- PASS frozen SQP/reportCheck/verifier exact
- PASS single final optimizer call
- PASS all early HOLD return before bounded gate
- PASS bounded full counters
- PASS graph gate before scalar intent
- PASS scalar independent same initial metrics
- PASS hold clears acceptance metadata
- PASS B admitted distinct from strict
- PASS both statuses full publication
- PASS source144 and 10 markers
- PASS 12 V21 pins and 14 links, no history load
- PASS unchanged publication helper tail
- PASS unchanged QP API preflight
- PASS 21 parser entries exact renamed
- PASS new declaration Source/controllers/nmpc/fast/n0_fast_fwi_v22_init.m
- PASS new declaration Source/controllers/nmpc/fast/n0_fast_fwi_v22_solve.m
- PASS new declaration Source/experiments/T004/fast/n0_fast_fwi_v22_offline_entry.m
- PASS new declaration Source/experiments/T004/fast/n0_fast_fwi_v22_offline_run.m
- PASS fixture all equality inclusive
- PASS fixture absolute cap failure
- PASS fixture relative cap equality
- PASS fixture relative cap failure
- PASS fixture phi fail
- PASS fixture J fail
- PASS fixture zero v classification fail
- PASS fixture zero phi and J inclusive
- PASS fixture box fail
- PASS fixture negative J structural
- PASS fixture negative phi structural
- PASS fixture nonfinite structural
- PASS fixture zero initial baseline structural
- PASS fixture V21 historical arithmetic only
- PASS fixture normal B exhaustion
- PASS fixture A cannot bounded
- PASS fixture early QP hold cannot admit
- PASS fixture last-round line search HOLD cannot admit
- PASS fixture strict branch not bounded
- PASS fixture scalar mismatch despite graph admit
- PASS fixture scalar agreement threshold inclusive
- PASS fixture receipt count and unchanged reserve
Synthetic fixtures use standalone JS predicates/arithmetic only, not actual MATLAB or model/optimizer. No replay or broad suites. Proposed single HELD MATLAB block in PR comment. SA_T004_FAST_Q5B_FWI_OFFLINE_V22_GO PROPOSED_HELD, no merge/Q6/T003; G3 HOLD/G4 NOT_RUN/T005 HELD.

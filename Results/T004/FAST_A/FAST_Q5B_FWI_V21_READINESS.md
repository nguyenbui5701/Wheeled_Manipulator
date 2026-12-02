# FWI-V2.1 focused source-only readiness / PROPOSED_HELD
Rules v1.5 / Design §48 / Task at 918748d547e60ff8d3f6ea6312973f3b5db65091; SA GO #7351355985, Owner material-approved. Exact V2 parent 4910c09184d8502c0d641275c5a62405f5ed19bc, V1 2f433af1c27670340bc18c3e19a8b1286a313a0f, original 2de6f453504660ed0ab4f13ad771290fa78f4569. New variant N0_FAST_A_AD_SQP_FWI_V21, graph N0_FAST_A_AD_SQP_V1. Original132 path/blob/mode unchanged, six additive files. Actual MATLAB/graph/predictor/QP/SQP NOT_RUN. No active token.
## Exact focused scientific delta and reverse proof
V2 cap block (bytes 310):
```matlab
  shat=max([0;aa+M*p1(1:80)]); sbar=min(s0,shat+1e-7);
  assert(isfinite(shat)&&isfinite(sbar));
  emit(sprintf('%sslack_%02d.json',prefix,round),struct('s0',s0,'shat',shat,'sbar',sbar,'returned_slack',p1(81)));
  if ~(shat<=s0&&sbar<=s0&&shat<=sbar), a.status='FWI_QP_NO_PROGRESS_HOLD'; finish(); return; end
```
V21 cap block (bytes 750):
```matlab
  shat=max([0;aa+M*p1(1:80)]);
  rho=.1; delta=s0-shat; sbar=shat+rho*delta;
  finiteArithmetic=all(isfinite([s0 shat delta sbar]));
  capAdmitted=finiteArithmetic&&0<=shat&&shat<s0&&delta>0&&shat<=sbar&&sbar<s0;
  retained=s0-sbar; fraction=[];
  if delta>0&&finiteArithmetic, fraction=retained/delta; end
  emit(sprintf('%sslack_%02d.json',prefix,round),struct('s0',s0,'shat',shat,'returned_slack',p1(81),'rho',rho,'delta',delta,'sbar',sbar,'retained_predicted_improvement',retained,'retained_fraction',fraction,'finite_arithmetic',finiteArithmetic,'admitted',capAdmitted));
  assert(finiteArithmetic,'FWI:SlackNonfinite','Nonfinite progress-fraction slack arithmetic');
  if ~capAdmitted, a.status='FWI_QP_NO_PROGRESS_HOLD'; finish(); return; end
```
Replace only the exact new block with old, reverse function/variant names: recovered full V2 initializer SHA256 96cb5ddba0a88f3093aac89a3ddf76bd52719a484c71d6bdaa14f62a2e384323, exact bytes. Solver reverse names only SHA256 37c0d3c0ed632189db089ed90dbd1dc714516f0ec8c5857a49337a37efc9d06d; runner reverse names/token only SHA256 3c98d8021023860538c39df9936cde070ef5f9bac667a37403012c6e03f5f01d; exact. No new nonlinear, QP, graph or final SQP logic. Fixed rho=.1, delta=s0-shat, sbar=shat+rho*delta; finite gate and strict ordered progress guard before QP2. Durable slack record includes returned slack, rho, delta, cap, retained improvement, retained fraction only when finite positive delta, admitted and finite arithmetic. No equality to .9; adjacent-double/subnormal roundoff may retain fraction1, no nudge. Nonfinite STOP after telemetry (JSON nonfinite represented by null, finite_arithmetic=false), no-progress HOLD before QP2. No adaptive cap, fallback, retry or clipping. In real arithmetic retains 90% predicted normalized improvement; not guarantee nonlinear improvement or QP/SQP convergence. Historical arithmetic only illustrative, no stored candidate seed. §45 remainder exact: all160 rows, SPD QP1/2, exact options, flag1 and independent residual/objective gates, nonlinear progression, strict scalar c<=0, final frozen positive-exitflag SQP100/20000. A1 graph/1 scalar/no QP/SQP; B49 graph/16 QP/1 scalar/1 SQP max, 8 rounds/6 trials, total50/16/2/1 and one graph build. No D/V1/V2 candidate seed, truth, trajectory, action. Future matched comparators must use same V21 policy and full compute accounting or segregate.
## Historical provenance and publication
Original V2 237-member transport 3198457 bytes SHA256 92fd8d7263e6fbc8379b96ff53af0f3ad1d17c5b6919b592e612b96e11e381eb, aggregate ebbc6ebca92d713e224d7727e158d9af63e3c579ec5d9edc55461c48d2293056, raw126 aggregate80bb7ca378f85d4b30b2f7262d12f52b63817bd9f96c270bbf8e50fdd42f543c. Prior accepted audit only, no repeat historical qualification. All13 §47 pins and 12 linked proof receipts from exact V2 terminal; full paths/identity and pre/post payload equality, old V2 status/consumed/PID10600/counts checked. Source132 raw identities from linked V2 source proof, six added/138 full detached tree. Preserve previous15+11+12 pins and V1 linked proofs, dependencies2698+ZIP, nine historical markers including exact V2 consumption receipt, retired2 absent, PID10600/prior excluded. Hash V2 candidate/failed QP MAT only, no load. No manually reconstructed transport required. Five remote refs, distinct Task release, exact head/manifest, parser21, API options, resources/ownership and truthful attestation before atomic consumption. Pre/post seven proof receipts linked; original qualified publication helpers and size limits retained. No direct disk verification by AI Code.
## Prospective size bound
V2 reserve 55574528 bytes exactly retained. Worker graph50*256KiB=12.5MiB; QP16*(320+192)KiB=8MiB; remaining six MATs*512KiB=3MiB; routine JSON260*16KiB=4.0625MiB. V21 slack telemetry expands existing receipt only, no extra receipt count. New v2_pre/post each <=128KiB (25 linked identities+marker/status; actual cap checked). Pre receipt already measured in current; post allocation increases from 3604480 to 3735552 bytes (3.5625MiB), reallocates 131072 from overhead (12582912->12451840 bytes, 11.875MiB). Future sessions5*2MiB=10MiB. Total unchanged53MiB, current<=11534336 bytes before marker and measured stage+worker reserve<=44MiB. Existing staged55/57/58/60MiB and final64MiB checks; terminal256KiB/session2MiB/JSON8MiB/archive512MiB/QP320+192KiB unchanged. Actual file sizes/log/error paths host-dependent, no guarantee of complete publication; cap failure HOLD preserving partial. No runtime executed.
## Focused static audit
- PASS initializer reverse-normalized exact V2
- PASS solver reverse-normalized exact V2
- PASS runner reverse-normalized exact V2
- PASS cap arithmetic exact and fixed
- PASS ordered cap admission and no extra equality
- PASS telemetry before finite and no progress guard
- PASS no fraction division on zero/nonfinite
- PASS all required slack receipt fields
- PASS new source identity
- PASS proof pre/post 7 links and V2 six pairs
- PASS 13 V2 pins exact count and no candidate load
- PASS historical 9 markers, prior exclusions, old V2 token preserved
- PASS five remote refs and distinct namespace
- PASS all original publication functions byte identical
- PASS QP API preflight exact
- PASS reservation allocation remains 53MiB
- PASS new preflight and post proof capped128KiB
- PASS new marker only after preflight proof
- PASS 21 parser declarations inherited exact except four names
- PASS new parser Source/controllers/nmpc/fast/n0_fast_fwi_v21_init.m
- PASS new parser Source/controllers/nmpc/fast/n0_fast_fwi_v21_solve.m
- PASS new parser Source/experiments/T004/fast/n0_fast_fwi_v21_offline_entry.m
- PASS new parser Source/experiments/T004/fast/n0_fast_fwi_v21_offline_run.m
- PASS fixture ordinary progress
- PASS fixture historical illustration arithmetic only
- PASS fixture zero achieved slack admitted
- PASS fixture equality HOLD no QP2
- PASS fixture negative progress HOLD no QP2
- PASS fixture zero initial slack HOLD
- PASS fixture negative shat HOLD
- PASS fixture infinite slack structural STOP
- PASS fixture NaN structural STOP
- PASS fixture overflow arithmetic structural STOP
- PASS fixture adjacent double roundoff permits sbar=shat
- PASS fixture subnormal rho product rounds to zero without nudge
- PASS fixture large finite ordered cap
- PASS fixture size reserve unchanged
- ordinary progress: {"s0":1,"shat":0.2,"rho":0.1,"delta":0.8,"sbar":0.28,"finite":true,"admitted":true,"retained":0.72,"fraction":0.8999999999999999,"nextQP":1}
- historical illustration arithmetic only: {"s0":0.7673946655,"shat":0.0699605902,"rho":0.1,"delta":0.6974340753,"sbar":0.13970399773000003,"finite":true,"admitted":true,"retained":0.62769066777,"fraction":0.9,"nextQP":1}
- zero achieved slack admitted: {"s0":1,"shat":0,"rho":0.1,"delta":1,"sbar":0.1,"finite":true,"admitted":true,"retained":0.9,"fraction":0.9,"nextQP":1}
- equality HOLD no QP2: {"s0":1,"shat":1,"rho":0.1,"delta":0,"sbar":1,"finite":true,"admitted":false,"retained":0,"fraction":null,"nextQP":0}
- negative progress HOLD no QP2: {"s0":1,"shat":1.1,"rho":0.1,"delta":-0.10000000000000009,"sbar":1.09,"finite":true,"admitted":false,"retained":-0.09000000000000008,"fraction":null,"nextQP":0}
- zero initial slack HOLD: {"s0":0,"shat":0,"rho":0.1,"delta":0,"sbar":0,"finite":true,"admitted":false,"retained":0,"fraction":null,"nextQP":0}
- negative shat HOLD: {"s0":1,"shat":-0.1,"rho":0.1,"delta":1.1,"sbar":0.010000000000000009,"finite":true,"admitted":false,"retained":0.99,"fraction":0.8999999999999999,"nextQP":0}
- infinite slack structural STOP: {"s0":1,"shat":null,"rho":0.1,"delta":null,"sbar":null,"finite":false,"admitted":false,"retained":null,"fraction":null,"nextQP":0}
- NaN structural STOP: {"s0":null,"shat":0,"rho":0.1,"delta":null,"sbar":null,"finite":false,"admitted":false,"retained":null,"fraction":null,"nextQP":0}
- overflow arithmetic structural STOP: {"s0":1.7976931348623157e+308,"shat":-1.7976931348623157e+308,"rho":0.1,"delta":null,"sbar":null,"finite":false,"admitted":false,"retained":null,"fraction":null,"nextQP":0}
- adjacent double roundoff permits sbar=shat: {"s0":1,"shat":0.9999999999999999,"rho":0.1,"delta":1.1102230246251565e-16,"sbar":0.9999999999999999,"finite":true,"admitted":true,"retained":1.1102230246251565e-16,"fraction":1,"nextQP":1}
- subnormal rho product rounds to zero without nudge: {"s0":5e-324,"shat":0,"rho":0.1,"delta":5e-324,"sbar":0,"finite":true,"admitted":true,"retained":5e-324,"fraction":1,"nextQP":1}
- large finite ordered cap: {"s0":1e+300,"shat":5e+299,"rho":0.1,"delta":5e+299,"sbar":5.5e+299,"finite":true,"admitted":true,"retained":4.5e+299,"fraction":0.9,"nextQP":1}
- size reserve unchanged: reserve=55574528, current allowance=11534336
Fixtures are standalone JS IEEE-754 arithmetic and source predicates, not actual MATLAB or solver/model calls. 21 parser arities: 17 inherited exact V2, four new declarations checked. V2 actual R2023b U7 API preflight accepted §47; V21 options constructor and calls exact after reverse normalization, same-session paths/options readback prepared before marker, no solver probe. Actual V21 parser/API/size/numerical gates NOT_RUN.
- Source/controllers/nmpc/fast/n0_fast_graph.m => 2
- Source/controllers/nmpc/fast/n0_fast_cache.m => 4
- Source/controllers/nmpc/n0_predict.m => 5
- Source/controllers/nmpc/n0_config.m => 0
- Source/controllers/nmpc/n0_admission.m => 5
- Source/model/wmm_config.m => 1
- Source/model/wmm_matrices.m => 2
- Source/model/wmm_validate.m => 1
- Source/model/wmm_step.m => 4
- Source/model/wmm_reduced.m => 3
- Source/model/wmm_rhs.m => 4
- Source/reference/wmm_reference.m => 1
- Source/reference/wmm_bound.m => 1
- Source/experiments/T004/fast/n0_fast_pub.m => -2
- Source/controllers/nmpc/n0_options.m => 0
- Source/controllers/nmpc/n0_warm_start.m => 1
- Source/controllers/nmpc/n0_verify_solution.m => 9
- Source/controllers/nmpc/fast/n0_fast_fwi_v21_init.m => 6
- Source/controllers/nmpc/fast/n0_fast_fwi_v21_solve.m => 5
- Source/experiments/T004/fast/n0_fast_fwi_v21_offline_entry.m => 6
- Source/experiments/T004/fast/n0_fast_fwi_v21_offline_run.m => 4
## Disposition
Original Q5a ACTUAL_PASS_SCOPED; Q5b SCIENTIFIC_HOLD; FA1 NUMERICAL_PASS_SCOPED/ORIGINAL_PUBLICATION_HOLD; V1 B_RESTORATION_HOLD; V2 INFRASTRUCTURE_PASS_SCOPED/A_PASSTHROUGH_PASS/B_QP2_HOLD/CLOSED_CONSUMED unchanged. SA_T004_FAST_Q5B_FWI_OFFLINE_V21_GO PROPOSED_HELD. Single HELD launcher in PR comment. SA independently reviews, no execution, no replay/tuning/retry/Q6/T003/merge. G3 HOLD/G4 NOT_RUN/T005 HELD.

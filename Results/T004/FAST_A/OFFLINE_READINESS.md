# T004-FAST-A source readiness — HELD
Authorization main e7e5b44758e5f4fd79c83ef8590b90af7077df9d; exact parent 4a9f80cc402d6e800135480d3ebad0b6ae9eaf9e; SA review6101370642. Q3 SCOPED_ACCEPTED and SA_T004_Q34_R1_Q3_GO permanently CLOSED_CONSUMED. Frozen Q3 benchmark 512.9987567s,77 iterations,6332 funcCount,J26.694059881077713,max_c=-0.152229362811854,violation0; actual Q3 MAT SHA dd886f1e8f00707b3bc5e49ee41140c0c3ec5d2623e47d64b1fa3c4d21450722. No original solver, Q12/G2 or trajectory rerun. Existing 94 paths/bytes represented by exact immutable blob identities in manifest; 11 new paths only in approved FAST subfolders; no modifications/deletions. 

## Implementation
Backend N0_FAST_A_AD_SQP_V1. Exact mount energy matrices and reduced nominal RHS, no gravity or D. SX local RHS, SX classical RK4, MX full 20 intervals/5 substeps each, reuse graph across two solve contexts, measured x/uPrev and precomputed 21-node reference/derivative/bounds parameter arrays. J unchanged including terminal cost, signed160 order. AD gradient80x1 and dc/dz160x80, transpose dense GC80x160 for fmincon; empty ceq/GCeq80x0. One exact binary z cache per immutable solve context; A-B-A 3 misses, both callbacks share all outputs, no cross-tick cache. Numeric admission unchanged. WMM parameter equality and original numerical initial-state admission outside graph, graph checks finite all output nodes and RK4 stage states/RHS and next states, mass symmetry/actual chol at every 421 evaluation nodes (400 RK4 stages+21 prediction nodes); no intermediate constraint tightening. Original n0_verify_solution unchanged; strict max_c<=0, exact cap, positive exitflag, cost/residual checks. Frozen n0_options reused, only gradient flags true, options equivalence check and actual values stored. Report validation retained. Rejected candidates retained as returned raw MAT where a solve returns. No fallback, no tuning, no time-cutoff.

## Dependency
Propose CasADi 3.7.2 official Windows MATLAB2018b distribution, rather than 3.7.0 example: 3.7.0 official GitHub asset digest null, binary download from this container failed DNS. 3.7.2 official asset metadata supplies exact SHA256 62c14a93949d907e4354c2a30741cfe03a64935b9fd88b2f14ef18edafefb28a, size50817115, asset293763578. Release documentation R2018b or later. Actual binary not downloaded or ABI checked by AI Code. Owner manually downloads/unzips outside repo; gate checks archive bytes/hash, every ZIP decompressed member SHA/CRC/size and complete extracted inventory, actual resolved class/MEX paths, version and polynomial AD before marker. Session-only addpath restored, no automatic installation or global mutation. LGPL, bundled licenses apply. 

## Focused source assertions (not MATLAB execution)
- PASS — 94 old blobs unchanged
- PASS — no truth call or actual original optimizer in new MATLAB source
- PASS — frozen symbolic 20x5 RK4
- PASS — linear mass solve
- PASS — 80+80 signed constraint order
- PASS — automatic gradient and Jacobian
- PASS — dense GC transpose, GCeq80x0
- PASS — exact bit key and shared callbacks
- PASS — 421 SPD guards and all RK4 finite guard outputs
- PASS — same SQP options except AD flags
- PASS — exact original verifier
- PASS — one actual optimizer call site, two bounded benchmark sites
- PASS — dependency archive and extracted member SHA
- PASS — marker after dependency/API and attestation
- PASS — offline analogue numerical summary
- PASS — all MATLAB source LF and named primary function

## Actual new offline analogue
CasADi 3.7.2 installed in Linux Python environment; separate transcription of symbolic and numeric equations, not actual MATLAB source or Windows dependency. Actual stored Q3 MAT hash matched. Four cases, four directions, three FD steps, 96 scalar aggregate comparisons all <=1e-6, max objective derivative error3.242660362332202e-8, max constraint derivative error1.2035377486285803e-9; max model/rollout/cost/c equivalence5.2735593669694936e-15, negative-sign mutation detected, Q3 next state error4.163336342344337e-16. Graph construction .3140847169997869s, graph eval+AD .03437-.03986s excluding MATLAB callback/guards/solver; not a solver speed estimate. Zero solver calls, zero closed-loop trajectories. See OFFLINE_ANALOGUE_SUMMARY.json; exact local Python script and raw output separately delivered to Owner with hashes. MATLAB/Octave unavailable, actual parser/API/Windows archive verification/gradient callback qualification and benchmarks NOT_RUN.

## Proposed bounded runtime
Distinct token SA_T004_FAST_A_BENCH_GO HELD. Four frozen groups: API_GRAPH_CACHE, EQUIVALENCE_AD, COLD_SOLVE, WARM_SOLVE. API smoke before marker; actual graph and cache test after one-use admission; compare stored Q3, zero, sine, nominal next state, original numerical functions only and directional FD, then exactly one FAST cold solve and conditional one FAST warm on constructed nominal next state from Q3 stored first torque and FAST cold shifted vector. Cold cost <= 26.694059881077713 + 1e-5*max(1,abs(26.694059881077713)); independent feasibility both. Report graph build, per callback count/time, cache hit/miss, rollout/guard time, fmincon wall, independent verifier, controller end-to-end and evidence time. If either solver >5s practical HOLD (preferred <=1s); no runtime interruption/time threshold or tuning. No actual trajectory/Q5a/Q5b/Q6/T005 or merge. New source exact review before runtime. No procedural proof beyond scoped Q3 acceptance.

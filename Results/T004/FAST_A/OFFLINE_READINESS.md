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


# FAST-A-R1 focused API correction — source/static ONLY

Authorization main 2726d13e9496faa8eb4b832cab7b51982726cfd2; immediate failed parent 8eb156c8015b79ac667c328f3dbf3142ddb6a940; immutable Q3 reference 4a9f80cc402d6e800135480d3ebad0b6ae9eaf9e; SA review6101597098. Original FAST-A token CLOSED_CONSUMED, historical marker and 15 Section18 file SHA256 pins retained. Previous actual benchmark failed only at casadi.solve, no solver or trajectory. All94 original blobs exact, 100/105 paths unchanged, 5 modified FAST paths, no added/deleted paths. Earlier offline analogue above is historical evidence, not rerun. No MATLAB/Octave, actual Windows binding or Owner disk access here. Runtime PROPOSED_HELD.

## Focused API audit
Pinned upstream source: https://github.com/casadi/casadi/blob/3.7.2/swig/casadi.i (read actual tag; lines684–705 DM dense real conversion; 3400–3407 solve wrappers; 3427/3456 jacobian/gradient; 4287–4304 symbolic indexing and assignment; 4370–4395 Function ordered multi-output dispatch); https://github.com/casadi/casadi/blob/3.7.2/casadi/core/generic_matrix.hpp (linear solve); https://web.casadi.org/docs/ and https://www.mathworks.com/help/optim/ug/nonlinear-constraints-with-gradients.html. Static source/docs review, not actual generated Windows classes. No package-level solve.m in previous receipt. No speculative changes to cache, solver or dependency.

| Call path / source anchor | Expected contract | Evidence / action |
|---|---|---|
| graph SX.sym, SX.zeros, arithmetic + sin/cos, powers and transpose, paren assignment S/Sd/E | SX9x1,4x1,7x4 etc; numeric constants promoted | SWIG matrix operators/subsref/subsasgn; actual full graph NOT_RUN; pre-marker qualification |
| graph mixed numeric-symbolic concat, indexing including end, reshape/horzcat, MX.sym | 4x21 previews, U4x20, state9x21, c160x1, masses16x421, finiteParts9x900 | SWIG generic matrix dispatch; actual graph and dimensional checks pre-marker |
| graph mount solve(Mn,En*u-Cn*nu) | SX4x4 SPD, SX4x1 RHS/solution | Concrete prior failure; only qualified name changed. SWIG solve overload, 3-point SX probe with independent numeric backslash, residual and FD under existing tolerances. No inverse/fallback. Actual NOT_RUN |
| graph Function constructors with cell inputs/outputs and multi-output calls (rhs/step/obs/eval) | SX/MX symbolic calls then DM outputs in declared order | SWIG ordered call code; previous polynomial Function actual PASS, full graph/outputs pre-marker |
| graph gradient/Jacobian and cache full(DM), transpose | grad80x1, dense real GC80x160, GCeq80x0; mass/finite checks unchanged | SWIG AD and mxCreateDoubleMatrix, prior polynomial PASS; full dimensions and cache test before marker, independent original EQUIVALENCE_AD afterwards |
| cache nested closures, exact typecast uint64 key, context immutable, chol/symmetry and finite checks | A-B-A 3 misses/2 hits, changed tk/x/uPrev misses; 421 mass checks | Existing group transferred intact; actual cache NOT_RUN, pre-marker; no cache source edit |
| solver optimoptions/fmincon SQP gradients, callbacks, reportCheck, independent numeric verifier | same original options except two gradient flags, actual fmincon output scalar report; strict cost/feasibility | Original Q3 fmincon and verifier actual PASS; FAST callbacks actual NOT_RUN; group1 options check, cold/warm actual bounded release only; no solver source edit |
| dependency Java ZIP/NIO SHA/CRC, class paths, CasadiMeta.version, Function polynomial smoke | official archive/extraction, actual 3.7.2, polynomial 31/gradient[4,18]/GC[[1,3],[2,2]] | Prior actual receipt PASS2698 members (binary not independently inspected); reuse unchanged; new pre-marker solve probe in group1 |
| entry source/JSON/MAT/archive and benchmark body | original t004_io; no symbolic handle serialization, same graph passed as struct in memory | Prior packaging actual PASS, new qualification binding includes attempt/head/main/PID/cwd/source manifest/graph UUID, durable group1 receipt checked before marker and at body start/post; actual R1 NOT_RUN |

## Focused static checks (not runtime)
- PASS — 94 original blobs unchanged
- PASS — Only solve dispatch changed in graph
- PASS — Remaining three original scientific group bodies and practical gates byte-identical
- PASS — Cache/solver/dependency/fixture unchanged
- PASS — Single graph construction and QUALIFY return before optimizer
- PASS — One cold, one conditional warm call site
- PASS — Graph before marker, same graph in body
- PASS — Durable group1 receipt identity and binding
- PASS — SX solve probe dispatched same method with independent numeric residual/FD
- PASS — R1 and old tokens distinct / Q3 reference separate
- PASS — Historical marker exact names and empty SHA
- PASS — Failure pins pre and post / no reset
- PASS — STOP before marker on failed qualification
- PASS — Archive preserves qualification and failed evidence receipt
- PASS — No original optimizer, truth, inverse fallback in changed source

## Phase contract
QUALIFY invokes complete original API_GRAPH_CACHE plus SX4x4 probe before marker, returns immediately, one graph build site. Failure row/time preserved (if process survives), STOP_NOT_INVOKED, no new marker and no optimizer. BENCHMARK receives same in-memory g and verified durable row; groups aggregate carries group1 once, loops 2:4 unchanged. Preserve all previous Q3 pins and separate parent, both old/new marker names validated before/after, no historical deletion/reset. New attempt prefix bench_R1_, new prospective SA_T004_FAST_A_R1_BENCH_GO, existing dependency and fixture manifest hashes unchanged. Actual runtime HELD; no rerun Q12/Q3/G2/Python suites, no trajectory, tuning, acados, T003 or merge. Q5a/b/Q6/T005 HELD.


## FAST-A-R2 focused lifecycle-only correction (source/static; actual MATLAB HELD)
Read Rules v1.4, Design Sections18–21, Task at 8aa09d51598a720b45ea30c53a0f11a7236a4d18 and SA review6101762017. Immediate parent 737a4b682cc130dad5f3dc56cccfe76ff25b4b97. R1 numerical/practical scoped PASS retained, outer destructor HOLD retained; cold 4.5786623s, warm 3.4835317s, 112.04x, 4/4 groups, FD96/96 are historical results, not replayed. Old R1 token permanently closed. Only entry and two evidence text files modified. No new files. All94 original blobs and full graph/cache/solver/dependency/benchmark/fixture blobs unchanged by construction. Exact23 R1 artifact pins from Section20 plus previous15/8 and both closed markers; reported STOP directory optionally hashed if present, absence recorded, no fabricated history.

Lifecycle ownership: private lifecycleWorker owns g, api nested closures and graph evaluation q; only plain numeric/char/struct receipt escapes, checked via existing bit_equal and JSON readback. NORMAL_EXIT returns plain detail; CONTROLLED_EXCEPTION throws exact error after live graph and cache evaluation and durable live receipt; catch is in caller after worker unwinds, dependency remains on path. Both use same corrected path and restore session only after unwind. Dependency verifier retains plain receipt and its own local symbolic objects unwind before path removal. Capture lastwarn without resetting it, snapshot handles/path/CWD before and after worker and restore; warning lines in stage logs, original exception separate from restoration exception. Explicit fallback onCleanup destroyed before terminal/disposition while no live symbolic ownership remains. Stop on unexpected error/warning, do not hide negative evidence; post-publication identity checks. Entry has no route to old benchmark or solver. Future runner integration not released.

Focused source assertions (not MATLAB parsing/runtime):
- PASS — single private worker graph construction
- PASS — one deterministic cache evaluate site
- PASS — no solver/benchmark call
- PASS — exact two fixtures
- PASS — worker before restore
- PASS — restore before terminal
- PASS — no warning suppression/reset
- PASS — old and R1 markers frozen
- PASS — prior evidence 23+15+8
- PASS — no previous token accepted
- PASS — source release gated
- PASS — source check preserved

Actual MATLAB R2023b U7, dependency runtime, both lifecycle fixtures and publication behavior NOT_RUN/BLOCKED_RUNTIME until distinct SA release. No historical suite, FD/equivalence replay, optimizer or trajectory invoked. Proposed token SA_T004_FAST_A_R2_LIFECYCLE_GO PROPOSED_HELD. No tuning/acados/T003/T005/merge.

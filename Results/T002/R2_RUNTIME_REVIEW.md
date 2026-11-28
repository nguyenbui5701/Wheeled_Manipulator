# T002-R2 — exact Owner runtime evidence submission
Runtime HEAD 7cd661eb9e7fb4e1843f2bf2dfe424b7b3969694; runtime tree 78eb9af8d6cff0a26d3bf62da036b66660b024d5; release main e2dd1c30b8d39e39435095200bfe9f132e07e62d; SA review 6096571955. This evidence-only submission does not authorize any new run or source modification. R1 offline accepted; G2 remains HOLD pending SA.

## Evidence and provenance
Owner archive T002_R2_evidence_20261128_144515_0cbf74d2.zip, SHA256 9c4425ae84ac187a8db47865f26a72e4247dfa34cfbb7e5b0ceb6f7e4e3be180, 1,105,260 bytes, 23/23 CRC, 21/21 payload SHA256 entries verified independently (JSON and text manifests), 8/8 inner artifact hashes. Owner batch MATLAB R2023b Update 7: outer and inner rc0, no retry, stage openloop, OWNER_TESTS_PASS_PENDING_SA. Full command, stderr (empty), stdout, Git commands, path and input receipts remain in private Owner ZIP. Exact runtime HEAD and clean status receipts; 24/24 source/test Git blob IDs and sizes match complete remote tree, SHA256 pre/post inner/outer identical; 21/21 expected MATLAB function paths verified from receipts; 5/5 exact Owner inputs rehashed independently from local private originals and match all receipts. Private patch receipt 2/2/1/1, no controller execution. No original/derivative source included in ZIP. Separate remote content SHA256 rehash not completed (connector call limit); no local MATLAB replay or direct access to Owner checkout.

## Independent oracle and numerical review
Read actual MATLAB MAT files; regenerate 90-digit geometry/congruent equation from actual x,u,D using R1 independently authored oracle. 312/312 input identity and 312/312 HP decimal output identity against accepted R1 archive, including empirical 300/300 regular RNG parity. Compare actual MATLAB method outputs to HP and separately reduced; tolerance 1e-7 unchanged.
| Method | Regular failures/300 | Regular HP max | Near failures/12 | Near HP max |
|---|---:|---:|---:|---:|
| direct | 0 | 8.619717275492349e-15 | 12 | 0.00268909213424479 |
| normal_rhs | 0 | 6.02910821189018e-15 | 6 | 0.002690018027463269 |
| unshifted_full_force_QR | 0 | 3.967361630900775e-15 | 0 | 5.480847118350092e-8 |
| shifted_QR | 0 | 3.917286185080068e-15 | 0 | 4.851873156406898e-11 |
| mixed | 0 | 2.1021945105374733e-15 | 0 | 5.485269365979085e-8 |
| reduced | 0 | 2.496289776637105e-15 | 0 | 5.713674356358737e-16 |
Direct near and normal-RHS failure evidence retained, not acceptance methods for near domain. Regular direct gate PASS. Required full-force QR, shifted QR, mixed, reduced all 312/312. HP congruent/reduced max 9.199210483778477e-79. QR reconstruction and orthogonality <=8.198e-16. Independent original-equation backward residual recomputed; see bundle raw rows and summary. 6/6 exact singular cases reject task transformation and reduced inertia SPD/finite. No claim of Cartesian transform at singularity.

## Physical model and reference
All 300 saved matrix/derivative rows finite and within locked tolerances; CSV matches MAT. Re-evaluate geometry, exact source scalar expressions, Christoffel product and central differences independently for actual states, all three configurations. Max source identity residual 6.309e-16 (normalized); analytic identities max 7.128e-16; min eigenvalues M=.0002, Mn=.011892583326464621. Maximum finite difference residual 2.2592088907591524e-8 <1e-6; reference receipt maximum 1.0527118066150365e-10. A-B-A and other non-Cartesian assertions completed per final receipt and original runner ordering. Individual raw records for non-Cartesian tests remain incomplete; do not claim independent replay of those actual MATLAB outputs. SA may require narrow supplemental receipts before G2.

## Open-loop verification
18 raw traces (3 geometries x 3 step sizes x smooth prescribed or zero torque), full 1 s each. 4,200 RK4 transitions independently recomputed from logged x and actual held torque, max state-step residual <=8.882e-16. Time grid, initial state, command/applied equality, prescribed ZOH sequence, finite, FK and energy checked at every logged node.
| Config | RK4 ratio | Max zero-input energy drift J | Max FK residual | Max RK4 transition residual |
|---|---:|---:|---:|---:|
| PAPER_FULLTRACK | 15.97894625687269 | 3.3603675397841926e-13 | 1.1102230246251565e-16 | 4.440892098500626e-16 |
| SOURCE_HALFTRACK | 15.96771755483415 | 8.405776075193216e-14 | 1.1102230246251565e-16 | 8.881784197001252e-16 |
| LEGACY_GEOMETRY | 15.967182640520834 | 7.886052921790565e-14 | 2.220446049250313e-16 | 8.881784197001252e-16 |
All frozen numerical conditions pass. Ratios near 16 are diagnostic: coarse-fine errors also below 1e-9 floor; no general stability/safety claim. No 50 s closed-loop, tuning, NN/NMPC, hardware or paper equivalence claim.

## SA delivery
Combined private review bundle T002_R2_SA_review_bundle.zip, SHA256 e20da4bccc62923752359b1d4287508563ba9b8953ad3430c351d6294712bd3b, 11 entries, CRC and payload hashes verified. Contains byte-identical Owner archive, 312 actual-state HP rows, review summary, reproducible offline reader, exact R1 oracle, final log and initial reader failure log. Initial local parser attempt stopped on empty MATLAB char decoded as NumPy array; corrected interpretation only, final offline reader rc0. No Owner retry. Raw HP SHA256 a311332b90346eb5fc288e8e00fb323470753659e93efe84f5826a862d3f6e64. No private original/controller copy redistributed. Bundle delivered via chat, not uploaded as Git blob. See R2_RUNTIME_MANIFEST.json for details.

Disposition: OWNER_RUNTIME_PASS / NUMERICAL_REVIEW_PASS_PENDING_SA / G2 HOLD. Request SA re-evaluate exact runtime head and this evidence-only submission, decide remaining non-Cartesian receipt requirement. Do not merge or release T003. T001 and historical R1 failures unchanged.

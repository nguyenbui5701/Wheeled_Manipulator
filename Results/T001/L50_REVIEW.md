# T001 final runtime evidence submission — AI Code (SA acceptance pending)

Runtime source head: 0331b18b807b57c31d2c6a1f7ba21d5b2aa91018. Pinned base and task release unchanged. Original L20 evidence retained; current archive T001_L50_evidence.zip SHA256 fe56f25f37b209ba8418fcc867f077f21ab1b13d018f0142ee9d50f2089f4772 (5,886,702 bytes, 78 files, CRC clean). Ledger SHA256 ba0f52797360601520896cdfddc1f511e39f2a00700fbff032c21b066fd5b0c7. Review performed on Owner-uploaded ZIP, not by running MATLAB locally. The exact current local Git HEAD is not independently attested inside this ZIP. Original package rights unresolved; no original or diagnostic SLX redistributed. Raw MAT, all logs/commands, CSVs and plots retained in Owner archives, bound by ZIP/ledger/file hashes; this commit adds a derived report and compact manifest only.

## Runtime and traceability
All seven continuation cases PASS with rc0; METRIC_TESTS log contains T001_METRIC_TOY_TESTS_PASS. All 7 prior L20 bindings independently matched earlier ZIP; all 32 plot hashes matched postprocess receipts; both new raw MAT hashes matched runtime/postprocess receipts. Seven worker log and console pairs byte-identical. All inventory pre/post entries match exact original four expected SHA256 and sizes. MATLAB R2023b Update 7, Simulink and Optimization licenses available by Owner receipts. No source mutation reported.

L50 and CAP60: fixed ode3 0.01, 5001 finite rows, exact t=tout=0:0.01:50. Widths controller 13->38, plant 4->23, Demux [4,34], Demux1 [13,10], capped saturation 4->4. L50 logical settings change only StopTime, root block count 10->10; CAP60 StopTime + saturation and two loggers, count 10->13, unchanged audited solver and other settings. Diagnostic file SHA matching compile/run receipts, but bytes not uploaded independently. R2023b backup/serialization warning recorded. Original Level-1 S-function deprecation remains. Model shadowing warning names original input SLX higher on path; explicit loaded FileName checks in worker and actual 50s output support intended diagnostic path, and exact L20/L50 prefix strengthens uncapped validity; no independently rehashed diagnostic model or local MATLAB replay. Keep warning and uncertainty for SA; do not suppress.

## Independent numeric verification
NumPy trapezoidal metrics from raw MAT (HDF5, correct shapes, finite) agree with worker. Historical script receipt matches independent legacy convention (E2, DE2_legacy, U2, gradient DU2, J) on all four traces. L50 and CAP60 actual plant input logs used, not command fallback. L20 vs L50 first 2001 rows: t,tout,y,y1,utol,q_dq exact equality (6/6). L50_CAP60 tau_cmd=utol and tau_log=clip(tau_cmd,-60,60) exactly; zero sampled clipping per axis and command/applied difference zero. Both full 50s cases have zero sampled BLF/torque-limit violations. No intersample proof.

| Metric | L50 | L50_CAP60 |
|---|---:|---:|
| RMSE_vector | 0.028182631731256968 | 0.02819208446941508 |
| RMSE_aggregate | 0.014091315865628484 | 0.01409604223470754 |
| E2 | 0.03971303656498261 | 0.039739681336531746 |
| DE2 | 0.9317750840946714 | 0.9320464675318693 |
| DE2_legacy | 1.0734465511143538 | 1.0737150921491074 |
| U2 | 4003.2515893700247 | 4005.233982765113 |
| DU2_gradient | 380391.07480420434 | 393149.3808867109 |
| DU2_control_grid | 761649.8048557747 | 785054.1392124819 |
| J | 420.1816772194938 | 420.3932389447772 |
| BLF_ratio | 0.7229944437964729 | 0.7231401839200596 |
| torque_peak | 53.01218764251104 | 54.33680636673768 |
Axis arrays, IAE, ITAE, clearance, receipt hashes and raw file hashes in L50_EVIDENCE_MANIFEST.json.
CAP60 vs L50: J +0.05035%, aggregate RMSE +0.03354%, gradient DU2 +3.3540%, peak +2.4987%. Differences start at row 2 for y/y1/utol despite zero sampled clipping. Legacy globals and changed execution topology or unobserved minor-step behavior are possible mechanisms only, not proven. Do not attribute differences to actual sampled saturation or claim improvement. Preserve results separately; no rerun/tuning/model repair without further task authorization.

## Paper Table 2 — 50s capped legacy diagnostic
| Axis | Reference RMSE m | Observed m | Relative error % | ±10% |
|---|---:|---:|---:|---|
| xee | 0.0081 | 0.008242038945228038 | 1.7536 | PASS |
| yee | 0.0209 | 0.019883793208445223 | -4.8622 | PASS |
| xm | 0.0175 | 0.01607745182119089 | -8.1288 | PASS |
| ym | 0.0104 | 0.00854474875798301 | -17.8390 | FAIL |
3/4 within tolerance; ym outside even though lower. PAPER_EQUIVALENCE HOLD. Known source-vs-paper discrepancies and model equations remain unresolved, not tuned. No general safety, stability or optimality claim.

## Disposition
Runtime PASS for planned legacy cases and metric tests. G1 evidence submission complete subject to SA acceptance and provenance limitations above; G2 HOLD on scientific blockers. Request SA review exact PR head; do not merge or delete Task. No changes to source/wrappers, Design/Task, dynamics, controller tuning, NMPC/NN, or other branch in this evidence commit. Raw data/plots remain in Owner ZIPs; no private paths or original model redistributed.

# T001 — Owner baseline static inventory / STOP receipt

**BLOCKED_RUNTIME — G1 INCOMPLETE; G2 HOLD.** No simulation was launched. No runtime PASS, numerical baseline, paper equivalence or controller changes claimed.

## Provenance
- Base: b0509e5e1528754ad22e737a00747339bf937b75
- Task release/main observed: 46c6a2d664294f027960a7a99d5c3862ab45e058
- Task blob: 9b4d1bd88af3e74d1df2bb739d974274912c210d. All seven Design documents read at pinned base; Task/T001.md read on main. Main tree contains only Design/ and Task/; original package recovered from Owner's file library (not upstream). Branch created exactly at base and compare returned identical before write.
- Owner PDF DOI 10.1109/ACCESS.2024.3521989, SHA256 recorded in manifest; Sections III–V inspected via local PDF extraction, Table 2 visually checked on PDF page 10 (printed 197976).
- Original source rights/license unresolved; no original, derivative model, PDF or source excerpt redistributed. Files outside tracked repository, mode 0444; originals not edited. Only independently written static findings and checksum metadata committed.

## Byte inventory (independent pre/post checks)
| File | Bytes | SHA256 (expected = before = after) |
|---|---:|---|
| controller.m | 18674 | d83440cfd37faf46e1e31d9caa0563bb5feb4ecaa627a0757ff192854cc87cc3 |
| sys.m | 11539 | 11fdd906bf3e82015ab77492b13110c243fc19be6ef6ce6df0e82862315a43dd |
| plot_result.m | 13203 | a0ce80402b6bc7c1cde5f9c3a99dc52725fa684aaecb16e8f7896389675f52e7 |
| chap4_2sim.slx | 23614 | 2068b8e1bf07627d419adcdb654d7e1369cded23d84becd5381bc36b890fb211 |

## Actual static execution receipt
Host: Debian GNU/Linux 13 (trixie), x86_64. Commands executed in private input directory (not a Git checkout):
```sh
chmod a-w *.m *.slx *.pdf
sha256sum *.m *.slx *.pdf
wc -c *.m *.slx
unzip -l chap4_2sim.slx
unzip -p chap4_2sim.slx simulink/systems/system_root.xml
unzip -p chap4_2sim.slx simulink/configSet0.xml
unzip -p chap4_2sim.slx simulink/bddefaults.xml
unzip -p chap4_2sim.slx simulink/blockdiagram.xml
unzip -p chap4_2sim.slx metadata/mwcorePropertiesReleaseInfo.xml
unzip -t chap4_2sim.slx
sha256sum *.m *.slx
stat -c '%a %n' *.m *.slx
command -v matlab
command -v octave
ls -d /usr/local/MATLAB* /opt/MATLAB* /opt/matlab*
```
Observed: both executable lookups rc=1, common installation path probe rc=2, no output from either lookup. ZIP integrity reported no errors; 27 entries. Hash and size commands returned all four expected values and repeat hash output identical; modes 444. XML extracted successfully. MATLAB/Simulink/Optimization Toolbox version and license cannot be queried; model recorded R2021a Update 5 is not an installed runtime. No MATLAB exit code or warnings exist. Shell command groups were executed, but individual exit codes for every successful inspection subcommand were not separately captured.

## Static model settings and wiring
- SLX config: start 0, stop 20, ode3, fixed step 0.01, MaxStep 0.1, RelTol 1e-3, AbsTol auto; save time tout and output yout, Array, ReturnWorkspaceOutputs off.
- ToWorkspace blocks use inherited sample time -1, unlimited points, default Array and decimation 1 from bddefaults.xml. Clock logs t; controller Demux SID19 output 1 forks directly to plant SID10 input and utol SID16. Output 2 logs y1 SID20. Plant Demux1 SID23 output 1 forks to controller and y SID15; output 2 logs q_dq SID24. No root saturation/rate limiter/hold or nested systems. No explicit model callback found in inspected model XML; compile-time callback behavior not verified.
- Source-declared controller: 13 inputs, 38 outputs, 201 continuous states (101 critic + 100 RBF), direct feedthrough, continuous sample time. Plant: 4 inputs, 23 outputs, 13 continuous states, no direct feedthrough, continuous sample time. Both Demux specify two outputs, not explicit widths: intended [4,34] and [13,10] are inferred, NOT compiled. Static topology shows intended command/applied wire identity for L20 only; actual signal width, time alignment, workspace collisions and values unverified.
- Primary function names differ from filenames (controller.m: s_function; sys.m: spacemodel). Potential compatibility issue, not a recorded runtime failure. Preserve as-is.

## Static discrepancy / risk register
| ID | Finding | Evidence | Action |
|---|---|---|---|
| F01 | Owner model 20 s uncapped versus paper ablation 50 s +/-60 Nm | SLX config and root wiring; paper Sec V | Do not claim equivalence |
| F02 | d=0.116 vs paper 0.1 m | sys.m initialization/parameters, Sec V | Preserve original |
| F03 | RBF width 1 vs 1.1; learning rates [1,1,1.5,2.5] vs 1 | controller.m initialization; Sec V | No tuning |
| F04 | Reference y velocity and acceleration twice analytical derivatives | controller.m 75–76,254–255; actual -0.02*pi*cos(0.2*pi*t), +0.004*pi^2*sin(0.2*pi*t) | Report legacy and analytical errors separately when runtime available |
| F05 | Mixed projection and identity actuator map; positive disturbance RHS; inverse/pseudoinverse | sys.m 279–331; paper Eqs 9–11 | G2 review only; no repair |
| F06 | Shared globals, previous callback velocity and zero initial dynamics matrices; possible stale/empty values | sys.m 37–65, controller.m 106–128,285–341 | Fresh process; do not assume runtime behavior |
| F07 | <= norm projection shadows equality branch, derivative may remain unassigned above limit | controller.m 118–121,209–230 | No correction in T001 |
| F08 | Critic state exists but active actor law and torque do not depend on critic output | controller.m 191–230,304 | Do not label as demonstrated actor–critic controller |
| F09 | Legacy plot accepts shortened horizon, deduplicates and interpolates, can mask raw spikes | plot_result.m 54–66,112–115 | Independent checks required; no simulated metrics |
| F10 | Torque fallback may use command, only two bound values logged, historical vector RMSE distinct from aggregate | plot_result.m 78–106,125–160 | Validate applied torque and separate conventions |
| F11 | Paper track-width/projection convention requires independent derivation | Sec III Eqs 3–11; Design/PAPER_ANALYSIS | G2 HOLD, no model edits |

Table 2 BLF+RBF reference per-axis RMSE (xee,yee,xm,ym) = [0.0081,0.0209,0.0175,0.0104] m; provisional relative tolerance +/-10% only for complete L50_CAP60. Backstepping xm RMSE 0.0167 is lower than BLF+RBF 0.0175; avoid blanket superiority claim.

## Case ledger and missing evidence
| Case | Status | Actual horizon | MATLAB rc | Raw/metrics/plots |
|---|---|---|---|---|
| L20 | BLOCKED_RUNTIME | N/A | not launched | unavailable |
| L20 repeat | BLOCKED_DEPENDENCY | N/A | not launched | unavailable |
| L50 | BLOCKED_DEPENDENCY | N/A | not launched | unavailable |
| L50_CAP60 | BLOCKED_DEPENDENCY | N/A | not launched | unavailable |

No first compile/init/solver failure observed because none was attempted. No diagnostic SLX copy, evaluator implementation, unit tests, execution command for simulation, raw timeseries, metrics or plots generated: Work 1 expressly restricts to static inventory when MATLAB unavailable. All requested runtime metrics (IAE/ITAE, vector/axis RMSE, E2/DE2/U2/J, both DU2, raw and grid bounds/torque, peak/excess/duration, cumulative J and repeat differences) unavailable, not zero. Metric tests (analytic toy, horizon, raw spike, missing torque, dimensions, equality, RMSE conventions) NOT_RUN. Original hash pre/post matched 4/4. No simulation data to hash or deliver.

## Disposition
G1 not complete: input integrity PASS, static topology documented, runtime/compiled dimensions/licenses/metrics/reproducible runtime receipts unavailable. RUNTIME_PASS not claimed; PAPER_EQUIVALENCE not evaluated and HOLD. Request SA review of static evidence and Owner-provided MATLAB/Simulink execution environment before continuing T001. No main/design/task change, model repair, tuning, NMPC/NN implementation, holdout or hardware execution. Do not merge automatically.

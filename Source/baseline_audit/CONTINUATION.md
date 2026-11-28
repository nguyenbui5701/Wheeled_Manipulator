# T001 continuation (after L20 pair)
Run from exact task checkout root in Owner MATLAB R2023b:
```matlab
addpath(fullfile(pwd,'Source','baseline_audit'));
t001_run_l50('D:\dktn\code_goc','<original T001_evidence folder>');
```
The previous L20 evidence must remain intact: exact 7 prior file hashes checked. No rerun of L20. Fresh processes for metric toy tests, original script + plots on both existing L20 traces, L50 compile/simulation, L50_CAP60 compile/simulation. The diagnostic compile worker creates and saves a private copy; simulation verifies exact diagnostic SHA from compile receipt. L50 only StopTime changes logically; capped copy adds actual vector saturation and separate pre/post logs; original utol preserved. R2023b save may rewrite serialization; no byte-equivalence claim for diagnostic copies. Important original settings and root block inventory checked, wiring and compiled widths validated. Model callback/order, physical derivation and intersample behavior are not certified. Raw cap logger equality to exact elementwise clip checked at sampled grid. Scientific performance failure reported separately from valid runtime. On invalid/failed worker STOP dependent cases. Return T001_EVIDENCE only, not T001_PRIVATE. All new code unexecuted in MATLAB by AI Code; do not claim PASS until evidence.

# T001 Owner runtime handoff — first L20 gate

Owner reports MATLAB R2023b Update 7 / Windows 10 build 19045. This is Owner-reported, not an independently executed runtime receipt. The launcher checks actual Simulink availability and records Optimization Toolbox availability (not required by legacy simulation). All new MATLAB source is independently authored; no original code or diagnostic SLX committed.

From the root of the exact task-branch checkout in MATLAB:
```matlab
addpath(fullfile(pwd,'Source','baseline_audit')); t001_run_l20
```
Select the folder outside the checkout containing the exact four original files. The launcher copies verified bytes to a private temp directory, marks copies read-only, and independently hashes the original and private copy pre/post. It uses three independent MATLAB processes: COMPILE, L20, L20_REPEAT, stopping on the first failed process or receipt. No repair or changed simulation parameters. The original Owner folder is only read by this wrapper; Owner should protect it with read-only permissions. Each process writes environment, model settings, topology, receipts and console log. Raw MAT traces and preliminary independent metrics are saved only after actual output is available. For failures, partial workspace data may be recorded explicitly as unvalidated. The parent prints T001_EVIDENCE; return that folder privately, including ledger.json, even on STOP. Do not upload T001_PRIVATE, source originals, diagnostic models, or owner PDF. Inspect logs for private paths before any public commit.

Separate toy metric test from repository root:
```matlab
addpath(fullfile(pwd,'Source','baseline_audit'),fullfile(pwd,'Tests','baseline_audit')); owner=uigetdir(pwd,'Original input directory'); assert(ischar(owner)); t001_test_metrics(owner)
```

## Limitations / next gate
No MATLAB/Simulink executable available in AI Code environment. All new code is unexecuted on MATLAB, including toy tests. No runtime PASS claimed. L20 and repeat each use same-byte SLX and source copies. Compile widths and actual data have not been verified. The model uses Array logs, which lack independent timestamps; worker checks exact t/tout, complete fixed grid and row counts, wiring and logger settings. The direct wire identifies the same command/applied signal only for uncapped L20. Repeat records exact equality and max absolute difference, not a preapproved scientific tolerance. Preliminary independent metrics are not the original plot_result.m script receipt; historical script invocation, plots, full raw receipt checks, L50 and L50_CAP60 implementation are pending successful L20 evidence and review. No G1 acceptance, paper-equivalence PASS or G2 release. If the legacy model fails compilation or simulation, preserve first failure and stop, do not tune or fix.
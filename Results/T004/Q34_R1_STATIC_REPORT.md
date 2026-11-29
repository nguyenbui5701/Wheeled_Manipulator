# T004-Q34-R1 focused source readiness — HELD

Authorization main: 1a5123a895a8763b2673e0e392c249c80011214f; accepted parent: 124eca1d0f7cd8fe4d0e02716b4b36c4dfe2ce06; SA review 6101229767. Q12 scoped accepted; both continuation authorizations closed. No historical test/recovery replay. No actual MATLAB parser/checkcode, solver or trajectories executed by AI Code. This is a source/static submission only.

## Scope and dependency proof
91 parent files, 9 modified, 3 necessary new files, 82 unchanged, 94 final files. New gate separates cross-head acceptance from frozen historical gate; new carry manifest pins actual Q12 artifacts; this report documents scope. All 9 model/reference pins and 13 unchanged original source-manifest rows exact. N0 predictor, cost, constraints, options, config, verification, warm-start and physical equations unchanged. Q1/Q2 fixture prefix preserved in source construction and checked at runtime admission. No T003 or Design/Task mutations. Source manifest SHA256: f6a02717ce4384a331568f58579a9be1ebb17c61463ef29ef35ad50443edbb19.

## Focused static assertions (not MATLAB runtime)
- PASS — original Q3 single actual solve call
- PASS — one per-tick solve site
- PASS — retired Q12/Q4
- PASS — early gate after tick 19
- PASS — independent case horizon 5
- PASS — typed journal before publication
- PASS — bitwise MAT readback
- PASS — post publication verification
- PASS — Q12 crosshead gate before marker
- PASS — no Q12 runtime route
- PASS — all changed executable files end with LF

## Runtime contract
Q3 original 3 groups, ADMISSION_NEGATIVES adds synthetic malformed solver reports (no optimizer), ZOH/partial metric/typed journal/MAT bit tests, WARM_AND_EXCEPTION unchanged, SINGLE_SOLVE one actual N0 solve. Q5a continuous ZERO 5s, early milestone 20 ticks/100 substeps (same trajectory and warm start, no separate 1s run); Q5b independent PAPER_OPPOSING 5s. Distinct fresh-session tokens/receipts. Torque command and truth-call attempt separated from accepted duration. DU2 over positive-duration intervals, attempted_DU2 separate, no initial jump. Accepted state grid preserved; interval plot transitions at t_k. Existing tolerances retained. Q6/G3/G4/T005 held. No tuning, merge, or new runtime approval.

## Changed identity map (blob / SHA256 / bytes)
- Results/T004/Q34_R1_CARRY_FORWARD.json: a97e7169f38db0fd55cab158871d317f7766c4a9 / dc329f88c1f8f1ff6d8caf3cbde9796899ade49e665b7fc3a4278b02319e942b / 4001
- Source/controllers/nmpc/n0_solver_call.m: adaf89a42d5bbdba8202c137dbdcd970a68ccada / fb862e767487f969ceb4a96d9d927c2ea1edc5ea5fff0ae24cd79e005a1cea51 / 1702
- Source/experiments/T004/t004_clusters.m: 786f389394f31e8ee379903e551fb39d192d3ff0 / b0880002a26365bd28ef284798c5e177221353d11e6d9872e98b8f36e3beeda2 / 709
- Source/experiments/T004/t004_entry.m: 83d213deb588b8363ef34359898506e507abd1e5 / ce291986765f266901f87d6f13b16d24031980f264d11becf0cd5687d931f351 / 14870
- Source/experiments/T004/t004_io.m: f1bc92e2c0e81fcba119f0188558d8ba0859ebcb / a65976650601d05eda1f3dd8d0da4a8827846e8613c0abd20cc2102c20360bb4 / 14068
- Source/experiments/T004/t004_plot.m: 57bbe1e1aacb2976747acdf73a597faba4e63563 / ca886fb75c0c8f7bd7525bb16ba4ef8e90eacd950f106fdc42afe13d4088d36b / 958
- Source/experiments/T004/t004_q34_gate.m: ba62a4ec136bede647fdbc29f2361e75ad2ddd82 / 0cc39418f6a19289c7ce21866a5686098f56a7ff623e817f21f1665c02ed1a20 / 5583
- Source/experiments/T004/t004_run_case.m: 222824e41556fa0d3979964f6305fbd23dd96186 / c85ebb76d8fa8d20bb0e88b3ce6d2aa16a1b9ee632c70bdc647b3dab67822095 / 11111
- Source/metrics/t004_metrics.m: adec983bc99c116ef7b55a8b187ad6c3ed5ee041 / d3c15244f5025062e2302c5ab44fc842b0e246c1246a28f967776ab000d0882c / 4814
- Tests/controllers/T004/t004_fixtures.m: 0f610c83a92cd8cbba3e297a314bb0e23693dd25 / 71ca5c8743218c55a977e6df98a2a21fa1019529efed1d03ab8b60effe74b158 / 18460

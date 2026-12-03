# T004-FAST-Q5b readiness — PROPOSED_HELD
Owner GO #7313481840; Rules v1.4, Design §§27–34, Task at 13de3f2df164fac78070e28d5497ad96f563b428; parent 46baa260c3fd00537c83846abbefd9b5673628a9. Source only. MATLAB/Octave NOT_RUN; no optimizer/trajectory. Exactly four additive paths; 116 preserved /120 total. Q5a ACTUAL_PASS_SCOPED retained and CLOSED_CONSUMED.
## Scientific mode and call-path audit
Five targeted worker substitutions (six occurrences): public worker name, token, cluster/truth mode, both early gate predicates, diagnostic early label. All local scientific functions row/quant/committed/fastCommitted/timingSummary byte-identical. Same x0, empty previous, zero prior command, fresh metric and GENESIS; no load from Q5a. Same nominal graph, solver and strict verifier; only wmm_truth(tj,y,u,pTruth,mode) receives PAPER_OPPOSING (d=[2sin(3t),2cos(3t),5sin(1.5t)-5,5cos(1.5t)+5] at actual RK4 stage times). No sign inversion; exact tracked graph and n0_predict have no disturbance input. Unchanged 66-column raw layout, actual D, stage/node margins, command/applied/duration, RK4, weight/tolerance, journal, metrics, plots, cache and accepted warm-start. Both early20/100 predicates now Q5b, PASS continues same loop, FAIL stops; final full100/500 worker predicate unchanged, entry additionally checks c.mode PAPER_OPPOSING; distinct Q5b disposition/labels/namespace, historical Q5a labels remain in read-only checks. No new timing gate.
## Schema matrix
| Collection | Rows | Exact fields or vector type |
|---|---:|---|
| preserved | 116 | path, blob, mode |
| added | 3 | path, blob, sha256, bytes |
| fast_pub_pins | 14 | path, bytes, sha256 |
| r2_originals | 12 | path, bytes, sha256, crc32 |
| q12_pins | 14 | path, sha256 |
| closed_markers | 5 | string |
| parser_names | 22 | string |
| parser_arities | 22 | number |
| parser_signatures | 22 | index, name, path, signature, nargin, blob |
| stop_pins | 29 | path, bytes, sha256 |
| stop_verify_raw_indices | 8 | number |
| excluded_pids | 9 | number |
| retired_authorizations | 2 | token, status, head, main, pid, marker |
| r1_stop_pins | 27 | path, bytes, sha256 |
| r1_stop_verify_raw_indices | 7 | number |
| q5a_pins | 7 | path, bytes, sha256 |
| q5a_marker | 1 | path, bytes, sha256, crc32, mtime |
| manifest_cross | 1 | contract, inventory, marker, parser, STOP mapping |
| prior history schemas | 9 | exact R2 schema bodies, unchanged |
| q5a_stage_manifest / q5a_outer_manifest | 373 / 1 | identity5 |
| q5a_inventory | 1 | expected/actual count, raw count, full/raw digest, archive member count and failure |
| dependency | 3 | exact R2 schema bodies, unchanged |
17 manifest schema +1 cross +9 prior history +3 new Q5a historical +3 dependency=33 durable receipts; 22 actual parser checks before consumption. Prior strict validators retain exact types/path/count/unique/identity. Parser contract:
- 1: `function final=n0_fast_q5b_entry(repo,head,mainHead,manifestSHA,token,zipPath,casRoot,attempt,initial)` => 9, blob 232a98415ac424973658093c19e07e5032f910c3
- 2: `function result=n0_fast_q5b_run(out,authorization,marker)` => 3, blob 82193ac5b0169a39a1f634acd55da68a9391ad96
- 3: `function out=n0_fast_pub(action,varargin)` => -2, blob a960204195397c89c4d4c03e2d15e8af66e29238
- 4: `function q=n0_fast_dependency(zipPath,casRoot,dep)` => 3, blob dc1c26fb42d2221c91f50588d5ec63fcaeb94ccd
- 5: `function g=n0_fast_graph(p,cfg)` => 2, blob a692c9f6b0ac65883345e39e16feee030447f320
- 6: `function api=n0_fast_cache(graph,tk,x,uPrev)` => 4, blob 13f579b06dbf2253d2e1fa9efa65199f9a72f2a5
- 7: `function s=n0_fast_solve(g,tk,x,up,previous)` => 5, blob 36bac44441f3e95d875724a2502e42d9ec8c2887
- 8: `function [v,a]=n0_verify_solution(z,fval,exitflag,reported,tk,x,uPrev,p,cfg)` => 9, blob 1867331c314dc59d3e65568f5aec0c70cb60345f
- 9: `function z=n0_warm_start(previous)` => 1, blob 6e27c2b65310f0ebfdc0e5f0383849b04f4c5848
- 10: `function cfg=n0_config()` => 0, blob 1081e38cedd6c7924dfafa2824bdb79e88cd4d63
- 11: `function options=n0_options()` => 0, blob 64781cda40045e51d10ac41c691b4f919debd9c6
- 12: `function n0_admission(tk,x,uPrev,p,cfg)` => 5, blob 687c4f04d5da2309b1ed71884eac8dc198e71be5
- 13: `function pred=n0_predict(tk,x,z,p,cfg)` => 5, blob 6d812a8c7d9ca9654d30e13493a8c2860ec82b8c
- 14: `function p=wmm_config(name)` => 1, blob 3d31fcf076aed91cbf4ca0c9eefc14138911d76a
- 15: `function [dx,m,D]=wmm_truth(t,x,u,p,mode)` => 5, blob 7e6ae4bc30b94c46e972b2ce13f9c7bff37e2634
- 16: `function m=wmm_matrices(x,p)` => 2, blob a86d40df082560b4df530cabdb5cdf66d08ec02f
- 17: `function [X,dX,ddX]=wmm_reference(t)` => 1, blob 52af5ea7b7227da4ae77f61c1e7daaef391e4428
- 18: `function [kb,dkb,ddkb]=wmm_bound(t)` => 1, blob 0415ff8326641eb7fae9605efbf701033104c709
- 19: `function a=t004_observe(t,x,p)` => 3, blob 8989be45557b10da29ecc094109a040cc9da4254
- 20: `function m=t004_metrics(m,action,varargin)` => -3, blob adec983bc99c116ef7b55a8b187ad6c3ed5ee041
- 21: `function t004_plot(out,P,I)` => 3, blob 57bbe1e1aacb2976747acdf73a597faba4e63563
- 22: `function out=t004_io(action,varargin)` => -2, blob f1bc92e2c0e81fcba119f0188558d8ba0859ebcb
## Historical evidence and publication
New Q5a read-only inventory hashes 765 files and raw389 in ASCII POSIX path TAB bytes TAB SHA LF, checks exact accepted hashes, pinned archive bytes, exact raw manifests373+1 and raw/verify identities376 incl both manifest files; Java ZIP enumeration checks names/size/CRC and sidecars. No extraction/mutation. Transport upload-only. Status/early/full/source/history/marker/receipt chain verified, no scientific replay; compact proof in pre/post equality, same after restore captured publication helper; no historical raw arrays embedded. Old Q5a/R1/R2 manifests hash pinned. Five historical markers exact incl Q5a full identity/mtime; two retired absent. All new paths100644 checked on host. Bounds JSON8MiB and archive512MiB unchanged; actual new full receipt sizes not measured. Actual host admission NOT_RUN. Q5a accepted evidence SHA aggregates: full 83d88ddc163cd0388f984001b3f276fe7b53c6d8608d2d312cdc01c4e8aba1c5, raw eb69bffaff52ab7e72ad7c7d821583e34f9bdfda3eb338cb121a06e77b10e662; upload SHA 67f0988ce83f9a51f94416efca5b01e713d23886c5c2e3e7d97d7414a6f02c99; marker mtime 740317.835324074. 
## Focused static checks
- PASS worker exact reverse
- PASS entry exact reverse
- PASS same local worker functions
- PASS truth mode only
- PASS early gates both active
- PASS independent fresh state
- PASS one graph and solver callsite
- PASS mode-specific final entry status
- PASS historical Q5a status retained
- PASS no former token consumption
- PASS receipt count before marker
- PASS retired and consumed marker distinct
- PASS STOP56 unchanged
- PASS parser mapping 22
- PASS Q5a pins 7
- PASS all 16 manifest array schemas homogeneous
Independent local Python read-only original Q5a ZIP: CRC765/765, full/raw aggregate exact, source/history equality, eight distinct identity references, ASCII names, stage373/outer1 manifest entries and nested/raw/verify bytes376/376. Positive aggregate fixture accepts exact inventory; five negative mutations (missing, extra, raw change, verify change, rename) rejected. Not MATLAB execution. 
Original accepted R2 runner SHA 3d2986b724e76ec7367d85f5c4c8899dec2cb5e78ed8e5f10e2229ecb1405e70; entry SHA f23d54d326aaa954e3fcfaccf38005872be2d09081e4027ae4a215dad0ffe0c2; reverse normalized exact. No new solver qualification; actual Q5b NOT_RUN.
## Worker reverse-normalized substitutions
### 1 (1 occurrence; zero-based UTF16 offsets after substitution: 16)
Before:
```matlab
n0_fast_q5a_run
```
After:
```matlab
n0_fast_q5b_run
```
### 2 (1 occurrence; zero-based UTF16 offsets after substitution: 161)
Before:
```matlab
SA_T004_FAST_Q5A_R2_GO
```
After:
```matlab
SA_T004_FAST_Q5B_GO
```
### 3 (1 occurrence; zero-based UTF16 offsets after substitution: 245)
Before:
```matlab
cluster='Q5a'; mode='ZERO';
```
After:
```matlab
cluster='Q5b'; mode='PAPER_OPPOSING';
```
### 4 (2 occurrences; zero-based UTF16 offsets after substitution: 6740,8001)
Before:
```matlab
strcmp(cluster,'Q5a')
```
After:
```matlab
strcmp(cluster,'Q5b')
```
### 5 (1 occurrence; zero-based UTF16 offsets after substitution: 7773)
Before:
```matlab
ZERO_EARLY_GATE
```
After:
```matlab
PAPER_OPPOSING_EARLY_GATE
```
## Entry reverse-normalized substitutions
### 1 (3 occurrences; zero-based UTF16 offsets after substitution: 15,1454,2818)
Before:
```matlab
n0_fast_q5a_entry
```
After:
```matlab
n0_fast_q5b_entry
```
### 2 (2 occurrences; zero-based UTF16 offsets after substitution: 2838,7940)
Before:
```matlab
n0_fast_q5a_run
```
After:
```matlab
n0_fast_q5b_run
```
### 3 (1 occurrence; zero-based UTF16 offsets after substitution: 183)
Before:
```matlab
assert(strcmp(token,'SA_T004_FAST_Q5A_R2_GO')
```
After:
```matlab
assert(strcmp(token,'SA_T004_FAST_Q5B_GO')
```
### 4 (1 occurrence; zero-based UTF16 offsets after substitution: 554)
Before:
```matlab
startsWith(attempt,[root '\FAST_Q5A_R2_'])
```
After:
```matlab
startsWith(attempt,[root '\FAST_Q5B_'])
```
### 5 (2 occurrences; zero-based UTF16 offsets after substitution: 776,19038)
Before:
```matlab
['CONSUMED_FAST_Q5A_R2_' head '.marker']
```
After:
```matlab
['CONSUMED_FAST_Q5B_' head '.marker']
```
### 6 (2 occurrences; zero-based UTF16 offsets after substitution: 1958,30742)
Before:
```matlab
23672 9880 13616 4520 21964 22908 6392 19732
```
After:
```matlab
23672 9880 13616 4520 21964 22908 6392 19732 7660
```
### 7 (1 occurrence; zero-based UTF16 offsets after substitution: 5463)
Before:
```matlab
sm.schema_receipt_count==29
```
After:
```matlab
sm.schema_receipt_count==33
```
### 8 (1 occurrence; zero-based UTF16 offsets after substitution: 6291)
Before:
```matlab
unused FAST-Q5a authorization
```
After:
```matlab
unused FAST-Q5b authorization
```
### 9 (3 occurrences; zero-based UTF16 offsets after substitution: 8810,11528,12473)
Before:
```matlab
FAST_Q5A_RECORDED_PENDING_SA
```
After:
```matlab
FAST_Q5B_RECORDED_PENDING_SA
```
### 10 (1 occurrence; zero-based UTF16 offsets after substitution: 11101)
Before:
```matlab
FAST-Q5a STAGE PACKAGING
```
After:
```matlab
FAST-Q5b STAGE PACKAGING
```
### 11 (1 occurrence; zero-based UTF16 offsets after substitution: 12996)
Before:
```matlab
FAST-Q5a OUTER PACKAGING
```
After:
```matlab
FAST-Q5b OUTER PACKAGING
```
### 12 (2 occurrences; zero-based UTF16 offsets after substitution: 15106,15539)
Before:
```matlab
FAST_Q5A_FINAL=
```
After:
```matlab
FAST_Q5B_FINAL=
```
### 13 (2 occurrences; zero-based UTF16 offsets after substitution: 13609,15272)
Before:
```matlab
fullfile(attempt,'FAST_Q5A_final_disposition.json')
```
After:
```matlab
fullfile(attempt,'FAST_Q5B_final_disposition.json')
```
### 14 (1 occurrence; zero-based UTF16 offsets after substitution: 8582)
Before:
```matlab
if strcmp(c.status,'FULL_HORIZON_RECORDED_PENDING_SA')
```
After:
```matlab
if strcmp(c.mode,'PAPER_OPPOSING')&&strcmp(c.status,'FULL_HORIZON_RECORDED_PENDING_SA')
```
### 15 (1 occurrence; zero-based UTF16 offsets after substitution: 20208)
Before:
```matlab
p.q5a_stop_status='STOP_NOT_INVOKED'; p.q5a_r1_stop_status='STOP_NOT_INVOKED';
```
After:
```matlab
p.q5a_stop_status='STOP_NOT_INVOKED'; p.q5a_r1_stop_status='STOP_NOT_INVOKED';
p.q5a_actual=q5aProof(pub,root,sm,stage);
```
### 16 (1 occurrence; zero-based UTF16 offsets after substitution: 23993)
Before:
```matlab
case 'signature', f={'index','name','path','base_blob','signature','old_nargin','nargin','r1_blob','r2_blob'};
```
After:
```matlab
case 'signature', f={'index','name','path','signature','nargin','blob'};
```
### 17 (1 occurrence; zero-based UTF16 offsets after substitution: 28926)
Before:
```matlab
'preserved','preserved',112,repo;'added','payload',3,repo;'changes','change',2,repo;
```
After:
```matlab
'preserved','preserved',116,repo;'added','payload',3,repo;
```
### 18 (1 occurrence; zero-based UTF16 offsets after substitution: 29082)
Before:
```matlab
'closed_markers','textvector',4,''
```
After:
```matlab
'closed_markers','textvector',5,''
```
### 19 (1 occurrence; zero-based UTF16 offsets after substitution: 29382)
Before:
```matlab
'excluded_pids','intvector',8,'';'retired_authorizations','retired',2,''
```
After:
```matlab
'excluded_pids','intvector',9,'';'retired_authorizations','retired',2,'';'q5a_pins','pin_bytes',7,root;'q5a_marker','identity',1,fullfile(root,'FAST_A')
```
### 20 (1 occurrence; zero-based UTF16 offsets after substitution: 30066)
Before:
```matlab
116 total, 112 preserved, 3 payloads, 2 change rows; exact parser vector and STOP copy indices; distinct tokens
```
After:
```matlab
120 total, 116 preserved, 3 payloads; exact parser vector and STOP copy indices; five markers; Q5a accepted pins
```
### 21 (1 occurrence; zero-based UTF16 offsets after substitution: 30404)
Before:
```matlab
sm.final_tree_count==116
```
After:
```matlab
sm.final_tree_count==120
```
### 22 (1 occurrence; zero-based UTF16 offsets after substitution: 30593)
Before:
```matlab
strcmp(sm.mode,'ZERO')
```
After:
```matlab
strcmp(sm.mode,'PAPER_OPPOSING')
```
### 23 (1 occurrence; zero-based UTF16 offsets after substitution: 31149)
Before:
```matlab
]))==116
```
After:
```matlab
]))==120
```
### 24 (1 occurrence; zero-based UTF16 offsets after substitution: 31161)
Before:
```matlab
assert(all(ismember({sm.changes.path},{sm.added.path})));
```
After:
```matlab
assert(strcmp(sm.q5a_authorization_status,'CLOSED_CONSUMED')&&sm.q5a_count==765&&sm.q5a_raw_count==389);
 assert(strcmp(sm.closed_markers{end},'CONSUMED_FAST_Q5A_R2_46baa260c3fd00537c83846abbefd9b5673628a9.marker'));
 assert(strcmp(sm.q5a_marker.path,fullfile(root,'FAST_A',sm.closed_markers{end}))&&sm.q5a_marker.bytes==0&&sm.q5a_marker.crc32==0&&strcmp(sm.q5a_marker.sha256,sm.empty_sha256));
 hashText(sm.q5a_full_aggregate,64); hashText(sm.q5a_raw_aggregate,64);
```
### 25 (1 occurrence; zero-based UTF16 offsets after substitution: 35201)
Before:
```matlab
95ac7e3fbd719af3a424c6b1fc898d3285c57104
```
After:
```matlab
13de3f2df164fac78070e28d5497ad96f563b428
```
### 26 (1 occurrence; zero-based UTF16 offsets after substitution: 35383)
Before:
```matlab
GO ONLY SA_T004_FAST_Q5A_R2_GO
```
After:
```matlab
GO ONLY SA_T004_FAST_Q5B_GO
```
### 27 (1 occurrence; zero-based UTF16 offsets after substitution: 35855)
Before:
```matlab
m=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_R2_MANIFEST.json')); assert(strcmp(m.sha256,manifestSHA));
```
After:
```matlab
r2Manifest=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_R2_MANIFEST.json')); assert(strcmp(r2Manifest.sha256,'5ced0e70a72d8cacd8c43b6bbe5b70bcdc4ddfa1cf4b1477eb950231f8d8fe3b'));
m=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5B_MANIFEST.json')); assert(strcmp(m.sha256,manifestSHA));
```
### 28 (1 occurrence; zero-based UTF16 offsets after substitution: 36203)
Before:
```matlab
strcmp(sm.parent,'b907c4ea08fbb829bf95703b8c6c676dcec360c5')&&strcmp(sm.proposed_token,'SA_T004_FAST_Q5A_R2_GO')
```
After:
```matlab
strcmp(sm.parent,'46baa260c3fd00537c83846abbefd9b5673628a9')&&strcmp(sm.proposed_token,'SA_T004_FAST_Q5B_GO')
```
### 29 (1 occurrence; zero-based UTF16 offsets after substitution: 36954)
Before:
```matlab
checkedRows(sm.preserved,'preserved',112,repo)
```
After:
```matlab
checkedRows(sm.preserved,'preserved',116,repo)
```
### 30 (1 occurrence; zero-based UTF16 offsets after substitution: 37048)
Before:
```matlab
assert(numel(qrows)==116);
```
After:
```matlab
assert(numel(qrows)==120);
```
### 31 (1 occurrence; zero-based UTF16 offsets after substitution: 37656)
Before:
```matlab
for k=1:numel(sm.changes)
 e=sm.changes(k); assert(strcmp(git(repo,sprintf('rev-parse "%s:%s"',sm.parent,e.path)),e.previous_blob));
 i=find(strcmp({qrows.path},e.path)); assert(isscalar(i));
 mode=git(repo,sprintf('ls-files --stage -- "%s"',e.path)); assert(startsWith(mode,[e.mode ' ' qrows(i).blob ' 0' char(9)]));
end
```
After:
```matlab
newPaths=[{added.path},{sm.self_excluded}];
for k=1:numel(newPaths)
 i=find(strcmp({qrows.path},newPaths{k})); assert(isscalar(i));
 mode=git(repo,sprintf('ls-files --stage -- "%s"',newPaths{k})); assert(startsWith(mode,['100644 ' qrows(i).blob ' 0' char(9)]));
end
```
### 32 (1 occurrence; zero-based UTF16 offsets after substitution: 37933)
Before:
```matlab
 e=sm.parser_signatures(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.r2_blob));
```
After:
```matlab
 e=sm.parser_signatures(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.blob));
```
### 33 (1 occurrence; zero-based UTF16 offsets after substitution: 38111)
Before:
```matlab
'original_r1_manifest',r1Manifest,'refs'
```
After:
```matlab
'original_r1_manifest',r1Manifest,'original_r2_manifest',r2Manifest,'refs'
```
### 34 (1 occurrence; zero-based UTF16 offsets after substitution: 20333)
Before:
```matlab
function q=pinRows(pub,root,pins,kind)
```
After:
```matlab
function q=q5aProof(pub,root,sm,stage)
% Read-only evidence: bind exact archived bytes and actual raw/verify files, not transport.
d=fullfile(root,sm.q5a_base); absolutePath(d,root);
p=pinRows(pub,root,sm.q5a_pins,'pin_bytes'); verifyIDs(pub,sm.q5a_marker);
stageRows=pub('readjson',fullfile(d,'stage','archive_manifest.json'));
outerRows=pub('readjson',fullfile(d,'outer','archive_manifest.json'));
a=schemaGate(pub,stage,'q5a_stage_manifest',stageRows,'identity',373,fullfile(d,'stage'));
b=schemaGate(pub,stage,'q5a_outer_manifest',outerRows,'identity',1,fullfile(d,'outer'));
q=struct('count',0,'raw_count',0,'full_aggregate','','raw_aggregate','','archive_members',0,'pins',{p},'marker',sm.q5a_marker);
receipt=struct('collection','q5a_inventory','expected_count',765,'expected_raw_count',389,'expected_full',sm.q5a_full_aggregate,'expected_raw',sm.q5a_raw_aggregate,'status','FAIL','failure_detail','');
try
 files=dir(fullfile(d,'**','*')); files=files(~[files.isdir]); rel=cell(numel(files),1); ids=cell(numel(files),1);
 for k=1:numel(files)
  f=fullfile(files(k).folder,files(k).name); absolutePath(f,d);
  n=strrep(f(numel(d)+2:end),'\','/'); relativePath(n,d); assert(all(double(n)>=33&double(n)<=126));
  rel{k}=n; ids{k}=pub('hash',f);
 end
 assert(numel(unique(lower(string(rel))))==numel(rel));
 % Explicit ASCII POSIX path sorting (not locale collation).
 [~,ix]=sortrows(double(char(rel))); rel=rel(ix); ids=ids(ix);
 raw=~startsWith(rel,'stage.zip.verify/')&~startsWith(rel,'outer.zip.verify/');
 q.count=numel(rel); q.raw_count=sum(raw);
 q.full_aggregate=inventoryDigest(rel,ids);
 q.raw_aggregate=inventoryDigest(rel(raw),ids(raw));
 assert(q.count==765&&q.raw_count==389&&strcmp(q.full_aggregate,sm.q5a_full_aggregate)&&strcmp(q.raw_aggregate,sm.q5a_raw_aggregate),'FASTQ5:Q5aAggregate','Accepted Q5a inventory changed');
 q.archive_members=archiveReconcile(d,'stage',a,rel,ids)+archiveReconcile(d,'outer',b,rel,ids);
 assert(q.archive_members==376);
 st=pub('readjson',fullfile(d,'stage','terminal.json'));
 ct=pub('readjson',fullfile(d,'stage','case_terminal.json'));
 early=pub('readjson',fullfile(d,'stage','early_gate_20_ticks.json'));
 ot=pub('readjson',fullfile(d,'outer','terminal.json'));
 fd=pub('readjson',fullfile(d,'FAST_Q5A_final_disposition.json'));
 pc=pub('readjson',fullfile(d,'POST_PUBLICATION_COMPLETION.json'));
 lr=pub('readjson',fullfile(d,'LAUNCHER_RETURN.json'));
 assert(strcmp(st.status,'FAST_Q5A_RECORDED_PENDING_SA')&&strcmp(st.head,sm.parent)&&strcmp(st.main,'16f718b6b63e773f47a01b07b5bacb4b81cbf3f3')&&strcmp(st.token,'SA_T004_FAST_Q5A_R2_GO')&&st.pid==7660&&st.consumed&&st.marker_present&&st.function_called&&st.function_returned&&st.integrity&&st.cleanup_pass&&st.retry_count==0);
 assert(isequaln(st.marker_identity,sm.q5a_marker)&&isequaln(st.source_pre,st.source_post)&&isequaln(st.history_pre,st.history_post)&&st.schema_pass&&numel(st.schema_receipts)==29&&st.parser_pass_count==22);
 assert(strcmp(ct.mode,'ZERO')&&strcmp(ct.status,'FULL_HORIZON_RECORDED_PENDING_SA')&&strcmp(ct.derived_status,'RECORDED_PENDING_SA')&&ct.accepted_ticks==100&&ct.accepted_steps==500&&ct.graph_builds==1&&ct.confirmed_optimizer_calls==100&&ct.unknown_optimizer_calls==0&&ct.metric.violations==0&&ct.metric.min_margin>=0);
 assert(strcmp(early.status,'PASS')&&early.ticks==20&&early.steps==100&&strcmp(early.fast_accounting.graph_id,ct.graph_id)&&strcmp(ct.last_hash,sm.q5a_last_hash)&&strcmp(ct.graph_id,sm.q5a_graph_id));
 assert(strcmp(ot.status,st.status)&&strcmp(ot.head,st.head)&&strcmp(ot.main,st.main)&&strcmp(ot.token,st.token)&&ot.pid==st.pid&&ot.consumed&&ot.retry_count==0);
 assert(strcmp(fd.status,st.status)&&fd.consumed&&fd.retry_count==0&&strcmp(pc.status,st.status)&&pc.postpublication_checks_completed&&pc.retry_count==0&&strcmp(lr.status,st.status)&&strcmp(lr.head,st.head)&&strcmp(lr.main,st.main)&&strcmp(lr.token,st.token)&&lr.pid==st.pid&&lr.entry_called&&lr.entry_returned&&lr.retry_count==0);
 verifyIDs(pub,{st.case_terminal,ct.early_gate,pc.final_disposition,lr.result.completion,fd.stage_disposition,fd.outer_terminal,fd.outer_archive,fd.outer_sidecar});
 q.status=st.status; q.last_hash=ct.last_hash; q.graph_id=ct.graph_id;
 receipt.status='PASS';
catch E
 receipt.failure_detail=E.message; receipt.failure_id=E.identifier;
end
receipt.actual_count=q.count; receipt.actual_raw_count=q.raw_count; receipt.actual_full=q.full_aggregate; receipt.actual_raw=q.raw_aggregate; receipt.actual_archive_members=q.archive_members;
if ~isempty(stage), pub('json',fullfile(stage,'schema_q5a_inventory.json'),receipt); end
assert(strcmp(receipt.status,'PASS'),'FASTQ5:Q5aEvidence','%s',receipt.failure_detail);
end
function s=inventoryDigest(rel,ids)
md=java.security.MessageDigest.getInstance('SHA-256');
for k=1:numel(rel)
 a=ids{k}; line=sprintf('%s\t%.0f\t%s\n',rel{k},a.bytes,a.sha256);
 raw=unicode2native(line,'UTF-8'); md.update(typecast(raw(:),'int8'));
end
s=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[]));
end
function n=archiveReconcile(d,kind,rows,rel,ids)
% Archive SHA pinned; reconcile member names/size/CRC with raw and verify.
prefix=[kind '/']; vp=[kind '.zip.verify/']; rawRoot=fullfile(d,kind);
names=cell(1,numel(rows)+1);
for k=1:numel(rows)
 [~,name,ext]=fileparts(rows(k).path); names{k}=[name ext];
 assert(strcmp(rows(k).path,fullfile(rawRoot,names{k})));
 ix=find(strcmp(rel,[prefix names{k}])); assert(isscalar(ix)&&isequaln(ids{ix},rows(k)));
end
names{end}='archive_manifest.json'; assert(numel(unique(names))==numel(names));
assert(sum(startsWith(rel,prefix))==numel(names)&&sum(startsWith(rel,vp))==numel(names));
j=java.util.zip.ZipFile(fullfile(d,[kind '.zip'])); own=onCleanup(@()j.close()); en=j.entries(); seen={};
while en.hasMoreElements()
 v=en.nextElement(); name=char(v.getName());
 assert(any(strcmp(names,name))&&~v.isDirectory()&&~any(strcmp(seen,name)));
 i=find(strcmp(rel,[prefix name])); k=find(strcmp(rel,[vp name])); assert(isscalar(i)&&isscalar(k));
 a=ids{i}; b=ids{k};
 assert(a.bytes==b.bytes&&a.crc32==b.crc32&&strcmp(a.sha256,b.sha256)&&a.bytes==double(v.getSize())&&a.crc32==double(v.getCrc()));
 seen{end+1}=name;
end
n=numel(seen); assert(n==numel(names)); clear own
i=find(strcmp(rel,[kind '.zip'])); assert(isscalar(i)&&strcmp(strtrim(fileread(fullfile(d,[kind '.zip.sha256']))),ids{i}.sha256));
end
function q=pinRows(pub,root,pins,kind)
```

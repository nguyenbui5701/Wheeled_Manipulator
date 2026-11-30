# T004-FAST-Q5a-R1 focused parser/provenance readiness (PROPOSED_HELD)
Rules v1.4, Design Sections16,20–29, Task and Owner/SA approval #7280708866 at main 61b876a74f3040a23522bf36f3dc8d96777270c9. Exact base 5fa7079c9618b90f4598bcf524ff540f2bbb9dc4. Old token SA_T004_FAST_Q5A_GO CLOSED_UNCONSUMED_NO_REUSE; old absent marker must stay absent. No actual MATLAB run, optimizer, trajectory or parser execution. No source changes beyond two authorized executable paths and two new metadata paths.
## Parser audit
Fetched all22 exact primary declarations in two bounded connector batches; matched their Git blob identities to complete base tree, mechanically derived nargin from argument lists (negative count for varargin) and compared against Section29. Exactly two base mismatches, index16 and19; corrected vector matches 22/22. R1 entry writes immutable parser_01..22.json (expected/actual path and nargin, result, failure detail and query exception) before respective assert; failed row retained, no bypass. All22 required before marker. No separate parser runtime. Fresh PID excludes6392.
| Index | Primary declaration | Old nargin | R1 nargin | Base blob |
|---:|---|---:|---:|---|
|1| `function final=n0_fast_q5a_entry(repo,head,mainHead,manifestSHA,token,zipPath,casRoot,attempt,initial)` | 9 | 9 | `63149d2f8683cdad5d84fb7eb547e8775113cd50` |
|2| `function result=n0_fast_q5a_run(out,authorization,marker)` | 3 | 3 | `05463a5a3fb07fe445c344ef0de8fefe95c979be` |
|3| `function out=n0_fast_pub(action,varargin)` | -2 | -2 | `a960204195397c89c4d4c03e2d15e8af66e29238` |
|4| `function q=n0_fast_dependency(zipPath,casRoot,dep)` | 3 | 3 | `dc1c26fb42d2221c91f50588d5ec63fcaeb94ccd` |
|5| `function g=n0_fast_graph(p,cfg)` | 2 | 2 | `a692c9f6b0ac65883345e39e16feee030447f320` |
|6| `function api=n0_fast_cache(graph,tk,x,uPrev)` | 4 | 4 | `13f579b06dbf2253d2e1fa9efa65199f9a72f2a5` |
|7| `function s=n0_fast_solve(g,tk,x,up,previous)` | 5 | 5 | `36bac44441f3e95d875724a2502e42d9ec8c2887` |
|8| `function [v,a]=n0_verify_solution(z,fval,exitflag,reported,tk,x,uPrev,p,cfg)` | 9 | 9 | `1867331c314dc59d3e65568f5aec0c70cb60345f` |
|9| `function z=n0_warm_start(previous)` | 1 | 1 | `6e27c2b65310f0ebfdc0e5f0383849b04f4c5848` |
|10| `function cfg=n0_config()` | 0 | 0 | `1081e38cedd6c7924dfafa2824bdb79e88cd4d63` |
|11| `function options=n0_options()` | 0 | 0 | `64781cda40045e51d10ac41c691b4f919debd9c6` |
|12| `function n0_admission(tk,x,uPrev,p,cfg)` | 5 | 5 | `687c4f04d5da2309b1ed71884eac8dc198e71be5` |
|13| `function pred=n0_predict(tk,x,z,p,cfg)` | 5 | 5 | `6d812a8c7d9ca9654d30e13493a8c2860ec82b8c` |
|14| `function p=wmm_config(name)` | 1 | 1 | `3d31fcf076aed91cbf4ca0c9eefc14138911d76a` |
|15| `function [dx,m,D]=wmm_truth(t,x,u,p,mode)` | 5 | 5 | `7e6ae4bc30b94c46e972b2ce13f9c7bff37e2634` |
|16| `function m=wmm_matrices(x,p)` | 1 | 2 | `a86d40df082560b4df530cabdb5cdf66d08ec02f` |
|17| `function [X,dX,ddX]=wmm_reference(t)` | 1 | 1 | `52af5ea7b7227da4ae77f61c1e7daaef391e4428` |
|18| `function [kb,dkb,ddkb]=wmm_bound(t)` | 1 | 1 | `0415ff8326641eb7fae9605efbf701033104c709` |
|19| `function a=t004_observe(t,x,p)` | 2 | 3 | `8989be45557b10da29ecc094109a040cc9da4254` |
|20| `function m=t004_metrics(m,action,varargin)` | -3 | -3 | `adec983bc99c116ef7b55a8b187ad6c3ed5ee041` |
|21| `function t004_plot(out,P,I)` | 3 | 3 | `57bbe1e1aacb2976747acdf73a597faba4e63563` |
|22| `function out=t004_io(action,varargin)` | -2 | -2 | `f1bc92e2c0e81fcba119f0188558d8ba0859ebcb` |
## Preservation
108/108 original FAST-PUB source blobs unchanged; 110/112 immediate-parent blobs unchanged (including original Q5a manifest/report). Two modified files, two additions, final114 tracked blobs. Worker old SHA ef2e30f4a5be7bc1da81277d5be94cb30ae5956fc51b43f61c4813c806106982, new SHA a1abfdd6bfb4b04d717f98bc0c3b3831401b7bec2b6e7f2c15b40fd46dd9d8ed; replace only distinct authorization guard literal back to old token -> byte-identical previous runner, all scientific code unchanged. Entry old SHA 02deca5488307343469a60ef87caaafe931f4f6f4e5715637ed72f87e5e4d643, new SHA 1ab16664ee5877542b1d2f3806dd16bb813274ac3e609722fa4dec27fb4dfbb4; inverse 15 anchored substitutions -> exact original entry text. No new optimizer call, graph construction, physical loop, threshold or publication helper change. Existing original Q5a manifest SHA 2e00f80717a55e50d311e453a71c7871ea7ebd71c80842695d399ead0f6700fa pinned. R1 attempt and consumed marker distinct; old marker absence, four prior consumed markers exact. New manifest separates preserved path/blob inventory and three payloads (entry, worker, new report), self excluded; original 108 subset preserved. 
## Evidence
Section29 21 raw pins extracted from exact Design, 8 verification copy pins same exact byte length/SHA as corresponding raw/nested member (actual upload checked separately); transport SHA c8cc4ac78c1bbeae0459e5c7f33a69b449c137fac7ee6946e29a77f5f64fd939 provenance only, not required on host. Hash all29 before/after; compare copy SHA/CRC/size, original STOP status/token/head/PID/consumption and no worker invocation, old marker absent. All previous history/source/dependency/resource/attestation gates remain. Generic FAST-PUB helper unchanged. Full original early20/100 then continuous100/500 contract, same graph/plant/metrics/solver/journal/plots, no fallback, no retry. Actual 22-parser checks inside same future runtime before consuming distinct marker.
## Exact entry changes (reverse-normalization)
### 1
Before:
```matlab
assert(strcmp(token,'SA_T004_FAST_Q5A_GO')
```
After:
```matlab
assert(strcmp(token,'SA_T004_FAST_Q5A_R1_GO')
```
### 2
Before:
```matlab
marker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5A_' head '.marker']);
```
After:
```matlab
marker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5A_R1_' head '.marker']);
```
### 3
Before:
```matlab
&&isfolder(attempt));
```
After:
```matlab
&&isfolder(attempt)&&startsWith(attempt,[root '\FAST_Q5A_R1_']));
```
### 4
Before:
```matlab
23672 9880 13616 4520 21964 22908
```
After:
```matlab
23672 9880 13616 4520 21964 22908 6392
```
### 5
Before:
```matlab
 names=cellstr(string(sm.parser_names)); rec.parser=cell(numel(names),1);
 for k=1:numel(names)
  ix=find(endsWith(string({rec.source_pre.rows.path}),['/' names{k} '.m'])); assert(isscalar(ix));
  w=which(names{k}); a=nargin(names{k}); expected=fullfile(repo,strrep(rec.source_pre.rows(ix).path,'/','\'));
  assert(strcmpi(w,expected)&&a==sm.parser_arities(k),'FASTQ5:Parser','Wrong path/arity %s',names{k}); rec.parser{k}=struct('name',names{k},'path',w,'nargin',a);
 end
```
After:
```matlab
 names=cellstr(string(sm.parser_names)); names=names(:).'; rec.parser=cell(22,1);
 expectedNames={'n0_fast_q5a_entry','n0_fast_q5a_run','n0_fast_pub','n0_fast_dependency','n0_fast_graph','n0_fast_cache','n0_fast_solve','n0_verify_solution','n0_warm_start','n0_config','n0_options','n0_admission','n0_predict','wmm_config','wmm_truth','wmm_matrices','wmm_reference','wmm_bound','t004_observe','t004_metrics','t004_plot','t004_io'};
 assert(isequal(names,expectedNames)&&isequal(sm.parser_arities(:).',[9,3,-2,3,2,4,5,9,1,0,0,5,5,1,5,2,1,1,3,-3,3,-2]),'FASTQ5:ParserContract','Wrong ordered parser manifest');
 for k=1:22
  ix=find(endsWith(string({rec.source_pre.rows.path}),['/' names{k} '.m']));
  row=struct('index',k,'name',names{k},'expected_path','','expected_nargin',sm.parser_arities(k),'actual_path','','actual_nargin',[],'path_match',false,'arity_match',false,'status','FAIL','failure_detail','','query_error',[]);
  if isscalar(ix), row.expected_path=fullfile(repo,strrep(rec.source_pre.rows(ix).path,'/','\')); end
  try
   row.actual_path=which(names{k}); row.actual_nargin=nargin(names{k});
   row.path_match=isscalar(ix)&&strcmpi(row.actual_path,row.expected_path);
   row.arity_match=isequal(row.actual_nargin,row.expected_nargin);
   if row.path_match&&row.arity_match, row.status='PASS'; else, row.failure_detail=sprintf('Expected path "%s" nargin=%d; actual path "%s" nargin=%d; inventory matches=%d',row.expected_path,row.expected_nargin,row.actual_path,row.actual_nargin,numel(ix)); end
  catch P
   row.query_error=err(P); row.failure_detail=P.message;
  end
  rec.parser{k}=row;
  pub('json',fullfile(stage,sprintf('parser_%02d.json',k)),row);
  assert(strcmp(row.status,'PASS'),'FASTQ5:Parser','%s: %s',names{k},row.failure_detail);
 end
 rec.parser_pass_count=sum(cellfun(@(v)strcmp(v.status,'PASS'),rec.parser)); assert(rec.parser_pass_count==22);
```
### 6
Before:
```matlab
 if rec.consumed, req=[req {'STARTED.json','runtime.log','source_pre.json','dependency_receipt.json'}]; end
```
After:
```matlab
 if rec.consumed, req=[req {'STARTED.json','runtime.log','source_pre.json','dependency_receipt.json'}]; for k=1:22, req{end+1}=sprintf('parser_%02d.json',k); end; end
```
### 7
Before:
```matlab
assert(strcmp(rm.provenance.head,sm.parent)
```
After:
```matlab
assert(strcmp(rm.provenance.head,sm.fast_pub_parent)
```
### 8
Before:
```matlab
p.original_outer_status='OUTER_PUBLICATION_HOLD'; p.original_runtime_publication_pass=false;
```
After:
```matlab
p.original_outer_status='OUTER_PUBLICATION_HOLD'; p.original_runtime_publication_pass=false;
% Retired unconsumed Q5a authorization is not represented by a fabricated marker.
retired=fullfile(folder,['CONSUMED_FAST_Q5A_' sm.parent '.marker']);
assert(~isfile(retired)&&~isfolder(retired),'FASTQ5:RetiredMarker','Unexpected retired marker');
p.retired_marker_absent=true;
assert(numel(sm.stop_pins)==29&&sm.stop_original_count==21&&sm.stop_verify_count==8);
p.q5a_stop=pinRows(pub,root,sm.stop_pins);
% Exact SHA and length pins bind both raw and verify copies to accepted nested ZIPs.
for k=1:8
 a=p.q5a_stop{sm.stop_verify_raw_indices(k)}; b=p.q5a_stop{21+k};
 assert(a.bytes==b.bytes&&a.crc32==b.crc32&&strcmp(a.sha256,b.sha256),'FASTQ5:STOPCopy','Original STOP verification copy changed');
end
stopDir=fullfile(root,sm.stop_base);
st=pub('readjson',fullfile(stopDir,'stage','terminal.json'));
fd=pub('readjson',fullfile(stopDir,'FAST_Q5A_final_disposition.json'));
lr=pub('readjson',fullfile(stopDir,'LAUNCHER_RETURN.json'));
assert(strcmp(st.status,'STOP_NOT_INVOKED')&&strcmp(st.head,sm.parent)&&strcmp(st.token,'SA_T004_FAST_Q5A_GO')&&st.pid==6392&&~st.consumed&&~st.marker_present&&~st.function_called&&~st.function_returned&&st.retry_count==0);
assert(strcmp(fd.status,st.status)&&strcmp(lr.status,st.status)&&lr.entry_called&&lr.entry_returned);
p.q5a_stop_status=st.status;
```
### 9
Before:
```matlab
if consumed, expected{end+1}=['CONSUMED_FAST_Q5A_' head '.marker']; end
```
After:
```matlab
if consumed, expected{end+1}=['CONSUMED_FAST_Q5A_R1_' head '.marker']; end
```
### 10
Before:
```matlab
b5ed559c9e05990321b31446321c11760669e867
```
After:
```matlab
61b876a74f3040a23522bf36f3dc8d96777270c9
```
### 11
Before:
```matlab
GO ONLY SA_T004_FAST_Q5A_GO
```
After:
```matlab
GO ONLY SA_T004_FAST_Q5A_R1_GO
```
### 12
Before:
```matlab
m=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_MANIFEST.json')); assert(strcmp(m.sha256,manifestSHA));
```
After:
```matlab
oldManifest=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_MANIFEST.json')); assert(strcmp(oldManifest.sha256,'2e00f80717a55e50d311e453a71c7871ea7ebd71c80842695d399ead0f6700fa'));
m=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_R1_MANIFEST.json')); assert(strcmp(m.sha256,manifestSHA));
```
### 13
Before:
```matlab
strcmp(sm.parent,'6bf657f24d8a0ab73cec9156b7fdec493c028f41')&&strcmp(sm.proposed_token,'SA_T004_FAST_Q5A_GO')
```
After:
```matlab
strcmp(sm.parent,'5fa7079c9618b90f4598bcf524ff540f2bbb9dc4')&&strcmp(sm.proposed_token,'SA_T004_FAST_Q5A_R1_GO')
```
### 14
Before:
```matlab
numel(old)==108&&numel(added)==3&&numel(qrows)==108+numel(added)+1
```
After:
```matlab
numel(old)==110&&numel(added)==3&&numel(qrows)==110+numel(added)+1
```
### 15
Before:
```matlab
q=struct('manifest',m,'refs',refs,'rows',qrows,'contract',sm);
```
After:
```matlab
q=struct('manifest',m,'original_q5a_manifest',oldManifest,'refs',refs,'rows',qrows,'contract',sm);
```
## Limitations
Remote exact-source inspection only; no local checkout/MATLAB/Octave and no actual host parser/dependency/history disk or trajectory qualification. Raw STOP transport inspected read-only; old on-host raw originals and all prior history still require host pre/post checks. No scientific acceptance claimed. Proposed token SA_T004_FAST_Q5A_R1_GO PROPOSED_HELD, source-only release cannot consume. No runtime reruns, tuning, acados, T003 mutation, merge or Q5b/Q6/T005.

# FAST-Q5a-R2 consolidated schema correction — PROPOSED_HELD
Owner/SA GO #7282537581, Rules v1.4 and Design Sections16,20–31/Task at 95ac7e3fbd719af3a424c6b1fc898d3285c57104. Exact parent b907c4ea08fbb829bf95703b8c6c676dcec360c5. Source only; MATLAB/Octave NOT_RUN. Original108 + both Q5a/R1 metadata preserved. Parent114 -> final116;112 unchanged,2 modified,2 added,0 deleted; worker guard-only reverse SHA a1abfdd6bfb4b04d717f98bc0c3b3831401b7bec2b6e7f2c15b40fd46dd9d8ed; entry reverse 33 anchored changes SHA 1ab16664ee5877542b1d2f3806dd16bb813274ac3e609722fa4dec27fb4dfbb4. No scientific source or helper change.
## Collection schema matrix
All homogeneous records require exact field set, scalar rows/vector, types and integer bounds; relative paths canonical containment, hash format, unique paths. Fields not padded or omitted. Text fields nonempty char row, numeric integers finite double, mtime positive finite double, CRC uint32-valued double, hash/blob fixed lowercase hex, dependency flags logical. Receipt groups observed fields/types and first shapes, counts; row error includes index. Actual schema gates are in the same preflight before marker, rechecks without duplicate receipt writes; no diagnostic timestamps in equality objects.
| Manifest collection | Fields/types | Count |
|---|---|---:|
| preserved | path blob mode | 112 |
| added | path blob sha256 bytes | 3 |
| changes | path previous_blob mode | 2 |
| fast_pub_pins | path bytes sha256 | 14 |
| r2_originals | path bytes crc32 sha256 | 12 |
| q12_pins | path sha256 | 14 |
| closed_markers | text | 4 |
| parser_names | text | 22 |
| parser_arities | int | 22 |
| parser_signatures | index name path base_blob signature old_nargin nargin r1_blob r2_blob | 22 |
| stop_pins | path bytes sha256 | 29 |
| stop_verify_raw_indices | int | 8 |
| r1_stop_pins | path bytes sha256 | 27 |
| r1_stop_verify_raw_indices | int | 7 |
| excluded_pids | int | 8 |
| retired_authorizations | token status head main pid marker | 2 |
| Cross collection | inventory, parser order, exact index bounds and copy paths/hash/bytes, tokens, limits | 1 |
| hp.history/originals/historical_markers/raw_outer_inventory | path bytes sha256 crc32 mtime | 53/12/3/7 |
| hp.stage_zip_members | name bytes sha256 crc32 | 19 |
| rm.mapping | original_relative original copy; nested identity5, contained paths, unique recovery paths | 12 |
| ft/ot identity references | identity5 | 6/7 |
| observed_outer_siblings | discriminated ABSENT(path/classification) or MANUAL_TRANSPORT_NOT_RUNTIME_PUBLICATION(path/classification/identity); no concat | 7 |
| dependency manifest | exact15 fields, scalar type/hash | 1 |
| dependency receipt files/archive | identity5, exact root/archive, 2698 extracted members | 2698/1 |
| verifyIDs postprocessing | identity5 scalar/vector, full isequaln incl mtime | actual |
| source qrows | internally constructed uniform path/blob/bytes/sha256; all preserved modes checked, changed previous blobs/modes checked | 116 |
## Callsite and path audit
- sourceProof: two old manifests pinned; exact remote refs, task literal, R2 manifest, manifestAudit before source hash iteration; uniform payload and separate change map; all116 raw Git bytes and preserved/modified mode proofs, parser signature blob binding. Original blind structRows removed. Internal qrows concat only explicit same-field constructors.
- historyProof: accepted FAST-PUB pinned recovery JSON and identity arrays checked, mapping nested scalar identities and relative path; optional union exact accepted variants, one manual/six absent; verifyIDs retains full identity including mtime. pinRows schema context pin_bytes/pin_crc/pin_sha; both STOP sets29+27 with explicit copy mapping, terminal/final/launcher status and token/head/main/PID. Both old markers absent, exactly four historical markers unchanged. Previous hashes checked before/after; no historical execution.
- dependency: frozen exact helper checks official archive/extraction and small API probe; exact schema of dependency manifest, identity rows/archive after private return; no new graph/optimizer before marker. Identity full comparison in cleanup and postpublication unchanged. All29 actual schema receipts (16 manifest,1 cross,9 history,3 dependency) and parser22 before marker; rehash receipt identities directly before marker and postpublication. Schema receipts mandatory in consumed stage archive. Failure pre-consumption STOP, raw receipts retained.
- Frozen JSON 8MiB and archive512MiB guard unchanged. New schema receipt summaries grouped by schema/type (not one row per dependency file); dependency identity receipts already2698 rows; manifest tens of KiB, two STOP pin sets add only identities not original bytes. Actual full terminal/ZIP size NOT_RUN; bound failure remains HOLD, no truncation. All raw/typed scientific evidence retained. No retry, no Q5b/Q6/T005.
## Static JSON fixture results (JS analogue; not MATLAB)
- positive normalized R2 schema (readiness pin placeholder prior to creation): expected ACCEPT, observed ACCEPT (accepted)
- exact original R1 heterogeneous payload reproduced: expected REJECT, observed REJECT (fields)
- missing field: expected REJECT, observed REJECT (fields)
- unknown extra field: expected REJECT, observed REJECT (fields)
- wrong bytes type: expected REJECT, observed REJECT (integer)
- bad SHA: expected REJECT, observed REJECT (sha)
- bad blob: expected REJECT, observed REJECT (blob)
- duplicate path: expected REJECT, observed REJECT (duplicate)
- traversal: expected REJECT, observed REJECT (path)
- wrong shape: expected REJECT, observed REJECT (shape/count)
- wrong count: expected REJECT, observed REJECT (shape/count)
- out of bounds index: expected REJECT, observed REJECT (index)
- duplicate index: expected REJECT, observed REJECT (index)
- mismatched copy bytes: expected REJECT, observed REJECT (copy mapping)
- wrong parser order: expected REJECT, observed REJECT (parser)
- wrong mode: expected REJECT, observed REJECT (mode)
Positive placeholder replaced and final exact serialized JSON revalidated after report blob creation. Historical schema based on actual FAST-PUB accepted upload enumerated in Section31; separate local read-only inspection confirmed identity5 rows, mapping12 and optional union one manual/six absent; no historical MATLAB simulation. Actual host schema and parser qualification NOT_RUN.
## Scoped entry reverse diff
### 1
Before:
```matlab
assert(strcmp(token,'SA_T004_FAST_Q5A_R1_GO')
```
After:
```matlab
assert(strcmp(token,'SA_T004_FAST_Q5A_R2_GO')
```
### 2
Before:
```matlab
startsWith(attempt,[root '\FAST_Q5A_R1_'])
```
After:
```matlab
startsWith(attempt,[root '\FAST_Q5A_R2_'])
```
### 3
Before:
```matlab
marker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5A_R1_' head '.marker']);
```
After:
```matlab
marker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5A_R2_' head '.marker']);
```
### 4
Before:
```matlab
23672 9880 13616 4520 21964 22908 6392
```
After:
```matlab
23672 9880 13616 4520 21964 22908 6392 19732
```
### 5
Before:
```matlab
rec.source_pre=sourceProof(pub,repo,head,mainHead,manifestSHA); sm=rec.source_pre.contract;
```
After:
```matlab
rec.source_pre=sourceProof(pub,repo,head,mainHead,manifestSHA,stage); sm=rec.source_pre.contract;
```
### 6
Before:
```matlab
rec.history_pre=historyProof(pub,root,sm,head,false);
```
After:
```matlab
rec.history_pre=historyProof(pub,root,sm,head,false,stage);
```
### 7
Before:
```matlab
rec.dependency=n0_fast_dependency(zipPath,casRoot,pub('readjson',dm.path)); % frozen small API probe only
```
After:
```matlab
dep=pub('readjson',dm.path);
 schemaGate(pub,stage,'dependency_manifest',dep,'dependency',1,'');
 rec.dependency=n0_fast_dependency(zipPath,casRoot,dep); % frozen small API probe only
 schemaGate(pub,stage,'dependency_files',rec.dependency.files,'identity',2698,casRoot);
 schemaGate(pub,stage,'dependency_archive',rec.dependency.archive,'identity',1,fileparts(zipPath));
 assert(rec.dependency.member_count==2698&&strcmp(rec.dependency.archive.path,zipPath)&&strcmp(rec.dependency.root,casRoot));
 rec.schema_pass=true;
```
### 8
Before:
```matlab
if rec.consumed, req=[req {'STARTED.json','runtime.log','source_pre.json','dependency_receipt.json'}]; for k=1:22, req{end+1}=sprintf('parser_%02d.json',k); end; end
```
After:
```matlab
if rec.consumed
  req=[req {'STARTED.json','runtime.log','source_pre.json','dependency_receipt.json'}];
  for k=1:22, req{end+1}=sprintf('parser_%02d.json',k); end
  sn=dir(fullfile(stage,'schema_*.json')); assert(rec.schema_pass&&numel(sn)==sm.schema_receipt_count);
  req=[req {sn.name}];
 end
```
### 9
Before:
```matlab
function p=historyProof(pub,root,sm,head,consumed)
```
After:
```matlab
function p=historyProof(pub,root,sm,head,consumed,stage)
if nargin<6, stage=''; end
```
### 10
Before:
```matlab
p=struct(); p.fast_pub=pinRows(pub,root,sm.fast_pub_pins);
```
After:
```matlab
p=struct(); p.fast_pub=pinRows(pub,root,sm.fast_pub_pins,'pin_bytes');
```
### 11
Before:
```matlab
p.prior=verifyIDs(pub,hp.history); p.originals=pinRows(pub,root,sm.r2_originals); verifyIDs(pub,hp.originals);
p.q12=pinRows(pub,root,sm.q12_pins);
rows=structRows(rm.mapping); assert(numel(rows)==12);
```
After:
```matlab
schemaGate(pub,stage,'history_prior',hp.history,'identity',53,root);
schemaGate(pub,stage,'history_originals',hp.originals,'identity',12,root);
schemaGate(pub,stage,'history_markers',hp.historical_markers,'identity',3,root);
schemaGate(pub,stage,'history_outer_raw',hp.raw_outer_inventory,'identity',7,root);
schemaGate(pub,stage,'history_stage_members',hp.stage_zip_members,'zipmember',19,'');
p.prior=verifyIDs(pub,hp.history); p.originals=pinRows(pub,root,sm.r2_originals,'pin_crc'); verifyIDs(pub,hp.originals);
p.q12=pinRows(pub,root,sm.q12_pins,'pin_sha');
rows=schemaGate(pub,stage,'recovery_mapping',rm.mapping,'mapping',12,root);
```
### 12
Before:
```matlab
verifyIDs(pub,ft.terminal); verifyIDs(pub,ft.archive); verifyIDs(pub,ft.sidecar); verifyIDs(pub,ft.packaging_log);
verifyIDs(pub,ft.recovery_disposition); verifyIDs(pub,ft.fixture_disposition);
for n={'recovery_archive','recovery_sidecar','fixture_archive','fixture_sidecar','recovery_manifest','fixture_receipt','publication_log'}
 verifyIDs(pub,ot.(n{1}));
end
```
After:
```matlab
fn={'terminal','archive','sidecar','packaging_log','recovery_disposition','fixture_disposition'};
on={'recovery_archive','recovery_sidecar','fixture_archive','fixture_sidecar','recovery_manifest','fixture_receipt','publication_log'};
fi=cellfun(@(n)ft.(n),fn,'UniformOutput',false); oi=cellfun(@(n)ot.(n),on,'UniformOutput',false);
schemaGate(pub,stage,'history_final_identities',fi,'identity',6,root);
schemaGate(pub,stage,'history_outer_identities',oi,'identity',7,root);
verifyIDs(pub,fi); verifyIDs(pub,oi);
```
### 13
Before:
```matlab
p.original_outer_inventory=verifyIDs(pub,hp.raw_outer_inventory); opt=hp.observed_outer_siblings;
if isstruct(opt), opt=num2cell(opt); end
```
After:
```matlab
p.original_outer_inventory=verifyIDs(pub,hp.raw_outer_inventory); opt=hp.observed_outer_siblings;
schemaGate(pub,stage,'history_optional_siblings',opt,'optional',7,root);
if isstruct(opt), opt=num2cell(opt); end
```
### 14
Before:
```matlab
 elseif isfield(v,'identity'), verifyIDs(pub,v.identity);
 elseif isfield(v,'members'), verifyIDs(pub,v.members);
```
After:
```matlab
 elseif strcmp(v.classification,'MANUAL_TRANSPORT_NOT_RUNTIME_PUBLICATION'), verifyIDs(pub,v.identity);
```
### 15
Before:
```matlab
if consumed, expected{end+1}=['CONSUMED_FAST_Q5A_R1_' head '.marker']; end
```
After:
```matlab
if consumed, expected{end+1}=['CONSUMED_FAST_Q5A_R2_' head '.marker']; end
```
### 16
Before:
```matlab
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
After:
```matlab
% Both retired authorizations must stay absent, never fabricate consumed markers.
for k=1:2
 retired=fullfile(folder,sm.retired_authorizations(k).marker);
 assert(~isfile(retired)&&~isfolder(retired),'FASTQ5:RetiredMarker','Unexpected retired marker');
end
p.retired_markers_absent=true;
p.q5a_stop=stopProof(pub,root,sm.stop_pins,sm.stop_base,sm.stop_verify_raw_indices,21,8,sm.retired_authorizations(1));
p.q5a_r1_stop=stopProof(pub,root,sm.r1_stop_pins,sm.r1_stop_base,sm.r1_stop_verify_raw_indices,20,7,sm.retired_authorizations(2));
p.q5a_stop_status='STOP_NOT_INVOKED'; p.q5a_r1_stop_status='STOP_NOT_INVOKED';
```
### 17
Before:
```matlab
function q=pinRows(pub,root,pins)
pins=structRows(pins); q=cell(numel(pins),1);
```
After:
```matlab
function q=pinRows(pub,root,pins,kind)
pins=checkedRows(pins,kind,numel(pins),root); q=cell(numel(pins),1);
```
### 18
Before:
```matlab
p=structRows(p); q=cell(numel(p),1);
```
After:
```matlab
p=checkedRows(p,'identity',numel(p),'D:\dktn'); q=cell(numel(p),1);
```
### 19
Before:
```matlab
function q=sourceProof(pub,repo,head,mainHead,manifestSHA)
```
After:
```matlab
function q=sourceProof(pub,repo,head,mainHead,manifestSHA,stage)
if nargin<6, stage=''; end
```
### 20
Before:
```matlab
61b876a74f3040a23522bf36f3dc8d96777270c9
```
After:
```matlab
95ac7e3fbd719af3a424c6b1fc898d3285c57104
```
### 21
Before:
```matlab
GO ONLY SA_T004_FAST_Q5A_R1_GO
```
After:
```matlab
GO ONLY SA_T004_FAST_Q5A_R2_GO
```
### 22
Before:
```matlab
m=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_R1_MANIFEST.json')); assert(strcmp(m.sha256,manifestSHA));
```
After:
```matlab
r1Manifest=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_R1_MANIFEST.json')); assert(strcmp(r1Manifest.sha256,'1cad85cec45b83ddd7758c70a0b4a14f0fda82d37fae22337789feb7ba6ff8bd'));
m=pub('hash',fullfile(repo,'Results','T004','FAST_A','FAST_Q5A_R2_MANIFEST.json')); assert(strcmp(m.sha256,manifestSHA));
```
### 23
Before:
```matlab
strcmp(sm.parent,'5fa7079c9618b90f4598bcf524ff540f2bbb9dc4')&&strcmp(sm.proposed_token,'SA_T004_FAST_Q5A_R1_GO')
```
After:
```matlab
strcmp(sm.parent,'b907c4ea08fbb829bf95703b8c6c676dcec360c5')&&strcmp(sm.proposed_token,'SA_T004_FAST_Q5A_R2_GO')
```
### 24
Before:
```matlab
paths=cellstr(splitlines(string(git(repo,'ls-files'))));
```
After:
```matlab
manifestAudit(pub,stage,sm,repo);
paths=cellstr(splitlines(string(git(repo,'ls-files'))));
```
### 25
Before:
```matlab
p=paths{k}; f=fullfile(repo,strrep(p,'/','\')); a=pub('hash',f);
```
After:
```matlab
p=paths{k}; relativePath(p,repo); f=fullfile(repo,strrep(p,'/','\')); a=pub('hash',f);
```
### 26
Before:
```matlab
qrows=[qrows{:}]; old=structRows(sm.preserved); added=structRows(sm.added);
assert(numel(old)==110&&numel(added)==3&&numel(qrows)==110+numel(added)+1);
```
After:
```matlab
% Internally constructed qrows have identical explicit fields (not decoded).
qrows=[qrows{:}]; old=checkedRows(sm.preserved,'preserved',112,repo); added=checkedRows(sm.added,'payload',3,repo);
assert(numel(qrows)==116);
```
### 27
Before:
```matlab
e=old(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.blob)&&strcmp(git(repo,sprintf('rev-parse "%s:%s"',sm.parent,e.path)),e.blob));
```
After:
```matlab
e=old(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.blob)&&strcmp(git(repo,sprintf('rev-parse "%s:%s"',sm.parent,e.path)),e.blob));
 mode=git(repo,sprintf('ls-files --stage -- "%s"',e.path)); assert(startsWith(mode,[e.mode ' ' e.blob ' 0' char(9)]));
```
### 28
Before:
```matlab
q=struct('manifest',m,'original_q5a_manifest',oldManifest,'refs',refs,'rows',qrows,'contract',sm);
```
After:
```matlab
for k=1:numel(sm.changes)
 e=sm.changes(k); assert(strcmp(git(repo,sprintf('rev-parse "%s:%s"',sm.parent,e.path)),e.previous_blob));
 i=find(strcmp({qrows.path},e.path)); assert(isscalar(i));
 mode=git(repo,sprintf('ls-files --stage -- "%s"',e.path)); assert(startsWith(mode,[e.mode ' ' qrows(i).blob ' 0' char(9)]));
end
for k=1:22
 e=sm.parser_signatures(k); i=find(strcmp({qrows.path},e.path)); assert(isscalar(i)&&strcmp(qrows(i).blob,e.r2_blob));
end
q=struct('manifest',m,'original_q5a_manifest',oldManifest,'original_r1_manifest',r1Manifest,'refs',refs,'rows',qrows,'contract',sm);
```
### 29
Before:
```matlab
function a=structRows(x)
if iscell(x), a=[x{:}]; else, a=x; end
assert(isstruct(a));
end
```
After:
```matlab
function p=stopProof(pub,root,pins,base,indices,nRaw,nVerify,retired)
assert(numel(pins)==nRaw+nVerify);
p=pinRows(pub,root,pins,'pin_bytes');
for k=1:nVerify
 a=p{indices(k)}; b=p{nRaw+k};
 assert(a.bytes==b.bytes&&a.crc32==b.crc32&&strcmp(a.sha256,b.sha256),'FASTQ5:STOPCopy','STOP verification copy changed');
end
d=fullfile(root,base);
st=pub('readjson',fullfile(d,'stage','terminal.json')); fd=pub('readjson',fullfile(d,'FAST_Q5A_final_disposition.json')); lr=pub('readjson',fullfile(d,'LAUNCHER_RETURN.json'));
assert(strcmp(st.status,'STOP_NOT_INVOKED')&&strcmp(st.head,retired.head)&&strcmp(st.main,retired.main)&&strcmp(st.token,retired.token)&&st.pid==retired.pid&&~st.consumed&&~st.marker_present&&~st.function_called&&~st.function_returned&&st.retry_count==0);
assert(strcmp(fd.status,st.status)&&strcmp(lr.status,st.status)&&lr.entry_called&&lr.entry_returned&&~fd.consumed&&lr.retry_count==0);
end
function a=schemaGate(pub,stage,label,x,kind,n,root)
% Diagnostic receipts remain separate from deterministic pre/post equality objects.
if isempty(stage), a=checkedRows(x,kind,n,root); return; end
q=struct('collection',label,'expected_kind',kind,'expected_count',n,'expected_fields',{schemaFields(kind)},'expected_shape','scalar or vector of scalar rows; optional union is discriminated','actual_class',class(x),'actual_size',size(x),'actual_count',numel(x),'actual_rows',{{}},'status','FAIL','failure_detail','');
try
 q.actual_rows=describeRows(x); a=checkedRows(x,kind,n,root); q.status='PASS';
catch E
 q.failure_detail=E.message; q.failure_id=E.identifier;
end
pub('json',fullfile(stage,['schema_' label '.json']),q);
assert(strcmp(q.status,'PASS'),'FASTQ5:Schema','%s: %s',label,q.failure_detail);
end
function d=describeRows(x)
d={}; keys={};
if ~(isstruct(x)||iscell(x)), return; end
for k=1:numel(x)
 if iscell(x), v=x{k}; else, v=x(k); end
 if isstruct(v)&&isscalar(v)
  f=sort(fieldnames(v)); types=cell(size(f)); shapes=cell(size(f));
  for j=1:numel(f), z=v.(f{j}); types{j}=class(z); shapes{j}=size(z); end
 else, f={}; types={class(v)}; shapes={size(v)}; end
 key=jsonencode({f,types,cellfun(@(z)numel(z),shapes)});
 ix=find(strcmp(keys,key));
 if isempty(ix), keys{end+1}=key; d{end+1}=struct('fields',{f},'types',{types},'first_shape',{shapes},'count',1,'first_index',k);
 else, d{ix}.count=d{ix}.count+1; end
end
end
function f=schemaFields(kind)
switch kind
 case 'preserved', f={'path','blob','mode'};
 case 'payload', f={'path','blob','sha256','bytes'};
 case 'change', f={'path','previous_blob','mode'};
 case 'pin_bytes', f={'path','bytes','sha256'};
 case 'pin_crc', f={'path','bytes','sha256','crc32'};
 case 'pin_sha', f={'path','sha256'};
 case 'identity', f={'path','bytes','sha256','crc32','mtime'};
 case 'mapping', f={'original_relative','original','copy'};
 case 'zipmember', f={'name','bytes','sha256','crc32'};
 case 'optional', f={'path','classification','identity (manual transport only)'};
 case 'signature', f={'index','name','path','base_blob','signature','old_nargin','nargin','r1_blob','r2_blob'};
 case 'retired', f={'token','status','head','main','pid','marker'};
 case 'dependency', f={'version','platform','matlab','release','asset_api','download','asset_id','bytes','sha256','digest_provenance','license','compatibility','docs','no_auto_install','global_path_change'};
 case 'textvector', f={'char row'};
 case 'intvector', f={'finite integer double'};
 otherwise, error('FASTQ5:SchemaKind','Unknown schema %s',kind);
end
end
function a=checkedRows(x,kind,n,root)
assert(numel(x)==n&&(isvector(x)||isscalar(x))&&n>0,'FASTQ5:SchemaShape','%s expected vector count %d, actual %s %s',kind,n,class(x),mat2str(size(x)));
if strcmp(kind,'intvector')
 assert(isa(x,'double')&&isreal(x)&&all(isfinite(x(:)))&&all(x(:)==fix(x(:))),'FASTQ5:SchemaType','Expected integer vector');
 a=x; return
end
if strcmp(kind,'textvector')
 assert(iscell(x),'FASTQ5:SchemaType','Expected text cell vector');
 for k=1:n, textScalar(x{k}); end
 assert(numel(unique(x(:)))==n,'FASTQ5:SchemaDuplicate','Duplicate text row'); a=x; return
end
assert(isstruct(x)||iscell(x),'FASTQ5:SchemaType','%s expected scalar structs',kind);
a=[]; paths=cell(n,1); optional=strcmp(kind,'optional'); manual=0;
for k=1:n
 try
  if iscell(x), v=x{k}; else, v=x(k); end
  assert(isstruct(v)&&isscalar(v),'FASTQ5:SchemaRow','Expected scalar structure');
  fields=schemaFields(kind);
  if optional
   assert(isfield(v,'classification')); textScalar(v.classification);
   if strcmp(v.classification,'ABSENT'), fields={'path','classification'};
   elseif strcmp(v.classification,'MANUAL_TRANSPORT_NOT_RUNTIME_PUBLICATION'), fields={'path','classification','identity'}; manual=manual+1;
   else, error('FASTQ5:SchemaVariant','Unexpected optional classification'); end
  end
  assert(isequal(sort(fieldnames(v)),sort(fields(:))),'FASTQ5:SchemaFields','Expected {%s}; actual {%s}',strjoin(fields,','),strjoin(fieldnames(v),','));
  for j=1:numel(fields)
   key=fields{j}; z=v.(key);
   switch key
    case {'bytes','crc32','asset_id','index','pid'}, integer(z,0,flintmax); if strcmp(key,'crc32'), integer(z,0,2^32-1); end
    case {'nargin','old_nargin'}, integer(z,-100,100);
    case 'mtime', assert(isa(z,'double')&&isscalar(z)&&isreal(z)&&isfinite(z)&&z>0);
    case 'sha256', hashText(z,64);
    case {'blob','base_blob','r1_blob','r2_blob','previous_blob','head','main'}, hashText(z,40);
    case {'no_auto_install','global_path_change'}, assert(islogical(z)&&isscalar(z));
    case {'original','copy','identity'}, checkedRows(z,'identity',1,root);
    otherwise, textScalar(z);
   end
  end
  if isfield(v,'path')
   if any(strcmp(kind,{'identity','optional'})), absolutePath(v.path,root);
   else, relativePath(v.path,root); end
   paths{k}=lower(strrep(v.path,'/','\'));
  elseif strcmp(kind,'mapping')
   relativePath(v.original_relative,root);
   assert(strcmpi(v.original.path,fullfile(root,v.original_relative)));
   paths{k}=lower(v.original_relative);
  elseif strcmp(kind,'zipmember'), relativePath(v.name,''); paths{k}=lower(v.name);
  elseif strcmp(kind,'retired'), relativePath(v.marker,''); paths{k}=lower(v.marker);
  end
  if isfield(v,'mode'), assert(strcmp(v.mode,'100644')||strcmp(v.mode,'100755')); end
  if optional
   if isfield(v,'identity'), assert(strcmp(v.path,v.identity.path)); end
  else
   % Assign only after exact validation. Never concatenate externally decoded cells.
   if k==1, a=repmat(v,1,n); else, a(k)=orderfields(v,a(1)); end
  end
 catch E
  error('FASTQ5:SchemaRow','%s row %d: %s',kind,k,E.message);
 end
end
if ~all(cellfun(@isempty,paths)), assert(all(~cellfun(@isempty,paths))&&numel(unique(paths))==n,'FASTQ5:SchemaDuplicate','Duplicate or empty path in %s',kind); end
if optional, assert(manual==1&&n==7,'FASTQ5:SchemaVariant','Expected one manual transport and six ABSENT'); a=x; end
end
function textScalar(x)
assert(ischar(x)&&isrow(x)&&~isempty(x)&&~any(double(x)<32),'FASTQ5:SchemaText','Expected nonempty scalar character row');
end
function hashText(x,n)
textScalar(x); assert(numel(x)==n&&~isempty(regexp(x,'^[0-9a-f]+$','once')),'FASTQ5:SchemaHash','Invalid hash format');
end
function integer(x,lo,hi)
assert(isa(x,'double')&&isreal(x)&&isscalar(x)&&isfinite(x)&&x==fix(x)&&x>=lo&&x<=hi,'FASTQ5:SchemaInteger','Invalid bounded integer');
end
function relativePath(p,root)
textScalar(p); s=strrep(p,'\','/');
assert(~startsWith(s,'/')&&~contains(s,':')&&~contains(s,'"')&&~any(ismember(strsplit(s,'/'),{'','.','..'})),'FASTQ5:SchemaPath','Unsafe relative path %s',p);
if ~isempty(root), f=fullfile(root,strrep(s,'/','\')); absolutePath(f,root); end
end
function absolutePath(p,root)
textScalar(p); assert(~isempty(root)&&startsWith(lower(p),[lower(root) '\'])&&strcmpi(canonical(p),p)&&~contains(p,'"'),'FASTQ5:SchemaPath','Path not canonical/contained: %s',p);
end
function manifestAudit(pub,stage,sm,repo)
root='D:\dktn\Results\T004';
spec={'preserved','preserved',112,repo;'added','payload',3,repo;'changes','change',2,repo;'fast_pub_pins','pin_bytes',14,root;'r2_originals','pin_crc',12,root;'q12_pins','pin_sha',14,root;'closed_markers','textvector',4,'';'parser_names','textvector',22,'';'parser_arities','intvector',22,'';'parser_signatures','signature',22,repo;'stop_pins','pin_bytes',29,root;'stop_verify_raw_indices','intvector',8,'';'r1_stop_pins','pin_bytes',27,root;'r1_stop_verify_raw_indices','intvector',7,'';'excluded_pids','intvector',8,'';'retired_authorizations','retired',2,''};
for k=1:size(spec,1)
 name=spec{k,1};
 if ~isfield(sm,name)
  q=struct('collection',name,'expected_kind',spec{k,2},'expected_count',spec{k,3},'actual_count',0,'status','FAIL','failure_detail','Missing manifest collection');
  if ~isempty(stage), pub('json',fullfile(stage,['schema_manifest_' name '.json']),q); end
  error('FASTQ5:SchemaMissing','Missing manifest collection %s',name);
 end
 schemaGate(pub,stage,['manifest_' name],sm.(name),spec{k,2},spec{k,3},spec{k,4});
end
q=struct('collection','manifest_cross','expected','116 total, 112 preserved, 3 payloads, 2 change rows; exact parser vector and STOP copy indices; distinct tokens','status','FAIL','failure_detail','');
try
 q.actual_count=sm.final_tree_count; q.actual_arities=sm.parser_arities; q.actual_stop_indices=sm.stop_verify_raw_indices; q.actual_r1_indices=sm.r1_stop_verify_raw_indices;
 assert(sm.final_tree_count==116&&sm.stop_original_count==21&&sm.stop_verify_count==8&&sm.r1_stop_original_count==20&&sm.r1_stop_verify_count==7);
 assert(strcmp(sm.backend,'N0_FAST_A_AD_SQP_V1')&&strcmp(sm.mode,'ZERO')&&sm.T==5&&sm.ticks==100&&sm.substeps==500&&sm.early_ticks==20&&sm.early_substeps==100);
 assert(isequal(sm.parser_arities(:).',[9,3,-2,3,2,4,5,9,1,0,0,5,5,1,5,2,1,1,3,-3,3,-2]));
 assert(isequal(sm.excluded_pids(:).',[23672 9880 13616 4520 21964 22908 6392 19732]));
 assert(isequal([sm.parser_signatures.index],1:22)&&isequal({sm.parser_signatures.name},sm.parser_names(:).')&&isequal([sm.parser_signatures.nargin],sm.parser_arities(:).'));
 assert(numel(unique([{sm.preserved.path},{sm.added.path},{sm.self_excluded}]))==116);
 assert(all(ismember({sm.changes.path},{sm.added.path})));
 assert(isequal({sm.retired_authorizations.token},{'SA_T004_FAST_Q5A_GO','SA_T004_FAST_Q5A_R1_GO'})&&all(strcmp({sm.retired_authorizations.status},'CLOSED_UNCONSUMED_NO_REUSE')));
 assert(isequal([sm.retired_authorizations.pid],[6392 19732]));
 checkCopyIndices(sm.stop_pins,sm.stop_verify_raw_indices,21,8,sm.stop_base);
 checkCopyIndices(sm.r1_stop_pins,sm.r1_stop_verify_raw_indices,20,7,sm.r1_stop_base);
 q.status='PASS';
catch E, q.failure_detail=E.message; q.failure_id=E.identifier; end
if ~isempty(stage), pub('json',fullfile(stage,'schema_manifest_cross.json'),q); end
assert(strcmp(q.status,'PASS'),'FASTQ5:SchemaCross','%s',q.failure_detail);
end
function checkCopyIndices(p,idx,n,m,base)
assert(numel(idx)==m&&all(idx>=1&idx<=n)&&numel(unique(idx))==m&&numel(p)==n+m);
for k=1:m
 a=p(idx(k)); b=p(n+k);
 assert(startsWith(a.path,[base '\'])&&startsWith(b.path,[base '\']));
 prefix=[base '\']; suffix=a.path(numel(prefix)+1:end);
 if startsWith(suffix,'stage\'), expected=[prefix 'stage.zip.verify\' suffix(7:end)];
 elseif startsWith(suffix,'outer\'), expected=[prefix 'outer.zip.verify\' suffix(7:end)];
 else, error('FASTQ5:SchemaCopy','Not a nested raw path'); end
 assert(strcmp(b.path,expected)&&a.bytes==b.bytes&&strcmp(a.sha256,b.sha256));
end
end
```
### 30
Before:
```matlab
rec.schema_pass=true;
```
After:
```matlab
sn=dir(fullfile(stage,'schema_*.json')); assert(numel(sn)==sm.schema_receipt_count&&sm.schema_receipt_count==29,'FASTQ5:SchemaReceipt','Incomplete schema receipt inventory');
 rec.schema_receipts=cell(numel(sn),1);
 for k=1:numel(sn)
  sr=pub('readjson',fullfile(stage,sn(k).name)); assert(strcmp(sr.status,'PASS'));
  rec.schema_receipts{k}=pub('hash',fullfile(stage,sn(k).name));
 end
 rec.schema_pass=true;
```
### 31
Before:
```matlab
resources(root); assert(isequaln(historyProof(pub,root,sm,head,false),rec.history_pre)); checkRefs(repo,head,mainHead); clean(session());
```
After:
```matlab
resources(root); assert(isequaln(historyProof(pub,root,sm,head,false),rec.history_pre)); checkRefs(repo,head,mainHead); clean(session());
  assert(rec.schema_pass&&rec.parser_pass_count==22); verifyIDs(pub,rec.schema_receipts);
```
### 32
Before:
```matlab
rows=schemaGate(pub,stage,'recovery_mapping',rm.mapping,'mapping',12,root);
```
After:
```matlab
rows=schemaGate(pub,stage,'recovery_mapping',rm.mapping,'mapping',12,root);
copyPaths=cell(12,1);
for k=1:12, copyPaths{k}=rows(k).copy.path; absolutePath(copyPaths{k},fullfile(b,'recovery')); end
assert(numel(unique(lower(string(copyPaths))))==12,'FASTQ5:SchemaDuplicate','Duplicate recovered copy path');
```
### 33
Before:
```matlab
if isfield(rec,'case_terminal'), verifyIDs(pub,rec.case_terminal); end
```
After:
```matlab
if isfield(rec,'case_terminal'), verifyIDs(pub,rec.case_terminal); end
 if isfield(rec,'schema_receipts'), verifyIDs(pub,rec.schema_receipts); end
```

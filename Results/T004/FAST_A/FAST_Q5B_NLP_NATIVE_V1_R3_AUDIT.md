# R3 infrastructure audit — source-only
Section63, Rules v1.5. Parent 27bcc301306c739b820d8e043ab08e3ad59980da; main 8912c246c66e10bc2646cd5fd24f3d10abf58d31. Original R2 ZIP 1620334 bytes SHA256 3a3b7ab955dd735471bba3b4b53983ecf5f732046d99b21966b8494778a104ad; 172 entries/167 regular; CRC valid; 11/11 pre/post pairs byte identical; 15 pinned receipts match; nested stage72/outer4 raw and verify exact. R2 NATIVE_STOP_PARTIAL, actual decoder receipt absent, zero native construction/invocation/scientific calls. Historical parser31 recorded; inherited 20+8+9. No actual decoder PASS.

## Finding matrix
|Classification|Exact old evidence/source|Correction and exact R3 source|Regression|Residual risk|
|---|---|---|---|---|
|CONFIRMED P1-R2-01|r2_qualify.m L33,42,44: D22 char rank3 -> uint16 still rank3; n0_fast_pub.m L44 ndims<=2; actual FASTPUB:Plain stack|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_typed.m:L1; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_decoder.m:L6: typed class/rank/shape/count/values; original decoder input unchanged, independent case receipts + index|D01-D24 including D22|MATLAB JSON dimension/readback not verified until Q0|
|CONFIRMED SOURCE P1-R2-02|r2_build.m L24-38 raw unsupported char/string/cell may itself violate publisher before rejection|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m:L3 typed supported envelope, bounded metadata otherwise, raw/normalized independent, preserve original rejection|I01-I05,J01-J07|Unknown objects/shape fail closed|
|CONFIRMED SOURCE P1-R2-02|r2_qualify.m L77-79 qualified receipt before warning gate|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_qualify.m:L51 publish only after all mandatory fixture checks|native fixture 0/1 once, synthetic schema only in Q0|Unknown warning/lastwarn HOLD; SA disposition required|
|LATENT P1-R2-02|v1_invoke.m L31-45 raw MAT before account/log; failure masks first; v1_ledger fatal latch precedes emit|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_invoke.m:L54; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_channel.m:L30; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_first.m:L1: independent once, retain first, separate secondary failures/metadata|F01-F03 and native controlled failure|Storage failure may prevent every persistent receipt|
|LATENT RESOURCE|r2_offline_run.m boundedRaw temp and final coexistence not reserved explicitly|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_io.m:L12 whos bound/2x reservation, typed readback; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_offline_entry.m:L72 +1MiB temp and 2x128KiB proof reserve|M01-M02,J07,L01-L02, archive|Serializer overhead, host memory/ZIP compression not hard proven|
|HOST_ONLY REGISTRATION|R2 stopped before build; no actual get_function/name/arity/is_equal result|Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_r3_build.m:L24: exact five CallbackInternal/name/arity/sparsity and raw typed metadata; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_entry.m:L117 read-only identities|I/S synthetic; future native 0/1|Actual generated Windows wrappers and return types unverified|
|HOST_ONLY PROJECTION/STATS|v1_invoke.m projected outputs, stats(1); CasADi MX stats forwarding|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_invoke.m:L11; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_invoke.m:L97 exact 8/6 symbolic cells and five finite return fields, omit lam_p; stats(1)==forwarded, exact 15 fields; ledger T=A+R and A=success+failed|S03-S11; native 0/1|Actual scalar/cell bindings, memory slot, exception status|
|HOST_ONLY WARNINGS/OWNERSHIP|ipopt_nlp.cpp L88-214 callbacks catch and return failure; frozen ledger latch|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_invoke.m:L112 no suppression or clearing, unknown warning HOLD, first fatal independent of secondary writes; qualify/worker original cleanup gates|F02; native controlled failure|Actual warning text/translation/ownership cleanup not proven|
|HOST_ONLY SCIENCE|n0_verify_solution strict c<=0 and positive flag, KKT/exact Hessian; zero R2 scientific calls|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_offline_run.m:L48 original numeric worker, guard/cache and verification unchanged|S07-S11 schema only; future A/B max1 B|No synthetic solver acceptance; no convergence claim|
|LATENT PUBLICATION|r2 entry terminal alone not acceptance, nested ZIP/cleanup and external return required|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_entry.m:L88; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m:L37 exact archive/return/launcher/PID/marker/head/manifest and linked receipts; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_offline_entry.m:L117 13 pre/post pairs|Q0 full ZIP/session/source/history; native inherits no replay|Host filesystem/ZIP/cleanup behavior may STOP|

## Pinned upstream and wrapper audit
CasADi 3.7.2 Windows64 MATLAB2018b archive release metadata 50817115 bytes SHA256 62c14a93949d907e4354c2a30741cfe03a64935b9fd88b2f14ef18edafefb28a. Download inaccessible in source environment; generated Windows wrapper content/actual return types not independently verified. Q0 rehashes ten pinned host files and extracts bounded signature lines read-only without invoking API/MEX: Function.m, Sparsity.m, Callback.m, DM.m, MX.m, nlpsol.m, CasadiMeta.m, has_nlpsol.m, SharedObject.m, casadiMEX.mexw64. Missing/ambiguous identity STOP; signature metadata not compatibility PASS.
- casadi.i (7be64320ce0266738fe8d26bcdda8126875db8f8) L166-173 mexPrintf, L964 bool, L1023 integer, L1069 double, L1330-1347 numeric/string vectors, L1367 generic cell, L1594 scalar string, L1717 dict: reject malformed class/shape rather than coerce.
- oracle_function.cpp L303-411 timing/L531-547 get_function; ipopt_nlp.cpp L88-214 callback null-output variants/exception catches. Original cache/ledger/guards and no-post-latch work retained.
- ipopt_interface.cpp L729-741 stats; mx_function.cpp L1506-1513 never_inline/L1833-1847 stats forwarding; function_internal.cpp L2968-2990 fields; timing.cpp L35-55. Actual memory slot and 15 stats fields need native qualification; no infer or zero-fill unknown fields.
- Unknown actual warning or unexpected controlled failure behavior remains HOLD; no policy weakening.

## Producer-consumer crosswalk
|Producer|Contract|Consumer/admission|Bounds/failure|
|---|---|---|---|
|decoder cases/raw inventory|typed class/rank/shape/count, column-major char uint16, numeric bit bytes, recursive bounded cell/string|original decoder input; unpack and compare exact recipe/class/shape/value; independently hash every case|64KiB each; unsupported diagnostic explicitly incomplete, never positive|
|normalized inventory|plain valid flag, names and reasons|raw readback, build strict five named callbacks, Q0 I readback|64KiB; preserve primary if evidence write fails|
|registration/projection|plain scalar fields, typed raw diagnostics and exact link|named CallbackInternal/type/arity/sparsity; 8/6 MX inputs/outputs; five projected numeric fields|64KiB; mismatch STOP before solve|
|intent/fatal/ledger/account|finite real counts/times; lower g -inf represented by explicit label in JSON; no fabricated status|frozen reconcile, schema stats/ledger, qualification and postB|64KiB; latch before I/O, independent publication|
|typed MAT return/candidate/KKT|exact class/shape/value, rejected diagnostic nonfinite allowed only in MAT; accepted returns finite|load payload and compare; schema/strict verifier|1MiB, reserve temp coexistence 1MiB; no overwrite|
|native transcript|UTF-8 exact log, overflow byte length/hash only|strict warning classification + qualification|2MiB, overflow HOLD|
|Q0 synthetic S/M/F|explicit SYNTHETIC_SCHEMA_FIXTURE; typed input MAT, deterministic faults|Q0 verify exact 56 IDs/receipts; no solver claim|same production I/O caps; no API calls|
|source/history/dependency/session/markers/parser|plain identity structs, byte count/CRC/SHA, exact canonical paths|pre/post source/history, R1 restore, pinned old markers, Q0 gate|source1MiB/dependency2MiB/history128KiB/session2MiB|
|terminal/disposition/return/launcher|plain status, first/secondary error, actual counts, linked identities|nested ZIP and session/source postproof; separate external Q0 and launcher return; native verifyAdmission|terminal256KiB, raw64MiB, worker44MiB, archive512MiB; fail closed|
|frozen publisher JSON/bytes/archive|plain finite real numeric <=2D, safe integer, no sparse/complex/missing/objects; uint8 bytes, immutable new target/.partial|readjson value semantics only, typed envelope exact reconstruction; archive manifest CRC/SHA/extracted identities|publisher unchanged; preserve partial; no retry|
|historical receipts|exact bytes/identity, negative terminal status retained|15 R2 pins + prior historical pre/post proof; old marker list|read-only no replay|

## Exact producer/consumer callsite index
Generated from the exact additive source; includes historical reads and failure branches. This is static source inspection, not actual execution coverage.

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_typed.m


### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_decoder.m
- L11: `rows{k}=emit(sprintf('decoder_%02d.json',k),row);`
- L14: `id=emit('fixture_decoder_regression.json',struct('source',source,'matrix',double(M),'ids',{ids},'results',{rows},'count',24,'schema','R3_DECODER_V1'));`
- L18: `assert(isequaln(pub('hash',id.path),id)); d=pub('readjson',id.path);`
- L23: `link=rows{k}; assert(strcmpi(link.path,fullfile(fileparts(id.path),sprintf('decoder_%02d.json',k)))&&isequaln(pub('hash',link.path),link));`
- L24: `row=pub('readjson',link.path); x=n0_fast_nlp_native_v1_r3_typed('unpack',row.input);`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_io.m
- L10: `b=unicode2native([jsonencode(obj,'PrettyPrint',true) newline],'UTF-8'); assert(numel(b)<=cap,'R3:JSONBound','Receipt exceeds cap');`
- L11: `id=pub('json',dst,obj); assert(id.bytes<=cap&&isequaln(pub('hash',dst),id));`
- L18: `save(tmp,'payload','-v7'); a=pub('hash',tmp); assert(a.bytes<=cap,'R3:MATBound','MAT exceeds cap');`
- L19: `v=load(tmp,'payload'); assert(isequaln(v.payload,payload),'R3:MATReadback','MAT mismatch');`
- L20: `fid=fopen(tmp,'rb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); [bytes,k]=fread(fid,a.bytes,'*uint8'); [~,er]=ferror(fid); assert(k==a.bytes&&er==0); clear own`
- L21: `id=pub('bytes',dst,bytes); assert(id.bytes==a.bytes&&id.crc32==a.crc32&&strcmp(id.sha256,a.sha256)); v=load(dst,'payload'); assert(isequaln(v.payload,payload)); delete(tmp);`
- L29: `room(stage,cap); id=pub('bytes',dst,b); assert(id.bytes==numel(b)&&isequaln(pub('hash',dst),id));`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_first.m
- L6: `out.receipt=emit(name,row); out.written=true;`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m
- L9: `assert(d.complete); ri=emit([prefix '_inventory_raw.json'],raw);`
- L10: `checkRaw(ri,actual,true); ni=emit([prefix '_inventory_normalized.json'],v);`
- L11: `nv=n0_fast_pub('readjson',ni.path); assert(isequaln(n0_fast_pub('hash',ni.path),ni)&&nv.valid);`
- L16: `try, ri=emit([prefix '_inventory_raw.json'],raw); checkRaw(ri,actual,d.complete); catch W, n0_fast_nlp_native_v1_r3_first(emit,[prefix '_inventory_raw_failure.json'],primary,W.identifier); end`
- L17: `try, emit([prefix '_inventory_normalized.json'],v); catch W, n0_fast_nlp_native_v1_r3_first(emit,[prefix '_inventory_normalized_failure.json'],primary,W.identifier); end`
- L51: `assert(isequaln(n0_fast_pub('hash',id.path),id)); r=n0_fast_pub('readjson',id.path);`

### Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_r3_build.m
- L28: `phase='named_registration'; requested=names{k}; emit(sprintf('%s_registration_intent_%d.json',prefix,k),struct('requested',requested,'attempt',1)); f=solver.get_function(names{k}); cb=owners{k};`
- L49: `try, emit(sprintf('%s_registration_%d.json',prefix,k),row); catch W, n0_fast_nlp_native_v1_r3_first(emit,sprintf('%s_registration_%d_failure.json',prefix,k),primary,W.identifier); end`
- L54: `id=emit(sprintf('%s_registration_%d.json',prefix,k),row);`
- L55: `zrow=n0_fast_pub('readjson',id.path);`
- L56: `assert(zrow.pass&&isequaln(n0_fast_pub('hash',id.path),id));`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_invoke.m
- L23: `try, emit([prefix '_projection_names.json'],row); catch W, n0_fast_nlp_native_v1_r3_first(emit,[prefix '_projection_names_failure.json'],primary,W.identifier); end`
- L26: `emit([prefix '_projection_names.json'],row);`
- L29: `emit([prefix '_projection_inputs.json'],struct('class',class(args),'shape',size(args),'count',numel(args)));`
- L32: `emit([prefix '_projection_outputs.json'],struct('class',class(allout),'shape',size(allout),'count',numel(allout)));`
- L38: `emit([prefix '_projection.json'],struct('input_names',{inNames},'output_names',{outNames(1:5)},'omitted_output','lam_p','native_memory_index',1,'construction_s',projection_s,'regularity_check',true,'numeric_calls',0));`
- L39: `emit([prefix '_intent.json'],struct('attempt',1,'z',z,'p',p,'lbx',lb,'ubx',ub,'lbg','NEGATIVE_INFINITY','ubg',ubg,'lam_x0',zeros(size(z)),'lam_g0',zeros(size(ubg))));`
- L54: `[values,errors,first]=channel.collect({@()raw([prefix '_return.mat'],result),@()publishAccount(ledger,stats,emit,prefix),@()logwrite([prefix '_native.log'],transcript)});`
- L62: `try, ss=statsSummary(stats); catch ME, metadata_error_id=ME.identifier; end`
- L63: `try, tm=transcriptMeta(transcript); catch ME, metadata_error_id=[metadata_error_id ' ' ME.identifier]; end`
- L74: `try, result.diagnostic_classification=diagnostics(transcript,w,wi,ledger,prefix); emit([prefix '_diagnostics.json'],result.diagnostic_classification); catch E`
- L86: `result.final_ledger=emit([prefix '_ledger_final.json'],ledger.snapshot());`
- L125: `a=struct('ok',ok,'account',account,'receipt',emit([prefix '_account.json'],account));`
- L127: `function v=statsSummary(s)`
- L140: `function v=transcriptMeta(s)`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_history.m
- L22: `a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;`
- L24: `t=pub('readjson',ids{2}.path); launch=pub('readjson',ids{1}.path);`
- L29: `err=pub('readjson',ids{3}.path); assert(strcmp(err.id,'FASTPUB:Plain')&&contains(err.message,'Unsupported numeric'));`
- L30: `sg=pub('readjson',ids{9}.path); ig=pub('readjson',ids{10}.path); pc=pub('readjson',ids{11}.path);`
- L32: `marker=t.marker; assert(strcmpi(marker.path,fullfile(root,'FAST_A','CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R2_27bcc301306c739b820d8e043ab08e3ad59980da.marker'))&&isequaln(marker,pub('readjson',ids{6}.path)));`
- L38: `assert(isequaln(pub('hash',pre{k}.path),pre{k})&&isequaln(pub('hash',post{k}.path),post{k}));`
- L42: `marks=pub('readjson',ids{8}.path); if isstruct(marks), marks=num2cell(marks); end; marks=marks(:); assert(numel(marks)==13);`
- L45: `a=marks{k}; assert(strcmpi(fileparts(a.path),folder)&&isequaln(pub('hash',a.path),a)&&a.bytes==0&&a.crc32==0&&strcmp(a.sha256,'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'));`
- L51: `a=pub('hash',[d '.zip']); assert(a.bytes==transport.bytes&&strcmp(a.sha256,transport.sha256)); transport.host_identity=a;`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_channel.m
- L8: `function id=emit(name,obj)`
- L27: `function id=raw(name,obj), matAttempts=matAttempts+1; assert(matAttempts<=11,'R3:MATCount','Typed MAT attempt cap'); id=n0_fast_nlp_native_v1_r3_io('mat',pub,stage,name,obj); end`
- L28: `function id=logwrite(name,obj), logAttempts=logAttempts+1; assert(logAttempts<=3,'R3:LogCount','Log attempt cap'); id=n0_fast_nlp_native_v1_r3_io('log',pub,stage,name,obj); end`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_qualify.m
- L8: `proof.direct=true; proof.direct_receipt=emit('fixture_direct_inherited.json',struct('source',history.direct,'count',20,'pass',true,'actual_replayed',0,'original_head',history.head));`
- L11: `proof.inherited=emit('fixture_r1_inherited.json',struct('inventory',history.inventory,'session',history.session,'inventory_count',8,'session_count',9,'actual_replayed',0,'pass',true));`
- L15: `proof.q0=emit('fixture_q0_inherited.json',struct('source',history.q0.result,'archive',history.q0.archive,'marker',history.q0.marker,'decoder',history.q0.decoder,'count',24,'actual_replayed',0,'pass',true));`
- L24: `emit([prefix '_build_intent.json'],struct('attempt',1,'controlled_failure',logical(fail)));`
- L27: `emit([prefix '_build_done.json'],struct('registration',{registration},'options',options,'build_s',toc(bt)));`
- L35: `emit([prefix '_ownership_cleared.json'],struct('solver_cleared_before_owners',true,'unload_verified',false));`
- L51: `emit([prefix '_qualified.json'],struct('pass',true,'guard_work',count,'ledger',L.snapshot(),'return_raw',r.raw,'account',r.account_receipt,'log',r.transcript));`
- L60: `proof.receipt=emit('qualification_done.json',proof);`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_offline_run.m
- L7: `emit('graph_build_intent.json',struct('attempt',1));`
- L9: `assert(strcmp(g.id,'N0_FAST_A_AD_SQP_V1')); emit('graph_build_done.json',struct('backend',g.id,'build_s',g.build_s));`
- L14: `emit(['init_' id '_graph_intent.json'],struct('attempt',1,'z',z,'context',api.context));`
- L16: `rid=raw(['init_' id '_graph.mat'],q); emit(['init_' id '_graph_done.json'],struct('raw',rid,'cache',api.stats()));`
- L17: `emit(['init_' id '_scalar_intent.json'],struct('attempt',1,'z',z));`
- L20: `sid=raw(['init_' id '_scalar.mat'],struct('prediction',pred,'terms',terms,'c',cs,'errors',errors,'z',z));`
- L23: `emit(['init_' id '_scalar_done.json'],struct('raw',sid,'pass',pass,'errors',errors,'strict_feasible',feasible,'scalar_s',scalar_s));`
- L24: `emit(['case_' id '_setup_done.json'],struct('pass',pass,'elapsed_s',toc(t),'bit_exact',true));`
- L39: `emit('solver_B_build_intent.json',struct('attempt',1)); t=tic;`
- L42: `emit('solver_B_build_done.json',struct('registration',{registration},'options',options,'hessian_build_s',hbuild,'solver_build_s',toc(t)));`
- L46: `emit('solver_B_ownership_cleared.json',struct('solver_cleared_before_owners',true,'unload_verified',false));`
- L58: `out.solver_exception=raw('solver_B_exception.mat',struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack));`
- L62: `try, emit('case_B_partial_ledger.json',L.snapshot()); catch W, n0_fast_nlp_native_v1_r3_first(emit,'case_B_partial_publication_failure.json',E,struct('secondary',W.identifier,'ledger',L.snapshot())); end`
- L65: `v=L.snapshot(); out.final_ledger=emit('case_B_final_ledger.json',v);`
- L67: `out.case_B_done=emit('case_B_done.json',struct('pass',out.solver_accepted,'status',out.status,'ledger',out.final_ledger));`
- L74: `L.latch('CACHE_ACCOUNTING_MISMATCH',0); emit('solver_B_cache_hold.json',delta); return`
- L82: `emit('diagnostic_B_graph_intent.json',struct('attempt',1)); tt=tic;`
- L84: `gid=raw('diagnostic_B_graph.mat',qf); emit('diagnostic_B_graph_done.json',struct('raw',gid,'elapsed_s',toc(tt)));`
- L85: `L.checkLive(); emit('diagnostic_B_hessian_intent.json',struct('attempt',1)); tt=tic;`
- L87: `[d,details]=kkt(v,qf,HH); hid=raw('diagnostic_B_kkt.mat',details);`
- L88: `emit('diagnostic_B_hessian_done.json',struct('raw',hid,'elapsed_s',toc(tt),'diagnostic',d));`
- L91: `L.checkLive(); emit('verifier_B_intent.json',struct('attempt',1,'adapter_flag',1,'native_status',ss.return_status)); tt=tic;`
- L93: `vid=raw('verifier_B_result.mat',struct('verification',ver,'prediction',pa));`
- L94: `emit('verifier_B_done.json',struct('raw',vid,'accepted',ver.accepted,'status',ver.status,'elapsed_s',toc(tt)));`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_suite.m
- L16: `v=pub('readjson',rp); normv=pub('readjson',np); assert(normv.valid==(k==1));`
- L18: `record(prefix,struct('expected_error',want,'actual_error',got,'raw',pub('hash',rp),'normalized',pub('hash',np)));`
- L25: `p=reject(@()pub('json',fullfile(stage,g),x)); q=reject(@()emit(f,x));`
- L29: `prefix='Q0_J07'; x=repmat('x',1,65536); q=reject(@()emit([prefix '_overflow.json'],x)); assert(strcmp(q,'R3:JSONBound')&&~isfile(fullfile(stage,[prefix '_overflow.json']))); record(prefix,struct('error',q,'input_count',numel(x),'destination_absent',true));`
- L42: `sid=raw('Q0_schema_inputs.mat',struct('classification','SYNTHETIC_SCHEMA_FIXTURE','actions',{actions},'inputs',{vals},'expected',want));`
- L48: `id=raw('Q0_M01_typed.mat',v); w=load(id.path,'payload'); assert(isequaln(w.payload,v)&&isequal(typecast(w.payload.numeric,'uint64'),typecast(v.numeric,'uint64'))); record('Q0_M01',struct('typed',id,'bit_roundtrip',true));`
- L49: `x=zeros(1,130000); q=reject(@()raw('Q0_M02_overflow.mat',x)); assert(strcmp(q,'R3:MATBound')&&~isfile(fullfile(stage,'Q0_M02_overflow.mat'))&&~isfile(fullfile(stage,'Q0_M02_overflow.mat.work.mat'))); record('Q0_M02',struct('error',q,'destination_absent',true,'input_count',numel(x)));`
- L50: `id=logwrite('Q0_L01.log',sprintf('SYNTHETIC_SCHEMA_FIXTURE\n')); assert(strcmp(fileread(id.path),sprintf('SYNTHETIC_SCHEMA_FIXTURE\n'))); record('Q0_L01',struct('log',id));`
- L51: `x=repmat('x',1,2^21+1); q=reject(@()logwrite('Q0_L02.log',x)); assert(strcmp(q,'NATIVE:TranscriptBound')&&~isfile(fullfile(stage,'Q0_L02.log'))); ov=pub('readjson',fullfile(stage,'Q0_L02.log_overflow.json')); assert(ov.bytes==2^21+1&&~ov.full_transcript_published); record('Q0_L02',struct('error',q,'overflow',pub('hash',fullfile(stage,'Q0_L02.log_overflow.json'))));`
- L53: `id=emit('Q0_F01_existing.json',struct('classification','SYNTHETIC_SCHEMA_FIXTURE')); first=MException('Q0:Primary','Primary synthetic fault');`
- L55: `assert(strcmp(f.primary_id,'Q0:Primary')&&strcmp(f.secondary_id,'FASTPUB:Exists')&&~f.written&&isequaln(pub('hash',id.path),id)); record('Q0_F01',struct('first',f,'unchanged',id));`
- L56: `faultch=n0_fast_nlp_native_v1_r3_channel(pub,stage); id=emit('Q0_F02_fatal.json',struct('classification','SYNTHETIC_SCHEMA_FIXTURE'));`
- L58: `z=faultch.emit('Q0_F02_fatal.json',first); fault=faultch.fault(); assert(isempty(z)&&fault.present&&strcmp(fault.first.reason,'Q0:Primary')&&strcmp(fault.id,'FASTPUB:Exists')&&isequaln(pub('hash',id.path),id)); record('Q0_F02',struct('fault',fault,'unchanged',id,'secondary',pub('hash',fullfile(stage,'Q0_F02_fatal.json_publication_failure.json'))));`
- L61: `sentinel=raw('Q0_F03_raw.mat',struct('classification','SYNTHETIC_SCHEMA_FIXTURE'));`
- L62: `[values,errors,first]=ch.collect({@()raw('Q0_F03_raw.mat',struct('replacement_forbidden',true)),@()emit('Q0_F03_account.json',struct('classification','SYNTHETIC_SCHEMA_FIXTURE','not_solver_account',true)),@()logwrite('Q0_F03.log','SYNTHETIC_SCHEMA_FIXTURE')});`
- L63: `assert(~isempty(first)&&strcmp(first.identifier,'R3:MATExists')&&strcmp(first.identifier,errors{1}.id)&&isempty(values{1})&&isempty(errors{2})&&isempty(errors{3})&&isequaln(pub('hash',sentinel.path),sentinel)&&isequaln(pub('hash',values{2}.path),values{2})&&isequaln(pub('hash',values{3}.path),values{3}));`
- L67: `out.receipt=emit('Q0_SUITE.json',out);`
- L71: `link=emit([id '_result.json'],row);`
- L72: `v=pub('readjson',link.path); assert(v.pass&&strcmp(v.id,id)&&strcmp(v.classification,'SYNTHETIC_SCHEMA_FIXTURE')&&isequaln(pub('hash',link.path),link));`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_verify.m
- L2: `assert(isequaln(pub('hash',id.path),id)); v=pub('readjson',id.path);`
- L10: `a=rows{k}; assert(strcmpi(a.path,fullfile(fileparts(id.path),[ids{k} '_result.json']))&&isequaln(pub('hash',a.path),a));`
- L11: `q=pub('readjson',a.path); assert(q.pass&&strcmp(q.id,ids{k})&&strcmp(q.classification,'SYNTHETIC_SCHEMA_FIXTURE'));`
- L15: `raw=pub('readjson',q.raw.path); norm=pub('readjson',q.normalized.path); assert(norm.valid==(k==1));`
- L26: `x=load(q.typed_inputs.path,'payload'); assert(strcmp(x.payload.classification,'SYNTHETIC_SCHEMA_FIXTURE')&&isequal(x.payload.expected,w)&&strcmp(q.action,x.payload.actions{j}));`
- L34: `check(pub,q.overflow); x=pub('readjson',q.overflow.path); assert(strcmp(q.error,'NATIVE:TranscriptBound')&&x.bytes==2^21+1&&~x.full_transcript_published);`
- L44: `function check(pub,id), assert(isequaln(pub('hash',id.path),id)); end`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m
- L15: `mp='Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_R3_MANIFEST.json'; mid=pub('hash',fullfile(repo,strrep(mp,'/','\'))); assert(strcmp(mid.sha256,ms));`
- L16: `sm=pub('readjson',mid.path); assert(strcmp(sm.parent,base)&&strcmp(sm.self_excluded,mp)&&strcmp(sm.runtime,'PROPOSED_HELD'));`
- L17: `p=rows(sm.preserved); a=rows(sm.added); rr=rows(pub('readjson',old.source_pre.path));`
- L26: `b=git(repo,sprintf('rev-parse "HEAD:%s"',n)); assert(strcmp(git(repo,sprintf('hash-object --no-filters -- "%s"',file)),b)); id=pub('hash',file);`
- L50: `ret=pub('hash',fullfile(folder,'Q0_RETURN.json')); arc=pub('hash',[folder '.zip']);`
- L52: `lid=pub('hash',fullfile(folder,'LAUNCHER_RETURN.json')); assert(strcmp(lid.sha256,launchsha));`
- L53: `lr=pub('readjson',lid.path); assert(strcmp(lr.status,'Q0_RECORDED_PENDING_SA')&&lr.entry_called&&lr.entry_returned&&lr.retry_count==0&&lr.pid==pid&&strcmp(lr.head,head)&&strcmp(lr.manifest_sha256,ms)&&isequaln(lr.result.return_receipt,ret)&&isequaln(lr.result.archive,arc));`
- L54: `assert(isequaln(pub('hash',lr.return_session.path),lr.return_session));`
- L55: `q=pub('readjson',ret.path); assert(strcmp(q.status,'Q0_RECORDED_PENDING_SA')&&q.postpublication_checks_completed&&q.cleanup_pass&&q.identity_pass&&q.pid==pid&&strcmp(q.head,head)&&strcmp(q.manifest_sha256,ms)&&strcmp(q.token,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_GO')&&q.consumed&&q.retry_count==0&&isequaln(q.archive,arc));`
- L56: `result=q.result; assert(strcmpi(result.path,fullfile(folder,'Q0_RESULT.json'))&&isequaln(pub('hash',result.path),result));`
- L57: `rr=pub('readjson',result.path);`
- L59: `mark=rr.marker; assert(strcmpi(mark.path,fullfile(root,'FAST_A',['CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_' head '.marker']))&&mark.bytes==0&&mark.crc32==0&&strcmp(mark.sha256,markerSHA)&&strcmp(markerSHA,'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855')&&isequaln(pub('hash',mark.path),mark));`
- L64: `for j=1:numel(links), assert(isequaln(pub('hash',links{j}.path),links{j})); end`
- L69: `mi=pub('hash',fullfile(dirpath,'archive_manifest.json')); mf=rows(pub('readjson',mi.path));`
- L72: `x=mf{k}; assert(strcmpi(fileparts(x.path),dirpath)&&isequaln(pub('hash',x.path),x)); [~,bn,ext]=fileparts(x.path); y=pub('hash',fullfile([archive.path '.verify'],[bn ext]));`
- L87: `v=varargin{1}; for j=1:numel(v.links), assert(isequaln(pub('hash',v.links{j}.path),v.links{j})); end`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_entry.m
- L21: `rec.session_initial=write(pub,stage,'session_initial.json',initial,2^21);`
- L23: `rec.history_pre=write(pub,stage,'history_pre.json',hist,2^17); rec.source_pre=write(pub,stage,'source_pre.json',pre,2^20);`
- L25: `raw=pub('hash',fullfile(root,'FAST_Q5B_NLP_NATIVE_V1_R1_7f7bd408-a471-4ed7-a725-212ae9e98cf0','stage','fixture_native_0_inventory_raw.json'));`
- L27: `q=pub('readjson',raw.path); assert(isequal(q.char_codes,double(n0_fast_nlp_native_v1_r3_decoder('matrix'))));`
- L28: `rec.parser=emit('q0_parser.json',pureParser(repo)); % only pure MATLAB source`
- L29: `rec.wrapper_audit=emit('wrapper_readonly.json',struct('rows',{wrappers(pub,hist,emit)},'count',10,'actual_api_called',false)); % no MEX or CasADi API`
- L30: `rec.size_plan=emit('size_plan.json',struct('routine_json_max',100,'routine_json_cap',2^16,'mat_max',3,'mat_cap',2^20,'mat_temp_peak_extra',2^20,'log_max',2,'log_cap',2^21,'source_proof_max',2,'source_cap',2^20,'history_proof_max',2,'history_cap',2^17,'session_cap',2^21,'stage_cap',24*2^20,'raw_cap',64*2^20,'archive_cap',512*2^20,'disk_reserve',224*2^20));`
- L33: `assert(java.io.File(marker).createNewFile(),'R3:Consumed','Exclusive marker failed'); rec.consumed=true; rec.marker=pub('hash',marker); assert(rec.marker.bytes==0&&rec.marker.crc32==0);`
- L34: `rec.status='STARTED'; emit('STARTED.json',rec);`
- L40: `if ~isempty(pub), try, rec.error=write(pub,stage,'runtime_error.json',errorData(E),2^18); catch W, rec.secondary_error_id=W.identifier; end; end`
- L45: `if ~isempty(pub), rec.session_restored=write(pub,stage,'session_restored.json',restored,2^21); end`
- L54: `rec.history_post=write(pub,stage,'history_post.json',h2,2^17); rec.source_post=write(pub,stage,'source_post.json',p2,2^20);`
- L56: `if rec.consumed, assert(isequaln(pub('hash',marker),rec.marker)); end`
- L69: `term=write(pub,stage,'terminal.json',rec,2^18); assert(bytes(stage)<=24*2^20);`
- L70: `sa=pub('archive',stage,fullfile(attempt,'stage.zip'),{'terminal.json'}); assert(sa.bytes<=28*2^20); verifyZip(pub,stage,sa);`
- L71: `os=write(pub,outer,'terminal.json',struct('status',rec.status,'stage_terminal',term,'stage_archive',sa,'cleanup_pass',cleanupOK,'identity_pass',identityOK),2^18);`
- L72: `oa=pub('archive',outer,fullfile(attempt,'outer.zip'),{'terminal.json'}); assert(oa.bytes<=3*2^20); verifyZip(pub,outer,oa);`
- L74: `result=write(pub,attempt,'Q0_RESULT.json',rec,2^18);`
- L76: `for k=1:3, launcherInputs{k}=pub('hash',fullfile(attempt,ln{k})); assert(launcherInputs{k}.bytes<=2^21); end`
- L77: `for item=[{result,sa,oa,pub('hash',[sa.path '.sha256']),pub('hash',[oa.path '.sha256'])} launcherInputs(:)']`
- L78: `a=item{1}; [~,bn,ext]=fileparts(a.path); b=readfile(a.path,28*2^20); copy=pub('bytes',fullfile(bundle,[bn ext]),b); assert(copy.bytes==a.bytes&&copy.crc32==a.crc32&&strcmp(copy.sha256,a.sha256));`
- L81: `arc=pub('archive',bundle,[attempt '.zip'],{'Q0_RESULT.json','stage.zip','outer.zip','launcher_session_initial.json','launcher_preflight.json','launcher_entry_intent.json'}); assert(arc.bytes<=40*2^20); verifyZip(pub,bundle,arc);`
- L88: `rid=write(pub,attempt,'Q0_RETURN.json',ret,2^18);`
- L92: `if ~isempty(pub), try, write(pub,attempt,'Q0_PUBLICATION_HOLD.json',struct('status',final.status,'first_status',rec.status,'first_error',rec,'publication_error',errorData(E)),2^18); catch W, fprintf(2,'PRIMARY=%s SECONDARY=%s\n',E.identifier,W.identifier); end; end`
- L118: `d=pub('readjson',h.proof_pre{3}.path); if iscell(d), d=[d{:}]; end`
- L124: `id=pub('hash',d(idx).path); assert(isequaln(id,d(idx)));`
- L140: `v{k}=emit(sprintf('wrapper_%02d.json',k),row);`
- L143: `function id=write(pub,folder,name,obj,cap)`
- L144: `assert(numel(unicode2native([jsonencode(obj,'PrettyPrint',true) newline],'UTF-8'))<=cap,'R3:ReceiptBound','Receipt exceeds cap');`
- L145: `id=pub('json',fullfile(folder,name),obj); assert(id.bytes<=cap&&isequaln(pub('hash',id.path),id));`
- L147: `function verifyZip(pub,folder,a)`
- L148: `assert(isequaln(pub('hash',a.path),a)&&strcmp(strtrim(fileread([a.path '.sha256'])),a.sha256));`
- L149: `m=pub('readjson',fullfile(folder,'archive_manifest.json')); if isstruct(m), m=num2cell(m); end`
- L151: `x=m{k}; assert(isequaln(pub('hash',x.path),x)); [~,n,e]=fileparts(x.path); y=pub('hash',fullfile([a.path '.verify'],[n e])); assert(x.bytes==y.bytes&&x.crc32==y.crc32&&strcmp(x.sha256,y.sha256));`
- L153: `x=pub('hash',fullfile(folder,'archive_manifest.json')); y=pub('hash',fullfile([a.path '.verify'],'archive_manifest.json')); assert(x.bytes==y.bytes&&x.crc32==y.crc32&&strcmp(x.sha256,y.sha256));`
- L156: `function b=readfile(p,cap)`
- L157: `d=dir(p); assert(isscalar(d)&&d.bytes<=cap); f=fopen(p,'rb'); assert(f>=0); own=onCleanup(@()fclose(f)); [b,n]=fread(f,d.bytes,'*uint8'); [~,er]=ferror(f); assert(n==d.bytes&&er==0); clear own`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_offline_entry.m
- L34: `rec.initial_session=emit(pub,stage,'session_initial.json',initial,2^21);`
- L58: `rec.native_api=emit(pub,stage,'native_api.json',struct('names',{apiNames},'paths',{apiPaths},'casadi_version',char(casadi.CasadiMeta.version()),'solver_probe',false,'actual_qualification','AFTER_CONSUMPTION'),2^14);`
- L59: `rec.admission_session=emit(pub,stage,'session_admission.json',sessionFn('capture'),2^21);`
- L64: `[w,wi]=lastwarn; assert(isempty(w)&&isempty(wi)&&isequal(initial.handles,sort(fopen('all'))));`
- L78: `rec.size_plan=emit(pub,stage,'size_plan.json',struct('current_bytes',current,'reserved_bytes',reserve,'total_bound',64*2^20,'worker_reserved_bytes',workerReserve,'typed_mat_max',11,'mat_cap',2^20,'mat_temporary_peak_extra',2^20,'native_log_max',3,'native_log_cap',2^21,'routine_json_cap',2^16,'worker_json_max',100,'worker_stage_cap',44*2^20,'post_proof_reserved_bytes',postReserve,'publication_overhead_reserved_bytes',overhead,'v22_proof_cap',2^17),2^14);`
- L80: `rec.preflight=emit(pub,stage,'preflight.json',rec,2^18);`
- L83: `verifyLinks(pub,rec.proof_pre); verifyLinks(pub,rec.parser_receipts); verifyLinks(pub,{rec.initial_session,rec.admission_session,rec.fixed_cases,rec.native_api,rec.size_plan,rec.preflight});`
- L86: `rec.marker=pub('hash',marker); assert(rec.marker.bytes==0&&rec.marker.crc32==0&&strcmp(rec.marker.sha256,old.marker_identity.sha256));`
- L87: `emit(pub,stage,'consumption.json',rec.marker,4096);`
- L88: `emit(pub,stage,'worker_intent.json',struct('utc',utc(),'backend','N0_FAST_A_AD_IPOPT_NATIVE_V1'),4096);`
- L99: `if ~isempty(pub), rec.before_restore=emit(pub,stage,'session_before_restore.json',sessionFn('capture'),2^21); end`
- L105: `if ~isempty(pub), rec.after_restore=emit(pub,stage,'session_after_restore.json',after,2^21); end`
- L122: `if consumed, assert(isequaln(rec.marker,pub('hash',marker))); end`
- L131: `rec.identity_gate=emit(pub,stage,'identity_gate.json',struct('pass',postOK,'proof_pairs',pairCount,'independent_of_session',true),2^16);`
- L136: `rec.session_gate=emit(pub,stage,'session_gate.json',struct('pass',cleanupOK,'independent_of_identity',true,'unload_verified',false),2^16);`
- L146: `verifyLinks(pub,{rec.identity_gate,rec.session_gate});`
- L156: `term=emit(pub,stage,'terminal.json',rec,2^18);`
- L159: `arc=pub('archive',stage,fullfile(attempt,'stage.zip'),{'STARTED.json','terminal.json'});`
- L160: `diary off; assert(noWarning(pack)&&arc.bytes<=512*2^20); physicalBound(attempt); side=pub('hash',[arc.path '.sha256']); verifySide(pub,arc,side);`
- L161: `sd=emit(pub,attempt,'stage_final_disposition.json',struct('status',rec.status,'terminal',term,'archive',arc,'sidecar',side,'counts',rec.counts),2^17);`
- L162: `osess=emit(pub,outer,'session_outer.json',sessionFn('capture'),2^21);`
- L163: `ot=emit(pub,outer,'terminal.json',struct('status',rec.status,'stage',sd,'stage_packaging_log',pub('hash',pack),'session',osess,'retry_count',0),2^18);`
- L166: `oa=pub('archive',outer,fullfile(attempt,'outer.zip'),{'terminal.json','stage_packaging.log','session_outer.json'});`
- L167: `diary off; assert(noWarning(op)&&oa.bytes<=512*2^20); physicalBound(attempt); os=pub('hash',[oa.path '.sha256']); verifySide(pub,oa,os);`
- L168: `verifyLinks(pub,{term,sd,ot,osess});`
- L170: `assert(sessionFn('equal',initial,sessionFn('capture'))); verifyLinks(pub,{rec.initial_session,rec.before_restore,rec.after_restore});`
- L171: `assert(sessionFn('equal',pub('readjson',rec.initial_session.path),pub('readjson',rec.after_restore.path))&&sessionFn('equal',pub('readjson',rec.initial_session.path),pub('readjson',osess.path)));`
- L173: `fd=emit(pub,attempt,'NATIVE_OFFLINE_final_disposition.json',struct('status',rec.status,'stage',sd,'outer_terminal',ot,'outer_archive',oa,'outer_sidecar',os,'outer_packaging_log',pub('hash',op),'counts',rec.counts,'consumed',consumed,'retry_count',0),2^17);`
- L174: `verifySide(pub,arc,side); verifySide(pub,oa,os); verifyArchive(pub,stage,arc); verifyArchive(pub,outer,oa);`
- L176: `comp=emit(pub,attempt,'POST_PUBLICATION_COMPLETION.json',struct('status',rec.status,'final_disposition',fd,'postpublication_checks_completed',true,'post_identity_pass',postOK,'cleanup_pass',cleanupOK,'counts',rec.counts),2^16);`
- L177: `verifyLinks(pub,{fd,comp});`
- L178: `rs=emit(pub,attempt,'session_return.json',sessionFn('capture'),2^21);`
- L179: `if cleanupOK, assert(sessionFn('equal',initial,sessionFn('capture'))&&sessionFn('equal',pub('readjson',rs.path),pub('readjson',rec.initial_session.path))); end`
- L180: `ret=emit(pub,attempt,'ENTRY_RETURN.json',struct('status',rec.status,'completion',comp,'session',rs,'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0),2^17);`
- L181: `verifyLinks(pub,{ret,rs}); rawBound(attempt,60*2^20); physicalBound(attempt);`
- L203: `mp='Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_R3_MANIFEST.json'; mf=pub('hash',fullfile(repo,strrep(mp,'/','\'))); assert(strcmp(mf.sha256,manifestSHA));`
- L204: `sm=pub('readjson',mf.path); assert(strcmp(sm.parent,base)&&strcmp(sm.proposed_token,token)&&strcmp(sm.runtime,'PROPOSED_HELD')&&sm.final_tree_count==193&&strcmp(sm.self_excluded,mp));`
- L205: `p=rowsOf(sm.preserved,173,{'path','blob','mode'}); a=rowsOf(sm.added,19,{'path','blob','mode','sha256','bytes'}); rr=pub('readjson',vt.source_pre.path); if isstruct(rr), rr=num2cell(rr); end`
- L215: `b=git(repo,sprintf('rev-parse "HEAD:%s"',pathName)); id=pub('hash',f);`
- L244: `v=load(ids{o+1}.path,'payload'); a=v.payload;`
- L245: `v=load(ids{o+2}.path,'payload'); b=v.payload; % only measured state and original shifted guess; rejected z is never referenced`
- L246: `j0=pub('readjson',ids{o+3}.path); j1=pub('readjson',ids{o+4}.path);`
- L247: `it0=pub('readjson',ids{o+5}.path); it1=pub('readjson',ids{o+6}.path); ct=pub('readjson',ids{o+7}.path);`
- L281: `f=fullfile(root,bases{i},'stage',files{j}); a=pub('hash',f); assert(a.bytes==sizes(i,j)&&strcmp(a.sha256,hashes{i,j})); ids{(i-1)*7+j}=a;`
- L283: `f=fullfile(root,bases{2},'stage','terminal.json'); a=pub('hash',f);`
- L285: `old=pub('readjson',f);`
- L304: `a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;`
- L306: `h=pub('readjson',ids{1}.path); q=pub('readjson',ids{2}.path); mark=pub('readjson',ids{end}.path);`
- L314: `a=pub('hash',zipPath); assert(a.bytes==50817115&&strcmp(a.sha256,'62c14a93949d907e4354c2a30741cfe03a64935b9fd88b2f14ef18edafefb28a')&&isequaln(a,d.archive));`
- L319: `a=pub('hash',f); assert(isequaln(a,e)); names{k}=f; rows{k+1}=a;`
- L344: `a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;`
- L346: `t=pub('readjson',ids{1}.path); marker=pub('readjson',ids{12}.path);`
- L355: `verifyLinks(pub,{pre{k},post{k}}); assert(isequaln(pub('readjson',pre{k}.path),pub('readjson',post{k}.path)));`
- L377: `a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;`
- L379: `t=pub('readjson',ids{1}.path); marker=pub('readjson',ids{13}.path);`
- L388: `verifyLinks(pub,{pre{k},post{k}}); assert(isequaln(pub('readjson',pre{k}.path),pub('readjson',post{k}.path)));`
- L409: `a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;`
- L411: `t=pub('readjson',ids{1}.path); marker=pub('readjson',ids{12}.path);`
- L420: `verifyLinks(pub,{pre{k},post{k}}); assert(isequaln(pub('readjson',pre{k}.path),pub('readjson',post{k}.path)));`
- L441: `a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;`
- L443: `t=pub('readjson',ids{4}.path); marker=t.marker;`
- L452: `verifyLinks(pub,{pre{k},post{k}}); assert(isequaln(pub('readjson',pre{k}.path),pub('readjson',post{k}.path)));`
- L460: `a=pub('hash',[d '.zip']); assert(a.bytes==transport.bytes&&strcmp(a.sha256,transport.sha256)); transport.host_identity=a;`
- L482: `a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;`
- L484: `t=pub('readjson',ids{2}.path); direct=pub('readjson',ids{6}.path);`
- L497: `verifyLinks(pub,{pre{k},post{k}});`
- L503: `a=pub('hash',[d '.zip']); assert(a.bytes==transport.bytes&&strcmp(a.sha256,transport.sha256)); transport.host_identity=a;`
- L528: `a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;`
- L530: `t=pub('readjson',ids{2}.path); launch=pub('readjson',ids{1}.path);`
- L535: `raw=pub('readjson',ids{4}.path);`
- L538: `failure=pub('readjson',ids{6}.path);`
- L540: `ic=pub('readjson',ids{7}.path); sc=pub('readjson',ids{8}.path); dc=pub('readjson',ids{9}.path);`
- L544: `sg=pub('readjson',ids{13}.path); ig=pub('readjson',ids{14}.path); pc=pub('readjson',ids{15}.path);`
- L546: `marker=t.marker; assert(strcmpi(marker.path,fullfile(root,'FAST_A','CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R1_a123d292ff5e8d608ede298bb871219ccfe8b215.marker'))&&isequaln(marker,pub('readjson',ids{10}.path)));`
- L552: `verifyLinks(pub,{pre{k},post{k}});`
- L558: `a=pub('hash',[d '.zip']); assert(a.bytes==transport.bytes&&strcmp(a.sha256,transport.sha256)); transport.host_identity=a;`
- L567: `e=p{k}; assert(strcmpi(fileparts(e.path),folder)); a=pub('hash',e.path);`
- L639: `ids{k}=emit(pub,stage,sprintf('parser_%02d.json',k),row,2^16); assert(row.pass,'FWI:Parser','Parser mismatch: %s',n);`
- L645: `n=names{k}; ids{k}=emit(pub,stage,[n '_' phase '.json'],p.(n),limits(k));`
- L648: `function verifyLinks(pub,ids)`
- L649: `for k=1:numel(ids), assert(isequaln(pub('hash',ids{k}.path),ids{k})); end`
- L657: `h=pub('readjson',q.direct_receipt.path); assert(h.pass&&h.count==20&&h.actual_replayed==0&&strcmp(h.original_head,'02aa5e3f1235d204858b68b633f5f34003186bbe')&&h.source.bytes==487&&strcmp(h.source.sha256,'092ddb989a2e472c47484da845c08d35f597c7fce1412ece84acf0d914a22d59')); verifyLinks(pub,{h.source});`
- L658: `ih=pub('readjson',q.inherited.path);`
- L660: `verifyLinks(pub,{q.inherited,q.decoder,ih.inventory,ih.session,q.q0});`
- L661: `iq=pub('readjson',q.q0.path); assert(iq.pass&&iq.count==24&&iq.actual_replayed==0&&isequaln(iq.decoder,q.decoder)); verifyLinks(pub,{iq.source,iq.archive,iq.marker,iq.decoder});`
- L662: `dc=pub('readjson',q.decoder.path); assert(strcmp(dc.schema,'R3_DECODER_V1')&&dc.count==24&&dc.source.bytes==977&&strcmp(dc.source.sha256,'2d9785dccc4f9b3f381a596c7a446f4be948daa06a792cb80baa53f46f8d0b1d')); verifyLinks(pub,{dc.source});`
- L664: `nm=prefix{1}; iv=pub('readjson',fullfile(stage,[nm '_inventory_normalized.json'])); assert(iv.valid&&iv.supported&&isempty(iv.extra)&&isempty(iv.missing)&&isempty(iv.duplicates));`
- L665: `for j=1:5, rr=pub('readjson',fullfile(stage,sprintf('%s_registration_%d.json',nm,j))); assert(rr.pass&&strcmp(rr.type,'CallbackInternal')); end`
- L666: `rr=pub('readjson',fullfile(stage,[nm '_ownership_cleared.json'])); assert(rr.solver_cleared_before_owners&&~rr.unload_verified);`
- L668: `verifyLinks(pub,{q.receipt,q.direct_receipt,diag.solver.account,diag.solver.raw,diag.solver.log,diag.solver.ledger,diag.final_ledger,diag.case_B_done,diag.verifier});`
- L670: `f=pub('readjson',fullfile(stage,sprintf('fixture_native_%d_qualified.json',k)));`
- L671: `assert(f.pass); verifyLinks(pub,{f.return_raw,f.account,f.log});`
- L672: `a=pub('readjson',f.account.path); assert(a.stats_known&&a.counts_match);`
- L676: `x=pub('readjson',fullfile(stage,['init_' id{1} '_scalar_done.json'])); assert(x.pass&&all(x.errors<=1e-10)&&x.strict_feasible==strcmp(id{1},'A')); verifyLinks(pub,{x.raw});`
- L678: `a=pub('readjson',diag.solver.account.path); l=pub('readjson',diag.final_ledger.path);`
- L681: `v=load(diag.solver.raw.path,'payload'); assert(v.payload.confirmed&&isempty(v.payload.exception)&&islogical(v.payload.stats.success)&&isscalar(v.payload.stats.success)&&v.payload.stats.success&&strcmp(v.payload.stats.return_status,'Solve_Succeeded'));`
- L683: `vv=load(diag.verifier.path,'payload'); assert(vv.payload.verification.accepted&&strcmp(vv.payload.verification.status,'ACCEPTED'));`
- L684: `c=pub('readjson',diag.case_B_done.path); assert(c.pass&&strcmp(c.status,'NATIVE_OFFLINE_RECORDED_PENDING_SA')&&isequaln(c.ledger,diag.final_ledger));`
- L690: `else, id=emit(pub,stage,name,err(E),2^21); end`
- L695: `function n=jsonSize(data), n=numel(unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8')); end`
- L698: `save(tmp,'payload','-v7'); a=pub('hash',tmp); assert(a.bytes<=cap,'FA1:RawBound','MAT exceeds per-file limit');`
- L699: `v=load(tmp,'payload'); assert(isequaln(v.payload,payload),'FA1:MAT','MAT semantic mismatch');`
- L700: `fid=fopen(tmp,'rb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); [raw,n]=fread(fid,a.bytes,'*uint8'); [~,er]=ferror(fid); assert(n==a.bytes&&er==0); clear own`
- L701: `id=pub('bytes',dst,raw); assert(id.bytes==a.bytes&&id.crc32==a.crc32&&strcmp(id.sha256,a.sha256)); v=load(dst,'payload'); assert(isequaln(v.payload,payload)); delete(tmp);`
- L703: `function id=emit(pub,folder,name,data,cap)`
- L704: `assert(numel(unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8'))<=cap,'FA1:ReceiptBound','Receipt exceeds cap: %s',name);`
- L705: `id=pub('json',fullfile(folder,name),data); assert(id.bytes<=cap&&isequaln(pub('hash',id.path),id));`
- L721: `function verifySide(pub,a,s)`
- L722: `assert(isequaln(pub('hash',a.path),a)&&isequaln(pub('hash',s.path),s)&&strcmp(strtrim(fileread(s.path)),a.sha256));`
- L724: `function verifyArchive(pub,folder,a)`
- L725: `assert(isequaln(pub('hash',a.path),a)); mf=pub('readjson',fullfile(folder,'archive_manifest.json')); if isstruct(mf), mf=num2cell(mf); end`
- L728: `e=mf{k}; [~,n,ext]=fileparts(e.path); f=[n ext]; assert(strcmpi(e.path,fullfile(folder,f))&&isequaln(pub('hash',e.path),e));`
- L729: `x=pub('hash',fullfile([a.path '.verify'],f)); assert(x.bytes==e.bytes&&x.crc32==e.crc32&&strcmp(x.sha256,e.sha256));`
- L731: `x=pub('hash',fullfile(folder,'archive_manifest.json')); y=pub('hash',fullfile([a.path '.verify'],'archive_manifest.json')); assert(x.bytes==y.bytes&&x.crc32==y.crc32&&strcmp(x.sha256,y.sha256));`
- L742: `raw=uint8(unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8')); assert(numel(raw)<=2^20);`
- L743: `fid=fopen(dst,'wb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); n=fwrite(fid,raw,'uint8'); [~,er]=ferror(fid); assert(n==numel(raw)&&er==0); clear own`
- L744: `assert(isequaln(jsondecode(fileread(dst)),jsondecode(native2unicode(raw,'UTF-8'))));`

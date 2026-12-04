# Section75 — Q0-C2 minimal identifier namespace closure
SA review https://github.com/nguyenbui5701/Wheeled_Manipulator/pull/12#pullrequestreview-6190827347; exact parent 0355b0fbe66411a3e336d976f7038124620acd85; source main afe39ed43e86bcd4cad1daec61de3ae509fa500e. SOURCE ONLY. Section74 core producer provenance accepted statically; residual P1-Q0-C2-04 namespace collision only.
Exactly three ordinary identifier substitutions in q0_gate.m: L350 R3:TraceIdentity -> R3:TraceReadbackIdentity; L351 -> R3:TraceReadbackMutation; L388 -> R3:ObservedTraceIdentity. No control-flow or predicate change. Exact identifier audit of all16 R3 MATLAB files plus frozen n0_fast_pub.m (17 total): reserved producer construction sites history.m L13, q0_gate.m L141/L323 only; exact parser comparisons q0_gate.m L463/L484 only. No other same-identifier call sites in those files. Ordinary readback errors continue to carry name-specific TraceValidation causes at L220/L317; primary predicate and secondary W preserved at L325. Other Section74 disposition and parser code unchanged byte-for-byte except L388 identifier; no genuine malformed/duplicate/conflict bypass. history.m exact blob d007ef40f8071177344457d58ce72972be7ab803.
### Static counterexample matrix
| Source-only counterexample (not executed) | Decisive condition | Expected disposition |
|---|---|---|
| Ordinary primary readback mismatch after prior verified PASS | L350/L351 ordinary disjoint IDs; finish catch retains TraceValidation(name); producerPins ignores ordinary IDs | prior unchanged verified PASS; failing named trace VALIDATION_FAILURE; unreached unbound absent trace omitted |
| Ordinary secondary readback mismatch after predicate failure | failure retains primary E, adds TraceSecondary(name) and W with TraceValidation(name); W ordinary ID not parsed as provenance | primary predicate preserved; failing named trace VALIDATION_FAILURE even if no file; prior unchanged verified PASS |
| Prior verified PASS and unreached names | no global producer parse error from ordinary IDs; returned pin/readback intact; no file/no pin/no tag continues | prior PASS, no invented unreached trace |
| Genuine malformed, duplicate or conflicting producer tags | reserved constructors/parser unchanged; strict name/SHA/bytes uniqueness and returned-pin reconciliation unchanged | VALIDATION_FAILURE as Section74 |
| All Section74 missing/changed verified identity, intermediate admit, unbound PASS and linked PASS/FAILED cases | entire disposition region byte-identical except L388 ordinary diagnostic identifier; producerPins and producer constructors unchanged | Section74 expected dispositions preserved |
Static source/order/scope checks: exact_three_identifier_edits=PASS_STATIC; producer_namespace_only=PASS_STATIC; primary_readback_name_specific=PASS_STATIC; secondary_readback_preserves_primary=PASS_STATIC; prior_pass_unreached=PASS_STATIC; section74_logic_byte_preserved_except_identifier=PASS_STATIC; ancestry_counts=PASS_STATIC; scope_and_history=PASS_STATIC. No actual MATLAB/Java execution or injected fixture.
Resource reconciliation: eight literal ancestry edges,768 commands (16+193*3+173),3645 checks (768*3+25+5+193*4+173*3+20), launcher range116..119. 139 JSON/12 MAT/4 log=155 attempts,18 rejects,1 overflow,137 preterminal/138 premanifest/139 final. Zero receipt name/fixture/schema delta. All frozen caps unchanged, native reserve59310080 bytes56.5625MiB. Existing byte guards fail closed; no host sizing claim. Preserve 173 historical entries,67/14/10,20+8+9 replay0,14 consumed markers, both retired marker absences, PID exclusions, Section72/73 historical evidence, frozen scientific contract. Both tokens PROPOSED_HELD, active0. Independent exact-source review pending; no Owner runtime approval request. No actual MATLAB/API/MEX/model/graph/optimizer execution, retry/replay/tuning/extra probes/continuous/Q6/T003 mutation/merge. G3 HOLD/G4 NOT_RUN/T005 HELD.

# Section74 — Q0-C2 verified producer trace provenance closure
SA review https://github.com/nguyenbui5701/Wheeled_Manipulator/pull/12#pullrequestreview-6190554132; exact parent 64e0e128cd7e146b05de41792f5927cfc88bc239; source main e894d0bc9117a7521c977d4ad41cdc9c2dfc0db8. SOURCE ONLY. P1-Q0-C2-01/02 preserved statically; only P1-Q0-C2-04 addressed.
Producer identity parsing is independent of observed file bytes: bounded cause traversal (128 nodes), exact allowlisted trace name, tag length <=200, 64 lowercase hex SHA, canonical positive decimal byte count within trace cap (64KiB small Git,1MiB full source/history). Duplicate tags even identical, conflicts and malformed/unknown tags rejected; unknown name/unparseable tag invalidates phase provenance. Returned matching links must agree with each other and with producer PASS identity; full identity compared to observed hash when present. Missing/changed verified trace becomes VALIDATION_FAILURE before publication/partial/content classification; no invented observed or producer identity. Existing V2 schema and exact readback retained. Verified PASS requires independent returned link or success producer tag; self-consistent unbound PASS is UNVERIFIED_PASS. Actual FAILED requires failure-kind producer pin, matching name/bytes/SHA, failure tag, false content and matching primary exception; preserve secondary flag. Unbound false remains PARTIAL_UNATTRIBUTED unless publication/validation evidence applies.
Native admit retains each of four successful readback-verified returned identities immediately after producer call; on later exception, append named TracePassIdentity causes and rethrow original E. If attaching identity fails, preserve primary and attach secondary cause where possible; no fabricated pin, unbound observation never PASS. Successful vq and scientific gate behavior unchanged. History.m untouched; Section72/73 archive role and operation attribution preserved. Q0/native entry changes only source main. No new receipt or runtime probe.
### Source-level counterexample matrix
| Source-level counterexample (not executed) | Decisive source condition | Expected disposition |
|---|---|---|
| Verified failed producer tag, file missing, no returned output | producerPins before isfile; producerBound true, verified true | VALIDATION_FAILURE / VerifiedTraceMissing; producer SHA/bytes retained, observed identity empty |
| Verified failed producer tag, replacement valid false trace with changed SHA/bytes | ProducerTraceMismatch before readTrace or observed failure classification | VALIDATION_FAILURE even with secondary publication cause; distinct observed and expected identities |
| Native intermediate success, later admission failure before vq assignment | four immediate verifiedAdmission appends; catch attaches TracePassIdentity without replacing primary | unchanged linked subtrace PASS; absent/changed VALIDATION_FAILURE; if tag cannot be retained, UNVERIFIED_PASS for self-consistent observed PASS |
| Duplicate/conflicting or malformed producer tags, including name unknown or invalid byte count | bounded producerPins, unique name allowlist, strict digest/decimal/cap, duplicate rejection before isfile; compare against all returned links | VALIDATION_FAILURE, no accepted producer claim for invalid tag; not an actual predicate failure |
| Unchanged verified returned PASS / intermediate PASS tag / failed producer tag | exact independent pin reconciliation, readTrace, expected pass kind, failure tag and primary error match | PASS / PASS / FAILED respectively; secondary cause remains separate |
| No producer claim and no returned link | valid observed PASS or false content cannot establish provenance | UNVERIFIED_PASS / PARTIAL_UNATTRIBUTED; missing with no evidence omitted, tagged missing partial/publication remains distinct |
Static source/order checks: producer_before_disk=PASS_STATIC; missing_verified_validation=PASS_STATIC; changed_false_identity_rejected_before_readback=PASS_STATIC; intermediate_admit_provenance=PASS_STATIC; malformed_conflicting_reject=PASS_STATIC; returned_link_crosscheck=PASS_STATIC; verified_pass_failed=PASS_STATIC; unbound_not_verified=PASS_STATIC; primary_phase_preserved=PASS_STATIC; bounded_identity_traversal=PASS_STATIC; ancestry_counts=PASS_STATIC; no_new_runtime_files=PASS_STATIC; scope_history_and_science_unchanged=PASS_STATIC. This is static source reasoning, not MATLAB execution or simulated injected runtime fixtures.
Resource reconciliation: seven literal ancestry edges;767 commands/3641 checks per full source proof (+1 command/+4 checks). Launcher admission command range115..118 (prior114..117 +1). 139 JSON+12 MAT+4 log=155 attempts,18 rejects,1 overflow,137 preterminal/138 premanifest/139 final, no extra receipt names. Added provenance fields only in existing negative context; 2 Q0 names per phase,8 native pre/2 post,4 possible intermediate identity tags; cause count128/tag chars200. Existing terminal256KiB, full trace1MiB/small Git64KiB, stage/raw/transport/physical and native44/64/512MiB caps unchanged; native reserve59310080 bytes56.5625MiB. No proof of host serialization/storage feasibility; existing bounds fail closed.
Preserve 173 historical source entries,67/14/10,20+8+9 replay0,14 consumed markers, both retired marker absences, PID7780/16112/prior exclusions, all Section72/73 historical evidence and numerical contract. Both tokens PROPOSED_HELD, active0. No MATLAB/API/MEX/model/graph/optimizer, retry/replay/tuning/native probes/continuous/Q6/T003 mutation/merge. G3 HOLD/G4 NOT_RUN/T005 HELD. Independent exact-source review pending, no Owner runtime approval request.

# Section73 — Q0-C2 focused failure evidence correction
SA independent review https://github.com/nguyenbui5701/Wheeled_Manipulator/pull/12#pullrequestreview-6190250282; exact parent c1f519ca6d59800b4b00200b3e6180d916e40874; source main 7d1b5eac97067e3fa469825b95981628cfc6bf86. SOURCE ONLY. P1-Q0-C2-01 accepted statically under §73 and unchanged role identities/pins. P1-Q0-C2-02/P1-Q0-C2-03 correction pending independent review.
History helper schema V2 separates active operation, actual evaluated failed predicate and last completed predicate. Operation scopes set before manifest row/schema/field evaluation, file stat/canonical/hash/JSON, ZIP archive enumeration/open/stream/channel/read/update/digest/close, and diagnostic write/readback; generic scoped labels reference prior source statement sequence where not a named operation. Structural identity checks precede access to path/bytes/SHA/CRC; structural success does not add trace rows. Missing fields and unsupported/oversized diagnostic values explicitly marked; bounded plain-safe diagnostic values only. Actual false predicate retains primary MException if row serialization fails. Failure snapshot occurs before trace publication; nested ZIP close failures attach as secondary cause without changing primary scope. Successful trace readback required, failure publication/validation exception tags separate. No generated identity substituted for combined, no historical writes/extraction/replay.
Shared Git trace V2 includes separate operation/predicate/last completed and re-read exact bytes; producer exception tagged with exact trace name and, only after successful readback, SHA256/bytes. Q0/native catch paths inspect bounded known names and compare returned identities when available; history PASS remains PASS on later source/parser/recheck failures. A FAILED trace requires producer exception tag, recorded failure, primary error match and exact producer digest/bytes tag. Missing/invalid/unattributed artifacts are never called verified predicate failures. Explicit pre/post phase and separate primary/post context. No extra successful receipt, only bounded inline negative context. Early native publisher-bootstrap still uses original emergency receipt; when publisher cannot be trusted no claim of verified shared-trace identity.
### Static counterexample matrix
| Source-only counterexample (not executed) | Expected operation and evidence | Required disposition |
|---|---|---|
| Unpinned manifest has valid count but row lacks path | manifest_row_NN_schema:field:path fails before fileparts; prior completed predicate remains separate; actual field-present=false, expected present | FAILED history if producer identity/readback verified; no fabricated member hash |
| ZIP open / stream open / channel open / read / digest / close throws | zip_open / zip_stream_open / zip_channel_open / zip_stream_read / zip_sha_update or zip_sha_digest / zip_stream_close set before call; no false prior predicate; failed_predicate empty unless actually evaluated false; close exception attached as cause when unwinding | FAILED operation, not previous PASS predicate |
| History pre PASS, later Git source fails | history link retained and re-read as PASS; Git producer tags actual exception and emits false trace, exact SHA/bytes cause; compare identity and readback | history PASS, Git FAILED or PARTIAL/PUBLICATION/VALIDATION as observed |
| History post PASS, later Git post or Q0 inventory recheck fails | distinct post phase and primary error context; existing history post PASS; Git post false trace only if reached and bound; if recheck fails before Git, no invented Git trace | history PASS; Git FAILED only if actual producer evidence; otherwise recheck error |
| Secondary trace serialization/publication failure | snapshot first operation before finish; primary MException retained, secondary cause/tag; no fictitious failed artifact or identity | PUBLICATION_FAILURE or PARTIAL_NOT_RECORDED; if predicate trace survives and verified, FAILED with secondary flag; validation failure separate |
| Returned PASS trace missing or changed before inspection | returned identity must match observed hash/readback; missing file or altered bytes not accepted | VALIDATION_FAILURE, not predicate failure |
Static source text/order/contract checks: manifest_schema_before_path=PASS_STATIC; zip_stream_scope=PASS_STATIC; primary_snapshot=PASS_STATIC; plain_bounded=PASS_STATIC; trace_failure_identity=PASS_STATIC; phase_pre_post=PASS_STATIC; git_link=PASS_STATIC; no_new_positive_trace_artifact=PASS_STATIC; ancestry=PASS_STATIC; hold_token=PASS_STATIC. These are source-level checks, not actual MATLAB fixture executions or proof of host exception behavior.
Resource reconciliation: six literal immediate edges; 766 Git commands and 3637 named checks per full source proof (prior765/3633 +1 edge/4 checks). Existing 139 JSON+12 MAT+4 log=155 attempts,18 rejects,1 overflow,137 preterminal/138 premanifest/139 final unchanged; no new artifact name. History trace remains1MiB/1200 rows/8KiB per value; Git full trace1MiB; small Git trace64KiB. Terminal cap256KiB and all existing publication caps preserved. Negative dispositions limited to 2 Q0 names per phase and 8 native pre/2 native post names; error messages limited1024 chars and Q0 post context4096 chars. Existing byte guards fail closed; no proof of host feasibility or hard peak RAM. Native reserve59310080 bytes=56.5625MiB, 44/64/512MiB unchanged; Q0 140/12/4,24MiB stage,7MiB preconsumption,64MiB raw,40MiB transport,224MiB physical unchanged.
Preserve 173 historical path/blob/mode, all Section72 pins, 20+8+9 accepted historical fixtures replay0,14 consumed markers, both retired marker paths absent, PID7780/PID16112/prior exclusions, 67 recipes/14 pure parser/10 readonly wrappers and frozen science. Q0-C2 and native PROPOSED_HELD active0. No actual MATLAB/API/MEX/model/graph/optimizer execution, retry, replay, tuning, extra native probes, continuous trajectory,Q6,T003 mutation or merge. G3 HOLD/G4 NOT_RUN/T005 HELD. Independent exact-source review before any Owner runtime approval request.

# Section72 — Q0-C2 role-aware historical archive and preflight correction
Exact parent 081b151b09b8a3d42114dcbdb08bfeddebfbb76a; source main 0b262d193dedfdc60418e091da570dab7ce5d47f; SA archive reconciliation https://github.com/nguyenbui5701/Wheeled_Manipulator/pull/12#issuecomment-7412861809. SOURCE ONLY. Q0 and C1 RETIRED_UNCONSUMED. P1-Q0-C2-01: old host sibling may be only the exact 267043-byte COMBINED_UPLOAD or the exact separately receipt-pinned 48132-byte GENERATED_TRANSPORT. C1 original 53521-byte GENERATED_TRANSPORT only. Unknown/missing/mismatched role HOLD; no historic writes, extraction or replay. Host role not established until actual C2 preflight.
Source-only evidence: independently read the exact combined and C1 ZIPs in a read-only Python archive inspection. SHA256 matched Section72; CRC valid in both outer and both nested ZIPs; 43 regular+6 dirs combined, 9 regular C1; 13/13 manifest identities for each, 9/9 top/bundle copies combined; terminal equals result minus four archive link fields for both; C1 external receipt/archive linkage and 115 recorded launcher checks agree. C1 launcher_session_return is receipt-derived, not independently supplied raw bytes. No MATLAB/Windows/CasADi execution. Actual host files not accessed.
History helper: original15 R2 raw pins and all prior proof/marker predicates retained, prior13 old Q0 pins and new13 C1 raw pins, exact receipt relationships and historical release identities, both retired markers absent. Expected/actual path, artifact role, bytes/SHA/CRC and named checks captured in bounded trace before rejection; exception precedence preserved; writer/readback before marker. Role-specific SHA/size classification, explicit combined inventory (43/6,9/34), all member SHA/CRC/size and raw/manifest/bundle/nested verified, streaming bounded without historical extraction. Exact generated identity remains receipt-pinned if combined present. C1 launcher return session verified on host from pin. Historical R2 transport remains optional as frozen.
Full active infrastructure audit: shared Git preflight extends C1 four-edge ancestry to five literal edges, 765 commands/3633 predicates; only final Task section with exact token and exact head/manifest can authorize, historical GO lines not active. New Q0-C2 namespace and PID7780 exclusions, same 14 pure parser bindings (history helper arity now4), native parser40; wrapper10 read-only; decoder/suite/verify unchanged. History trace pre/post required exact readback and equality; native inheritance checks linked traces and current history digest, all seven release pins, exact launcher parent identities. Fresh/restore and nested archive gates retained. Failure trace emitted in stage; publication/storage failure may prevent persistence; no retry. New two stage history traces <=1MiB each/1200 rows/8KiB per value, 139 JSON/12 MAT/4 log attempts,18 rejects,1 overflow,137 preterminal/138 premanifest/139 final; unchanged overall Q0 caps 140/12/4,24MiB stage/7MiB preconsumption/64MiB raw/40MiB transport/224MiB physical. Native extra 1MiB post history trace, 56.5625MiB prospective reserve, unchanged 44/64/512MiB caps. Actual MATLAB serialization/storage/ZIP behavior and host resource feasibility NOT_RUN; stage and raw bounds fail closed, not hard peak RAM guarantee.
Frozen 173 historical source entries, 20+8+9 accepted fixtures,14 consumed markers,67 Q0 recipes,14 parser,10 wrapper, numerical/scientific contract and solver/guard/cache/ledger/reconcile/Hessian/verifier/KKT untouched. Both tokens PROPOSED_HELD, active0. No actual runtime, retry, replay, tuning, extra native probes, continuous/Q6/T003 mutation/merge. G3 HOLD/G4 NOT_RUN/T005 HELD.

# Section68 — R3-Q0-C1 Windows Git preflight focused correction (source only)
SA review https://github.com/nguyenbui5701/Wheeled_Manipulator/pull/12#pullrequestreview-6188890822; disposition https://github.com/nguyenbui5701/Wheeled_Manipulator/pull/12#issuecomment-7411490641; exact implementation parent b690407436a6d24928c5b69154df4a78d57620d1; source main fba9d87d867d5193d7dbf8f9896b6401fd32232d.
STOP_NOT_INVOKED / RETIRED_UNCONSUMED. Actual launcher PASS, entry source composite assertion failed, exact failed conjunct not recorded. Unquoted caret revision is a confirmed source defect, probable actual cause only. PID16112 excluded. Preserve both distinct prior combined upload and generated transport identities and all 13 exact negative pins in R3 history; no consumed marker created. No old token reuse.
## Shell and evidence audit
- q0_gate sourceAudit/repoChecks/gitTrace: one production MATLAB system() read-only contract for Q0 pre/post, native repo/source pre/post and Q0 inheritance. Four exact single-parent rev-list --parents -n 1 literal-SHA edges, HEAD, clean porcelain including untracked, detached rc=1/empty, origin, local autocrlf=false, ten refs, exact full release lines and head/manifest, exact 193 paths and blob/index/base-tree/disk/hash proof. No caret revision arguments; quoted repo/path/HEAD:path; fixed command forms, validate IDs/path characters. Output bounds, return codes, SHA256 of raw stdout, parsed public hashes/refs/modes/empty flags, named predicates; no raw error/credential text in traces. Complete and partial traces published via existing channel before outward rejection; first exception retained if trace publication fails. Source rows stay immutable and unchanged schema.
- q0_entry: same source helper and exact trace readback before marker; two journalled <=1MiB traces git_source_pre/post, unchanged source/history pre/post hashes, no extra parser or Q0 case. Preconsumption stage<=7MiB; stage cap24MiB. STOP before marker when preflight fails. Native admission links and validates both source traces and launcher checks; new token and marker namespace.
- offline_entry: fixed publisher bootstrap hash-object command with bounded receipt; shared repo/source gate replaces duplicated Git code. Native initial and final repo traces <=64KiB, native source pre/post and inherited source <=1MiB; separate bounded release lookup/ancestor/historical release traces <=64KiB. Extra prospective post reserve1MiB and final admission reserve64KiB; total 55.5625MiB, original 44/64/512MiB caps. No native science budget/options changes. Same immutable source/history rows. Native Q0 admission exact corrected HEAD/C1 token/PID/marker, seven release pins retained.
- Both HELD launcher blocks: literal four-edge ancestry, every Git command annotated in existing launcher receipt including return code, bounded parsed result and predicate ID; ten refs and exact release lines, 50 raw hash pins; distinct checkout and Q0_C1 attempt/marker. No automatic clean/reset, clone/checkout only if new path. No actual Windows shell or MATLAB execution in source phase; compatibility remains unqualified until distinct authorized host preflight.
- Section65 recipes unchanged: 67 (24+43), 14 pure parser,10 read-only wrappers, no new native probes, zero historical replay. Expected137 JSON+12 MAT+4 log attempts,18 rejects,1 overflow;135 preterminal/136 premanifest/137 final. Exact journal checks and existing caps retained. Storage failure cannot guarantee evidence persistence; bounds fail closed; not hard peak RAM proof.
- Historical Q0 retired evidence pins checked read-only by history helper; prior14 consumed marker identities and all exclusions retained. New token PROPOSED_HELD, native PROPOSED_HELD, active0. Owner explicit corrected approval and separate exact-source release required; native only after independent actual Q0 acceptance and separate approval/release. No execution/retry/replay/tuning/continuous/Q6/T003 mutation/merge; G3 HOLD/G4 NOT_RUN/T005 HELD.

# Section65 — focused integration correction (source only)
Reviewed immediate parent f500612bc90d567fc8cd9ac90c602db432c18f21; source main 88b00d3fd5d77f2d3db7477652a6d2dfedd54fa7; [SA review](https://github.com/nguyenbui5701/Wheeled_Manipulator/pull/12#pullrequestreview-6188168218); [SA disposition](https://github.com/nguyenbui5701/Wheeled_Manipulator/pull/12#issuecomment-7410207456).
Section64 accepted static improvements retained; this correction addresses only two integration boundaries, plus dependent counts/provenance. No MATLAB/API/MEX/model/graph/optimizer execution. No new paths, no historical replay.
 
## P1-R3-C1-01 — confirmed dynamic ledger phase contradiction
Reviewed invoke L51 raw snapshot precedes raw MAT write; frozen reconcile L3 samples another snapshot, and L24 can latch/resample. Frozen ledger L58–62 uses live toc(self.clock); Section64 schema L124 full equality contradicted legitimate elapsed 1.25/1.75. Static counterexample, not observed native runtime failure.
- Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_invoke.m:51: raw MAT explicitly POST_CALL_PRE_RECONCILE, original full ledger incl started/elapsed/first retained.
- Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_invoke.m:125, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m:29: same frozen reconcile on the live ledger, with original independent raw/account/log attempts. Receipt POST_RECONCILE, transition UNCHANGED or RECONCILE_HOLD. No mutation of frozen ledger/reconcile, no additional numerical work. Diagnostic from authoritative account phase and readback uses that phase. Existing error collection and first fatal preservation unchanged.
- Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m:158: validate complete actual snapshot schema at both timepoints; compare all invariant fields via frozen JSON representation (no elapsed equality requirement), require finite nonnegative elapsed and post>=pre. Both timestamps retained unmodified. Recompute reconciled/eligible flags, validate first latch schema/counters; when frozen reconcile rejects a previously nonfatal ledger, ONLY exact ACCOUNTING_OR_NATIVE_STATUS_HOLD oracle0 with exact pre counts, unchanged started/reconciled, eligible=false allowed. A preexisting fatal may not change reason/first. Mandatory projection admission rejects RECONCILE_HOLD even if stats read/equality gates succeed. Stable field mutation cannot be hidden by phase comparison. No clock reset, stop or 60s live guard change.
- Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_suite.m:125, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_verify.m:117: P01–P05 refined with full actual snapshot schema and 1.25/1.75s deterministic synthetic samples. P06 nonfatal positive, P07 count mismatch causes exactly one frozen reconcile latch via synthetic adapter and later 2s snapshot. P01/P06 each include three negative mutations (backwards time, consistent counter mutation, first/created fatal mutation). Same production reconcile and account_readback and linked projection reader, independent expected raw/MAT/JSON outcomes, no fake solver result. All67 planned fixtures NOT_RUN.
- Residual: actual wall-clock sampling, JSON representation, native stats, real first-error publication/storage behavior require actual qualification. Synthetic adapter is evidence only, not live ledger execution.

## P1-R3-C1-02 — semantic session comparison
Reviewed q0_gate L84 full raw equality conflicts with frozen R1 L40–44 verified absence semantics. Actual Q0 raw variation unobserved; host-only risk/static contract mismatch.
- Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m:86: four independently linked raw receipts retain exact hashes, three pair checks against initial capture using frozen R1 semantic equality. Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m:256: both captures must satisfy unchanged freshSession incl zero inmem_m/mex/class, clean warning/handles/diary, absence/residency/capture flags, and frozen path/CWD/handles/warning/diary equality. No arbitrary normalization or new exemption.
- Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_suite.m:103, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_verify.m:106: E01 empty char vs sentinel, E02 same plus changed CWD. Run same production helper on JSON-decoded synthetic captures; store full raw values and independently compare exact expected payloads during readback. No accepted historical R1 replay or actual session capture in fixtures.

## Count/resource and inheritance delta
63 prior planned/unexecuted, refine P01–P05, add P06/P07 and E01/E02 =67 (24+43). P06/P07 each add account+diagnostic+result JSON and raw MAT; E01/E02 each add one JSON. Delta +8 JSON/+2 MAT, no extra log. 135 JSON +12 MAT +4 log =151 attempts;18 rejects,1 overflow;120 successful JSON (including one overflow),10 MAT,3 log,134 files before archive manifest/135 after. Q0 caps140 JSON,12 MAT,4 log; prewrite24MiB, manifest reserve256KiB, external return3MiB, raw64MiB and other caps unchanged. Native 54.5MiB/44/64/512 unchanged. Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_entry.m:75; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m:193. Native inheritance total67, original 14 parser/10 wrapper/50 launcher pins,7 acceptance pins and unresolved-wrapper disposition unchanged. No added native probe. Both HELD; explicit Owner Q0 approval and separate SA release after corrected source review; native requires independent actual Q0 acceptance and separate Owner approval/release. Preserve 14 consumed markers/PID9740/all exclusions. G3 HOLD/G4 NOT_RUN/T005 HELD.

## Prior Section64 audit (historical reviewed source; line numbers refer to prior HEAD)
# Section 64 — consolidated focused correction (source only)
Exact reviewed parent 6224c2873bf12e767a100e30796ea814fa6ab3f6; SA source main 9b1b7ff8b5b8c3180d93034ec92c4707a00bc259; [SA review](https://github.com/nguyenbui5701/Wheeled_Manipulator/pull/12#pullrequestreview-6187624914), [disposition](https://github.com/nguyenbui5701/Wheeled_Manipulator/pull/12#issuecomment-7409264533). Original 173 historical blobs and reviewed HEAD ancestry retained. Both authorizations PROPOSED_HELD. No actual MATLAB/API/MEX/model/graph/optimizer. Original56 proposed fixtures unexecuted, now63 (24+39). No historical20+8+9 replay.
 
## Focused findings and corrected exact source crosswalk
|Finding|Reviewed evidence / classification|Corrected producer/consumer and validation|Focused checks / residual uncertainty|
|---|---|---|---|
|P1-R3-01|CONFIRMED_STATIC r3_invoke reviewed L94–109, r3_qualify L44–51: controlled first fatal masks failed/mismatched forwarded stats|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_invoke.m:109; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_invoke.m:110; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m:97: independent read flags, exact class/shape/bit comparison, raw native+forwarded structs and distinct secondary errors; gate independent of fatal. Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m:35: raw MAT+account+log+diagnostic receipt hashes and independent gate readback.|P01 equal, P02 mismatch, P03 forwarded throw, P04 native throw, P05 missing forwarded field. Synthetic, no actual native invocation. Host-only stats representations/size/exception behavior remain unproved.|
|P1-R3-01 final|Reviewed positive/fault fixture and scientific B acceptance lacked independent projection proof|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_qualify.m:36; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_offline_run.m:48; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_offline_entry.m:655 gates for fixture0/1 and B, recheck raw typed flags and linked evidence at final admission. Capture schema/typed handles before restoration to avoid path dependency. Original numerical postB through KKT unchanged.|No extra native probe; two unexecuted qualification invocations and max1 scientific B only.|
|P1-R3-02|STATIC_COVERAGE_GAP: reviewed q0_suite L31–46, q0_verify L23–28 minimal structs and claimed bit roundtrip|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_suite.m:65, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_verify.m:77; Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m:23, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m:72, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m:110, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m:140. R01/R02 use full typed named-registration schema incl nested raw arity/sparsity; P01–05 use frozen reconcile with synthetic snapshot, same account writer/readback, actual diagnostic classifier/reader and production projection gate. Every expected fixture input derived from frozen recipe, no acceptance based on pass alone.|63 actual checks NOT_RUN. Original S/M typed payload reconstructed; numeric bits incl signed zero, D22 class/rank/value, exact frozen decoder receipt fields, overflow digest and first-error sentinel/secondary paths. Actual MATLAB serialization still HOST_ONLY.|
|P1-R3-03|STATIC_ADMISSION_GAP: reviewed q0_gate L53–85, recheck L87; wrapper summary alone not sufficient|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m:37, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_entry.m:120, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m:163: 14 exact paths/arities + source identity, 10 pinned wrappers, per-selector bounded signatures and disposition, MEX identity only. Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m:44, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m:213, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m:231: seven primary pins, exact launcher50, initial/preflight/intent/return, Q0 session/source/history, exact stage/outer/bundle ZIP members+raw/extracted identities+sidecars, full bounded inventory digest pre/post. Explicit SA disposition if unresolved selectors. No fixture predicate replay.|Source signatures do not prove SWIG/native types; missing/inherited selectors require SA adjudication. Actual readback and host identity NOT_RUN.|
|P1-R3-03 bounds|Reviewed room 44MiB applied to Q0; separate channels undercounted attempts|Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_io.m:38, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_channel.m:32, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_channel.m:54, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_entry.m:75, Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m:189. Shared journal for all Q0 writes, including direct frozen negatives; reserve 256KiB for frozen archive manifest, reject temporary/partial outputs, Q0 24MiB before writes, no cap change to native44/raw64/archive512. Exact127 JSON attempts,10 MAT,4 log,18 rejected,1 overflow,124 retained before manifest/125 after; journal records individual attempted paths and error, verifies retained and raw bytes. External returns reserve3MiB.|Static count derivation only. MAT/ZIP actual size and host memory not guaranteed; fail closed.|
 
## Corrections to evidence semantics
- No native projection PASS from first-latched callback failure alone. Independently require both successful statistics reads, valid 15-field schemas, reported and recomputed exact equality, no native/forwarded/equality error, full matching account. First fatal reason untouched even when secondary statistics error exists; independent comparator errors are recorded separately and gate fails closed. The native inherited Q0 receipt also carries total63, suite/parser/wrapper/launcher links and compact inventory identity. Native B postB/KKT remains unchanged, additional gate is before it.
- No Q0 synthetic registration/account/log is an actual native solver result. Full raw/receipt and independent expected bits/shape/value checks; expected decoder receipt fields frozen for all24 cases from source analogue, decoder recipes unchanged; no decoder/qualification predicate replay during native Q0 inheritance.
- Parser and wrappers are separately pinned and checked. Unresolved local signature/overlarge signature is explicit, not PASS; binary MEX identity only and no load. For unresolved selectors require additional SA adjudication line with wrapper summary SHA; seven original Q0 acceptance pins remain mandatory.
- Admission retains compact complete inventory identity digest rather than a large list in native pre/post proof. Full inventory is rehashed, includes launcher return and session, initial/preflight/intent, all nested raw/extracted/ZIP/sidecar files and consumed Q0 marker. Source pre/post and launcher50 compared to exact checkout; Q0 release main must be ancestor of native release main. No extra computation probes.
- Resource choices: add7 cases (2 registration,5 projection) only; Q0 expected writer attempts derived statically 127+10+4=141, 18 rejects, 1 separate overflow JSON, 124 retained + archive manifest =125. Journal and exact counts validated fail closed. No numerical budget changes. Original native reserve54.5MiB, worker44MiB, raw64MiB, archive512MiB unchanged. Increased Q0 attempt caps only (140 JSON/10 MAT/4 log) and retained bounds; stage24MiB unchanged. 
- Host-only residuals: actual MATLAB parser/JSON/MAT/ZIP/session behavior, generated Windows wrapper contents and native return types, forwarded stats memory/field representation, native warning/exception/ownership, storage failures and scientific convergence remain unproved. No claim of actual PASS or hard peak-RAM bound.

## Corrected exact producer-consumer callsite index

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_typed.m


### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_decoder.m
- L12: `rows{k}=emit(sprintf('decoder_%02d.json',k),row);`
- L15: `id=emit('fixture_decoder_regression.json',struct('source',source,'matrix',double(M),'ids',{ids},'results',{rows},'count',24,'schema','R3_DECODER_V1'));`
- L19: `assert(isequaln(pub('hash',id.path),id)); d=pub('readjson',id.path);`
- L24: `link=rows{k}; assert(strcmpi(link.path,fullfile(fileparts(id.path),sprintf('decoder_%02d.json',k)))&&isequaln(pub('hash',link.path),link));`
- L25: `row=pub('readjson',link.path); x=n0_fast_nlp_native_v1_r3_typed('unpack',row.input);`
- L94: `v=jsondecode(rows{k});`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_io.m
- L12: `b=unicode2native([jsonencode(obj,'PrettyPrint',true) newline],'UTF-8'); assert(numel(b)<=cap,'R3:JSONBound','Receipt exceeds cap');`
- L13: `id=pub('json',dst,obj); assert(id.bytes<=cap&&isequaln(pub('hash',dst),id));`
- L20: `save(tmp,'payload','-v7'); a=pub('hash',tmp); assert(a.bytes<=cap,'R3:MATBound','MAT exceeds cap');`
- L21: `v=load(tmp,'payload'); assert(isequaln(v.payload,payload),'R3:MATReadback','MAT mismatch');`
- L22: `fid=fopen(tmp,'rb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); [bytes,k]=fread(fid,a.bytes,'*uint8'); [~,er]=ferror(fid); assert(k==a.bytes&&er==0); clear own`
- L23: `id=pub('bytes',dst,bytes); assert(id.bytes==a.bytes&&id.crc32==a.crc32&&strcmp(id.sha256,a.sha256)); v=load(dst,'payload'); assert(isequaln(v.payload,payload)); delete(tmp);`
- L31: `room(stage,cap); id=pub('bytes',dst,b); assert(id.bytes==numel(b)&&isequaln(pub('hash',dst),id));`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_schema.m
- L9: `assert(d.complete); ri=emit([prefix '_inventory_raw.json'],raw);`
- L10: `checkRaw(ri,actual,true); ni=emit([prefix '_inventory_normalized.json'],v);`
- L11: `nv=n0_fast_pub('readjson',ni.path); assert(isequaln(n0_fast_pub('hash',ni.path),ni)&&nv.valid);`
- L16: `try, ri=emit([prefix '_inventory_raw.json'],raw); checkRaw(ri,actual,d.complete); catch W, n0_fast_nlp_native_v1_r3_first(emit,[prefix '_inventory_raw_failure.json'],primary,W.identifier); end`
- L17: `try, emit([prefix '_inventory_normalized.json'],v); catch W, n0_fast_nlp_native_v1_r3_first(emit,[prefix '_inventory_normalized_failure.json'],primary,W.identifier); end`
- L25: `out=emit(name,value);`
- L26: `assert(isequaln(n0_fast_pub('hash',out.path),out)&&isequaln(n0_fast_pub('readjson',out.path),jsondecode(jsonencode(value))),'R3:PayloadReadback','Full payload readback mismatch');`
- L28: `out=projectionGate(varargin{1},varargin{2},@n0_fast_nlp_native_v1_r3_typed);`
- L30: `out=accountReadback(varargin{1},varargin{2},varargin{3});`
- L34: `row=varargin{1}; if numel(varargin)==2, typed=varargin{2}; else, typed=@n0_fast_nlp_native_v1_r3_typed; end; out=registrationReadback(row,typed);`
- L37: `for z={raw,account,log,id}, v=z{1}; assert(isequaln(pub('hash',v.path),v)); end`
- L39: `v=load(raw.path,'payload'); p=v.payload; gate=projectionGate(p.stats,p.projection,typed);`
- L40: `d=pub('readjson',id.path); a=pub('readjson',account.path);`
- L41: `assert(isequaln(gate,p.projection.gate)&&isequaln(d.projection,jsondecode(jsonencode(gate)))&&isequaln(d.raw,raw)&&isequaln(d.account,account)&&isequaln(d.log,log),'R3:StatsProjectionEvidence','Projection raw/receipt mismatch');`
- L42: `assert(accountReadback(a,p.stats,p.ledger),'R3:AccountReadback','Raw statistics/account/ledger mismatch');`
- L44: `assert(isequaln(d.diagnostic,jsondecode(jsonencode(dExpected))),'R3:DiagnosticReadback','Diagnostic payload/log mismatch');`
- L64: `assert(isequaln(n0_fast_pub('hash',id.path),id)); r=n0_fast_pub('readjson',id.path);`
- L72: `function ok=registrationReadback(r,typed)`
- L97: `function out=projectionGate(stats,p,typed)`
- L110: `function out=accountReadback(a,stats,v)`
- L124: `out=isequal(a.fields_present,present)&&isequal(a.native_calls(:),calls(:))&&isequal(a.native_wall_s(:),wall(:))&&isequal(a.native_cpu_s(:),cpu(:))&&a.stats_known==known&&a.counts_match==(known&&isequal(calls(:),v.T(:)))&&a.eligible==(known&&isempty(extra)&&v.eligible&&isequal(calls(:),v.T(:)))&&isequal(sort(cellstr(string(a.unexpected_paths(:)))),sort(cellstr(string(extra(:)))))&&isequaln(a.ledger,jsondecode(jsonenco`

### Source/controllers/nmpc/fast/n0_fast_nlp_native_v1_r3_build.m
- L28: `phase='named_registration'; requested=names{k}; emit(sprintf('%s_registration_intent_%d.json',prefix,k),struct('requested',requested,'attempt',1)); f=solver.get_function(names{k}); cb=owners{k};`
- L49: `try, emit(sprintf('%s_registration_%d.json',prefix,k),row); catch W, n0_fast_nlp_native_v1_r3_first(emit,sprintf('%s_registration_%d_failure.json',prefix,k),primary,W.identifier); end`
- L55: `zrow=n0_fast_pub('readjson',id.path);`
- L56: `assert(zrow.pass&&n0_fast_nlp_native_v1_r3_schema('registration_readback',zrow)&&isequaln(n0_fast_pub('hash',id.path),id));`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_invoke.m
- L23: `try, emit([prefix '_projection_names.json'],row); catch W, n0_fast_nlp_native_v1_r3_first(emit,[prefix '_projection_names_failure.json'],primary,W.identifier); end`
- L26: `emit([prefix '_projection_names.json'],row);`
- L29: `emit([prefix '_projection_inputs.json'],struct('class',class(args),'shape',size(args),'count',numel(args)));`
- L32: `emit([prefix '_projection_outputs.json'],struct('class',class(allout),'shape',size(allout),'count',numel(allout)));`
- L38: `emit([prefix '_projection.json'],struct('input_names',{inNames},'output_names',{outNames(1:5)},'omitted_output','lam_p','native_memory_index',1,'construction_s',projection_s,'regularity_check',true,'numeric_calls',0));`
- L39: `emit([prefix '_intent.json'],struct('attempt',1,'z',z,'p',p,'lbx',lb,'ubx',ub,'lbg','NEGATIVE_INFINITY','ubg',ubg,'lam_x0',zeros(size(z)),'lam_g0',zeros(size(ubg))));`
- L54: `[values,errors,first]=channel.collect({@()raw([prefix '_return.mat'],result),@()publishAccount(ledger,stats,emit,prefix),@()logwrite([prefix '_native.log'],transcript)});`
- L87: `result.final_ledger=emit([prefix '_ledger_final.json'],ledger.snapshot());`
- L129: `v=n0_fast_pub('readjson',id.path); assert(n0_fast_nlp_native_v1_r3_schema('account_readback',v,stats,account.ledger));`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_channel.m
- L11: `function id=emit(name,obj)`
- L13: `id=track('json',name,obj,2^16);`
- L20: `track('json',[name '_publication_failure.json'],fault,2^16);`
- L28: `function id=raw(name,obj), id=track('mat',name,obj,2^20); end`
- L29: `function id=logwrite(name,obj), id=track('log',name,obj,2^21); end`
- L30: `function id=sized(name,obj,cap), assert(q0); id=track('json',name,obj,cap); end`
- L31: `function id=frozen(name,obj), assert(q0); id=track('frozen',name,obj,2^16); end`
- L32: `function id=track(kind,name,obj,cap)`
- L42: `id=pub('json',fullfile(stage,name),obj);`
- L54: `function v=summary()`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_qualify.m
- L8: `proof.direct=true; proof.direct_receipt=emit('fixture_direct_inherited.json',struct('source',history.direct,'count',20,'pass',true,'actual_replayed',0,'original_head',history.head));`
- L11: `proof.inherited=emit('fixture_r1_inherited.json',struct('inventory',history.inventory,'session',history.session,'inventory_count',8,'session_count',9,'actual_replayed',0,'pass',true));`
- L15: `proof.q0=emit('fixture_q0_inherited.json',struct('source',history.q0.result,'archive',history.q0.archive,'marker',history.q0.marker,'decoder',history.q0.decoder,'count',24,'total_count',63,'suite',history.q0.suite,'parser',history.q0.parser,'wrapper_audit',history.q0.wrapper_audit,'launcher_return',history.q0.launcher_return,'identity_inventory',history.q0.identity_inventory,'actual_replayed',0,'pass',true));`
- L24: `emit([prefix '_build_intent.json'],struct('attempt',1,'controlled_failure',logical(fail)));`
- L27: `emit([prefix '_build_done.json'],struct('registration',{registration},'options',options,'build_s',toc(bt)));`
- L35: `emit([prefix '_ownership_cleared.json'],struct('solver_cleared_before_owners',true,'unload_verified',false));`
- L52: `emit([prefix '_qualified.json'],struct('pass',true,'guard_work',count,'ledger',L.snapshot(),'return_raw',r.raw,'account',r.account_receipt,'log',r.transcript,'diagnostic',r.diagnostic_receipt));`
- L61: `proof.receipt=emit('qualification_done.json',proof);`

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
- L60: `out.solver_exception=raw('solver_B_exception.mat',struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack));`
- L64: `try, emit('case_B_partial_ledger.json',L.snapshot()); catch W, n0_fast_nlp_native_v1_r3_first(emit,'case_B_partial_publication_failure.json',E,struct('secondary',W.identifier,'ledger',L.snapshot())); end`
- L67: `v=L.snapshot(); out.final_ledger=emit('case_B_final_ledger.json',v);`
- L69: `out.case_B_done=emit('case_B_done.json',struct('pass',out.solver_accepted,'status',out.status,'ledger',out.final_ledger));`
- L76: `L.latch('CACHE_ACCOUNTING_MISMATCH',0); emit('solver_B_cache_hold.json',delta); return`
- L84: `emit('diagnostic_B_graph_intent.json',struct('attempt',1)); tt=tic;`
- L86: `gid=raw('diagnostic_B_graph.mat',qf); emit('diagnostic_B_graph_done.json',struct('raw',gid,'elapsed_s',toc(tt)));`
- L87: `L.checkLive(); emit('diagnostic_B_hessian_intent.json',struct('attempt',1)); tt=tic;`
- L89: `[d,details]=kkt(v,qf,HH); hid=raw('diagnostic_B_kkt.mat',details);`
- L90: `emit('diagnostic_B_hessian_done.json',struct('raw',hid,'elapsed_s',toc(tt),'diagnostic',d));`
- L93: `L.checkLive(); emit('verifier_B_intent.json',struct('attempt',1,'adapter_flag',1,'native_status',ss.return_status)); tt=tic;`
- L95: `vid=raw('verifier_B_result.mat',struct('verification',ver,'prediction',pa));`
- L96: `emit('verifier_B_done.json',struct('raw',vid,'accepted',ver.accepted,'status',ver.status,'elapsed_s',toc(tt)));`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_suite.m
- L16: `v=pub('readjson',rp); normv=pub('readjson',np); assert(normv.valid==(k==1));`
- L18: `record(prefix,struct('expected_error',want,'actual_error',got,'raw',pub('hash',rp),'normalized',pub('hash',np)));`
- L25: `p=reject(@()ch.frozen(g,x)); q=reject(@()emit(f,x));`
- L29: `prefix='Q0_J07'; x=repmat('x',1,65536); q=reject(@()emit([prefix '_overflow.json'],x)); assert(strcmp(q,'R3:JSONBound')&&~isfile(fullfile(stage,[prefix '_overflow.json']))); record(prefix,struct('error',q,'input_count',numel(x),'destination_absent',true));`
- L42: `sid=raw('Q0_schema_inputs.mat',struct('classification','SYNTHETIC_SCHEMA_FIXTURE','actions',{actions},'inputs',{vals},'expected',want));`
- L48: `id=raw('Q0_M01_typed.mat',v); w=load(id.path,'payload'); assert(isequaln(w.payload,v)&&isequal(typecast(w.payload.numeric,'uint64'),typecast(v.numeric,'uint64'))); record('Q0_M01',struct('typed',id,'bit_roundtrip',true));`
- L49: `x=zeros(1,130000); q=reject(@()raw('Q0_M02_overflow.mat',x)); assert(strcmp(q,'R3:MATBound')&&~isfile(fullfile(stage,'Q0_M02_overflow.mat'))&&~isfile(fullfile(stage,'Q0_M02_overflow.mat.work.mat'))); record('Q0_M02',struct('error',q,'destination_absent',true,'input_count',numel(x)));`
- L50: `id=logwrite('Q0_L01.log',sprintf('SYNTHETIC_SCHEMA_FIXTURE\n')); assert(strcmp(fileread(id.path),sprintf('SYNTHETIC_SCHEMA_FIXTURE\n'))); record('Q0_L01',struct('log',id));`
- L51: `x=repmat('x',1,2^21+1); q=reject(@()logwrite('Q0_L02.log',x)); assert(strcmp(q,'NATIVE:TranscriptBound')&&~isfile(fullfile(stage,'Q0_L02.log'))); ov=pub('readjson',fullfile(stage,'Q0_L02.log_overflow.json')); assert(ov.bytes==2^21+1&&~ov.full_transcript_published); record('Q0_L02',struct('error',q,'overflow',pub('hash',fullfile(stage,'Q0_L02.log_overflow.json'))));`
- L53: `id=emit('Q0_F01_existing.json',struct('classification','SYNTHETIC_SCHEMA_FIXTURE')); first=MException('Q0:Primary','Primary synthetic fault');`
- L55: `assert(strcmp(f.primary_id,'Q0:Primary')&&strcmp(f.secondary_id,'FASTPUB:Exists')&&~f.written&&isequaln(pub('hash',id.path),id)); record('Q0_F01',struct('first',f,'unchanged',id));`
- L56: `id=emit('Q0_F02_fatal.json',struct('classification','SYNTHETIC_SCHEMA_FIXTURE'));`
- L58: `z=ch.emit('Q0_F02_fatal.json',first); fault=ch.fault(); assert(isempty(z)&&fault.present&&strcmp(fault.first.reason,'Q0:Primary')&&strcmp(fault.id,'FASTPUB:Exists')&&isequaln(pub('hash',id.path),id)); record('Q0_F02',struct('fault',fault,'unchanged',id,'secondary',pub('hash',fullfile(stage,'Q0_F02_fatal.json_publication_failure.json'))));`
- L61: `sentinel=raw('Q0_F03_raw.mat',struct('classification','SYNTHETIC_SCHEMA_FIXTURE'));`
- L62: `[values,errors,first]=ch.collect({@()raw('Q0_F03_raw.mat',struct('replacement_forbidden',true)),@()emit('Q0_F03_account.json',struct('classification','SYNTHETIC_SCHEMA_FIXTURE','not_solver_account',true)),@()logwrite('Q0_F03.log','SYNTHETIC_SCHEMA_FIXTURE')});`
- L63: `assert(~isempty(first)&&strcmp(first.identifier,'R3:MATExists')&&strcmp(first.identifier,errors{1}.id)&&isempty(values{1})&&isempty(errors{2})&&isempty(errors{3})&&isequaln(pub('hash',sentinel.path),sentinel)&&isequaln(pub('hash',values{2}.path),values{2})&&isequaln(pub('hash',values{3}.path),values{3}));`
- L70: `read=pub('readjson',link.path); got=n0_fast_nlp_native_v1_r3_schema('registration_readback',read);`
- L75: `log=logwrite('Q0_projection.log',sprintf('SYNTHETIC_SCHEMA_FIXTURE\nError in NATIVE:FixtureTrial\n'));`
- L83: `av=pub('readjson',aId.path); assert(n0_fast_nlp_native_v1_r3_schema('account_readback',av,p.stats,p.ledger));`
- L84: `rawId=raw([id '_return.mat'],p);`
- L94: `out.receipt=emit('Q0_SUITE.json',out);`
- L98: `link=emit([id '_result.json'],row);`
- L99: `v=pub('readjson',link.path); assert(v.pass&&strcmp(v.id,id)&&strcmp(v.classification,'SYNTHETIC_SCHEMA_FIXTURE')&&isequaln(pub('hash',link.path),link));`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_verify.m
- L3: `assert(isequaln(pub('hash',id.path),id)); v=pub('readjson',id.path);`
- L11: `a=rows{k}; assert(strcmpi(a.path,fullfile(fileparts(id.path),[ids{k} '_result.json']))&&isequaln(pub('hash',a.path),a));`
- L12: `q=pub('readjson',a.path); assert(q.pass&&strcmp(q.id,ids{k})&&strcmp(q.classification,'SYNTHETIC_SCHEMA_FIXTURE'));`
- L17: `raw=pub('readjson',q.raw.path); norm=pub('readjson',q.normalized.path); assert(norm.valid==(k==1)&&norm.supported==(k==1)&&strcmp(raw.schema,'R3_INVENTORY_V1')); expectedReceipt=[1 22 20 19 21]; assert(isequaln(norm,n0_fast_nlp_native_v1_r3_decoder('expected',expectedReceipt(k))));`
- L31: `x=load(q.typed_inputs.path,'payload'); expected=recipe('S'); assert(strcmpi(q.typed_inputs.path,fullfile(fileparts(id.path),'Q0_schema_inputs.mat'))&&n0_fast_nlp_native_v1_r3_typed('exact',{x.payload,expected})&&strcmp(q.action,expected.actions{j}));`
- L33: `check(pub,q.typed); x=load(q.typed.path,'payload'); expected=recipe('M'); assert(strcmpi(q.typed.path,fullfile(fileparts(id.path),'Q0_M01_typed.mat'))&&q.bit_roundtrip&&n0_fast_nlp_native_v1_r3_typed('exact',{x.payload,expected})&&isequal(typecast(x.payload.numeric,'uint64'),typecast(expected.numeric,'uint64')));`
- L39: `check(pub,q.overflow); assert(strcmpi(q.overflow.path,fullfile(fileparts(id.path),'Q0_L02.log_overflow.json'))); x=pub('readjson',q.overflow.path); assert(strcmp(q.error,'NATIVE:TranscriptBound')&&x.bytes==2^21+1&&~x.full_transcript_published&&strcmp(x.status,'HOLD')&&strcmp(x.sha256,digest(repmat(uint8(120),1,2^21+1)))); absent(fileparts(id.path),'Q0_L02.log');`
- L43: `check(pub,q.unchanged); check(pub,q.secondary); assert(strcmpi(q.unchanged.path,fullfile(fileparts(id.path),'Q0_F02_fatal.json'))&&strcmpi(q.secondary.path,fullfile(fileparts(id.path),'Q0_F02_fatal.json_publication_failure.json'))); assert(q.fault.present&&strcmp(q.fault.first.reason,'Q0:Primary')&&strcmp(q.fault.id,'FASTPUB:Exists')&&isequaln(pub('readjson',q.secondary.path),q.fault)); sentinel(pub,q.unchanged); z=q`
- L46: `x=load(q.raw_unchanged.path,'payload'); assert(n0_fast_nlp_native_v1_r3_typed('exact',{x.payload,struct('classification','SYNTHETIC_SCHEMA_FIXTURE')}));`
- L47: `a=pub('readjson',q.account.path); assert(isequaln(a,struct('classification','SYNTHETIC_SCHEMA_FIXTURE','not_solver_account',true)));`
- L50: `assert(isequaln(pub('readjson',q.registration.path),jsondecode(jsonencode(spec.payload))));`
- L54: `x=load(q.raw.path,'payload'); p=x.payload; g=p.projection.gate; p.projection=rmfield(p.projection,'gate');`
- L58: `a=pub('readjson',q.account.path); expectedAccount=spec.account;`
- L59: `assert(isequaln(a,jsondecode(jsonencode(expectedAccount)))&&strcmp(a.ledger.reason,'NATIVE:FixtureTrial'));`
- L60: `d=pub('readjson',q.diagnostic.path); expectedDiagnostic=struct('diagnostic',spec.diagnostic,'projection',g,'raw',q.raw,'account',q.account,'log',q.log);`
- L61: `assert(isequaln(d,jsondecode(jsonencode(expectedDiagnostic)))&&strcmp(fileread(q.log.path),sprintf('SYNTHETIC_SCHEMA_FIXTURE\nError in NATIVE:FixtureTrial\n')));`
- L67: `function check(pub,id), assert(isequaln(pub('hash',id.path),id)); end`
- L72: `assert(isequaln(pub('readjson',id.path),struct('classification','SYNTHETIC_SCHEMA_FIXTURE')));`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_gate.m
- L15: `mp='Results/T004/FAST_A/FAST_Q5B_NLP_NATIVE_V1_R3_MANIFEST.json'; mid=pub('hash',fullfile(repo,strrep(mp,'/','\'))); assert(strcmp(mid.sha256,ms));`
- L16: `sm=pub('readjson',mid.path); assert(strcmp(sm.parent,base)&&strcmp(sm.correction_parent,'6224c2873bf12e767a100e30796ea814fa6ab3f6')&&strcmp(sm.self_excluded,mp)&&strcmp(sm.runtime,'PROPOSED_HELD'));`
- L17: `p=rows(sm.preserved); a=rows(sm.added); rr=rows(pub('readjson',old.source_pre.path));`
- L26: `b=git(repo,sprintf('rev-parse "HEAD:%s"',n)); assert(strcmp(git(repo,sprintf('hash-object --no-filters -- "%s"',file)),b)); id=pub('hash',file);`
- L57: `ret=pub('hash',fullfile(folder,'Q0_RETURN.json')); arc=pub('hash',[folder '.zip']);`
- L59: `lid=pub('hash',fullfile(folder,'LAUNCHER_RETURN.json')); assert(strcmp(lid.sha256,launchsha));`
- L60: `lr=pub('readjson',lid.path); assert(strcmp(lr.status,'Q0_RECORDED_PENDING_SA')&&lr.entry_called&&lr.entry_returned&&lr.retry_count==0&&lr.pid==pid&&strcmp(lr.head,head)&&strcmp(lr.manifest_sha256,ms)&&isequaln(lr.result.return_receipt,ret)&&isequaln(lr.result.archive,arc));`
- L61: `assert(isequaln(pub('hash',lr.return_session.path),lr.return_session));`
- L62: `q=pub('readjson',ret.path); assert(strcmp(q.status,'Q0_RECORDED_PENDING_SA')&&q.postpublication_checks_completed&&q.cleanup_pass&&q.identity_pass&&q.pid==pid&&strcmp(q.head,head)&&strcmp(q.manifest_sha256,ms)&&strcmp(q.token,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_GO')&&q.consumed&&q.retry_count==0&&isequaln(q.archive,arc));`
- L63: `result=q.result; assert(strcmpi(result.path,fullfile(folder,'Q0_RESULT.json'))&&isequaln(pub('hash',result.path),result));`
- L64: `rr=pub('readjson',result.path);`
- L66: `mark=rr.marker; assert(strcmpi(mark.path,fullfile(root,'FAST_A',['CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_' head '.marker']))&&mark.bytes==0&&mark.crc32==0&&strcmp(mark.sha256,markerSHA)&&strcmp(markerSHA,'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855')&&isequaln(pub('hash',mark.path),mark));`
- L74: `initial=linked(pub,lr.initial_session,fullfile(folder,'launcher_session_initial.json'));`
- L75: `launchPre=linked(pub,lr.preflight,fullfile(folder,'launcher_preflight.json'));`
- L76: `launchIntent=linked(pub,lr.entry_intent,fullfile(folder,'launcher_entry_intent.json'));`
- L77: `restored=linked(pub,lr.return_session,fullfile(folder,'launcher_session_return.json'));`
- L82: `session=linked(pub,rr.session_initial,fullfile(folder,'stage','session_initial.json'));`
- L83: `after=linked(pub,rr.session_restored,fullfile(folder,'stage','session_restored.json'));`
- L85: `p1=linked(pub,rr.source_pre,fullfile(folder,'stage','source_pre.json')); p2=linked(pub,rr.source_post,fullfile(folder,'stage','source_post.json'));`
- L86: `h1=linked(pub,rr.history_pre,fullfile(folder,'stage','history_pre.json')); h2=linked(pub,rr.history_post,fullfile(folder,'stage','history_post.json'));`
- L88: `assert(isequaln(p1,p2)&&isequaln(p1,jsondecode(jsonencode(nowSource)))&&isequaln(h1,h2)&&isequaln(h1,jsondecode(jsonencode(history)))&&strcmp(rr.source_pre.sha256,rr.source_post.sha256)&&strcmp(rr.history_pre.sha256,rr.history_post.sha256));`
- L98: `mf=pub('readjson',fullfile(repo,'Results','T004','FAST_A','FAST_Q5B_NLP_NATIVE_V1_R3_MANIFEST.json'));`
- L100: `specs=n0_fast_nlp_native_v1_r3_q0_gate('parser_specs',pub); parser=rows(linked(pub,rr.parser,fullfile(folder,'stage','q0_parser.json')));`
- L103: `a=parser{k}; p=fullfile(repo,strrep(specs{k}.path,'/','\')); [~,nm]=fileparts(p); assert(a.id==k&&strcmp(a.name,nm)&&strcmpi(a.path,p)&&a.arity==specs{k}.arity&&a.pass&&isequaln(pub('hash',p),a.identity));`
- L105: `wa=linked(pub,rr.wrapper_audit,fullfile(folder,'stage','wrapper_readonly.json')); wr=rows(wa.rows); expected=wrapperRows(pub,history); unresolved=0;`
- L108: `a=linked(pub,wr{k},fullfile(folder,'stage',sprintf('wrapper_%02d.json',k))); assert(isequaln(a,jsondecode(jsonencode(expected{k}))));`
- L118: `started=pub('readjson',fullfile(folder,'stage','STARTED.json'));`
- L120: `term=linked(pub,rr.stage_terminal,fullfile(folder,'stage','terminal.json'));`
- L121: `ot=linked(pub,rr.outer_terminal,fullfile(folder,'outer','terminal.json'));`
- L125: `verifyArchive(pub,fullfile(folder,'stage'),rr.stage_archive,28*2^20);`
- L126: `verifyArchive(pub,fullfile(folder,'outer'),rr.outer_archive,3*2^20);`
- L127: `verifyArchive(pub,fullfile(folder,'bundle'),arc,40*2^20);`
- L128: `copies={result,rr.stage_archive,rr.outer_archive,pub('hash',[rr.stage_archive.path '.sha256']),pub('hash',[rr.outer_archive.path '.sha256']),lr.initial_session,lr.preflight,lr.entry_intent};`
- L131: `a=copies{k}; [~,bn,ext]=fileparts(a.path); expectedNames{k}=[bn ext]; b=pub('hash',fullfile(folder,'bundle',expectedNames{k})); assert(same(a,b));`
- L134: `inv=inventory(pub,folder,arc,mark);`
- L137: `v=varargin{1}; assert(isequaln(inventory(pub,fileparts(v.result.path),v.archive,v.marker),v.identity_inventory),'R3:Q0Mutation','Complete Q0 immutable inventory changed');`
- L157: `function v=linked(pub,id,path)`
- L158: `assert(strcmpi(id.path,path)&&isequaln(pub('hash',path),id)); v=pub('readjson',path);`
- L164: `d=rows(pub('readjson',h.proof_pre{3}.path)); dp=cellfun(@(x)x.path,d,'UniformOutput',false);`
- L170: `id=pub('hash',dp{idx}); assert(isequaln(id,d{idx})); ss=selectors{k}; items=cell(numel(ss),1); unresolved=0;`
- L210: `mf=pub('hash',fullfile(stage,'archive_manifest.json')); tr=pub('hash',fullfile(stage,'terminal.json'));`
- L213: `function verifyArchive(pub,folder,id,cap)`
- L214: `assert(isequaln(pub('hash',id.path),id)&&id.bytes<=cap&&strcmp(strtrim(fileread([id.path '.sha256'])),id.sha256));`
- L215: `mf=rows(pub('readjson',fullfile(folder,'archive_manifest.json'))); a=pub('hash',fullfile(folder,'archive_manifest.json')); mf{end+1}=a;`
- L219: `a=mf{k}; assert(strcmpi(fileparts(a.path),folder)&&isequaln(pub('hash',a.path),a)); [~,n,x]=fileparts(a.path); names{k}=[n x]; b=pub('hash',fullfile([id.path '.verify'],names{k})); assert(same(a,b));`
- L231: `function v=inventory(pub,folder,arc,marker)`
- L236: `assert(strcmpi(arc.path,[folder '.zip'])&&isequaln(pub('hash',arc.path),arc)&&isequaln(pub('hash',marker.path),marker));`
- L244: `assert(~endsWith(p,{'.partial','.work.mat','.partial.zip'})); a=pub('hash',p); ids{k}=a; total=total+a.bytes; files=files+1;`
- L247: `side=pub('hash',[arc.path '.sha256']); assert(strcmp(strtrim(fileread(side.path)),arc.sha256)); ids(end-2:end)={arc;side;marker}; total=total+arc.bytes+side.bytes;`
- L249: `raw=unicode2native(jsonencode(ids),'UTF-8'); assert(numel(raw)<=2^19); v=struct('files',files+3,'directories',numel(d)-files,'bytes',total,'sha256',digest(raw));`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_q0_entry.m
- L25: `raw=pub('hash',fullfile(root,'FAST_Q5B_NLP_NATIVE_V1_R1_7f7bd408-a471-4ed7-a725-212ae9e98cf0','stage','fixture_native_0_inventory_raw.json'));`
- L27: `q=pub('readjson',raw.path); assert(isequal(q.char_codes,double(n0_fast_nlp_native_v1_r3_decoder('matrix'))));`
- L28: `rec.parser=emit('q0_parser.json',pureParser(repo,pub,gate)); % only pure MATLAB source`
- L30: `for j=1:10, wlinks{j}=emit(sprintf('wrapper_%02d.json',j),wr{j}); unresolved=unresolved+wr{j}.unresolved_selectors; end`
- L31: `rec.wrapper_audit=emit('wrapper_readonly.json',struct('rows',{wlinks},'count',10,'actual_api_called',false,'actual_return_types_verified',false,'unresolved_selectors',unresolved,'host_binding','UNVERIFIED_NATIVE_RUNTIME'));`
- L33: `rec.size_plan=emit('size_plan.json',struct('json_attempts_max',140,'routine_json_cap',2^16,'mat_attempts_max',10,'mat_retained_max',8,'mat_cap',2^20,'mat_temp_peak_extra',2^20,'log_attempts_max',4,'log_retained_max',3,'log_cap',2^21,'source_proof_max',2,'source_cap',2^20,'history_proof_max',2,'history_cap',2^17,'session_cap',2^21,'stage_cap',24*2^20,'manifest_reserved_bytes',2^18,'stage_retained_max',156,'raw_cap',64`
- L36: `assert(java.io.File(marker).createNewFile(),'R3:Consumed','Exclusive marker failed'); rec.consumed=true; rec.marker=pub('hash',marker); assert(rec.marker.bytes==0&&rec.marker.crc32==0);`
- L37: `rec.status='STARTED'; emit('STARTED.json',rec);`
- L59: `if rec.consumed, assert(isequaln(pub('hash',marker),rec.marker)); end`
- L72: `if strcmp(rec.status,'Q0_RECORDED_PENDING_SA'), rec.resources=ch.summary(); end`
- L75: `z=ch.summary(); assert(z.json_attempts==127&&z.mat_attempts==10&&z.log_attempts==4&&z.overflow_count==1&&z.retained_count==124&&z.json_attempts==rec.resources.json_attempts+1&&z.retained_count==rec.resources.retained_count+1,'R3:Q0Counts','Exact Q0 resource inventory mismatch');`
- L80: `ids=cell(1,numel(d)); for j=1:numel(d), ids{j}=pub('hash',fullfile(stage,d(j).name)); end`
- L81: `assert(numel(unicode2native([jsonencode(ids,'PrettyPrint',true) newline],'UTF-8'))<=2^18&&bytes(stage)+2^18<=24*2^20);`
- L82: `sa=pub('archive',stage,fullfile(attempt,'stage.zip'),{'terminal.json'}); assert(sa.bytes<=28*2^20); verifyZip(pub,stage,sa); assert(bytes(stage)<=24*2^20);`
- L83: `os=write(pub,outer,'terminal.json',struct('status',rec.status,'stage_terminal',term,'stage_archive',sa,'cleanup_pass',cleanupOK,'identity_pass',identityOK),2^18);`
- L84: `oa=pub('archive',outer,fullfile(attempt,'outer.zip'),{'terminal.json'}); assert(oa.bytes<=3*2^20); verifyZip(pub,outer,oa);`
- L87: `result=write(pub,attempt,'Q0_RESULT.json',rec,2^18);`
- L89: `for k=1:3, launcherInputs{k}=pub('hash',fullfile(attempt,ln{k})); assert(launcherInputs{k}.bytes<=2^21); end`
- L90: `for item=[{result,sa,oa,pub('hash',[sa.path '.sha256']),pub('hash',[oa.path '.sha256'])} launcherInputs(:)']`
- L91: `a=item{1}; [~,bn,ext]=fileparts(a.path); b=readfile(a.path,28*2^20); copy=pub('bytes',fullfile(bundle,[bn ext]),b); assert(copy.bytes==a.bytes&&copy.crc32==a.crc32&&strcmp(copy.sha256,a.sha256));`
- L94: `arc=pub('archive',bundle,[attempt '.zip'],{'Q0_RESULT.json','stage.zip','outer.zip','launcher_session_initial.json','launcher_preflight.json','launcher_entry_intent.json'}); assert(arc.bytes<=40*2^20); verifyZip(pub,bundle,arc);`
- L102: `rid=write(pub,attempt,'Q0_RETURN.json',ret,2^18);`
- L106: `if ~isempty(pub), try, write(pub,attempt,'Q0_PUBLICATION_HOLD.json',struct('status',final.status,'first_status',rec.status,'first_error',rec,'publication_error',errorData(E)),2^18); catch W, fprintf(2,'PRIMARY=%s SECONDARY=%s\n',E.identifier,W.identifier); end; end`
- L125: `v{j}=struct('id',j,'name',name,'path',actual,'arity',a,'identity',pub('hash',p),'pass',true);`
- L128: `function id=write(pub,folder,name,obj,cap)`
- L129: `assert(numel(unicode2native([jsonencode(obj,'PrettyPrint',true) newline],'UTF-8'))<=cap,'R3:ReceiptBound','Receipt exceeds cap');`
- L130: `id=pub('json',fullfile(folder,name),obj); assert(id.bytes<=cap&&isequaln(pub('hash',id.path),id));`
- L132: `function verifyZip(pub,folder,a)`
- L133: `assert(isequaln(pub('hash',a.path),a)&&strcmp(strtrim(fileread([a.path '.sha256'])),a.sha256));`
- L134: `m=pub('readjson',fullfile(folder,'archive_manifest.json')); if isstruct(m), m=num2cell(m); end`
- L137: `x=m{k}; assert(isequaln(pub('hash',x.path),x)); [~,n,e]=fileparts(x.path); y=pub('hash',fullfile([a.path '.verify'],[n e])); assert(x.bytes==y.bytes&&x.crc32==y.crc32&&strcmp(x.sha256,y.sha256));`
- L139: `x=pub('hash',fullfile(folder,'archive_manifest.json')); y=pub('hash',fullfile([a.path '.verify'],'archive_manifest.json')); assert(x.bytes==y.bytes&&x.crc32==y.crc32&&strcmp(x.sha256,y.sha256));`
- L142: `function b=readfile(p,cap)`
- L143: `d=dir(p); assert(isscalar(d)&&d.bytes<=cap); f=fopen(p,'rb'); assert(f>=0); own=onCleanup(@()fclose(f)); [b,n]=fread(f,d.bytes,'*uint8'); [~,er]=ferror(f); assert(n==d.bytes&&er==0); clear own`

### Source/experiments/T004/fast/n0_fast_nlp_native_v1_r3_offline_entry.m
- L34: `rec.initial_session=emit(pub,stage,'session_initial.json',initial,2^21);`
- L58: `rec.native_api=emit(pub,stage,'native_api.json',struct('names',{apiNames},'paths',{apiPaths},'casadi_version',char(casadi.CasadiMeta.version()),'solver_probe',false,'actual_qualification','AFTER_CONSUMPTION'),2^14);`
- L59: `rec.admission_session=emit(pub,stage,'session_admission.json',sessionFn('capture'),2^21);`
- L64: `[w,wi]=lastwarn; assert(isempty(w)&&isempty(wi)&&isequal(initial.handles,sort(fopen('all'))));`
- L78: `rec.size_plan=emit(pub,stage,'size_plan.json',struct('current_bytes',current,'reserved_bytes',reserve,'total_bound',64*2^20,'worker_reserved_bytes',workerReserve,'typed_mat_max',11,'mat_cap',2^20,'mat_temporary_peak_extra',2^20,'native_log_max',3,'native_log_cap',2^21,'routine_json_cap',2^16,'worker_json_max',100,'worker_stage_cap',44*2^20,'post_proof_reserved_bytes',postReserve,'publication_overhead_reserved_bytes',`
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
- L204: `sm=pub('readjson',mf.path); assert(strcmp(sm.parent,base)&&strcmp(sm.correction_parent,'6224c2873bf12e767a100e30796ea814fa6ab3f6')&&strcmp(sm.proposed_token,token)&&strcmp(sm.runtime,'PROPOSED_HELD')&&sm.final_tree_count==193&&strcmp(sm.self_excluded,mp));`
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
- L661: `iq=pub('readjson',q.q0.path); assert(iq.pass&&iq.count==24&&iq.total_count==63&&iq.actual_replayed==0&&isequaln(iq.decoder,q.decoder)&&iq.identity_inventory.files>0&&iq.identity_inventory.bytes<=224*2^20); verifyLinks(pub,{iq.source,iq.archive,iq.marker,iq.decoder,iq.suite,iq.parser,iq.wrapper_audit,iq.launcher_return});`
- L662: `dc=pub('readjson',q.decoder.path); assert(strcmp(dc.schema,'R3_DECODER_V1')&&dc.count==24&&dc.source.bytes==977&&strcmp(dc.source.sha256,'2d9785dccc4f9b3f381a596c7a446f4be948daa06a792cb80baa53f46f8d0b1d')); verifyLinks(pub,{dc.source});`
- L664: `nm=prefix{1}; iv=pub('readjson',fullfile(stage,[nm '_inventory_normalized.json'])); assert(iv.valid&&iv.supported&&isempty(iv.extra)&&isempty(iv.missing)&&isempty(iv.duplicates));`
- L665: `for j=1:5, rr=pub('readjson',fullfile(stage,sprintf('%s_registration_%d.json',nm,j))); assert(rr.pass&&strcmp(rr.type,'CallbackInternal')&&schemaFn('registration_readback',rr,typedFn)); end`
- L666: `rr=pub('readjson',fullfile(stage,[nm '_ownership_cleared.json'])); assert(rr.solver_cleared_before_owners&&~rr.unload_verified);`
- L668: `verifyLinks(pub,{q.receipt,q.direct_receipt,diag.solver.account,diag.solver.raw,diag.solver.log,diag.solver.ledger,diag.final_ledger,diag.case_B_done,diag.verifier});`
- L670: `f=pub('readjson',fullfile(stage,sprintf('fixture_native_%d_qualified.json',k)));`
- L671: `assert(f.pass); verifyLinks(pub,{f.return_raw,f.account,f.log,f.diagnostic});`
- L673: `a=pub('readjson',f.account.path); assert(a.stats_known&&a.counts_match);`
- L677: `x=pub('readjson',fullfile(stage,['init_' id{1} '_scalar_done.json'])); assert(x.pass&&all(x.errors<=1e-10)&&x.strict_feasible==strcmp(id{1},'A')); verifyLinks(pub,{x.raw});`
- L680: `a=pub('readjson',diag.solver.account.path); l=pub('readjson',diag.final_ledger.path);`
- L683: `v=load(diag.solver.raw.path,'payload'); assert(v.payload.confirmed&&isempty(v.payload.exception)&&islogical(v.payload.stats.success)&&isscalar(v.payload.stats.success)&&v.payload.stats.success&&strcmp(v.payload.stats.return_status,'Solve_Succeeded'));`
- L685: `vv=load(diag.verifier.path,'payload'); assert(vv.payload.verification.accepted&&strcmp(vv.payload.verification.status,'ACCEPTED'));`
- L686: `c=pub('readjson',diag.case_B_done.path); assert(c.pass&&strcmp(c.status,'NATIVE_OFFLINE_RECORDED_PENDING_SA')&&isequaln(c.ledger,diag.final_ledger));`
- L692: `else, id=emit(pub,stage,name,err(E),2^21); end`
- L697: `function n=jsonSize(data), n=numel(unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8')); end`
- L700: `save(tmp,'payload','-v7'); a=pub('hash',tmp); assert(a.bytes<=cap,'FA1:RawBound','MAT exceeds per-file limit');`
- L701: `v=load(tmp,'payload'); assert(isequaln(v.payload,payload),'FA1:MAT','MAT semantic mismatch');`
- L702: `fid=fopen(tmp,'rb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); [raw,n]=fread(fid,a.bytes,'*uint8'); [~,er]=ferror(fid); assert(n==a.bytes&&er==0); clear own`
- L703: `id=pub('bytes',dst,raw); assert(id.bytes==a.bytes&&id.crc32==a.crc32&&strcmp(id.sha256,a.sha256)); v=load(dst,'payload'); assert(isequaln(v.payload,payload)); delete(tmp);`
- L705: `function id=emit(pub,folder,name,data,cap)`
- L706: `assert(numel(unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8'))<=cap,'FA1:ReceiptBound','Receipt exceeds cap: %s',name);`
- L707: `id=pub('json',fullfile(folder,name),data); assert(id.bytes<=cap&&isequaln(pub('hash',id.path),id));`
- L723: `function verifySide(pub,a,s)`
- L724: `assert(isequaln(pub('hash',a.path),a)&&isequaln(pub('hash',s.path),s)&&strcmp(strtrim(fileread(s.path)),a.sha256));`
- L726: `function verifyArchive(pub,folder,a)`
- L727: `assert(isequaln(pub('hash',a.path),a)); mf=pub('readjson',fullfile(folder,'archive_manifest.json')); if isstruct(mf), mf=num2cell(mf); end`
- L730: `e=mf{k}; [~,n,ext]=fileparts(e.path); f=[n ext]; assert(strcmpi(e.path,fullfile(folder,f))&&isequaln(pub('hash',e.path),e));`
- L731: `x=pub('hash',fullfile([a.path '.verify'],f)); assert(x.bytes==e.bytes&&x.crc32==e.crc32&&strcmp(x.sha256,e.sha256));`
- L733: `x=pub('hash',fullfile(folder,'archive_manifest.json')); y=pub('hash',fullfile([a.path '.verify'],'archive_manifest.json')); assert(x.bytes==y.bytes&&x.crc32==y.crc32&&strcmp(x.sha256,y.sha256));`
- L744: `raw=uint8(unicode2native([jsonencode(data,'PrettyPrint',true) newline],'UTF-8')); assert(numel(raw)<=2^20);`
- L745: `fid=fopen(dst,'wb'); assert(fid>=0); own=onCleanup(@()fclose(fid)); n=fwrite(fid,raw,'uint8'); [~,er]=ferror(fid); assert(n==numel(raw)&&er==0); clear own`
- L746: `assert(isequaln(jsondecode(fileread(dst)),jsondecode(native2unicode(raw,'UTF-8'))));`

## Historical Section63 audit (reviewed parent, line numbers refer to prior source)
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

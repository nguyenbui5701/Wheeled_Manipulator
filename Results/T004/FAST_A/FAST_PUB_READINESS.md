# T004-FAST-PUB source/readiness audit — PROPOSED_HELD
Read Rules v1.4, Design Sections23–24, Task and SA review6103470607 at f1e758ee62a9c021b2495eb88a78eb3a3fc11d20. Immediate parent d118d7f96300bab45efba52460b715ef168dff37; accepted scoped R2 and R1 results carried, original OUTER_PUBLICATION_HOLD retained. Closed R2 token never reused. Three additions only: Source/experiments/T004/fast/n0_fast_pub.m (one public action dispatcher, nargin -2; all operations local), Results/T004/FAST_A/FAST_PUB_MANIFEST.json (105 preserved tree pins, two added payloads, self excluded, twelve original pins and frozen one fixture), Results/T004/FAST_A/FAST_PUB_READINESS.md (audit). No modification/deletion. No Design/Task changes.
## API and ownership audit
- Frozen t004_io.m is untouched; its line18 public recursive readback is deliberately not called. FAST local readJSON/writeJSON/publishBytes/identity/archive dispatch all in the same .m file; no call to public entry from local functions. Captured handle is used after actual Path/CWD restoration; which('n0_fast_pub') must be empty and same session/handles/warnings before and after. No path re-add, warning reset, CasADi init or optimization.
- Binary checked fopen/fread/fwrite/fseek/ferror/ftell/fclose use owned handles; partial files exclusively created via Java createNewFile; immutable new private directories, canonical paths; sync and same-directory Java ATOMIC_MOVE; before/after identity and byte equality. Assumes single authorized writer in unique private attempt (no adversarial concurrent destination creation); no replacement option or fallback. Preserve partials. UTF-8 validation and byte roundtrip, decode before and after publication, local semantic readback. JSON data-model semantics only, not MAT bit/class/shape preservation: standard JSON number/array/string normalization; reject unsupported classes, sparse/complex/nonfinite numbers, unsafe integers, missing strings and char matrices. Raw historical bytes copied, never re-encoded.
- Flat ZIP inventory unique exact safe names, bounded total, verify Java entry CRC/size, unzip into fresh private verification directory, independently SHA/CRC/size rehash each member and source, atomic ZIP and sidecar. Recovery and fixture each have distinct dispositions; outer archive/terminal/final postpublication checks. Original missing disposition not reconstructed.
- Existing stage ZIP read-only Java ZipFile and NIO Channels/ByteBuffer bounded member read, SHA/CRC check all18 plus manifest/terminal, 19 exact entries. Seven original outer raw pins plus stage archive/sidecar/disposition/log/terminal pinned. Stage/outer receipt reconciliation, original HOLD retained, old 15+23+8+3+2+2 historical receipt paths checked, three FAST markers, optional siblings inventoried without acceptance. Rehash source/evidence before and after, separate copy mapping original-relative path/SHA/CRC/size. Manual transport only a provenance pin, optional if present on Owner disk, never considered original runtime publication. All twelve pins now include exact byte length/CRC32/SHA256; computed length/CRC from the previously supplied stage and outer archives/sidecars/dispositions/logs, without executing any scientific suite. Historical source_pre/post SHA and 105 source rows reconcile against original tree; outer preflight/intent/terminal carry-through checked. Separate outer_packaging.log captured after recovery/fixture publication log closes.
- One plain nested JSON fixture including exact semantic check, one overwrite refusal only against fixture-owned file; same local JSON/ZIP/sidecar operations after restoring session, no graph or runtime scientific qualification. New marker only after preflight/attestation/ref/resource/history recheck. STOP before marker, HOLD/POST_PUBLICATION_HOLD after consumption; no automatic retry. If early launcher cannot resolve helper, preserve separate raw STOP receipt. All previous files/markers immutable.
- Actual MATLAB R2023b U7 / Java NIO behavior / captured handle resolution / ZIP and publication on Owner disk NOT_RUN. No actual parser check or native execution here. File-handle checks are scoped; no native memory proof. No benchmark/lifecycle/Q12/Q3/G2/FD/equivalence/Python suite replay, tuning/acados, T003/T005, merge or closed-loop release.
## Focused static assertions (source text only)
- PASS — no public recursive invocation
- PASS — no frozen helper call
- PASS — no solver or graph call
- PASS — local JSON readback
- PASS — exclusive partial creation
- PASS — archive local manifest and sidecar
- PASS — atomic publish and sync
- PASS — archive CRC and extracted SHA
- PASS — post-restore actual run gate
- PASS — one marker create site
- PASS — history pre/post same
- PASS — source pre/post same
- PASS — one fixture
- PASS — original HOLD literal retained
- PASS — no warning reset/suppression

Additional focused checks: 12/12 exact length/CRC/SHA pins (source data); source reconciliation against stage/outer 105 rows; separate outer packaging log captured and rehashed. No actual MATLAB invocation.

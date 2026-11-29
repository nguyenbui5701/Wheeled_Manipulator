function report=t003_fv_combined_r2(repo,src,owner,pdf,head,authA,authB,manifestSHA,fixtureSHA,outerDir)
% One Command Window; distinct held admissions. Segmented diaries, no retries.
assert(ispc&&usejava('jvm')&&strcmp(version('-release'),'2023b'));
tokens={'SA_R2A_F_READ_ONLY_GO','SA_R2B_V_WRITER_VERIFICATION_GO'}; auth={authA,authB};
assert(all(cellfun(@(x,y)strcmp(x,'HOLD')||strcmp(x,y),auth,tokens))&&any(strcmp(auth,tokens)),'R2FV:Held','No authorized stage');
canon=@(x)char(java.io.File(x).getCanonicalPath()); assert(strcmpi(canon(pwd),canon(repo)));
assert(strcmpi(canon(src),'D:\dktn\T003_R1_0ff76309\T003_EVIDENCE'));
roots={'D:\dktn\Results\T003_R2A','D:\dktn\Results\T003_R2B'}; names={'R2A_F','R2B_V'};
assert(strcmpi(fileparts(canon(outerDir)),roots{1})&&isfolder(outerDir));
diary(fullfile(outerDir,'combined.log')); diary on
fprintf('COMBINED_START %s\n',head);
manifestPath=fullfile(repo,'Results','T003','R2','FV_SOURCE_MANIFEST.json');
mi=t003_reader_file_identity_r2(manifestPath,manifestSHA); mf=jsondecode(fileread(manifestPath));
fp=fullfile(repo,'Results','T003','R2','FV_FIXTURE_MANIFEST.json'); fi=t003_reader_file_identity_r2(fp,fixtureSHA);
assert(strcmp(mf.fixture_manifest_sha256,fi.sha256)); frozen=jsondecode(fileread(fp));
assert(numel(frozen.B.ordered)==54&&numel(unique({frozen.B.ordered.id}))==54);
source=t003_fv_source_r2(repo,head); assert(numel(source)==mf.final_tree_count);
for k=1:numel(mf.source_readback)
 x=mf.source_readback(k); assert(any(cellfun(@(v)strcmp(v.path,x.path)&&strcmp(v.blob,x.blob)&&strcmp(v.sha256,x.sha256),source)));
end
inputs=t003_fv_inputs_r2(src,owner,pdf);
entryHandles=sort(fopen('all')); entryH5=t003_c3_h5_inventory_r2(); assert(entryH5.supported);
att=input('Confirm admitted stages unused, no active writers or other attempts, historical location complete: type FV_READ_ONLY_CONFIRMED: ','s');
assert(strcmp(att,'FV_READ_ONLY_CONFIRMED'));
assert(admit(true,tokens{1},tokens{1})&&~admit(false,tokens{2},tokens{2})&&~admit(true,'HOLD',tokens{2}));
assert(strcmp(disposeStatus('INDEPENDENT_HOLD',true,true),'INDEPENDENT_HOLD'));
assert(strcmp(disposeStatus('RECORDED_PENDING_SA',false,true),'PACKAGING_HOLD_RAW_PRESERVED'));
assert(strcmp(disposeStatus('RECORDED_PENDING_SA',true,false),'COMMON_OWNERSHIP_HOLD'));
t003_json_atomic_r2(fullfile(outerDir,'routing_qualification.json'),struct('status','PASS','cases',6,'no_marker',true));
report=cell(1,2); shared=true;
for k=1:2
 stage=names{k}; root=roots{k}; out=''; marker=''; consumed=false; stageLog=false; terminalID=[]; packageID=[];
 rec=struct('stage',stage,'status','STOP_NOT_INVOKED','authorization',auth{k},'head',head,'cwd',pwd,'source',src,'output','','marker','','owner_attestation',att,'utc_start',char(datetime('now','TimeZone','UTC')),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0,'scientific_trajectories',0,'function_called',false,'function_returned',false,'G3','HOLD');
 if ~admit(shared,auth{k},tokens{k})
  rec.status='NOT_ADMITTED_HOLD'; rec.shared_safe=shared; report{k}=rec;
  t003_json_atomic_r2(fullfile(outerDir,[stage '_disposition.json']),rec); continue
 end
 try
  if ~isfolder(root), [ok,msg]=mkdir(root); assert(ok,'%s',msg); end
  assert(strcmpi(canon(root),root)&&~startsWith([root filesep],[canon(repo) filesep],'IgnoreCase',true)&&~startsWith([root filesep],[canon(src) filesep],'IgnoreCase',true));
  assert(isempty(dir(fullfile(root,['CONSUMED_' stage '_*.marker']))),'R2FV:Consumed','Stage authorization previously consumed');
  old=dir(fullfile(root,[stage '_attempt_*'])); assert(~any([old.isdir]),'R2FV:Consumed','Prior attempt evidence, no automatic retry');
  out=fullfile(root,[stage '_attempt_' char(java.util.UUID.randomUUID())]); assert(java.io.File(out).mkdir());
  marker=fullfile(root,['CONSUMED_' stage '_' head '.marker']); rec.output=out; rec.marker=marker;
  rec.source_pre=source; rec.inputs_pre=inputs; rec.manifest=mi; rec.fixture=fi;
  assert(isequal(source,t003_fv_source_r2(repo,head))&&isequal(inputs,t003_fv_inputs_r2(src,owner,pdf)),'R2FV:CommonIntegrity','Common pre-admission integrity mismatch');
  t003_json_atomic_r2(fullfile(out,'admission.json'),rec);
  assert(java.io.File(marker).createNewFile(),'R2FV:Consumed','Stage already consumed'); consumed=true;
  fprintf('SEGMENT_STAGE_START %s %s\n',stage,out); diary off
  diary(fullfile(out,'runtime.log')); diary on; stageLog=true; lastwarn('');
  stageHandles=sort(fopen('all')); stageH5=t003_c3_h5_inventory_r2();
  rec.status='STARTED'; rec.consumed=true;
  [~,mem]=memory; free=double(java.io.File(root).getUsableSpace());
  if k==1, assert(free>=100e6&&mem.PhysicalMemory.Available>=256*2^20); else, assert(free>=10e9&&mem.PhysicalMemory.Available>=2*2^30); end
  rec.api=t003_fv_api_r2(out,inputs,stage); shared=shared&&rec.api.shared_safe;
  if strcmp(rec.api.status,'PASS')
   rec.function_called=true; t003_json_atomic_r2(fullfile(out,'runner_started.json'),rec);
   if k==1, rec.result=t003_recovery_f_r2(src,out,inputs,auth{k}); shared=shared&&rec.result.shared_safe;
   else, rec.result=t003_verify_writer_v_r2(src,out,inputs,auth{k},frozen,fi); end
   rec.function_returned=true; rec.status=rec.result.status;
  else, rec.status='API_GATE_HOLD'; end
 catch E
  if consumed, rec.status='FUNCTION_EXCEPTION_HOLD'; else, rec.status='STOP_NOT_INVOKED'; end
  rec.error_id=E.identifier; rec.error=getReport(E,'extended','hyperlinks','off'); rec.stack=E.stack; disp(rec.error);
  if strcmp(E.identifier,'R2FV:CommonIntegrity'), shared=false; end
 end
 if stageLog
  try
   rec.source_post=t003_fv_source_r2(repo,head); rec.inputs_post=t003_fv_inputs_r2(src,owner,pdf);
   rec.handles_before=stageHandles; rec.handles_after=sort(fopen('all')); rec.hdf_before=stageH5; rec.hdf_after=t003_c3_h5_inventory_r2();
   assert(isequal(source,rec.source_post)&&isequal(inputs,rec.inputs_post)&&isequal(stageHandles,rec.handles_after)&&isequal(stageH5,rec.hdf_after));
   rec.integrity=true;
  catch E
   shared=false; rec.integrity=false; rec.status='COMMON_INTEGRITY_HOLD'; rec.post_error=getReport(E,'extended','hyperlinks','off');
  end
  fprintf('SEGMENT_STAGE_END %s %s\n',stage,rec.status); diary off
  log=fileread(fullfile(out,'runtime.log')); rec.warning_lines=regexp(log,'(?m)^\s*Warning:.*$','match');
  if ~isempty(rec.warning_lines), rec.status='WARNING_HOLD'; shared=false; end
 end
 diary(fullfile(outerDir,'combined.log')); diary on
 rec.consumed=consumed; rec.marker_present=~isempty(marker)&&isfile(marker);
 rec.utc_end=char(datetime('now','TimeZone','UTC')); rec.shared_safe=shared;
 if ~isempty(out)&&isfolder(out)
  try
   t003_json_atomic_r2(fullfile(out,'terminal.json'),rec);
   terminalID=t003_reader_file_identity_r2(fullfile(out,'terminal.json'));
   pack=struct('terminal',terminalID,'status','HOLD','metadata_ok',false,'raw_ok',k==1);
   fprintf('SEGMENT_PACK_START %s\n',stage); diary off
   diary(fullfile(out,'packaging.log')); diary on; lastwarn('');
   try
  % Stage flat metadata/derived evidence plus nested bounded API and writer metadata.
  d=dir(fullfile(out,'**','*')); d=d(~[d.isdir]); paths={};
  for j=1:numel(d)
   f=fullfile(d(j).folder,d(j).name); n=strrep(f(numel(out)+2:end),'\','/');
   if strcmp(n,'packaging.log')||contains(n,'_verify/')||contains(n,'/staged/')||contains(n,'/reject_stage/'), continue; end
   if endsWith(n,'.json')||endsWith(n,'.log')||endsWith(n,'.json.partial')||endsWith(n,'.json.held')||endsWith(n,'metadata.mat')||endsWith(n,'_derived.mat')||endsWith(n,'.png')||endsWith(n,'mapped.zip')||endsWith(n,'mapped.zip.sha256')
    paths{end+1}=n;
   end
  end
  pack.archive=t003_fv_nested_archive_r2(out,sort(paths),[out '_metadata_stage'],[out '_metadata.zip']);
  % Selected bounded raw fixtures; large raw retained in place and hash-linked.
  pack.metadata_ok=true;
  if k==2
   paths={};
   for j=1:numel(d)
    f=fullfile(d(j).folder,d(j).name); n=strrep(f(numel(out)+2:end),'\','/');
    if ~isempty(regexp(n,'^(SMOKE_|SYN_B[0-3]_(FAIL_|ZERO/)|FAULT_|CORRUPT_)','once'))&&(endsWith(n,'.mat')||endsWith(n,'.mat.partial')||endsWith(n,'.mat.held'))
     paths{end+1}=n;
    end
   end
   if ~isempty(paths), pack.bounded_raw_archive=t003_fv_nested_archive_r2(out,sort(paths),[out '_raw_stage'],[out '_bounded_raw.zip']); end
  end

    if k==2, pack.raw_ok=isfield(pack,'bounded_raw_archive'); end
    pack.status='ARCHIVES_VERIFIED_PENDING_OUTER';
   catch E
    pack.status='PACKAGING_HOLD_RAW_PRESERVED'; pack.error_id=E.identifier; pack.error=getReport(E,'extended','hyperlinks','off'); disp(pack.error);
   end
   fprintf('SEGMENT_PACK_END %s %s\n',stage,pack.status); diary off
   pack.log=t003_reader_file_identity_r2(fullfile(out,'packaging.log'));
   pack.warning_lines=regexp(fileread(pack.log.path),'(?m)^\s*Warning:.*$','match');
   diary(fullfile(outerDir,'combined.log')); diary on
   if ~isempty(pack.warning_lines), shared=false; pack.status='WARNING_HOLD'; end
   pack.handles_after=sort(fopen('all')); pack.hdf_after=t003_c3_h5_inventory_r2();
   if ~isequal(entryHandles,pack.handles_after)||~isequal(entryH5,pack.hdf_after), shared=false; pack.status='COMMON_OWNERSHIP_HOLD'; end
   pack.shared_safe=shared;
   t003_json_atomic_r2(fullfile(out,'packaging_disposition.json'),pack);
   packageID=t003_reader_file_identity_r2(fullfile(out,'packaging_disposition.json'));
   outerOK=false;
   try
    outerArchive=t003_c2_archive_r2([out '_outer.zip'],{'terminal.json','packaging_disposition.json','packaging.log'},out);
    outerSide=t003_reader_file_identity_r2([out '_outer.zip.sha256']); outerOK=true;
   catch E
    rec.outer_error_id=E.identifier; rec.outer_error=getReport(E,'extended','hyperlinks','off'); disp(rec.outer_error);
   end
   rec.final_handles=sort(fopen('all')); rec.final_hdf=t003_c3_h5_inventory_r2(); [rec.final_warning,rec.final_warning_id]=lastwarn;
   shared=shared&&isequal(entryHandles,rec.final_handles)&&isequal(entryH5,rec.final_hdf)&&isempty(rec.final_warning);
   rec.status=disposeStatus(rec.status,pack.metadata_ok&&pack.raw_ok&&outerOK&&strcmp(pack.status,'ARCHIVES_VERIFIED_PENDING_OUTER'),shared);
   if outerOK, rec.outer_archive=outerArchive; rec.outer_sidecar=outerSide; end
  catch E
   diary off; diary(fullfile(outerDir,'combined.log')); diary on
   rec.status='PACKAGING_HOLD_RAW_PRESERVED'; rec.packaging_exception=getReport(E,'extended','hyperlinks','off'); disp(rec.packaging_exception);
   shared=shared&&isequal(entryHandles,sort(fopen('all')))&&isequal(entryH5,t003_c3_h5_inventory_r2());
  end
 else
  % A failed admission does not erase a prior independent stage.
  shared=shared&&isequal(entryHandles,sort(fopen('all')))&&isequal(entryH5,t003_c3_h5_inventory_r2());
 end
 rec.shared_safe=shared; if ~shared, rec.status='COMMON_INTEGRITY_OR_OWNERSHIP_HOLD'; end
 result=struct('stage',stage,'status',rec.status,'path',out,'shared_safe',shared,'consumed',consumed,'function_called',rec.function_called,'function_returned',rec.function_returned,'terminal',terminalID,'packaging',packageID,'disposition',rec);
 report{k}=result;
 t003_json_atomic_r2(fullfile(outerDir,[stage '_disposition.json']),result);
 if ~isempty(out)&&isfolder(out), t003_json_atomic_r2(fullfile(out,'final_disposition.json'),result); end
 fprintf('STAGE_FINAL %s %s %s\n',stage,rec.status,out);
end
fprintf('COMBINED_END NO_RETRY G3=HOLD\n'); diary off
end
function yes=admit(shared,authorization,token)
yes=shared&&strcmp(authorization,token);
end
function status=disposeStatus(status,archivesOK,shared)
if ~shared, status='COMMON_OWNERSHIP_HOLD'; elseif ~archivesOK, status='PACKAGING_HOLD_RAW_PRESERVED'; end
end

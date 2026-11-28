function report=t003_fv_combined_r2(repo,src,owner,pdf,head,authA,authB,manifestSHA)
% One Command Window, two independent one-use admissions; no scientific case driver.
assert(ispc&&usejava('jvm')&&strcmp(version('-release'),'2023b'));
tokens={'SA_R2A_F_READ_ONLY_GO','SA_R2B_V_WRITER_VERIFICATION_GO'}; auth={authA,authB};
assert(all(cellfun(@(x,y)strcmp(x,'HOLD')||strcmp(x,y),auth,tokens))&&any(strcmp(auth,tokens)),'R2FV:Held','No authorized stage');
canon=@(x)char(java.io.File(x).getCanonicalPath()); assert(strcmpi(canon(pwd),canon(repo)));
assert(strcmpi(canon(src),'D:\dktn\T003_R1_0ff76309\T003_EVIDENCE'));
roots={'D:\dktn\Results\T003_R2A','D:\dktn\Results\T003_R2B'}; names={'R2A_F','R2B_V'};
manifestPath=fullfile(repo,'Results','T003','R2','FV_SOURCE_MANIFEST.json');
mi=t003_reader_file_identity_r2(manifestPath,manifestSHA); mf=jsondecode(fileread(manifestPath));
source=t003_fv_source_r2(repo,head); assert(numel(source)==mf.final_tree_count);
for k=1:numel(mf.source_readback)
 x=mf.source_readback(k); assert(any(cellfun(@(v)strcmp(v.path,x.path)&&strcmp(v.blob,x.blob)&&strcmp(v.sha256,x.sha256),source)));
end
inputs=t003_fv_inputs_r2(src,owner,pdf);
entryHandles=sort(fopen('all')); entryH5=t003_c3_h5_inventory_r2(); assert(entryH5.supported);
att=input('Confirm both admitted stages unused, no active writers or other attempts, historical location complete: type FV_READ_ONLY_CONFIRMED: ','s');
assert(strcmp(att,'FV_READ_ONLY_CONFIRMED'));
report=cell(1,2); shared=true;
for k=1:2
 stage=names{k}; root=roots{k};
 if ~shared||~strcmp(auth{k},tokens{k}), report{k}=struct('stage',stage,'status','NOT_ADMITTED_HOLD'); continue; end
 if ~isfolder(root), [ok,msg]=mkdir(root); assert(ok,'%s',msg); end
 assert(strcmpi(canon(root),root)&&~startsWith([root filesep],[canon(repo) filesep],'IgnoreCase',true)&&~startsWith([root filesep],[canon(src) filesep],'IgnoreCase',true));
 assert(isempty(dir(fullfile(root,['CONSUMED_' stage '_*.marker']))),'R2FV:Consumed','Stage authorization previously consumed');
 old=dir(fullfile(root,[stage '_attempt_*'])); assert(~any([old.isdir]),'R2FV:Consumed','Prior attempt evidence, no automatic retry');
 out=fullfile(root,[stage '_attempt_' char(java.util.UUID.randomUUID())]); assert(java.io.File(out).mkdir());
 marker=fullfile(root,['CONSUMED_' stage '_' head '.marker']);
 lt=datetime('now','TimeZone','local');
 rec=struct('stage',stage,'status','STARTED','authorization',auth{k},'head',head,'cwd',pwd,'source',src,'output',out,'marker',marker,'owner_attestation',att,'utc_start',char(datetime('now','TimeZone','UTC')),'local_start',char(lt),'timezone',char(lt.TimeZone),'utc_offset',char(tzoffset(lt)),'version',version,'os',system_dependent('getos'),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0,'scientific_trajectories',0,'function_called',false,'function_returned',false,'G3','HOLD');
 rec.source_pre=source; rec.inputs_pre=inputs; rec.manifest=mi;
 t003_json_atomic_r2(fullfile(out,'admission.json'),rec);
 assert(java.io.File(marker).createNewFile(),'R2FV:Consumed','Stage already consumed');
 diary(fullfile(out,'runtime.log')); diary on; stageHandles=sort(fopen('all')); stageH5=t003_c3_h5_inventory_r2(); lastwarn('');
 try
  [~,mem]=memory; free=double(java.io.File(root).getUsableSpace());
  if k==1, assert(free>=100e6&&mem.PhysicalMemory.Available>=256*2^20); else, assert(free>=10e9&&mem.PhysicalMemory.Available>=2*2^30); end
  rec.api=t003_fv_api_r2(out,inputs,stage); shared=rec.api.shared_safe;
  if strcmp(rec.api.status,'PASS')
   rec.function_called=true;
   t003_json_atomic_r2(fullfile(out,'runner_started.json'),rec);
   if k==1, rec.result=t003_recovery_f_r2(src,out,inputs,auth{k}); shared=shared&&rec.result.shared_safe;
   else, rec.result=t003_verify_writer_v_r2(src,out,inputs,auth{k}); end
   rec.function_returned=true; rec.status=rec.result.status;
  else, rec.status='API_GATE_HOLD'; end
 catch E
  rec.status='FUNCTION_EXCEPTION_HOLD'; rec.error_id=E.identifier; rec.error=getReport(E,'extended','hyperlinks','off'); disp(rec.error);
 end
 try
  rec.source_post=t003_fv_source_r2(repo,head); rec.inputs_post=t003_fv_inputs_r2(src,owner,pdf);
  rec.handles_before=stageHandles; rec.handles_after=sort(fopen('all')); rec.hdf_before=stageH5; rec.hdf_after=t003_c3_h5_inventory_r2();
  assert(isequal(source,rec.source_post)&&isequal(inputs,rec.inputs_post)&&isequal(stageHandles,rec.handles_after)&&isequal(stageH5,rec.hdf_after));
  rec.integrity=true;
 catch E
  shared=false; rec.integrity=false; rec.status='COMMON_INTEGRITY_HOLD'; rec.post_error=getReport(E,'extended','hyperlinks','off');
 end
 rec.utc_end=char(datetime('now','TimeZone','UTC')); diary off
 log=fileread(fullfile(out,'runtime.log')); rec.warning_lines=regexp(log,'(?m)^\s*Warning:.*$','match');
 if ~isempty(rec.warning_lines), rec.status='WARNING_HOLD'; shared=false; end
 rec.shared_safe=shared;
 t003_json_atomic_r2(fullfile(out,'terminal.json'),rec);
 try
  % Stage flat metadata/derived evidence plus nested bounded API and writer metadata.
  d=dir(fullfile(out,'**','*')); d=d(~[d.isdir]); paths={};
  for j=1:numel(d)
   f=fullfile(d(j).folder,d(j).name); n=strrep(f(numel(out)+2:end),'\','/');
   if contains(n,'_verify/')||contains(n,'/staged/')||contains(n,'/reject_stage/'), continue; end
   if endsWith(n,'.json')||endsWith(n,'.log')||endsWith(n,'.json.partial')||endsWith(n,'.json.held')||endsWith(n,'metadata.mat')||endsWith(n,'_derived.mat')||endsWith(n,'.png')||endsWith(n,'mapped.zip')||endsWith(n,'mapped.zip.sha256')
    paths{end+1}=n;
   end
  end
  rec.archive=t003_fv_nested_archive_r2(out,sort(paths),[out '_metadata_stage'],[out '_metadata.zip']);
  % Selected bounded raw fixtures; large raw retained in place and hash-linked.
  if k==2
   paths={};
   for j=1:numel(d)
    f=fullfile(d(j).folder,d(j).name); n=strrep(f(numel(out)+2:end),'\','/');
    if ~isempty(regexp(n,'^(SMOKE_|SYN_B[0-3]_(FAIL_|ZERO/)|FAULT_|CORRUPT_)','once'))&&(endsWith(n,'.mat')||endsWith(n,'.mat.partial')||endsWith(n,'.mat.held'))
     paths{end+1}=n;
    end
   end
   if ~isempty(paths), rec.bounded_raw_archive=t003_fv_nested_archive_r2(out,sort(paths),[out '_raw_stage'],[out '_bounded_raw.zip']); end
  end
 catch E
  rec.status='PACKAGING_HOLD_RAW_PRESERVED'; rec.packaging_error=getReport(E,'extended','hyperlinks','off'); disp(rec.packaging_error);
 end
 rec.marker_present=isfile(marker);
 rec.outer_handles_after=sort(fopen('all')); rec.outer_hdf_after=t003_c3_h5_inventory_r2();
 if ~isequal(entryHandles,rec.outer_handles_after)||~isequal(entryH5,rec.outer_hdf_after), shared=false; rec.status='COMMON_OWNERSHIP_HOLD'; end
 t003_json_atomic_r2(fullfile(out,'outer_terminal.json'),rec);
 try, t003_c2_archive_r2([out '_outer.zip'],{'outer_terminal.json'},out);
 catch E, shared=false; fprintf('OUTER_ARCHIVE_HOLD=%s\n',getReport(E,'extended','hyperlinks','off')); end
 report{k}=struct('stage',stage,'status',rec.status,'path',out,'shared_safe',shared);
 fprintf('%s %s %s\n',stage,rec.status,out);
end
disp(report); fprintf('NO_RETRY\nG3=HOLD\n');
end

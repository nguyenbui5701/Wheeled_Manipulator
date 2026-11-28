function out=t003_verify_writer_r2(src,outputRoot,expectedHead,owner,pdf,authorization)
% Held test-only entry. Read-only eval of stored states is allowed; no trajectory integration.
assert(strcmp(authorization,'SA_R2B_WRITER_VERIFICATION_GO'),'R2:Held','Separate SA/Owner release required');
repo=fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));
assert(strcmpi(char(java.io.File(pwd).getCanonicalPath()),repo));
[rc,head]=system('git rev-parse HEAD'); assert(rc==0&&strcmp(strtrim(head),expectedHead));
[rc,st]=system('git status --porcelain --untracked-files=all'); assert(rc==0&&isempty(strtrim(st)));
[rc,branch]=system('git symbolic-ref -q HEAD'); assert(rc==1&&isempty(strtrim(branch)));
assert(strcmpi(char(java.io.File(outputRoot).getCanonicalPath()),'D:\dktn\Results\T003_R2B'));
assert(isfolder(outputRoot)&&isfolder(src));
assert(~startsWith([outputRoot filesep],[repo filesep],'IgnoreCase',true));
free=double(java.io.File(outputRoot).getUsableSpace()); assert(free>=10e9);
[~,mem]=memory; assert(mem.PhysicalMemory.Available>=2*2^30);
out=fullfile(outputRoot,['verification_' char(java.util.UUID.randomUUID())]); assert(java.io.File(out).mkdir());
diary(fullfile(out,'verification.log')); dc=onCleanup(@()diary('off'));
status=struct('status','STARTED','head',expectedHead,'source',src,'matlab',version,'os',system_dependent('getos'),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','scientific_trajectories',0,'utc',char(datetime('now','TimeZone','UTC')),'free_bytes',free,'available_memory',mem.PhysicalMemory.Available);
t003_json_atomic_r2(fullfile(out,'STARTED.json'),status);
original=t002_inventory(owner,pdf); sourcePre=inventory(repo);
labels={'SMOKE_B0_PAPER_OPPOSING','SMOKE_B0_ZERO','SMOKE_B1_PAPER_OPPOSING','SMOKE_B1_ZERO','SMOKE_B2_PAPER_OPPOSING','SMOKE_B2_ZERO','SMOKE_B3_PAPER_OPPOSING','SMOKE_B3_ZERO'};
hashes={'01874a39c3afadc26fc92a3067dc5a9a6ff9063b85647774f80d9c67046efdc2','438cfa590244b5b5737ce648e0666e7fd4706981d94d94297d3640d35d48ac91','9d4dc03225a0ef9750752cd360bf7ea0c04df30625201fa5840509df7c176186','fcaefd278ac047f2e1fa713f1c20cf0e44f6c306915220c0ed22da2bcc70ff47','3b1a9f2e1bc6af5d613d376fda12e5195070f6bc27d2d1a6d871b386f14ecb60','d5ff4f517a79cb211614a122efa7c6ac55bec9a9df42672727c0912c5286ca24','aaa0f90e691067bf3ee8064df1c7ba7f5ea116e22d682b8601c4af50c66dd189','368a76209856e6c2f43d5087aaff1d687486b8ec0ab55729a453a74aa5630751'};
% Correct exact hash of B1 disturbed verified against manifest at implementation below.
hashes{3}='9d4dc03225a0ef9750752cd360bf7ea0c04df30625201fa5840509df7c176186';
plan=struct('labels',{labels},'hashes',{hashes},'synthetic_shapes',{{'B0','B1','B2','B3'}},'failure_phases',0:5,'matched_steps',1024,'large_steps',20000,'faults',{{'BEFORE_SAVE','BEFORE_PUBLICATION','AFTER_PUBLICATION','JOURNAL_INTERRUPTION','AFTER_JOURNAL','TRUNCATED_CHUNK'}});
t003_json_atomic_r2(fullfile(out,'verification_manifest.json'),plan);
lock=fullfile(outputRoot,['CONSUMED_WRITER_TEST_' expectedHead '.marker']);
assert(java.io.File(lock).createNewFile(),'R2:Consumed','Writer-test authorization already consumed');
report=struct('status','HOLD','smoke',{{}},'synthetic',{{}},'faults',{{}},'resources',{{}},'source_pre',{sourcePre},'original_pre',original);
try
 templates=cell(1,4);
 for k=1:8
  file=fullfile(src,[labels{k} '_raw.mat']); assert(strcmp(t002_sha256(file),hashes{k}));
  old=load(file,'nodes','stages','p','result'); assert(numel(old.nodes)==11&&isequal(size(old.stages),[10 4]));
  [get,p,res,~,cl]=t003_old_reader_r2(file); t003_compare_r2(p,old.p,true); t003_compare_r2(res,old.result,true);
  meta=makeMeta(old,labels{k},10,.01);
  t=tic; w=t003_writer_r2(out,meta); w.append(old.nodes{1});
  t003_compare_r2(get(0,0),old.nodes{1},true);
  for i=1:10
   for j=1:4, t003_compare_r2(get(i,j),old.stages{i,j},true); w.append(old.stages{i,j}); end
   t003_compare_r2(get(i,0),old.nodes{i+1},true); w.append(old.nodes{i+1});
  end
  clear cl get
  w.finish(); elapsed=toc(t);
  [read,summary]=t003_chunk_reader_r2(w.root); assert(summary.completed==10&&summary.attempted==51);
  t003_compare_r2(read(0,0),old.nodes{1},true);
  for i=1:10
   for j=1:4, t003_compare_r2(read(i,j),old.stages{i,j},true); end
   t003_compare_r2(read(i,0),old.nodes{i+1},true);
  end
  oldMetrics=t003_metrics(old.nodes,old.stages,10,.01,.1);
  newMetrics=t003_metrics_r2(read,10,.01,.1);
  residual=t003_compare_r2(oldMetrics,newMetrics,false);
  stored=t003_check_stored_r2(read,10,.01,old.p,old.result.ID,old.result.mode);
  assert(strcmp(t002_sha256(file),hashes{k}));
  info=dir(file);
  report.smoke{end+1}=struct('label',labels{k},'records',51,'metric_residual',residual,'stored_checks',stored,'raw_old_bytes',info.bytes,'raw_new_bytes',w.bytes,'writer_wall_s',elapsed,'source_sha256',hashes{k});
  templates{ceil(k/2)}=old;
  clear read w
  t003_json(fullfile(out,'progress.json'),report);
 end
 % Failure phases: node0, stages 1-4, candidate. Preserve missing and nonfinite fields.
 for k=1:4
  old=templates{k};
  for phase=0:5
   label=sprintf('SYN_B%d_FAIL_%d',k-1,phase);
   w=t003_writer_r2(out,makeMeta(old,label,1,.01)); rs=[old.nodes(1);old.stages(1,:)';old.nodes(2)];
   q=rs{phase+1}; q.ok=false; q.error_id='R2:Synthetic'; q.error='Synthetic failure with stack text';
   q.rcondJ=typecast(bitor(bitshift(uint64(hex2dec('7ff80000')),32),uint64(66)),'double'); q.rhs=[typecast(bitshift(uint64(1),63),'double');Inf;-Inf]; q=rmfield(q,'D'); q.Wdot=zeros(0,4);
   if isstruct(q.d), q.d=rmfield(q.d,'Mmix'); end
   rs{phase+1}=q;
   for j=1:phase+1, w.append(rs{j}); end
   w.finish(); [read,s]=t003_chunk_reader_r2(w.root);
   assert(s.attempted==phase+1&&s.completed==0&&s.failed);
   for j=1:phase+1
    z=rs{j}; t003_compare_r2(read(z.step,z.stage),z,true);
   end
   assert(isempty(read(1,0))||phase==5);
   ns=rs(1); ss=cell(0,4); if phase>0, ss=cell(1,4); ss(1,1:min(phase,4))=reshape(rs(2:min(phase,4)+1),1,[]); end
   if phase==5, ns{2}=q; end
   t003_compare_r2(t003_metrics(ns,ss,0,.01,.01),t003_metrics_r2(read,0,.01,.01),false);
   report.synthetic{end+1}=struct('label',label,'records',s.attempted,'status','PASS');
   clear read w
  end
  w=t003_writer_r2(out,makeMeta(old,sprintf('SYN_B%d_ZERO',k-1),0,.01)); z=old.nodes{1}; z.e=z.kb; z.tau_cmd=[60;-60;60;-60]; z.tau_log=z.tau_cmd; w.append(z); w.finish();
  [read,s]=t003_chunk_reader_r2(w.root); assert(s.completed==0&&s.attempted==1);
  t003_compare_r2(read(0,0),z,true); a=t003_metrics({z},cell(0,4),0,.01,0); b=t003_metrics_r2(read,0,.01,0); t003_compare_r2(a,b,false); assert(b.raw_observed_violation&&b.raw_peak_applied==60); clear read w
 end
 % Faults: no committed publication before journal, retained prefix after journal.
 for k=1:numel(plan.faults)
  old=templates{1}; w=t003_writer_r2(out,makeMeta(old,['FAULT_' plan.faults{k}],0,.01),plan.faults{k});
  w.append(old.nodes{1}); caught=false;
  try, w.finish(); catch E, caught=strcmp(E.identifier,'R2:Injected'); end
  assert(caught); [~,s]=t003_chunk_reader_r2(w.root);
  assert(strcmp(s.status,'INTERRUPTED_OR_UNKNOWN'));
  assert(s.attempted==double(strcmp(plan.faults{k},'AFTER_JOURNAL')));
  report.faults{end+1}=struct('fault',plan.faults{k},'committed',s.attempted,'status','PASS'); clear w
 end
 % Matched safe 1024-step synthetic streams and new-only 20k-step streams.
 for k=[1 4]
  old=templates{k};
  for N=[1024 20000]
   label=sprintf('SYN_B%d_%d',k-1,N);
   meta=makeMeta(old,label,N,.0025); start=tic; w=t003_writer_r2(out,meta);
   a=old.nodes{1}; w.append(a); maxMem=memUsed(); baseMem=maxMem;
   for i=1:N
    for j=1:5
     if j==5, z=old.nodes{2}; z.stage=0; else, z=old.stages{1,j}; z.stage=j; end
     z.step=i; z.t=i*.0025; w.append(z);
    end
    if mod(i,256)==0, maxMem=max(maxMem,memUsed()); end
   end
   w.finish(); wall=toc(start); [read,s]=t003_chunk_reader_r2(w.root);
   assert(s.attempted==5*N+1&&s.completed==N&&w.maxRows<=1281);
   rr=struct('label',label,'N',N,'max_rows',w.maxRows,'estimated_flat_buffer_bytes',w.maxBufferBytes,'new_bytes',w.bytes,'new_wall_s',wall,'sampled_process_mem_delta',maxMem-baseMem,'resource_gate','PENDING');
   if N==1024
    % Safe bounded legacy materialization, same synthetic records. Not science.
    nodes=cell(N+1,1); stages=cell(N,4); nodes{1}=old.nodes{1}; oldBase=memUsed(); oldMax=oldBase;
    for i=1:N
      for j=1:4, z=old.stages{1,j}; z.stage=j; z.step=i; z.t=i*.0025; stages{i,j}=z; end
      z=old.nodes{2}; z.stage=0; z.step=i; z.t=i*.0025; nodes{i+1}=z;
      if mod(i,256)==0, oldMax=max(oldMax,memUsed()); end
    end
    rr.old_sampled_buffer_memory_delta=oldMax-oldBase;
    oldfile=fullfile(out,[label '_legacy_raw.mat']); t=tic; before=memUsed();
    save(oldfile,'nodes','stages','-v7.3'); rr.old_wall_s=toc(t);
    d=dir(oldfile); rr.old_bytes=d.bytes; rr.old_sampled_memory_after_save_delta=memUsed()-before;
    rr.reduction=1-rr.new_bytes/rr.old_bytes; rr.resource_gate='HOLD_REDUCTION';
    if rr.reduction>=.5, rr.resource_gate='SIZE_PASS_RAM_SAMPLED_ONLY'; end
    for i=1:N, for j=1:4, t003_compare_r2(read(i,j),stages{i,j},true); end; t003_compare_r2(read(i,0),nodes{i+1},true); end
    clear nodes stages
   end
   report.resources{end+1}=rr; clear read w
   t003_json(fullfile(out,'progress.json'),report);
  end
 end
 % Read-only archive fault fixture: invalid target under an ordinary file.
 zfail=fullfile(out,'ZIP_FAILURE_PARENT'); fid=fopen(zfail,'wb'); assert(fid>=0); fwrite(fid,uint8(1)); fclose(fid);
 sourceFile=fullfile(out,'verification_manifest.json'); before=t002_sha256(sourceFile); caught=false;
 try, zip(fullfile(zfail,'invalid.zip'),{'verification_manifest.json'},out); catch, caught=true; end
 assert(caught&&strcmp(t002_sha256(sourceFile),before));
 report.faults{end+1}=struct('fault','ZIP_FAILURE','status','PASS');
 report.status='VERIFICATION_RECORDED_PENDING_SA';
catch E
 report.status='HOLD'; report.error_id=E.identifier; report.error=getReport(E,'extended','hyperlinks','off'); fprintf('%s\n',report.error);
end
[rc,x]=system('git rev-parse HEAD'); assert(rc==0&&strcmp(strtrim(x),expectedHead));
[rc,x]=system('git status --porcelain --untracked-files=all'); assert(rc==0&&isempty(strtrim(x)));
report.source_post=inventory(repo); report.original_post=t002_inventory(owner,pdf);
assert(isequal(report.source_pre,report.source_post)&&isequal(original,report.original_post));
report.runtime_gate='HOLD_SA'; report.scientific_trajectories=0;
t003_json_atomic_r2(fullfile(out,'verification_report.json'),report);
fprintf('R2B_EVIDENCE=%s\n',out); diary off
% Metadata only archive; raw chunks remain persistent and hash-linked.
z=[out '_metadata.zip']; all=dir(fullfile(out,'**','*')); all=all(~[all.isdir]); names={};
for i=1:numel(all), name=all(i).name; if endsWith(name,'.json')||endsWith(name,'.log')||endsWith(name,'.json.partial')||strcmp(name,'metadata.mat'), f=fullfile(all(i).folder,name); names{end+1}=f(numel(out)+2:end); end; end
try, t003_zip_r2(z,names,out); catch E, fprintf('PACKAGING_HOLD=%s\n',getReport(E,'extended','hyperlinks','off')); end
fprintf('R2B_ZIP=%s\n',z);
end
function meta=makeMeta(old,label,N,h)
meta=struct('schema',1,'label',label,'N',N,'h',h,'T',N*h,'p',old.p,'ID',old.result.ID,'mode',old.result.mode,'x0',old.nodes{1}.x,'W0',old.nodes{1}.W,'provenance','STORED_OR_SYNTHETIC_NOT_NEW_TRAJECTORY');
end
function v=memUsed()
v=memory; v=double(v.MemUsedMATLAB);
end
function a=inventory(repo)
[rc,x]=system('git ls-files'); assert(rc==0); paths=splitlines(strtrim(x)); a=cell(numel(paths),1);
for i=1:numel(paths)
 n=char(paths{i}); [rc,b]=system(sprintf('git rev-parse "HEAD:%s"',n)); assert(rc==0);
 [rc,c]=system(sprintf('git hash-object --no-filters -- "%s"',n)); assert(rc==0&&strcmp(strtrim(b),strtrim(c)));
 a{i}=struct('path',n,'blob',strtrim(b),'sha256',t002_sha256(fullfile(repo,n)));
 [folder,name,ext]=fileparts(n); folder=strrep(folder,'\','/');
 dirs={'Source/model','Source/reference','Source/paper_alignment','Source/controllers/baseline','Source/experiments/T003','Source/metrics','Tests/controllers/baseline','Tests/metrics/T003','Tests/experiments/T003_R2'};
 if strcmp(ext,'.m')&&any(strcmp(folder,dirs)), resolved=which(name); assert(~isempty(resolved)&&strcmpi(char(java.io.File(resolved).getCanonicalPath()),char(java.io.File(fullfile(repo,n)).getCanonicalPath()))); a{i}.which=resolved; end
end
end

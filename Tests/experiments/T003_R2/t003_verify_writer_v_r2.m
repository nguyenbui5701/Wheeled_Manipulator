function report=t003_verify_writer_v_r2(src,out,inputs,authorization)
assert(strcmp(authorization,'SA_R2B_V_WRITER_VERIFICATION_GO'),'R2FV:Held','R2B-V held');
p=t003_fv_manifest_r2(); labels=p.smoke_labels; hashes=p.smoke_hashes;
plan=struct('labels',{labels},'hashes',{hashes},'failure_phases',0:5,'matched_steps',1024,'large_steps',20000,'faults',{{'BEFORE_SAVE','BEFORE_PUBLICATION','AFTER_PUBLICATION','JOURNAL_INTERRUPTION','AFTER_JOURNAL','TRUNCATED_CHUNK'}});
plan.zero_horizon=0:3; plan.corruption={'CHUNK_BYTES','MANIFEST_HASH','MISSING_CHUNK','EXTRA_CHUNK','REORDER_JOURNAL','MISSING_JOURNAL','PARTIAL_PREFIX'};
t003_json_atomic_r2(fullfile(out,'verification_manifest.json'),plan);
assert(double(java.io.File(out).getUsableSpace())>=10e9); a=t003_fv_memory_r2(); assert(a.available>=2*2^30);
report=struct('status','HOLD','smoke',{{}},'synthetic',{{}},'faults',{{}},'resources',{{}},'scientific_trajectories',0,'retry_count',0,'G3','HOLD');
try
 templates=cell(1,4); sentOpen=false;
 for k=1:8
  file=fullfile(src,[labels{k} '_raw.mat']); t003_reader_file_identity_r2(file,hashes{k});
  old=load(file,'nodes','stages','p','result'); assert(numel(old.nodes)==11&&isequal(size(old.stages),[10 4]));
  [sent,baseline]=t003_c3_h5_sentinel_r2(file); sentOpen=true;
  [get,p,res,~,cl]=t003_old_reader_r2(file); t003_compare_r2(p,old.p,true); t003_compare_r2(res,old.result,true);
  meta=makeMeta(old,labels{k},10,.01);
  t=tic; w=t003_writer_r2(out,meta); w.append(old.nodes{1});
  t003_compare_r2(get(0,0),old.nodes{1},true);
  for i=1:10
   for j=1:4, t003_compare_r2(get(i,j),old.stages{i,j},true); w.append(old.stages{i,j}); end
   t003_compare_r2(get(i,0),old.nodes{i+1},true); w.append(old.nodes{i+1});
  end
  clear get cl
  sentOpen=false; owned=t003_c3_h5_finish_r2(sent,baseline);
  w.finish(); elapsed=toc(t); t003_fv_chunk_check_r2(w.root);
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
  t003_reader_file_identity_r2(file,hashes{k});
  info=dir(file);
  report.smoke{end+1}=struct('label',labels{k},'records',51,'metric_residual',residual,'stored_checks',stored,'hdf_owned',owned,'raw_old_bytes',info.bytes,'raw_new_bytes',w.bytes,'writer_wall_s',elapsed,'source_sha256',hashes{k});
  templates{ceil(k/2)}=old;
  t003_json_atomic_r2(fullfile(out,[labels{k} '_receipt.json']),report.smoke{end});
  clear read w
  t003_json(fullfile(out,'progress.json'),report);
 end
 % Failure phases: node0, stages 1-4, candidate. Preserve missing and nonfinite fields.
 for k=1:4
  old=templates{k};
  for phase=0:5
   label=sprintf('SYN_B%d_FAIL_%d',k-1,phase);
   w=t003_writer_r2(out,makeMeta(old,label,1,.01)); rs=[old.nodes(1);old.stages(1,:)';old.nodes(2)];
   q=rs{phase+1}; q.ok=false; q.error_id='R2:Synthetic'; q.error=char([83 121 110 32 9731 0 55357 56832]);
   q.rcondJ=typecast(bitor(bitshift(uint64(hex2dec('7ff80000')),32),uint64(66)),'double'); q.rhs=[typecast(bitshift(uint64(1),63),'double');Inf;-Inf]; q=rmfield(q,'D'); q.Wdot=zeros(0,4);
   if isstruct(q.d), q.d=rmfield(q.d,'Mmix'); end
   rs{phase+1}=q;
   for j=1:phase+1, w.append(rs{j}); end
   w.finish(); t003_fv_chunk_check_r2(w.root); [read,s]=t003_chunk_reader_r2(w.root);
   assert(s.attempted==phase+1&&s.completed==0&&s.failed);
   for j=1:phase+1
    z=rs{j}; t003_compare_r2(read(z.step,z.stage),z,true);
   end
   assert(isempty(read(1,0))||phase==5);
   ns=rs(1); ss=cell(0,4); if phase>0, ss=cell(1,4); ss(1,1:min(phase,4))=reshape(rs(2:min(phase,4)+1),1,[]); end
   if phase==5, ns{2}=q; end
   t003_compare_r2(t003_metrics(ns,ss,0,.01,.01),t003_metrics_r2(read,0,.01,.01),false);
   report.synthetic{end+1}=struct('label',label,'records',s.attempted,'status','PASS');
   t003_json_atomic_r2(fullfile(out,[label '_receipt.json']),report.synthetic{end});
   clear read w
  end
  w=t003_writer_r2(out,makeMeta(old,sprintf('SYN_B%d_ZERO',k-1),0,.01)); z=old.nodes{1}; z.e=z.kb; z.tau_cmd=[60;-60;60;-60]; z.tau_log=z.tau_cmd; w.append(z); w.finish();
  [read,s]=t003_chunk_reader_r2(w.root); assert(s.completed==0&&s.attempted==1);
  t003_compare_r2(read(0,0),z,true); a=t003_metrics({z},cell(0,4),0,.01,0); b=t003_metrics_r2(read,0,.01,0); t003_compare_r2(a,b,false); assert(b.raw_observed_violation&&b.raw_peak_applied==60); report.synthetic{end+1}=struct('label',w.metadata.label,'records',1,'status','PASS'); t003_json_atomic_r2(fullfile(out,[w.metadata.label '_receipt.json']),report.synthetic{end}); t003_fv_chunk_check_r2(w.root); clear read w
 end
 % Faults: no committed publication before journal, retained prefix after journal.
 for k=1:numel(plan.faults)
  old=templates{1}; w=t003_writer_r2(out,makeMeta(old,['FAULT_' plan.faults{k}],0,.01),plan.faults{k});
  w.append(old.nodes{1}); caught=false;
  try, w.finish(); catch E, caught=strcmp(E.identifier,'R2:Injected')&&contains(E.message,plan.faults{k}); faultError=getReport(E,'extended','hyperlinks','off'); end
  assert(caught); t003_fv_chunk_check_r2(w.root); [~,s]=t003_chunk_reader_r2(w.root);
  assert(strcmp(s.status,'INTERRUPTED_OR_UNKNOWN'));
  assert(s.attempted==double(strcmp(plan.faults{k},'AFTER_JOURNAL')));
  report.faults{end+1}=struct('fault',plan.faults{k},'committed',s.attempted,'status','PASS','error',faultError); t003_json_atomic_r2(fullfile(out,['FAULT_' plan.faults{k} '_receipt.json']),report.faults{end}); clear w
 end
 % Deterministic synthetic streams; not a physical trajectory.
 for k=[1 4]
  old=templates{k};
  for N=[1024 20000]
   label=sprintf('SYN_B%d_%d',k-1,N); meta=makeMeta(old,label,N,.0025);
   resource=t003_fv_memory_r2(); start=tic; w=t003_writer_r2(out,meta); w.append(old.nodes{1});
   samples={resource,t003_fv_memory_r2()};
   for i=1:N
    for j=[1:4 0]
     if j==0&&mod(i,256)==0, samples{end+1}=t003_fv_memory_r2(); end
     w.append(syntheticRecord(old,i,j));
    end
    if mod(i,256)==0||i==N
     samples{end+1}=t003_fv_memory_r2();
     t003_json_atomic_r2(fullfile(out,sprintf('%s_progress_%06d.json',label,i)),struct('step',i,'max_rows',w.maxRows,'memory',samples{end},'chunks',w.chunks,'committed',w.committed));
    end
   end
   samples{end+1}=t003_fv_memory_r2(); w.finish(); wall=toc(start); samples{end+1}=t003_fv_memory_r2();
   identities=t003_fv_chunk_check_r2(w.root);
   [read,s]=t003_chunk_reader_r2(w.root); assert(s.attempted==5*N+1&&s.completed==N&&w.maxRows<=1281&&s.chunks==ceil(N/256));
   t003_compare_r2(read(0,0),old.nodes{1},true); count=1;
   for i=1:N
    for j=[1:4 0], t003_compare_r2(read(i,j),syntheticRecord(old,i,j),true); count=count+1; end
    if mod(i,256)==0||i==N
     samples{end+1}=t003_fv_memory_r2();
     t003_json_atomic_r2(fullfile(out,sprintf('%s_read_%06d.json',label,i)),struct('step',i,'records_verified',count,'memory',samples{end}));
    end
   end
   assert(count==5*N+1&&isempty(read(N+1,0)));
   % Metrics on synthetic fields only; not a scientific score.
   metric=t003_metrics_r2(read,N,.0025,N*.0025); samples{end+1}=t003_fv_memory_r2();
   clear read
   rr=struct('label',label,'N',N,'records_verified',count,'max_rows',w.maxRows,'max_buffer_bytes_estimate',w.maxBufferBytes,'new_bytes',w.bytes,'new_wall_s',wall,'samples',{samples},'baseline',resource,'resource_gate','HOLD_PEAK_ATTRIBUTION','chunk_identities',{identities},'metric_J',metric.J);
   rr.peak_working_set_lower=max(cellfun(@(x)x.working_set,samples)); rr.peak_working_set_upper=samples{end}.lifetime_peak;
   rr.peak_delta_bounds=[max(0,rr.peak_working_set_lower-resource.working_set) max(0,rr.peak_working_set_upper-resource.working_set)];
   dd=dir(fullfile(w.root,'*')); rr.total_disk_bytes=sum([dd(~[dd.isdir]).bytes]);
   if N==1024
    oldBase=t003_fv_memory_r2(); oldSamples={oldBase}; nodes=cell(N+1,1); stages=cell(N,4); nodes{1}=old.nodes{1};
    for i=1:N
     for j=1:4, stages{i,j}=syntheticRecord(old,i,j); end; nodes{i+1}=syntheticRecord(old,i,0);
     if mod(i,256)==0, oldSamples{end+1}=t003_fv_memory_r2(); end
    end
    oldfile=fullfile(out,[label '_legacy_raw.mat']); t=tic;
    save(oldfile,'nodes','stages','-v7.3'); rr.old_wall_s=toc(t); rr.old_memory_before=oldBase; rr.old_memory_after=t003_fv_memory_r2(); oldSamples{end+1}=rr.old_memory_after; rr.old_samples=oldSamples; rr.old_peak_delta_bounds=[max(0,max(cellfun(@(x)x.working_set,oldSamples))-oldBase.working_set) max(0,rr.old_memory_after.lifetime_peak-oldBase.working_set)];
    a=t003_reader_file_identity_r2(oldfile); rr.old_bytes=a.bytes; rr.reduction=1-rr.new_bytes/rr.old_bytes;
    clear nodes stages
    legacy=load(oldfile,'nodes','stages'); [read,~]=t003_chunk_reader_r2(w.root);
    t003_compare_r2(read(0,0),legacy.nodes{1},true);
    for i=1:N, for j=1:4, t003_compare_r2(read(i,j),legacy.stages{i,j},true); end; t003_compare_r2(read(i,0),legacy.nodes{i+1},true); end
    t003_compare_r2(metric,t003_metrics(legacy.nodes,legacy.stages,N,.0025,N*.0025),false);
    clear legacy read
    if rr.reduction<.5, rr.resource_gate='HOLD_REDUCTION'; end
   end
   assert(isequal(identities,t003_fv_chunk_check_r2(w.root)));
   report.resources{end+1}=rr; t003_json_atomic_r2(fullfile(out,[label '_receipt.json']),rr); clear w
  end
 end
 report.corruption=t003_fv_corruption_r2(out,templates{1});
 % Read-only archive fault fixture: invalid target under an ordinary file.
 zroot=fullfile(out,'ZIP_FAILURE'); assert(java.io.File(zroot).mkdir());
 zfail=fullfile(zroot,'parent.bin'); fid=fopen(zfail,'wb'); assert(fid>=0); try, assert(fwrite(fid,uint8(1),'uint8')==1); catch E, t003_c3_close_owned_r2(fid,E); end; t003_c3_close_owned_r2(fid);
 sourceFile=fullfile(zroot,'verification_manifest.json'); [ok,msg]=copyfile(fullfile(out,'verification_manifest.json'),sourceFile); assert(ok,'%s',msg); before=t003_reader_file_identity_r2(sourceFile); caught=false;
 try, t003_c2_archive_r2(fullfile(zfail,'invalid.zip'),{'verification_manifest.json'},zroot); catch E, caught=true; report.zip_error=getReport(E,'extended','hyperlinks','off'); end
 assert(caught&&isequal(t003_reader_file_identity_r2(sourceFile),before));
 report.faults{end+1}=struct('fault','ZIP_FAILURE','status','PASS');
 assert(numel(report.smoke)==8&&numel(report.synthetic)==28&&numel(report.faults)==7&&numel(report.resources)==4&&numel(report.corruption)==7);
 report.status='CONTENT_RECORDED_RESOURCE_HOLD_PENDING_SA';
catch E
 clear get cl read w
 if exist('sentOpen','var')&&sentOpen, sentOpen=false; try, t003_c3_h5_finish_r2(sent,baseline); catch C, E=addCause(E,C); end; end
 report.status='HOLD'; report.error_id=E.identifier; report.error=getReport(E,'extended','hyperlinks','off'); fprintf('%s\n',report.error);
end

end
function meta=makeMeta(old,label,N,h)
meta=struct('schema',1,'label',label,'N',N,'h',h,'T',N*h,'p',old.p,'ID',old.result.ID,'mode',old.result.mode,'x0',old.nodes{1}.x,'W0',old.nodes{1}.W,'provenance','STORED_OR_SYNTHETIC_NOT_NEW_TRAJECTORY');
end

function z=syntheticRecord(old,i,j)
if j==0, z=old.nodes{2}; else, z=old.stages{1,j}; end
z.step=i; z.stage=j; z.t=i*.0025;
% Nonidentical pattern: exact binary perturbation, no RHS evaluation.
z.x(1)=z.x(1)+double(i+j)/1024;
end

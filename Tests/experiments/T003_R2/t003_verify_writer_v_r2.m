function report=t003_verify_writer_v_r2(src,out,inputs,authorization,frozen,fixtureIdentity)
assert(strcmp(authorization,'SA_R2B_V_WRITER_VERIFICATION_GO'),'R2FV:Held','R2B-V held');
p=t003_fv_manifest_r2(); labels=p.smoke_labels; hashes=p.smoke_hashes;
plan=struct('labels',{labels},'hashes',{hashes},'failure_phases',0:5,'matched_steps',1024,'large_steps',20000,'faults',{{'BEFORE_SAVE','BEFORE_PUBLICATION','AFTER_PUBLICATION','JOURNAL_INTERRUPTION','AFTER_JOURNAL','TRUNCATED_CHUNK'}});
plan.zero_horizon=0:3; plan.corruption={'CHUNK_BYTES','MANIFEST_HASH','MISSING_CHUNK','EXTRA_CHUNK','REORDER_JOURNAL','MISSING_JOURNAL','PARTIAL_PREFIX'};
expected=frozen.B.ordered; assert(numel(expected)==54&&numel(unique({expected.id}))==54&&frozen.B.count==54);
assert(isequal(t003_reader_file_identity_r2(fixtureIdentity.path),fixtureIdentity));
plan.frozen_identity=fixtureIdentity; plan.ordered=expected;
t003_json_atomic_r2(fullfile(out,'verification_manifest.json'),plan);
assert(double(java.io.File(out).getUsableSpace())>=10e9); a=t003_fv_memory_r2(); assert(a.available>=2*2^30);
report=struct('status','HOLD','smoke',{{}},'synthetic',{{}},'faults',{{}},'resources',{{}},'scientific_trajectories',0,'retry_count',0,'G3','HOLD');
actual={}; active='';
try
 % Affected bounded negative path qualification before the expensive streams.
 qualification=fullfile(out,'NEGATIVE_QUALIFICATION'); assert(java.io.File(qualification).mkdir());
 old=load(inputs.smoke{2}.path,'nodes','stages','p','result');
 qc=t003_fv_corruption_r2(qualification,old,expected(47:53));
 for i=1:7, validateOutcome(qc{i},expected(46+i)); end
 qz=zipFault(qualification); validateOutcome(qz,expected(54));
 t003_json_atomic_r2(fullfile(out,'negative_qualification.json'),struct('corruption',{qc},'zip',qz));
 templates=cell(1,4); sentOpen=false;
 for k=1:8
  active=labels{k};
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
  for j=0:4, assert(isempty(read(11,j))); end
  record(committed(w,summary,51,'CONTENT'));
  templates{ceil(k/2)}=old;
  t003_json_atomic_r2(fullfile(out,[labels{k} '_receipt.json']),report.smoke{end});
  clear read w
  t003_json(fullfile(out,'progress.json'),report);
 end
 % Failure phases: node0, stages 1-4, candidate. Preserve missing and nonfinite fields.
 for k=1:4
  old=templates{k};
  for phase=0:5
   label=sprintf('SYN_B%d_FAIL_%d',k-1,phase); active=label;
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
   for j=1:4, if j>phase, assert(isempty(read(1,j))); end; end
   assert(isempty(read(1,0))||phase==5); assert(isempty(read(2,0)));
   ns=rs(1); ss=cell(0,4); if phase>0, ss=cell(1,4); ss(1,1:min(phase,4))=reshape(rs(2:min(phase,4)+1),1,[]); end
   if phase==5, ns{2}=q; end
   t003_compare_r2(t003_metrics(ns,ss,0,.01,.01),t003_metrics_r2(read,0,.01,.01),false);
   record(committed(w,s,phase+1,'FAILED_RECORD'));
   report.synthetic{end+1}=struct('label',label,'records',s.attempted,'status','PASS');
   t003_json_atomic_r2(fullfile(out,[label '_receipt.json']),report.synthetic{end});
   clear read w
  end
  active=sprintf('SYN_B%d_ZERO',k-1); w=t003_writer_r2(out,makeMeta(old,active,0,.01)); z=old.nodes{1}; z.e=z.kb; z.tau_cmd=[60;-60;60;-60]; z.tau_log=z.tau_cmd; w.append(z); w.finish();
  [read,s]=t003_chunk_reader_r2(w.root); assert(s.completed==0&&s.attempted==1);
  t003_compare_r2(read(0,0),z,true); a=t003_metrics({z},cell(0,4),0,.01,0); b=t003_metrics_r2(read,0,.01,0); t003_compare_r2(a,b,false); assert(b.raw_observed_violation&&b.raw_peak_applied==60&&isempty(read(1,0))); record(committed(w,s,1,'ZERO_HORIZON')); report.synthetic{end+1}=struct('label',w.metadata.label,'records',1,'status','PASS'); t003_json_atomic_r2(fullfile(out,[w.metadata.label '_receipt.json']),report.synthetic{end}); t003_fv_chunk_check_r2(w.root); clear read w
 end
 % Faults: no committed publication before journal, retained prefix after journal.
 for k=1:numel(plan.faults)
  old=templates{1}; phase=plan.faults{k}; active=['FAULT_' phase]; e=expected(numel(actual)+1); assert(strcmp(active,e.id));
  w=t003_writer_r2(out,makeMeta(old,active,0,.01),phase);
  pre=snapshot(w.root); w.append(old.nodes{1}); caught=false;
  try, w.finish(); catch E
   assert(strcmp(E.identifier,e.identifier)&&strcmp(E.message,e.message)&&strcmpi(E.stack(1).file,which('t003_writer_r2'))&&E.stack(1).line==e.anchor);
   if e.caller_anchor>0, assert(numel(E.stack)>=2&&strcmpi(E.stack(2).file,which('t003_writer_r2'))&&E.stack(2).line==e.caller_anchor); end
   caught=true; faultError=getReport(E,'extended','hyperlinks','off'); stack=E.stack;
  end
  assert(caught); post=snapshot(w.root); assert(~isequal(pre,post));
  assert(~isfile(fullfile(w.root,'RAW_FINAL.json')));
  finalChunk=isfile(fullfile(w.root,'chunk_000001.mat')); partialChunk=isfile(fullfile(w.root,'chunk_000001.mat.partial'));
  finalJournal=isfile(fullfile(w.root,'commit_000001.json')); partialJournal=isfile(fullfile(w.root,'commit_000001.json.partial'));
  assert(finalChunk==any(strcmp(phase,{'AFTER_PUBLICATION','JOURNAL_INTERRUPTION','AFTER_JOURNAL'})));
  assert(partialChunk==any(strcmp(phase,{'BEFORE_PUBLICATION','TRUNCATED_CHUNK'})));
  assert(finalJournal==strcmp(phase,'AFTER_JOURNAL')&&partialJournal==strcmp(phase,'JOURNAL_INTERRUPTION'));
  if strcmp(phase,'TRUNCATED_CHUNK'), d=dir(fullfile(w.root,'chunk_000001.mat.partial')); assert(d.bytes==8); end
  failure=jsondecode(fileread(fullfile(w.root,'WRITER_FAILURE.json'))); assert(strcmp(failure.error_id,e.identifier)&&failure.committed_events==e.committed&&failure.attempted_events==1);
  identities=t003_fv_chunk_check_r2(w.root); [read,s]=t003_chunk_reader_r2(w.root);
  assert(strcmp(s.status,'INTERRUPTED_OR_UNKNOWN')&&s.attempted==e.committed&&s.completed==0&&~s.failed);
  if s.attempted==1, t003_compare_r2(read(0,0),old.nodes{1},true); else, assert(isempty(read(0,0))); end
  assert(isequal(post,snapshot(w.root)));
  for j=0:4, assert(isempty(read(1,j))); end
  row=struct('id',active,'phase',phase,'identifier',failure.error_id,'message',phase,'anchor',stack(1).line,'caller_anchor',e.caller_anchor,'coverage',s.attempted,'completed',s.completed,'committed',s.attempted,'chunks',s.chunks,'raw_status',s.status,'simulation','NOT_FINAL','outcome','EXPECTED_REJECT','stack',stack,'error',faultError,'mutation_pre',{pre},'mutation_post',{post},'summary',s,'failure_receipt',failure,'journal',{identities});
  record(row); report.faults{end+1}=row; t003_json_atomic_r2(fullfile(out,[active '_receipt.json']),row); clear read w
 end
 % Deterministic synthetic streams; not a physical trajectory.
 for k=[1 4]
  old=templates{k};
  for N=[1024 20000]
   label=sprintf('SYN_B%d_%d',k-1,N); active=label; meta=makeMeta(old,label,N,.0025);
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
   assert(count==5*N+1); for j=0:4, assert(isempty(read(N+1,j))); end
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
    oldSamples{end+1}=t003_fv_memory_r2(); save(oldfile,'nodes','stages','-v7.3'); rr.old_wall_s=toc(t); rr.old_memory_before=oldBase; rr.old_memory_after=t003_fv_memory_r2(); oldSamples{end+1}=rr.old_memory_after; rr.old_samples=oldSamples; rr.old_peak_delta_bounds=[max(0,max(cellfun(@(x)x.working_set,oldSamples))-oldBase.working_set) max(0,rr.old_memory_after.lifetime_peak-oldBase.working_set)];
    a=t003_reader_file_identity_r2(oldfile); rr.old_bytes=a.bytes; rr.old_total_disk_bytes=a.bytes; rr.reduction=1-rr.new_bytes/rr.old_bytes;
    clear nodes stages
    legacy=load(oldfile,'nodes','stages'); [read,~]=t003_chunk_reader_r2(w.root);
    t003_compare_r2(read(0,0),legacy.nodes{1},true);
    for i=1:N, for j=1:4, t003_compare_r2(read(i,j),legacy.stages{i,j},true); end; t003_compare_r2(read(i,0),legacy.nodes{i+1},true); end
    t003_compare_r2(metric,t003_metrics(legacy.nodes,legacy.stages,N,.0025,N*.0025),false);
    clear legacy read
    rr.ram_improvement_supported=rr.peak_delta_bounds(2)<rr.old_peak_delta_bounds(1);
    if rr.reduction<.5, rr.resource_gate='HOLD_REDUCTION'; elseif rr.ram_improvement_supported, rr.resource_gate='CONSERVATIVE_IMPROVEMENT_SUPPORTED_PENDING_SA'; end
   end
   assert(isequal(identities,t003_fv_chunk_check_r2(w.root)));
   record(committed(w,s,count,'CONTENT'));
   report.resources{end+1}=rr; t003_json_atomic_r2(fullfile(out,[label '_receipt.json']),rr); clear w
  end
 end
 active='CORRUPTION_GROUP'; report.corruption=t003_fv_corruption_r2(out,templates{1},expected(47:53),@record);
 active='ZIP_FAILURE'; row=zipFault(out); record(row); report.faults{end+1}=row;
 assert(numel(actual)==54&&isequal(cellfun(@(x)x.id,actual,'UniformOutput',false),{expected.id}));
 report.content_status='CONTENT_RECORDED_PENDING_SA'; report.resource_status='HOLD';
 matched=report.resources([1 3]); if all(cellfun(@(x)strcmp(x.resource_gate,'CONSERVATIVE_IMPROVEMENT_SUPPORTED_PENDING_SA'),matched)), report.resource_status='CONSERVATIVE_IMPROVEMENT_RECORDED_PENDING_SA'; end
 report.status='CONTENT_RECORDED_RESOURCE_DISPOSITION_PENDING_SA';
catch E
 clear get cl read w
 if exist('sentOpen','var')&&sentOpen, sentOpen=false; try, t003_c3_h5_finish_r2(sent,baseline); catch C, E=addCause(E,C); end; end
 report.status='HOLD'; report.active_fixture=active; report.error_id=E.identifier; report.error=getReport(E,'extended','hyperlinks','off'); fprintf('%s\n',report.error);
end
if numel(actual)<54, report.next_expected=expected(numel(actual)+1).id; end
report.actual_ordered=actual; report.fixture_manifest_identity=fixtureIdentity;
t003_json_atomic_r2(fullfile(out,'ordered_outcomes_terminal.json'),struct('actual',{actual},'count',numel(actual),'active',active,'status',report.status));
 function record(row)
  n=numel(actual)+1; assert(n<=numel(expected)); validateOutcome(row,expected(n)); row.expected=expected(n); actual{n}=row;
  t003_json_atomic_r2(fullfile(out,sprintf('ordered_%03d.json',n)),row);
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
function row=committed(w,s,coverage,phase)
f=jsondecode(fileread(fullfile(w.root,'RAW_FINAL.json')));
assert(strcmp(s.status,'RAW_COMMITTED')&&f.completed==s.completed&&f.attempted==s.attempted&&f.chunks==s.chunks&&strcmp(f.last_hash,s.last_hash)&&f.bytes==w.bytes&&f.max_rows<=1281);
assert(strcmp(f.simulation_status,'PASS')==(s.completed==w.metadata.N&&~s.failed));
row=struct('id',w.metadata.label,'phase',phase,'identifier','','message','','anchor',0,'caller_anchor',0,'coverage',coverage,'completed',s.completed,'committed',s.attempted,'chunks',s.chunks,'raw_status',s.status,'simulation',f.simulation_status,'outcome','PASS','final',f,'summary',s,'journal',{t003_fv_chunk_check_r2(w.root)});
end
function validateOutcome(row,e)
keys={'id','phase','identifier','anchor','caller_anchor','coverage','completed','committed','chunks','raw_status','simulation','outcome'};
for k=1:numel(keys), n=keys{k}; assert(isequal(row.(n),e.(n)),'R2FV:Outcome','%s mismatch %s',e.id,n); end
if ~isempty(e.message), assert(strcmp(row.message,e.message),'R2FV:Outcome','Wrong phase message'); end
end
function rows=snapshot(root)
d=dir(fullfile(root,'*')); d=d(~[d.isdir]); [~,ix]=sort({d.name}); d=d(ix); rows=cell(1,numel(d));
for i=1:numel(d), rows{i}=t003_reader_file_identity_r2(fullfile(root,d(i).name)); end
end
function row=zipFault(out)
root=fullfile(out,'ZIP_FAILURE'); assert(java.io.File(root).mkdir());
parent=fullfile(root,'parent.bin'); f=fopen(parent,'wb'); assert(f>=0);
try, assert(fwrite(f,uint8(1),'uint8')==1); catch E, t003_c3_close_owned_r2(f,E); end; t003_c3_close_owned_r2(f);
src=fullfile(root,'payload.bin'); [ok,msg]=copyfile(parent,src); assert(ok,'%s',msg);
pre=snapshot(root); z=fullfile(parent,'invalid.zip'); assert(isfile(parent)&&~isfolder(parent)&&~isfile(z)&&~isfile([z '.sha256']));
caught=false;
try, t003_fv_nested_archive_r2(root,{'payload.bin'},fullfile(root,'stage'),z);
catch E
 assert(strcmp(E.identifier,'R2FV:ArchiveParent')&&strcmp(E.message,'ZIP parent must be an existing directory')&&strcmpi(E.stack(1).file,which('t003_fv_nested_archive_r2'))&&E.stack(1).line==4);
 caught=true; row=struct('id','ZIP_FAILURE','phase','ARCHIVE_INVALID_PARENT','identifier',E.identifier,'message',E.message,'anchor',E.stack(1).line,'caller_anchor',0,'coverage',0,'completed',0,'committed',0,'chunks',0,'raw_status','NOT_APPLICABLE','simulation','NOT_APPLICABLE','outcome','EXPECTED_REJECT','stack',E.stack,'error',getReport(E,'extended','hyperlinks','off'));
end
assert(caught&&~isfile(z)&&~isfile([z '.sha256'])&&~isfile([z '.sha256.partial'])&&~isfolder(fullfile(root,'stage')));
post=snapshot(root); assert(isequal(pre,post)); row.mutation_pre=pre; row.mutation_post=post; row.invalid_parent=parent; row.zip_absent=true; row.sidecar_absent=true;
t003_json_atomic_r2(fullfile(out,'ZIP_FAILURE_receipt.json'),row);
end

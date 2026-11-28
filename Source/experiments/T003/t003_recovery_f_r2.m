function report=t003_recovery_f_r2(src,out,inputs,authorization)
assert(strcmp(authorization,'SA_R2A_F_READ_ONLY_GO'),'R2FV:Held','R2A-F held');
plan=t003_fv_manifest_r2(); prior=inputs.ledger_rows;
assert(sum(plan.records)==250005&&sum(plan.steps)==50000);
report=struct('status','HOLD','cases',{{}},'h3',plan.h3,'scientific_trajectories',0,'retry_count',0,'G3','HOLD','shared_safe',true);
t003_json_atomic_r2(fullfile(out,'manifest.json'),plan);
report.metric_adapter=t003_fv_metric_probe_r2(inputs);
t003_json_atomic_r2(fullfile(out,'metric_adapter.json'),report.metric_adapter);
p0=wmm_config('PAPER_FULLTRACK'); rows=cell(1,24); mm=cell(1,5);
for i=1:24
 q=prior{i}; rows{i}=struct('index',i,'label',q.label,'original_status',q.status,'status','HOLD');
 if i==6, rows{i}.status=plan.h3.status; elseif i>=7
  rows{i}.artifacts=inputs.inventory{i-6};
  if isempty(rows{i}.artifacts)&&strcmp(q.status,'BLOCKED_DEPENDENCY'), rows{i}.status='NO_CASE_ARTIFACT_AT_ATTESTED_LOCATION_HOLD'; else, rows{i}.status='UNCERTAIN_ATTEMPT_HOLD'; end
 end
end
% Qualification uses identical read/check/metric/result/plot path with bounded B0 smoke.
for i=0:5
 qualification=(i==0);
 if qualification
  N=10; h=.01; T=.1; mode='ZERO'; label='SMOKE_B0_ZERO';
  smokeLedger=t003_reader_file_identity_r2(fullfile(src,'smoke_ledger.json'));
  sl=jsondecode(fileread(smokeLedger.path)); if isstruct(sl), sl=num2cell(sl); end
  assert(numel(sl)==8); priorRow=sl{1}; assert(strcmp(priorRow.label,label)&&strcmp(priorRow.status,'PASS'));
  row=struct('index',0,'label',label,'original_status',priorRow.status);
  rawExpected=inputs.smoke{2}; expectedHash=rawExpected.sha256; expectedBytes=rawExpected.bytes;
  metID=t003_reader_file_identity_r2(fullfile(src,[label '_metrics.mat']));
  receiptID=t003_reader_file_identity_r2(fullfile(src,[label '_receipt.json']));
 else
  row=rows{i}; N=plan.steps(i); h=plan.h(i); T=50; j=1+mod(i-1,3);
  mode='ZERO'; if i>3, mode='PAPER_OPPOSING'; end
  label=sprintf('LONG_B0_%s_H%d',mode,j); priorRow=prior{i};
  expectedHash=plan.raw_hashes{i}; expectedBytes=plan.bytes(i);
  metID=inputs.historical{2*i-1}; receiptID=inputs.historical{2*i};
 end
 assert(strcmp(row.label,label)&&strcmp(row.original_status,'PASS'));
 file=fullfile(src,[label '_raw.mat']); row.coverage=0; row.transitions=0; row.expected_records=5*N+1; row.status='RECOVERY_INCOMPLETE'; row.raw_status='HOLD'; row.derived_status='NOT_RUN'; row.qualification=qualification;
 row.phase='IDENTITY_PRE'; row.handles_before=sort(fopen('all')); row.hdf_before=t003_c3_h5_inventory_r2(); lastwarn(''); sentOpen=false;
 row.max_algebra=0; row.max_rk4=0; rawPre=[]; started=tic;
 try
  [~,mem]=memory; assert(mem.PhysicalMemory.Available>=256*2^20&&double(java.io.File(out).getUsableSpace())>=100e6,'R2FV:CaseResources','Insufficient per-case resources');
  rawPre=t003_reader_file_identity_r2(file,expectedHash); assert(rawPre.bytes==expectedBytes); row.raw_pre=rawPre;
  t003_json_atomic_r2(fullfile(out,[label '_STARTED.json']),row);
  row.phase='READ'; [sent,baseline]=t003_c3_h5_sentinel_r2(file); sentOpen=true;
  [get,p,res,meta,cl]=t003_old_reader_r2(file); row.hdf=meta;
  t003_compare_r2(p,p0,true);
  assert(strcmp(res.ID,'B0')&&strcmp(res.mode,mode)&&res.h==h&&res.requested_T==T&&strcmp(res.label,label)&&res.completed==N&&strcmp(res.status,'PASS')&&isempty(res.failure));
  assert(isequal(meta.nodes,[N+1 1])&&isequal(meta.stages,[N 4]));
  A=zeros(23,5*N+1); P=zeros(N+1,25); prev=get(0,0); assert(isequal(prev.x,p0.x0));
  row.max_algebra=check(prev,0,0,0,p,'B0',mode); row.coverage=1;
  A(:,1)=t003_fv_cache_r2(prev); P(1,:)=plotrow(prev);
  for n=1:N
   y=prev.x; tt=(n-1)*h; times=[tt tt+h/2 tt+h/2 tt+h]; ks=cell(1,4);
   for stage=1:4
    row.last_attempt=[n stage]; z=get(n,stage);
    row.max_algebra=max(row.max_algebra,check(z,n,stage,times(stage),p,'B0',mode)); ks{stage}=z.rhs;
    if stage==1, yy=y; elseif stage==2, yy=y+h*ks{1}/2; elseif stage==3, yy=y+h*ks{2}/2; else, yy=y+h*ks{3}; end
    row.max_rk4=max(row.max_rk4,t003_compare_r2(z.x,yy,false)); A(:,1+5*(n-1)+stage)=t003_fv_cache_r2(z); row.coverage=row.coverage+1;
   end
   row.last_attempt=[n 0]; next=get(n,0); row.max_algebra=max(row.max_algebra,check(next,n,0,n*h,p,'B0',mode));
   row.max_rk4=max(row.max_rk4,t003_compare_r2(next.x,y+h*(ks{1}+2*ks{2}+2*ks{3}+ks{4})/6,false));
   prev=next; A(:,1+5*n)=t003_fv_cache_r2(next); P(n+1,:)=plotrow(next); row.coverage=row.coverage+1; row.transitions=n;
   if mod(n,256)==0||n==N
    row.elapsed=toc(started); row.memory=memory; 
    t003_json_atomic_r2(fullfile(out,sprintf('%s_progress_%06d.json',label,n)),row);
    fprintf('%s %d/%d stored records=%d wall=%.1f s\n',label,n,N,row.coverage,row.elapsed); drawnow limitrate
   end
  end
  clear get cl
  sentOpen=false; row.hdf_owned=t003_c3_h5_finish_r2(sent,baseline);
  row.phase='METRICS'; assert(row.coverage==5*N+1&&row.transitions==N);
  metrics=t003_metrics_r2(@(n,j)t003_fv_metric_record_r2(A,N,n,j),N,h,T);
  saved=load(metID.path,'metrics','result');
  row.metrics_residual=t003_compare_r2(metrics,saved.metrics,false);
  assert(metrics.raw_failed_evaluations==saved.metrics.raw_failed_evaluations&&metrics.grid_samples==saved.metrics.grid_samples&&metrics.full_horizon==saved.metrics.full_horizon&&metrics.raw_observed_violation==saved.metrics.raw_observed_violation);
  t003_compare_r2(rmfield(saved.result,'metrics'),res,true);
  t003_compare_r2(saved.result.metrics,saved.metrics,true);
  old=jsondecode(fileread(receiptID.path)); assert(strcmp(old.label,label)&&strcmp(old.status,'PASS')&&old.completed==N);
  assert(isequaln(old,priorRow),'R2FV:LedgerLink','Receipt differs from historical ledger'); row.ledger_link=true;
  fn=fieldnames(saved.metrics); assert(isequal(sort(fn),sort(fieldnames(old.metrics))));
  assert(strcmp(old.ID,res.ID)&&strcmp(old.mode,res.mode)&&old.h==res.h&&old.requested_T==res.requested_T&&isempty(old.failure));
  for k=1:numel(fn)
   v=saved.metrics.(fn{k}); b=old.metrics.(fn{k}); assert(numel(v)==numel(b)&&strcmp(class(v),class(b)));
   if islogical(v), assert(isequal(v(:),b(:))); elseif isnumeric(v), t003_compare_r2(v(:),b(:),false); else, assert(isequal(v,b)); end
  end
  if qualification
   native=load(file,'nodes','stages'); assert(numel(native.nodes)==11&&numel(native.stages)==40);
   t003_compare_r2(metrics,t003_metrics(native.nodes,native.stages,N,h,T),false);
  else
   t003_compare_r2(saved.metrics.J,plan.J(i),true); t003_compare_r2(saved.metrics.U2,plan.U2(i),true); mm{i}=metrics;
  end
  row.raw_status='VERIFIED_PENDING_SA'; row.metrics=metrics; row.status='COMPLETED_RAW_VERIFIED_PENDING_SA';
  row.phase='DERIVED'; row.derived_status='HOLD'; save(fullfile(out,[label '_derived.mat']),'metrics','P','-v7');
  t003_json_atomic_r2(fullfile(out,[label '_verified_metrics.json']),metrics);
  t003_r2_plot(out,[label '_derived'],P,metrics,zeros(N+1,1));
  assert(numel(dir(fullfile(out,[label '_derived_*.png'])))==4); row.derived_status='RECORDED_PENDING_SA';
 catch E
  clear get cl
  if sentOpen, sentOpen=false; try, row.hdf_owned=t003_c3_h5_finish_r2(sent,baseline); catch C, E=addCause(E,C); end; end
  row.error_id=E.identifier; row.error=getReport(E,'extended','hyperlinks','off');
 end
 clear A P
 try
  row.phase_at_exit=row.phase;
  assert(~isempty(rawPre),'R2FV:Integrity','Raw preidentity not established');
  row.raw_post=t003_reader_file_identity_r2(file,expectedHash); assert(isequal(rawPre,row.raw_post));
  assert(isequal(metID,t003_reader_file_identity_r2(metID.path))&&isequal(receiptID,t003_reader_file_identity_r2(receiptID.path)));
  if qualification, assert(isequal(smokeLedger,t003_reader_file_identity_r2(smokeLedger.path))); end
  row.handles_after=sort(fopen('all')); row.hdf_after=t003_c3_h5_inventory_r2(); [row.warning,row.warning_id]=lastwarn;
  assert(isequal(row.handles_before,row.handles_after)&&row.hdf_before.supported&&isequal(row.hdf_before,row.hdf_after)&&isempty(row.warning),'R2FV:Ownership','Integrity/ownership/warning gate failed');
 catch E
  row.status='INTEGRITY_HOLD'; row.raw_status='HOLD'; if ~qualification, mm{i}=[]; end; row.post_error=getReport(E,'extended','hyperlinks','off'); report.shared_safe=false;
 end
 t003_json_atomic_r2(fullfile(out,[label '_terminal.json']),row);
 if qualification
  report.qualification=row;
  if ~report.shared_safe||~strcmp(row.raw_status,'VERIFIED_PENDING_SA')||~strcmp(row.derived_status,'RECORDED_PENDING_SA')
   report.status='QUALIFICATION_HOLD'; break
  end
 else
  rows{i}=row; report.cases{end+1}=row;
 end
 if ~report.shared_safe, break; end
end
report.ledger=rows; report.refinement=cell(1,4);
for j=1:2
 a=struct('coarse',j,'fine',3,'status','HOLD_INCOMPLETE');
 if ~isempty(mm{j})&&~isempty(mm{3})
  x=mm{j}; y=mm{3}; v=[x.J x.RMSE_aggregate x.U2]; w=[y.J y.RMSE_aggregate y.U2];
  a.relative=abs(v-w)./max(abs(w),1e-12); a.ratio_diff=abs(x.raw_max_ratio-y.raw_max_ratio);
  if all(a.relative<=.01)&&a.ratio_diff<=.01, a.status='PASS'; else, a.status='FAIL_REFINEMENT'; end
 end
 report.refinement{j}=a;
end
for j=1:2, report.refinement{j+2}=struct('coarse',j+3,'fine',6,'status','HOLD_MISSING_FINE_H3'); end
report.historical_B0_ZERO_FAIL='2.155185_PERCENT_RETAINED';
if numel(report.cases)==5&&all(cellfun(@(x)strcmp(x.status,'COMPLETED_RAW_VERIFIED_PENDING_SA'),report.cases))
 assert(strcmp(report.refinement{1}.status,'FAIL_REFINEMENT')&&report.refinement{1}.relative(3)>.01);
 report.status='FIVE_CASES_RAW_RECORDED_PENDING_SA';
 if any(cellfun(@(x)~strcmp(x.derived_status,'RECORDED_PENDING_SA'),report.cases)), report.status='FIVE_CASES_RAW_RECORDED_DERIVED_HOLD'; end
end
t003_json_atomic_r2(fullfile(out,'reconciled_ledger.json'),rows);
end
function v=plotrow(r)
v=[r.t r.X' r.Xd' r.e' r.kb' r.tau_cmd' r.tau_log'];
end
function residual=check(r,i,j,t,p,ID,mode)
assert(isstruct(r)&&r.ok&&r.step==i&&r.stage==j&&r.t==t&&isempty(r.error_id)&&isempty(r.error));
assert(isequal(size(r.x),[9 1])&&isequal(size(r.W),[0 4])&&isequal(size(r.rhs),[9 1]));
assert(all(isfinite([r.x;r.rhs;r.tau_cmd;r.tau_log;r.D]))&&isequal(r.tau_log,min(max(r.tau_cmd,-60),60)));
if strcmp(mode,'ZERO'), D=zeros(4,1); else, D=[2*sin(3*t);2*cos(3*t);5*sin(1.5*t)-5;5*cos(1.5*t)+5]; end
residual=t003_compare_r2(r.D,D,false);
% Re-evaluate only stored state. Does not advance physical state.
[expected,~]=t003_eval(t,r.x,p,ID,mode,i,j);
residual=max(residual,t003_compare_r2(r,expected,false));
end

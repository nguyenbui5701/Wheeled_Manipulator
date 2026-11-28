function q=t003_fv_api_r2(out,inputs,stage)
% Actual short capability gate, same approved volume and same APIs as heavy path.
root=fullfile(out,'API_QUALIFICATION'); assert(java.io.File(root).mkdir());
q=struct('stage',stage,'status','HOLD','checks',{{}},'handles_before',sort(fopen('all')),'hdf_before',t003_c3_h5_inventory_r2()); lastwarn('');
try
 q.capabilities=ver; q.optimization_toolbox_installed=~isempty(ver('optim')); q.fmincon_path=which('fmincon'); q.optimization_license_available=license('test','Optimization_Toolbox');
 [m,s]=memory; q.memory=m; q.available=s.PhysicalMemory.Available;
 q.checks{end+1}='MEMORY_AND_READ_ONLY_CAPABILITY';
 raw=typecast([bitshift(uint64(1),63);bitor(bitshift(uint64(hex2dec('7ff80000')),32),uint64(66))],'double');
 v=struct('bits',raw,'empty',zeros(0,4),'utf16',char([65 0 9731 55357 56832]));
 tmp=fullfile(root,'probe.mat.partial'); dst=fullfile(root,'probe.mat');
 save(tmp,'v','-v7.3'); x=load(tmp,'-mat'); t003_compare_r2(x.v,v,true); pre=t003_reader_file_identity_r2(tmp);
 t003_publish_r2(tmp,dst); assert(~isfile(tmp)); t003_reader_file_identity_r2(dst,pre.sha256);
 x=load(dst,'-mat'); t003_compare_r2(x.v,v,true); q.checks{end+1}='V73_PARTIAL_LOAD_ATOMIC_FSYNC';
 t003_json_atomic_r2(fullfile(root,'probe.json'),struct('sha256',pre.sha256));
 a=jsondecode(fileread(fullfile(root,'probe.json'))); assert(strcmp(a.sha256,pre.sha256));
 q.checks{end+1}='JSON_PUBLICATION';
 nested=fullfile(root,'nested'); assert(java.io.File(nested).mkdir());
 [ok,msg]=copyfile(dst,fullfile(nested,'probe.mat')); assert(ok,'%s',msg);
 q.archive=t003_fv_nested_archive_r2(root,{'probe.mat','nested/probe.mat','probe.json'},fullfile(root,'staged'),fullfile(root,'mapped.zip'));
 q.checks{end+1}='NESTED_ARCHIVE_ROUNDTRIP';
 try
  t003_fv_nested_archive_r2(root,{'../probe.mat'},fullfile(root,'reject_stage'),fullfile(root,'reject.zip'));
  error('R2FV:UnexpectedAcceptance','Traversal accepted');
 catch E
  assert(strcmp(E.identifier,'MATLAB:assertion:failed')&&any(strcmp({E.stack.name},'t003_fv_nested_archive_r2')));
  q.traversal_error=getReport(E,'extended','hyperlinks','off');
 end
 assert(~isfile(fullfile(root,'reject.zip.sha256'))); q.checks{end+1}='TRAVERSAL_REJECT';
 if strcmp(stage,'R2A_F')
  a=load(inputs.smoke{2}.path,'nodes','stages','result');
  z=a.nodes{1}; P=zeros(11,25);
  for i=1:11, z=a.nodes{i}; P(i,:)=[z.t z.X' z.Xd' z.e' z.kb' z.tau_cmd' z.tau_log']; end
  m=t003_metrics(a.nodes,a.stages,10,a.result.h,10*a.result.h);
  t003_r2_plot(root,'API_PLOT',P,m,zeros(11,1));
  assert(numel(dir(fullfile(root,'API_PLOT_*.png')))==4);
  q.checks{end+1}='PLOT_EXPORT';
 else
  q.peak_api=t003_fv_memory_r2(); a=load(inputs.smoke{2}.path,'nodes','p','result');
  z=a.nodes{1}; meta=struct('schema',1,'label','API_WRITER','N',0,'h',.01,'T',0,'p',a.p,'ID',a.result.ID,'mode',a.result.mode,'x0',z.x,'W0',z.W,'provenance','API_SYNTHETIC_ONLY');
  w=t003_writer_r2(root,meta); w.append(z); w.finish();
  q.journal=t003_fv_chunk_check_r2(w.root);
  [get,summary]=t003_chunk_reader_r2(w.root); assert(summary.attempted==1&&summary.completed==0&&strcmp(summary.status,'RAW_COMMITTED'));
  t003_compare_r2(z,get(0,0),true); clear get w
  q.checks{end+1}='WRITER_JOURNAL_READER';
 end
 q.status='PASS';
catch E
 q.error_id=E.identifier; q.error=getReport(E,'extended','hyperlinks','off');
end
q.handles_after=sort(fopen('all')); q.hdf_after=t003_c3_h5_inventory_r2(); [q.warning,q.warning_id]=lastwarn;
q.shared_safe=isequal(q.handles_before,q.handles_after)&&q.hdf_before.supported&&isequal(q.hdf_before,q.hdf_after)&&isempty(q.warning);
if ~q.shared_safe, q.status='HOLD'; end
t003_json_atomic_r2(fullfile(out,'API_receipt.json'),q);
end

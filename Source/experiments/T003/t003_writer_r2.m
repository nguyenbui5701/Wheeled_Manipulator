classdef t003_writer_r2 < handle
% Append-only compact wire format. One initial node + <=256 steps per chunk.
properties (SetAccess=private)
 root; metadata; metadataHash; seq=0; chunks=0; completed=0; failed=false; closed=false;
 committed=0; previous='GENESIS'; bytes=0; maxRows=0; maxBufferBytes=0;
 kind; nrow; ncol; offset; count; values; event; nr=0; started; fault; broken=false;
end
methods
 function w=t003_writer_r2(outputRoot,meta,fault)
  if nargin<3, fault='NONE'; end
  assert(isfolder(outputRoot)); root=char(java.io.File(outputRoot).getCanonicalPath());
  approved='D:\dktn\Results\T003_R2B';
  assert(strcmpi(root,approved)||startsWith([root filesep],[approved filesep],'IgnoreCase',true));
  repo=fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));
  assert(~startsWith([root filesep],[repo filesep],'IgnoreCase',true));
  assert(~isempty(regexp(meta.label,'^[A-Za-z0-9_]+$','once')));
  w.root=fullfile(root,meta.label); assert(java.io.File(w.root).mkdir());
  w.metadata=meta; w.fault=fault; w.started=tic; w.reset();
  tmp=fullfile(w.root,'metadata.mat.partial'); dst=fullfile(w.root,'metadata.mat');
  save(tmp,'meta','-v7.3'); a=load(tmp,'-mat'); t003_compare_r2(a.meta,meta,true); t003_publish_r2(tmp,dst);
  w.metadataHash=t002_sha256(dst);
  t003_json_atomic_r2(fullfile(w.root,'metadata.json'),struct('schema',1,'label',meta.label,'N',meta.N,'h',meta.h,'metadata_sha256',w.metadataHash));
  t003_json_atomic_r2(fullfile(w.root,'STARTED.json'),struct('status','STARTED','utc',char(datetime('now','TimeZone','UTC')),'completed',0,'attempted',0,'metadata_sha256',w.metadataHash));
  fprintf('START %s\n',meta.label);
 end
 function append(w,r)
  assert(~w.closed&&~w.broken&&~w.failed);
  try
   assert(isfield(r,'ok')&&islogical(r.ok)&&isscalar(r.ok));
   q=w.seq+1; i=floor((q-2)/5)+1; j=mod(q-2,5)+1;
   if q==1, i=0; j=0; elseif j==5, j=0; end
   assert(r.step==i&&r.stage==j&&i<=w.metadata.N);
   [k,a,b,o,n,v]=t003_pack_r2(r); col=w.nr+1; assert(col<=1281);
   present=k~=0; o(present)=o(present)+uint64(numel(w.values));
   w.kind(:,col)=k; w.nrow(:,col)=a; w.ncol(:,col)=b; w.offset(:,col)=o; w.count(:,col)=n;
   w.values=[w.values;v]; w.event(:,col)=double([q;i;j;r.ok;j==0&&r.ok]);
   w.nr=col; w.seq=q;
   if j==0&&r.ok, w.completed=i; end
   w.failed=~r.ok;
   w.maxRows=max(w.maxRows,col);
   w.maxBufferBytes=max(w.maxBufferBytes,8*numel(w.values)+25*numel(w.kind)+8*numel(w.event));
   if (i>0&&mod(i,256)==0&&j==0)||w.failed, w.flush(); end
  catch E
   w.broken=true; w.failureReceipt(E); rethrow(E);
  end
 end
 function flush(w)
  assert(~w.broken&&~w.closed);
  if w.nr==0, return; end
  try
   n=w.nr; kind=w.kind(:,1:n); nrow=w.nrow(:,1:n); ncol=w.ncol(:,1:n);
   offset=w.offset(:,1:n); count=w.count(:,1:n); values=w.values; event=w.event(:,1:n);
   chunk=w.chunks+1; name=sprintf('chunk_%06d.mat',chunk); dst=fullfile(w.root,name); tmp=[dst '.partial'];
   assert(~isfile(tmp)&&~isfile(dst)); w.inject('BEFORE_SAVE');
   if strcmp(w.fault,'TRUNCATED_CHUNK'), f=fopen(tmp,'wb'); assert(f>=0); fwrite(f,uint8([137 72 68 70 13 10 26 10])); fclose(f); error('R2:Injected','TRUNCATED_CHUNK'); end
   save(tmp,'kind','nrow','ncol','offset','count','values','event','-v7.3');
   actual=load(tmp,'-mat'); expected=struct('kind',kind,'nrow',nrow,'ncol',ncol,'offset',offset,'count',count,'values',values,'event',event);
   t003_compare_r2(actual,expected,true);
   digest=t002_sha256(tmp); d=dir(tmp); w.inject('BEFORE_PUBLICATION');
   t003_publish_r2(tmp,dst); assert(strcmp(t002_sha256(dst),digest)); w.inject('AFTER_PUBLICATION');
   journal=struct('sequence',chunk,'path',name,'bytes',d.bytes,'sha256',digest,'previous_sha256',w.previous,...
       'metadata_sha256',w.metadataHash,'first_event',event(1,1),'last_event',event(1,end),'first_step',event(2,1),'last_step',event(2,end),...
       'last_phase',event(3,end),'completed',w.completed,'attempted',w.seq,'count',n,'failed',w.failed);
   jp=fullfile(w.root,sprintf('commit_%06d.json',chunk));
   if strcmp(w.fault,'JOURNAL_INTERRUPTION'), t003_json([jp '.partial'],journal); error('R2:Injected','JOURNAL_INTERRUPTION'); end
   t003_json_atomic_r2(jp,journal);
   w.chunks=chunk; w.previous=digest; w.committed=w.seq; w.bytes=w.bytes+d.bytes;
   fprintf('%s step=%d/%d sim_t=%.9g committed_chunks=%d bytes=%d wall_s=%.3f phase=%d\n',w.metadata.label,w.completed,w.metadata.N,w.completed*w.metadata.h,w.chunks,w.bytes,toc(w.started),event(3,end));
   drawnow limitrate; w.inject('AFTER_JOURNAL'); w.reset();
  catch E
   w.broken=true; w.failureReceipt(E); rethrow(E);
  end
 end
 function finish(w)
  assert(~w.closed&&~w.broken); w.flush();
  sim='FAIL'; if w.completed==w.metadata.N&&~w.failed, sim='PASS'; end
  t003_json_atomic_r2(fullfile(w.root,'RAW_FINAL.json'),struct('simulation_status',sim,'evidence_status','RAW_COMMITTED_PENDING_METRICS',...
    'metadata_sha256',w.metadataHash,'completed',w.completed,'attempted',w.seq,'chunks',w.chunks,'bytes',w.bytes,'last_hash',w.previous,'max_rows',w.maxRows,'max_buffer_bytes_estimate',w.maxBufferBytes,'elapsed',toc(w.started)));
  w.closed=true;
 end
end
methods (Access=private)
 function reset(w)
  K=numel(t003_schema_r2()); w.kind=zeros(K,1281,'uint8'); w.nrow=zeros(K,1281,'uint32'); w.ncol=w.nrow;
  w.offset=zeros(K,1281,'uint64'); w.count=w.offset; w.event=zeros(5,1281); w.values=zeros(0,1); w.nr=0;
 end
 function inject(w,where)
  if strcmp(w.fault,where), error('R2:Injected','%s',where); end
 end
 function failureReceipt(w,E)
  try
   f=fullfile(w.root,'WRITER_FAILURE.json');
   if ~isfile(f)&&~isfile([f '.partial'])
    t003_json_atomic_r2(f,struct('status','EVIDENCE_FAIL','committed_events',w.committed,'attempted_events',w.seq,...
      'completed_in_memory',w.completed,'last_chunk',w.chunks,'error_id',E.identifier,'error',getReport(E,'extended','hyperlinks','off')));
   end
  catch receiptError
   fprintf('FAILURE_RECEIPT_ERROR=%s\n',receiptError.message);
  end
 end
end
end

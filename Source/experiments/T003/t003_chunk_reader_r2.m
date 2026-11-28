function [get,summary,meta]=t003_chunk_reader_r2(root)
% Independent committed-prefix reader. Only one decoded numeric chunk cached.
header=jsondecode(fileread(fullfile(root,'metadata.json')));
assert(strcmp(t002_sha256(fullfile(root,'metadata.mat')),header.metadata_sha256));
a=load(fullfile(root,'metadata.mat'),'meta'); meta=a.meta;
assert(header.schema==1&&meta.N==header.N&&meta.h==header.h&&strcmp(meta.label,header.label));
started=jsondecode(fileread(fullfile(root,'STARTED.json'))); assert(strcmp(started.metadata_sha256,header.metadata_sha256));
j=dir(fullfile(root,'commit_*.json')); [~,order]=sort({j.name}); j=j(order);
ends=zeros(numel(j),1); starts=ends; journals=cell(numel(j),1);
prev='GENESIS'; last=0; completed=0; failed=false;
for i=1:numel(j)
 a=jsondecode(fileread(fullfile(root,j(i).name)));
 assert(strcmp(j(i).name,sprintf('commit_%06d.json',i))&&a.sequence==i);
 assert(strcmp(a.metadata_sha256,header.metadata_sha256)&&strcmp(a.previous_sha256,prev)&&a.first_event==last+1&&~failed);
 assert(strcmp(a.path,sprintf('chunk_%06d.mat',i)));
 path=fullfile(root,a.path); d=dir(path); assert(numel(d)==1&&d.bytes==a.bytes);
 assert(strcmp(t002_sha256(path),a.sha256));
 C=load(path,'-mat'); assert(isa(C.values,'double')&&isa(C.kind,'uint8')&&isa(C.nrow,'uint32')&&isa(C.ncol,'uint32')&&isa(C.offset,'uint64')&&isa(C.count,'uint64')&&isa(C.event,'double'));
 assert(isequal(size(C.kind),[numel(t003_schema_r2()) a.count])&&a.count<=1281);
 assert(isequal(size(C.kind),size(C.nrow),size(C.ncol),size(C.offset),size(C.count)));
 assert(isequal(size(C.event),[5 a.count]));
 assert(isequal(C.event(1,:),a.first_event:a.last_event));
 nextValue=1;
 for k=1:a.count
  assert(~failed); q=C.event(1,k); step=floor((q-2)/5)+1; stage=mod(q-2,5)+1;
  if q==1, step=0; stage=0; elseif stage==5, stage=0; end
  for field=1:size(C.kind,1)
   if C.kind(field,k)~=0, assert(double(C.offset(field,k))==nextValue); nextValue=nextValue+double(C.count(field,k)); end
  end
  v=t003_unpack_r2(C,k);
  assert(step<=meta.N&&v.step==step&&v.stage==stage&&isequal(C.event(:,k),double([q;step;stage;v.ok;stage==0&&v.ok])));
  if stage==0&&v.ok, completed=step; end
  failed=~v.ok;
 end
 assert(nextValue==numel(C.values)+1);
 assert(a.completed==completed&&a.attempted==a.last_event&&a.failed==failed&&a.count==a.last_event-a.first_event+1);
 assert(a.first_step==C.event(2,1)&&a.last_step==C.event(2,end)&&a.last_phase==C.event(3,end));
 starts(i)=a.first_event; ends(i)=a.last_event; last=a.last_event; prev=a.sha256; journals{i}=a; C=[];
end
summary=struct('completed',completed,'attempted',last,'chunks',numel(j),'failed',failed,'status','INTERRUPTED_OR_UNKNOWN','last_hash',prev);
if isfile(fullfile(root,'RAW_FINAL.json'))
 f=jsondecode(fileread(fullfile(root,'RAW_FINAL.json')));
 assert(strcmp(f.metadata_sha256,header.metadata_sha256)&&f.completed==completed&&f.attempted==last&&f.chunks==numel(j)&&strcmp(f.last_hash,prev));
 assert(strcmp(f.simulation_status,'PASS')==(completed==meta.N&&~failed));
 assert(numel(dir(fullfile(root,'chunk_*.mat')))==numel(j)&&isempty(dir(fullfile(root,'*.partial'))));
 summary.status='RAW_COMMITTED';
 assert(last>=1);
end
cache=0; C=[];
get=@record;
 function v=record(i,s)
  v=[]; if i<0||s<0||s>4||(i==0&&s~=0), return; end
  if s==0, q=1+5*i; else, q=1+5*(i-1)+s; end
  k=find(ends>=q&starts<=q,1); if isempty(k), return; end
  if k~=cache
    path=fullfile(root,journals{k}.path);
    assert(strcmp(t002_sha256(path),journals{k}.sha256));
    C=load(path,'-mat'); cache=k;
  end
  v=t003_unpack_r2(C,q-starts(k)+1);
 end
end

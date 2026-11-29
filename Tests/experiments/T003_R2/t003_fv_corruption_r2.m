function rows=t003_fv_corruption_r2(out,old,expected,onOutcome)
if nargin<4, onOutcome=[]; end
ids={'CHUNK_BYTES','MANIFEST_HASH','MISSING_CHUNK','EXTRA_CHUNK','REORDER_JOURNAL','MISSING_JOURNAL','PARTIAL_PREFIX'};
assert(numel(expected)==numel(ids)&&isequal({expected.id},strcat('CORRUPT_',ids)));
rows=cell(1,numel(ids));
for k=1:numel(ids)
 label=['CORRUPT_' ids{k}];
 meta=struct('schema',1,'label',label,'N',1,'h',.01,'T',.01,'p',old.p,'ID',old.result.ID,'mode',old.result.mode,'x0',old.nodes{1}.x,'W0',old.nodes{1}.W,'provenance','SYNTHETIC_NOT_SCIENCE');
 w=t003_writer_r2(out,meta); w.append(old.nodes{1}); w.flush();
 for j=1:4, w.append(old.stages{1,j}); end
 w.append(old.nodes{2}); w.finish(); root=w.root;
 [get,s]=t003_chunk_reader_r2(root); assert(s.completed==1&&s.attempted==6&&strcmp(s.status,'RAW_COMMITTED'));
 t003_compare_r2(get(0,0),old.nodes{1},true); for j=1:4, t003_compare_r2(get(1,j),old.stages{1,j},true); end; t003_compare_r2(get(1,0),old.nodes{2},true); clear get
 baseline=snapshot(root); basej1=jsondecode(fileread(fullfile(root,'commit_000001.json'))); basej2=jsondecode(fileread(fullfile(root,'commit_000002.json')));
 a=fullfile(root,'chunk_000001.mat'); b=fullfile(root,'chunk_000002.mat');
 j1=fullfile(root,'commit_000001.json'); j2=fullfile(root,'commit_000002.json');
 switch ids{k}
  case 'CHUNK_BYTES'
   f=fopen(a,'ab'); assert(f>=0); try, assert(fwrite(f,uint8(1),'uint8')==1); catch E, t003_c3_close_owned_r2(f,E); end; t003_c3_close_owned_r2(f);
  case 'MANIFEST_HASH'
   q=jsondecode(fileread(j1)); q.sha256=repmat('0',1,64); t003_json(j1,q);
  case 'MISSING_CHUNK', moveChecked(b,[b '.held']);
  case 'EXTRA_CHUNK', [ok,msg]=copyfile(b,fullfile(root,'chunk_000003.mat')); assert(ok,'%s',msg);
  case 'REORDER_JOURNAL', moveChecked(j1,[j1 '.held']); moveChecked(j2,j1); moveChecked([j1 '.held'],j2);
  case 'MISSING_JOURNAL', moveChecked(j1,[j1 '.held']);
  case 'PARTIAL_PREFIX'
   moveChecked(fullfile(root,'RAW_FINAL.json'),fullfile(root,'RAW_FINAL.json.held')); moveChecked(j2,[j2 '.partial']);
 end
 post=snapshot(root); assert(~isequal(baseline,post)); e=expected(k);
 changed={'chunk_000001.mat','commit_000001.json','chunk_000002.mat','chunk_000003.mat','commit_000001.json','commit_000001.json','RAW_FINAL.json'};
 permitted={changed{k}};
 if k==3, permitted{end+1}='chunk_000002.mat.held';
 elseif k==5, permitted{end+1}='commit_000002.json';
 elseif k==6, permitted{end+1}='commit_000001.json.held';
 elseif k==7, permitted=[permitted {'RAW_FINAL.json.held','commit_000002.json','commit_000002.json.partial'}]; end
 verifyMutation(baseline,post,permitted);
 switch ids{k}
  case 'CHUNK_BYTES', d=dir(a); assert(d.bytes==basej1.bytes+1);
  case 'MANIFEST_HASH', q=jsondecode(fileread(j1)); assert(strcmp(q.sha256,repmat('0',1,64))); q.sha256=basej1.sha256; assert(isequal(q,basej1)); t003_reader_file_identity_r2(a,basej1.sha256);
  case 'MISSING_CHUNK', assert(~isfile(b)); t003_reader_file_identity_r2([b '.held'],basej2.sha256);
  case 'EXTRA_CHUNK', t003_reader_file_identity_r2(fullfile(root,'chunk_000003.mat'),basej2.sha256);
  case 'REORDER_JOURNAL', assert(isequal(jsondecode(fileread(j1)),basej2)&&isequal(jsondecode(fileread(j2)),basej1));
  case 'MISSING_JOURNAL', assert(~isfile(j1)&&isequal(jsondecode(fileread([j1 '.held'])),basej1));
  case 'PARTIAL_PREFIX', assert(~isfile(fullfile(root,'RAW_FINAL.json'))&&~isfile(j2)&&isequal(jsondecode(fileread([j2 '.partial'])),basej2));
 end
 row=struct('id',label,'phase',e.phase,'status','FAIL','mutation_pre',{baseline},'mutation_post',{post},'baseline',s,'identifier','','message','','anchor',0,'caller_anchor',0,'coverage',0,'completed',-1,'committed',-1,'chunks',-1,'raw_status','REJECTED','simulation','NOT_ACCEPTED','outcome','EXPECTED_REJECT');
 t003_json_atomic_r2(fullfile(out,[label '_mutation.json']),row);
 if k==7
  [get,s]=t003_chunk_reader_r2(root); assert(strcmp(s.status,'INTERRUPTED_OR_UNKNOWN')&&s.attempted==1&&s.completed==0&&isempty(get(1,0)));
  t003_compare_r2(get(0,0),old.nodes{1},true); for j=1:4, assert(isempty(get(1,j))); end; clear get; row.status='PASS'; row.outcome='PASS'; row.coverage=1; row.completed=s.completed; row.committed=s.attempted; row.chunks=s.chunks; row.raw_status=s.status; row.simulation='NOT_FINAL'; row.summary=s;
 else
  try, [get,~]=t003_chunk_reader_r2(root); clear get;
  catch E
   assert(strcmp(E.identifier,e.identifier)&&~isempty(E.stack)&&strcmpi(E.stack(1).file,which('t003_chunk_reader_r2'))&&E.stack(1).line==e.anchor,'R2FV:WrongFailure','Unexpected rejection %s',E.identifier);
   row.identifier=E.identifier; row.message=E.message; row.anchor=E.stack(1).line; row.stack=E.stack;
   row.error_id=E.identifier; row.error=getReport(E,'extended','hyperlinks','off'); row.status='EXPECTED_REJECT';
  end
  assert(strcmp(row.status,'EXPECTED_REJECT'));
 end
 assert(isequal(post,snapshot(root)));
 rows{k}=row; t003_json_atomic_r2(fullfile(out,[label '_receipt.json']),row); if ~isempty(onOutcome), onOutcome(row); end; clear w
end
end
function moveChecked(a,b)
assert(~isfile(b)); [ok,msg]=movefile(a,b); assert(ok,'%s',msg);
end
function rows=snapshot(root)
d=dir(fullfile(root,'*')); d=d(~[d.isdir]); [~,ix]=sort({d.name}); d=d(ix); rows=cell(1,numel(d));
for i=1:numel(d), rows{i}=t003_reader_file_identity_r2(fullfile(root,d(i).name)); end
end
function verifyMutation(pre,post,allowed)
names=@(rows)cellfun(@(x)basename(x.path),rows,'UniformOutput',false);
a=names(pre); b=names(post); all=union(a,b); changed={};
for i=1:numel(all)
 x=find(strcmp(a,all{i})); y=find(strcmp(b,all{i}));
 if isempty(x)||isempty(y)||~isequal(pre{x},post{y}), changed{end+1}=all{i}; end
end
assert(isequal(sort(changed),sort(allowed)),'R2FV:MutationScope','Unexpected mutation scope');
end
function s=basename(p)
[~,n,e]=fileparts(p); s=[n e];
end

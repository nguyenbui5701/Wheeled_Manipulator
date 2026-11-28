function rows=t003_fv_corruption_r2(out,old)
ids={'CHUNK_BYTES','MANIFEST_HASH','MISSING_CHUNK','EXTRA_CHUNK','REORDER_JOURNAL','MISSING_JOURNAL','PARTIAL_PREFIX'};
rows=cell(1,numel(ids));
for k=1:numel(ids)
 label=['CORRUPT_' ids{k}];
 meta=struct('schema',1,'label',label,'N',1,'h',.01,'T',.01,'p',old.p,'ID',old.result.ID,'mode',old.result.mode,'x0',old.nodes{1}.x,'W0',old.nodes{1}.W,'provenance','SYNTHETIC_NOT_SCIENCE');
 w=t003_writer_r2(out,meta); w.append(old.nodes{1}); w.flush();
 for j=1:4, w.append(old.stages{1,j}); end
 w.append(old.nodes{2}); w.finish(); root=w.root;
 [get,s]=t003_chunk_reader_r2(root); assert(s.completed==1&&s.attempted==6); clear get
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
 row=struct('id',ids{k},'phase','READER_ADMISSION','status','FAIL');
 if k==7
  [get,s]=t003_chunk_reader_r2(root); assert(strcmp(s.status,'INTERRUPTED_OR_UNKNOWN')&&s.attempted==1&&s.completed==0&&isempty(get(1,0)));
  t003_compare_r2(get(0,0),old.nodes{1},true); clear get; row.status='PASS';
 else
  try, [get,~]=t003_chunk_reader_r2(root); clear get;
  catch E
   assert(any(strcmp({E.stack.name},'t003_chunk_reader_r2'))&&strcmp(E.identifier,'MATLAB:assertion:failed'),'R2FV:WrongFailure','Unexpected rejection %s',E.identifier);
   row.error_id=E.identifier; row.error=getReport(E,'extended','hyperlinks','off'); row.status='EXPECTED_REJECT';
  end
  assert(strcmp(row.status,'EXPECTED_REJECT'));
 end
 rows{k}=row; t003_json_atomic_r2(fullfile(out,[label '_receipt.json']),row); clear w
end
end
function moveChecked(a,b)
assert(~isfile(b)); [ok,msg]=movefile(a,b); assert(ok,'%s',msg);
end

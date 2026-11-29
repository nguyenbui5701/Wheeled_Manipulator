function a=t003_fv_nested_archive_r2(root,names,stage,z)
% Bounded metadata staging with explicit collision-free flat name mapping.
canon=@(x)char(java.io.File(x).getCanonicalPath()); root=canon(root);
assert(isfolder(fileparts(z)),'R2FV:ArchiveParent','ZIP parent must be an existing directory');
assert(~isfolder(stage)&&~isfile(stage)&&java.io.File(stage).mkdir());
assert(numel(unique(lower(string(names))))==numel(names)&&~isempty(names));
rows=cell(1,numel(names)); flat=cell(1,numel(names)); total=0;
for k=1:numel(names)
 n=char(names{k}); parts=strsplit(n,'/');
 assert(~isempty(regexp(n,'^[A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)*$','once'))&&~any(ismember(parts,{'.','..'})));
 f=fullfile(root,parts{:}); assert(startsWith(canon(f),[root filesep],'IgnoreCase',true)&&strcmpi(canon(f),f));
 x=t003_reader_file_identity_r2(f); total=total+x.bytes; assert(total<=512*2^20,'R2FV:ArchiveBound','Metadata archive exceeds bound');
 flat{k}=sprintf('payload_%06d.bin',k); target=fullfile(stage,flat{k});
 [ok,msg]=copyfile(f,target); assert(ok,'%s',msg);
 y=t003_reader_file_identity_r2(target,x.sha256); assert(y.bytes==x.bytes&&y.crc32==x.crc32);
 rows{k}=struct('relative',n,'flat',flat{k},'source',x,'staged',y);
end
t003_json_atomic_r2(fullfile(stage,'path_mapping.json'),rows);
a=t003_c2_archive_r2(z,[flat {'path_mapping.json'}],stage);
for k=1:numel(rows), assert(isequal(rows{k}.source,t003_reader_file_identity_r2(rows{k}.source.path))); end
end

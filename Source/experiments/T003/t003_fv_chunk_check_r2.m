function rows=t003_fv_chunk_check_r2(root)
% Independently hash each committed chunk with accepted exact-count I/O.
h=jsondecode(fileread(fullfile(root,'metadata.json')));
t003_reader_file_identity_r2(fullfile(root,'metadata.mat'),h.metadata_sha256);
d=dir(fullfile(root,'commit_*.json')); [~,ix]=sort({d.name}); d=d(ix); rows=cell(1,numel(d));
prev='GENESIS';
for k=1:numel(d)
 j=jsondecode(fileread(fullfile(root,d(k).name)));
 assert(strcmp(d(k).name,sprintf('commit_%06d.json',k))&&j.sequence==k&&strcmp(j.path,sprintf('chunk_%06d.mat',k))&&strcmp(j.previous_sha256,prev));
 q=t003_reader_file_identity_r2(fullfile(root,j.path),j.sha256); assert(q.bytes==j.bytes);
 rows{k}=struct('journal',j,'identity',q); prev=q.sha256;
end
end

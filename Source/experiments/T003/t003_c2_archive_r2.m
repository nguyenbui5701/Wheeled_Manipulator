function archive=t003_c2_archive_r2(z,names,root)
% Strict unique flat archive; sidecar only after closed ZIP + CRC/SHA extraction verification.
assert(isfolder(root)&&~isfile(z)&&~isfolder(z)&&~isfile([z '.sha256'])&&~isempty(names),'R2C2:ArchivePath','Archive target already exists or invalid');
assert(numel(unique(names))==numel(names),'R2C2:ArchiveInventory','Duplicate expected payload');
root=char(java.io.File(root).getCanonicalPath());
ids=cell(1,numel(names)); manifest=cell(1,numel(names));
for k=1:numel(names)
    assert(~isempty(regexp(names{k},'^[A-Za-z0-9_.-]+$','once'))&&~any(strcmp(names{k},{'.','..','archive_manifest.json'})),'R2C2:ArchivePath','Invalid payload name');
    f=fullfile(root,names{k});
    assert(strcmpi(fileparts(char(java.io.File(f).getCanonicalPath())),root),'R2C2:ArchivePath','Payload outside root');
    ids{k}=t003_reader_file_identity_r2(f);
    manifest{k}=struct('path',names{k},'bytes',ids{k}.bytes,'sha256',ids{k}.sha256,'crc32',ids{k}.crc32);
end
mp=fullfile(root,'archive_manifest.json');
t003_json_atomic_r2(mp,manifest);
names{end+1}='archive_manifest.json'; ids{end+1}=t003_reader_file_identity_r2(mp);
zip(z,names,root);
archive=t003_c2_verify_zip_r2(z,names,ids,[z '_verify']);
for k=1:numel(names)
    assert(isequal(ids{k},t003_reader_file_identity_r2(fullfile(root,names{k}))),'R2C2:ArchiveSourceChanged','Source changed during packaging');
end
side=[z '.sha256']; tmp=[side '.partial']; assert(~isfile(side)&&~isfile(tmp));
writelines(string(archive.sha256),tmp); t003_publish_r2(tmp,side);
fprintf('C2_ARCHIVE_VERIFIED=%s SHA256=%s\n',z,archive.sha256);
end

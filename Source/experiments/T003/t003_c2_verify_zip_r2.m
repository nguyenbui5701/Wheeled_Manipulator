function archive=t003_c2_verify_zip_r2(z,names,ids,verify)
% Validate exact flat ZIP inventory before extraction; CRC32 and SHA256 of every payload.
assert(iscell(names)&&numel(names)==numel(ids)&&numel(unique(names))==numel(names),'R2C2:ArchiveInventory','Invalid expected inventory');
for k=1:numel(names)
    assert(~isempty(regexp(names{k},'^[A-Za-z0-9_.-]+$','once'))&&~any(strcmp(names{k},{'.','..'})),'R2C2:ArchivePath','Non-flat archive path');
end
archive=t003_reader_file_identity_r2(z);
jf=java.util.zip.ZipFile(java.io.File(z)); cj=onCleanup(@()jf.close());
en=jf.entries(); got={};
while en.hasMoreElements()
    item=en.nextElement(); name=char(item.getName()); k=find(strcmp(names,name));
    assert(~item.isDirectory()&&isscalar(k)&&~any(strcmp(got,name)),'R2C2:ArchiveInventory','Unexpected or duplicate ZIP entry %s',name);
    assert(double(item.getSize())==ids{k}.bytes&&double(item.getCrc())==ids{k}.crc32,'R2C2:ArchiveCRC','Entry size/CRC mismatch %s',name);
    got{end+1}=name;
end
assert(isequal(sort(got),sort(names)),'R2C2:ArchiveInventory','ZIP inventory differs'); clear cj
assert(java.io.File(verify).mkdir(),'R2C2:ArchiveVerifyDir','Extraction directory already exists or cannot be created');
unzip(z,verify);
ff=dir(fullfile(verify,'**','*')); ff=ff(~ismember({ff.name},{'.','..'}));
assert(~any([ff.isdir])&&isequal(sort({ff.name}),sort(names)),'R2C2:ArchiveInventory','Extracted inventory differs');
for k=1:numel(names)
    id=t003_reader_file_identity_r2(fullfile(verify,names{k}),ids{k}.sha256);
    assert(id.bytes==ids{k}.bytes&&id.crc32==ids{k}.crc32,'R2C2:ArchiveCRC','Extracted size/CRC mismatch');
end
assert(isequal(archive,t003_reader_file_identity_r2(z)),'R2C2:ArchiveChanged','Archive changed during verification');
end

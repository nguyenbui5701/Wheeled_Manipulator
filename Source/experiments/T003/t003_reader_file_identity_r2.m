function info=t003_reader_file_identity_r2(file,expected)
% C2 bounded exact-count SHA256, CRC32, checked handle/path metadata.
if nargin<2, expected=''; end
file=char(java.io.File(char(file)).getCanonicalPath());
d=dir(file); assert(numel(d)==1&&~d.isdir,'R2C2:File','Missing input file');
info=t003_c2_hash_snapshot_r2(file,d,expected);
end

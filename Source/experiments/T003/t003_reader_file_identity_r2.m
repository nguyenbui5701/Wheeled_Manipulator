function info=t003_reader_file_identity_r2(file)
% Strict streamed SHA256 + byte count + file metadata, no writes.
d=dir(file); assert(numel(d)==1&&~d.isdir,'R2C1:File','Missing input file');
fid=fopen(file,'rb'); assert(fid>=0,'R2C1:FileOpen','Cannot open input');
c=onCleanup(@()fclose(fid)); md=java.security.MessageDigest.getInstance('SHA-256');
total=0;
while true
    b=fread(fid,1048576,'*uint8');
    [msg,err]=ferror(fid); assert(err==0,'R2C1:FileRead','%s',msg);
    if isempty(b), break; end
    md.update(typecast(b,'int8')); total=total+numel(b);
end
assert(total==d.bytes,'R2C1:ShortRead','File length differs from bytes read');
clear c
e=dir(file); assert(numel(e)==1&&e.bytes==d.bytes&&e.datenum==d.datenum,'R2C1:FileChanged','File changed while hashing');
info=struct('path',file,'bytes',d.bytes,'mtime',d.datenum,'sha256',lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[])));
end

function info=t003_c2_hash_snapshot_r2(file,snapshot,expected)
% Same production path used with a deliberately stale snapshot in a private fixture.
% No bypass: actual path, handle size and post metadata must match snapshot.
if nargin<3, expected=''; end
canon=@(x)char(java.io.File(char(x)).getCanonicalPath());
file=canon(file); N=double(snapshot.bytes);
assert(isscalar(N)&&isfinite(N)&&N>=0&&N<=flintmax&&N==fix(N),'R2C2:Size','Invalid snapshot size');
assert(isscalar(snapshot.datenum)&&isfinite(snapshot.datenum)&&~snapshot.isdir,'R2C2:Metadata','Invalid snapshot metadata');
assert(strcmpi(file,canon(fullfile(snapshot.folder,snapshot.name))),'R2C2:Path','Snapshot path mismatch');
fid=fopen(file,'rb'); assert(fid>=0,'R2C2:FileOpen','Cannot open file');
try
handleSize();
assert(fseek(fid,0,'bof')==0&&ftell(fid)==0,'R2C2:Seek','Rewind failed');
md=java.security.MessageDigest.getInstance('SHA-256');
crc=java.util.zip.CRC32();
total=0; calls=0; last=[];
while total<N
    n=min(1048576,N-total);
    [b,last]=t003_c2_read_exact_r2(fid,n,total);
    bytes=typecast(b,'int8'); md.update(bytes,0,numel(bytes)); crc.update(bytes,0,numel(bytes));
    total=total+n; calls=calls+1;
end
assert(total==N&&ftell(fid)==N&&calls==ceil(N/1048576),'R2C2:Coverage','File coverage mismatch');
handleSize();
catch primary
    t003_c3_close_owned_r2(fid,primary); % always rethrows primary (with cause if close failed)
end
t003_c3_close_owned_r2(fid);
d=dir(file); assert(numel(d)==1&&~d.isdir&&d.bytes==N&&d.datenum==snapshot.datenum&&strcmpi(file,canon(fullfile(d.folder,d.name))),'R2C2:FileChanged','File metadata changed');
digest=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[]));
if ~isempty(expected)
    assert(ischar(expected)&&~isempty(regexp(expected,'^[0-9a-f]{64}$','once')),'R2C2:ExpectedDigest','Invalid expected SHA256');
    assert(strcmp(digest,expected),'R2C2:DigestMismatch','actual=%s expected=%s',digest,expected);
end
info=struct('path',file,'bytes',N,'mtime',snapshot.datenum,'sha256',digest,'crc32',double(crc.getValue()),'total_read',total,'read_calls',calls,'last_read',last,'eof_sentinel_reads',0);
    function handleSize()
        assert(fseek(fid,0,'eof')==0,'R2C2:Seek','Handle EOF seek failed');
        actual=ftell(fid);
        assert(actual==N,'R2C2:HandleSize','snapshot=%d actual=%d',N,actual);
    end
% No nested destructor; explicit single-owner checked close above.
end

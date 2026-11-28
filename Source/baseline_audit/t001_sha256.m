function hex = t001_sha256(p)
fid=fopen(p,'rb');
assert(fid>=0,'T001:FileOpen','Cannot read %s',p);
c=onCleanup(@()fclose(fid));
md=java.security.MessageDigest.getInstance('SHA-256');
while true
    b=fread(fid,1048576,'*uint8');
    if isempty(b), break; end
    md.update(typecast(b,'int8'));
end
hex=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[]));
end

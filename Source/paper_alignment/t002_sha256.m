function h=t002_sha256(file)
fid=fopen(file,'rb'); assert(fid>=0,'T002:File','Cannot open %s',file);
c=onCleanup(@()fclose(fid)); md=java.security.MessageDigest.getInstance('SHA-256');
while true
 b=fread(fid,1048576,'*uint8'); if isempty(b), break; end
 md.update(typecast(b,'int8'));
end
h=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[]));
end

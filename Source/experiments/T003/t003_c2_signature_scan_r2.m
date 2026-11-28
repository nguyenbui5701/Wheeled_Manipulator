function [rows,found]=t003_c2_signature_scan_r2(file,N)
% HDF5 legal signature offsets only; short final legal offset is valid evidence.
assert(isscalar(N)&&isfinite(N)&&N>=0&&N<=flintmax&&N==fix(N));
fid=fopen(file,'rb'); assert(fid>=0,'R2C2:FileOpen','Cannot open signature file'); c=onCleanup(@closeOnError);
assert(fseek(fid,0,'eof')==0&&ftell(fid)==N,'R2C2:HandleSize','Signature snapshot size mismatch');
offset=0; signature=uint8([137 72 68 70 13 10 26 10]); found=[]; rows={};
while offset<N
    assert(fseek(fid,offset,'bof')==0&&ftell(fid)==offset,'R2C2:Seek','Signature seek failed');
    n=min(8,N-offset); [b,read]=t003_c2_read_exact_r2(fid,n,offset); b=b';
    entry=struct('offset',offset,'requested',n,'bytes_read',read.count,'hex',reshape(dec2hex(b,2).',1,[]),'short_read',n<8,'legal_tail',n<8,'signature',isequal(b,signature),'io_error',read.io_error,'io_message',read.io_message,'position_after',read.position_after);
    rows{end+1}=entry;
    if entry.signature, found(end+1)=offset; end
    if offset==0, offset=512; else, offset=2*offset; end
end
assert(fseek(fid,0,'eof')==0&&ftell(fid)==N,'R2C2:HandleSize','Signature file size changed');
rc=fclose(fid); fid=-1; assert(rc==0,'R2C2:Close','Signature close failed'); clear c
    function closeOnError()
        if fid>=0, fclose(fid); end
    end
end

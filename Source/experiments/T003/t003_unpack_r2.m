function r=t003_unpack_r2(C,j)
% Independent inverse of the flat wire format; does not evaluate controller.
keys=t003_schema_r2(); r=struct();
for k=1:numel(keys)
 tag=C.kind(k,j); nr=double(C.nrow(k,j)); nc=double(C.ncol(k,j));
 pos=double(C.offset(k,j)); n=double(C.count(k,j));
 if tag==0, assert(n==0&&pos==0&&nr==0&&nc==0); continue; end
 assert(pos>=1&&pos+n-1<=numel(C.values));
 vals=C.values(pos:pos+n-1);
 if tag==4
    assert(strcmp(keys{k},'d')&&nr==1&&nc==1&&n==0); v=struct();
 else
    assert(n==nr*nc);
    switch tag
     case 1, v=reshape(vals,nr,nc);
     case 2, assert(all(vals==0|vals==1)); v=reshape(logical(vals),nr,nc);
     case 3, assert(all(vals>=0&vals<=65535&vals==floor(vals))); v=reshape(char(uint16(vals)),nr,nc);
     otherwise, error('R2:Tag','Invalid type tag');
    end
 end
 names=strsplit(keys{k},'.');
 if numel(names)==1, r.(names{1})=v; else, assert(isfield(r,'d')&&isstruct(r.d)); r.d.(names{2})=v; end
end
end

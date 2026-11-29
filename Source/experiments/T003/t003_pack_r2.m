function [kind,nrow,ncol,offset,count,values]=t003_pack_r2(r)
% Class codes 0 missing, 1 double, 2 logical, 3 char UTF16, 4 scalar struct.
% Doubles stored directly, including signed zero and NaN payload.
keys=t003_schema_r2(); K=numel(keys);
kind=zeros(K,1,'uint8'); nrow=zeros(K,1,'uint32'); ncol=nrow;
offset=zeros(K,1,'uint64'); count=offset; values=zeros(0,1);
assert(isstruct(r)&&isscalar(r));
assert(all(ismember(fieldnames(r),keys(1:21))));
if isfield(r,'d')&&isstruct(r.d)
 assert(isscalar(r.d)); names=cellfun(@(x)x(3:end),keys(22:end),'UniformOutput',false);
 assert(all(ismember(fieldnames(r.d),names)));
end
for k=1:K
 names=strsplit(keys{k},'.');
 if ~isfield(r,names{1}), continue; end
 v=r.(names{1});
 if numel(names)==2
    if ~isstruct(v)||~isfield(v,names{2}), continue; end
    v=v.(names{2});
 end
 assert(ismatrix(v)); if ~isstruct(v), assert(isreal(v)); end
 nrow(k)=size(v,1); ncol(k)=size(v,2); offset(k)=uint64(numel(values)+1);
 if isa(v,'double'), kind(k)=1; vals=v(:);
 elseif islogical(v), kind(k)=2; vals=double(v(:));
 elseif ischar(v), kind(k)=3; vals=double(uint16(v(:)));
 elseif isstruct(v)&&strcmp(keys{k},'d')&&isscalar(v), kind(k)=4; vals=zeros(0,1);
 else, error('R2:Schema','Unsupported type %s',keys{k}); end
 count(k)=numel(vals); values=[values;vals];
end
end

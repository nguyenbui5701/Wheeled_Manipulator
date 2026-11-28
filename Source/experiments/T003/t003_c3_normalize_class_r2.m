function [cls,meta]=t003_c3_normalize_class_r2(raw,observedNumeric)
% Pure normalization. Numeric units allowed only at observed HDF5 STRING boundary.
if nargin<2, observedNumeric=false; end
assert(islogical(observedNumeric)&&isscalar(observedNumeric),'R2C1:ClassAttribute','Invalid numeric policy');
meta=struct('wrapper_class',class(raw),'wrapper_size',size(raw));
if iscell(raw)
    assert(isscalar(raw),'R2C1:AttributeShape','Expected singleton attribute cell');
    raw=raw{1};
end
meta.raw_class=class(raw); meta.raw_size=size(raw);
assert(~isempty(raw)&&ismatrix(raw)&&isvector(raw),'R2C1:ClassAttribute','Nonempty vector required');
if isstring(raw)
    assert(isscalar(raw)&&~ismissing(raw),'R2C1:ClassAttribute','Scalar nonmissing string required');
    raw=char(raw);
elseif isnumeric(raw)
    assert(isreal(raw)&&all(isfinite(raw(:)))&&all(raw(:)==fix(raw(:))&raw(:)>=0&raw(:)<=127),'R2C1:ClassAttribute','Invalid numeric class code units');
    assert(observedNumeric,'R2C1:ClassAttribute','Numeric representation not observed at HDF5 string boundary');
elseif ~ischar(raw)
    error('R2C1:ClassAttribute','Unsupported class representation');
end
assert(~isempty(raw)&&ismatrix(raw)&&isvector(raw)&&numel(raw)<=64,'R2C1:ClassAttribute','Invalid bounded class vector');
u=reshape(double(raw),1,[]);
assert(all(isfinite(u)&u==fix(u)&u>=0&u<=127),'R2C1:ClassAttribute','Invalid ASCII class code units');
meta.code_units=u; meta.observed_numeric=observedNumeric;
% Only homogeneous trailing NUL or ASCII space padding; no leading/interior NUL.
last=numel(u);
if u(end)==0||u(end)==32
    pad=u(end);
    while last>0&&u(last)==pad, last=last-1; end
else
    pad=-1;
end
assert(last>0&&u(1)~=32&&u(1)~=0&&u(last)~=32&&all(u(1:last)>=32&u(1:last)<=126),'R2C1:ClassAttribute','Invalid padding or whitespace');
cls=char(u(1:last));
assert(isrow(cls)&&any(strcmp(cls,{'double','logical','char','struct','canonical empty'})),'R2C1:ClassAttribute','Unsupported MATLAB_class %s',cls);
meta.padding_code=pad; meta.padding_count=numel(u)-last; meta.normalized=cls;
end

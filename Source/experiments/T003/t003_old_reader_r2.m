function [get,p,result,meta,closeReader]=t003_old_reader_r2(file)
% Bounded read-only MATLAB v7.3 reference decoder. No whole-cell loading.
f=H5F.open(file,'H5F_ACC_RDONLY','H5P_DEFAULT');
closeReader=onCleanup(@()H5F.close(f));
n=H5D.open(f,'/nodes'); cn=onCleanup(@()H5D.close(n));
s=H5D.open(f,'/stages'); cs=onCleanup(@()H5D.close(s));
meta.nodes=sizeOf(n); meta.stages=sizeOf(s);
meta.file_size=H5F.get_filesize(f); [ma,mi,re]=H5.get_libversion(); meta.library_version=[ma mi re];
assert(numel(meta.nodes)==2&&meta.nodes(2)==1,'R2:NodeOrientation','Expected MATLAB column cell');
assert(numel(meta.stages)==2&&meta.stages(2)==4,'R2:StageOrientation','Expected MATLAB N x 4 cell');
meta.node_type=kind(n); meta.stage_type=kind(s);
assert(strcmp(meta.node_type,'H5T_REFERENCE')&&strcmp(meta.stage_type,'H5T_REFERENCE'));
v=load(file,'p','result'); p=v.p; result=v.result;
% Capture f, not dataset handles; opened/closed per bounded record.
get=@(i,j)record(f,meta,i,j);
clear cn cs
end
function k=kind(d)
t=H5D.get_type(d); c=onCleanup(@()H5T.close(t)); v=H5T.get_class(t);
if v==H5ML.get_constant_value('H5T_REFERENCE'), k='H5T_REFERENCE'; else, k=num2str(v); end
end
function dims=sizeOf(d)
s=H5D.get_space(d); c=onCleanup(@()H5S.close(s));
[~,dims,~]=H5S.get_simple_extent_dims(s); dims=fliplr(double(dims));
end
function r=record(f,m,i,j)
r=[];
if j==0
    if i<0||i>=m.nodes(1), return; end
    path='/nodes'; offset=[0 i];
else
    if i<1||i>m.stages(1)||j<1||j>4, return; end
    path='/stages'; offset=[j-1 i-1];
end
d=H5D.open(f,path); cd=onCleanup(@()H5D.close(d));
s=H5D.get_space(d); cs=onCleanup(@()H5S.close(s));
H5S.select_hyperslab(s,'H5S_SELECT_SET',offset,[],[1 1],[]);
ms=H5S.create_simple(2,[1 1],[]); cm=onCleanup(@()H5S.close(ms));
ref=H5D.read(d,'H5T_STD_REF_OBJ',ms,s,'H5P_DEFAULT');
if iscell(ref), assert(numel(ref)==1,'R2C1:RefShape','Expected one reference'); ref=ref{1}; end
assert(isnumeric(ref)&&isreal(ref)&&isvector(ref)&&numel(ref)==8&&all(isfinite(ref(:)))&&all(ref(:)>=0&ref(:)<=255&ref(:)==fix(ref(:))), ...
    'R2C1:RefShape','Malformed HDF5 object reference');
assert(any(ref(:)~=0),'R2C1:NullRef','Null in-range reference is not a MATLAB canonical empty');
obj=H5R.dereference(d,'H5R_OBJECT',ref(:)); co=onCleanup(@()H5O.close(obj));
r=decode(obj);
if isempty(r), return; end
assert(isstruct(r)&&isscalar(r),'R2:Record','Nonstruct referenced record');
end
function v=decode(obj)
names=t003_reader_attrs_r2(obj);
assert(any(strcmp(names,'MATLAB_class')),'R2C1:MissingClass','Required MATLAB_class attribute missing');
cls=attr(obj,'MATLAB_class');
if isstring(cls), cls=char(cls); end
if isnumeric(cls), cls=char(cls(:)'); end
assert(ischar(cls)&&isvector(cls),'R2C1:ClassAttribute','Malformed MATLAB_class');
cls=strtrim(cls); cls=cls(cls~=char(0));
assert(any(strcmp(cls,{'double','logical','char','struct','canonical empty'})),'R2C1:ClassAttribute','Unexpected MATLAB_class %s',cls);
if any(strcmp(names,'MATLAB_empty'))
    flag=attr(obj,'MATLAB_empty');
    assert((isnumeric(flag)||islogical(flag))&&isscalar(flag)&&isreal(flag)&&flag==1,'R2C1:EmptyAttribute','Malformed MATLAB_empty attribute');
    rawDims=H5D.read(obj); dims=double(rawDims(:)');
    assert(isnumeric(rawDims)&&isreal(rawDims)&&isvector(rawDims)&&numel(dims)>=2&&all(isfinite(dims)&dims>=0&dims==fix(dims))&&any(dims==0), ...
        'R2C1:EmptyDimensions','Malformed empty dimensions');
    if strcmp(cls,'char'), v=char(zeros(dims,'uint16'));
    elseif strcmp(cls,'logical'), v=false(dims);
    elseif strcmp(cls,'double')||strcmp(cls,'canonical empty'), v=zeros(dims);
    else, error('R2:EmptyClass','Unexpected class %s',cls); end
    return
end
if strcmp(cls,'struct')
    v=struct(); count=H5G.get_num_objs(obj);
    for k=0:double(count)-1
        name=H5G.get_objname_by_idx(obj,k);
        child=H5O.open(obj,name,'H5P_DEFAULT'); c=onCleanup(@()H5O.close(child));
        v.(name)=decode(child); clear c
    end
else
    v=H5D.read(obj);
    switch cls
        case 'double', assert(isa(v,'double'));
        case 'logical', assert((isnumeric(v)||islogical(v))&&all(v(:)==0|v(:)==1),'R2C1:Logical','Invalid logical representation'); v=logical(v);
        case 'char', assert(isnumeric(v)&&all(v(:)>=0&v(:)<=65535&v(:)==fix(v(:))),'R2C1:Char','Invalid UTF16 representation'); v=char(v);
        otherwise, error('R2:Class','Unexpected class %s',cls);
    end
end
end
function v=attr(obj,name)
a=H5A.open(obj,name); c=onCleanup(@()H5A.close(a));
t=H5A.get_type(a); ct=onCleanup(@()H5T.close(t)); k=H5T.get_class(t);
if strcmp(name,'MATLAB_class'), assert(k==H5ML.get_constant_value('H5T_STRING'),'R2C1:ClassAttribute','MATLAB_class must be HDF5 string');
elseif strcmp(name,'MATLAB_empty'), assert(k==H5ML.get_constant_value('H5T_INTEGER'),'R2C1:EmptyAttribute','MATLAB_empty must be HDF5 integer'); end
v=H5A.read(a);
if iscell(v), assert(numel(v)==1,'R2C1:AttributeShape','Expected scalar attribute cell'); v=v{1}; end
end

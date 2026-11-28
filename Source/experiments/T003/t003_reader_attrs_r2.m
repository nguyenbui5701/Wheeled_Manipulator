function names=t003_reader_attrs_r2(obj)
% Enumerate every attribute before declaring any optional attribute absent.
% No catch: metadata/open/name/close failures propagate to the caller.
% MathWorks H5O.get_info and H5A.open_by_idx/get_name (five arguments).
info=H5O.get_info(obj);
n=double(info.num_attrs);
assert(isscalar(n)&&isfinite(n)&&n>=0&&n==fix(n),'R2C1:AttributeCount','Invalid attribute count');
names=cell(n,1);
for k=0:n-1
    a=H5A.open_by_idx(obj,'.','H5_INDEX_NAME','H5_ITER_INC',k);
    cleanup=onCleanup(@()H5A.close(a));
    names{k+1}=H5A.get_name(a);
    assert(ischar(names{k+1})&&isrow(names{k+1})&&~isempty(names{k+1}),'R2C1:AttributeName','Invalid attribute name');
    clear cleanup
end
assert(numel(unique(names))==n,'R2C1:AttributeNames','Duplicate attribute names');
end

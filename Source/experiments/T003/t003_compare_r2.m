function residual=t003_compare_r2(a,b,bitExact)
% Compare recursively by field identity, class and shape; no omitted fields.
assert(strcmp(class(a),class(b))&&isequal(size(a),size(b)),'R2:Shape','Class/shape mismatch');
residual=0;
if isstruct(a)
    assert(isequal(sort(fieldnames(a)),sort(fieldnames(b))),'R2:Fields','Field mismatch');
    names=fieldnames(a);
    for i=1:numel(a), for j=1:numel(names)
        n=names{j}; residual=max(residual,t003_compare_r2(a(i).(n),b(i).(n),bitExact));
    end,end
elseif isa(a,'double')
    if bitExact
        assert(isequal(typecast(a(:),'uint64'),typecast(b(:),'uint64')),'R2:Bits','Double bit mismatch');
    else
        assert(isequal(isnan(a),isnan(b))&&isequal(isinf(a),isinf(b)));
        assert(isequal(a(isinf(a)),b(isinf(b))));
        mask=isfinite(a);
        if any(mask(:)), residual=max(abs(a(mask)-b(mask))./max(1,max(abs(a(mask)),abs(b(mask))))); end
        assert(residual<=1e-10,'R2:Algebra','Scale-aware residual exceeds frozen 1e-10');
    end
else
    assert(isequal(a,b),'R2:Value','Discrete value mismatch');
end
end

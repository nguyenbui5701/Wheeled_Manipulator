function [f,baseline]=t003_c3_h5_sentinel_r2(file)
% Independent handle for the same file, global-in-file count (not H5F_OBJ_LOCAL).
f=H5F.open(file,'H5F_ACC_RDONLY','H5P_DEFAULT');
try
    assert(H5I.is_valid(f)>0,'R2C3:H5Ownership','Invalid sentinel ID');
    baseline=double(H5F.get_obj_count(f,'H5F_OBJ_ALL'));
    assert(isscalar(baseline)&&baseline>=1);
catch E
    try, H5F.close(f); catch closeError, E=addCause(E,closeError); end
    rethrow(E);
end
end

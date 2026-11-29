function q=t003_c3_h5_finish_r2(f,baseline)
% Check before closing sentinel; close exactly once, including failure path.
try
    q=struct('before',baseline,'after',double(H5F.get_obj_count(f,'H5F_OBJ_ALL')),'sentinel_valid_before',H5I.is_valid(f)>0);
    assert(q.sentinel_valid_before&&q.before==q.after,'R2C3:H5Leak','Per-file HDF5 object count changed');
catch E
    try, H5F.close(f); catch closeError, E=addCause(E,closeError); end
    rethrow(E);
end
H5F.close(f);
q.sentinel_valid_after=H5I.is_valid(f)>0;
assert(~q.sentinel_valid_after,'R2C3:H5Leak','Sentinel remained valid after close');
end

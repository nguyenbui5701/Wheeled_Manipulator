function q=t003_c3_h5_inventory_r2()
% Global count if supported by the running MATLAB wrapper; otherwise record actual failure.
q=struct('supported',false,'count',[]);
try
    all=H5ML.get_constant_value('H5F_OBJ_ALL');
    q.count=double(H5F.get_obj_count(all,all));
    assert(isscalar(q.count)&&isfinite(q.count)&&q.count>=0);
    q.supported=true;
catch E
    q.count=[]; q.error_id=E.identifier; q.error=getReport(E,'extended','hyperlinks','off');
end
end

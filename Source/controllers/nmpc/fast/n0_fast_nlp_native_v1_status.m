function flag=n0_fast_nlp_native_v1_status(stats)
flag=0;
if isstruct(stats)&&isscalar(stats)&&isfield(stats,'success')&&isfield(stats,'return_status')&&islogical(stats.success)&&isscalar(stats.success)&&stats.success&&ischar(stats.return_status)&&strcmp(stats.return_status,'Solve_Succeeded')
 flag=1;
end
end

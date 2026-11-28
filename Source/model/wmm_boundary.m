function [applied,log]=wmm_boundary(command,capped)
assert(isnumeric(command)&&isreal(command)&&isequal(size(command),[4 1])&&all(isfinite(command)),'WMM:Input','Invalid command.');
assert(islogical(capped)&&isscalar(capped),'WMM:Cap','Explicit logical cap required.');
applied=command;
if capped, applied=min(max(command,-60),60); end
log=struct('tau_cmd',command,'tau_log',applied,'capped',capped);
end

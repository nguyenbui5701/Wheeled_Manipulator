function rows=t003_c3_class_metadata_r2(obj)
% First record root and at most six representative children; attribute metadata only.
rows={};
[~,q]=t003_c3_read_class_r2(obj,true); q.field='root'; rows{end+1}=q;
% Root record is a group; do not traverse arbitrary data or dump state.
if ~strcmp(q.status,'PASS')||~strcmp(q.normalization.normalized,'struct'), return; end
fields={'x','W','ok','error_id','d'};
for k=1:numel(fields)
    n=fields{k};
    try
        child=H5O.open(obj,n,'H5P_DEFAULT'); c=onCleanup(@()H5O.close(child));
        [~,q]=t003_c3_read_class_r2(child,true); q.field=n; rows{end+1}=q;
        if strcmp(n,'d')
            nested=H5O.open(child,'phi','H5P_DEFAULT'); nc=onCleanup(@()H5O.close(nested));
            [~,q]=t003_c3_read_class_r2(nested,true); q.field='d.phi'; rows{end+1}=q; clear nc
        end
        clear c
    catch E
        clear nc c
        rows{end+1}=struct('field',n,'status','FAIL','error_id',E.identifier,'error',getReport(E,'extended','hyperlinks','off'));
    end
end
end

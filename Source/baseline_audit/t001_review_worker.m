function t001_review_worker(inputs,scratch,out,id,rawFile)
% Run unit tests or historical L20 evaluation in a dedicated process.
r=struct('case_id',id,'status','STARTED','error','');
try
    wrapper=fileparts(mfilename('fullpath'));
    repo=fileparts(fileparts(wrapper));
    cd(scratch); restoredefaultpath; addpath(wrapper,'-begin'); addpath(inputs,'-begin');
    r.pre=t001_inventory(inputs); r.matlab=version;
    if strcmp(id,'METRIC_TESTS')
        addpath(fullfile(repo,'Tests','baseline_audit'),'-begin');
        t001_test_metrics(inputs);
    else
        assert(any(strcmp(id,{'L20_POST','L20_REPEAT_POST'})));
        t001_postprocess(inputs,rawFile,out,id,20);
    end
    r.post=t001_inventory(inputs); r.status='PASS';
    t001_json(fullfile(out,'receipt.json'),r);
catch ME
    r.status='FAIL'; r.error=getReport(ME,'extended','hyperlinks','off');
    try, r.post=t001_inventory(inputs); catch E, r.integrity_error=E.message; end
    t001_json(fullfile(out,'receipt.json'),r); rethrow(ME);
end
end

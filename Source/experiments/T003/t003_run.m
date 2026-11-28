function out=t003_run(owner,pdf,expectedHead)
% Owner runtime only after SA admission at exact reviewed implementation HEAD.
repo=fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));
old=pwd; c=onCleanup(@()cd(old)); cd(repo); restoredefaultpath;
dirs={'Source/model','Source/reference','Source/paper_alignment','Source/controllers/baseline','Source/experiments/T003','Source/metrics','Tests/controllers/baseline','Tests/metrics/T003'};
for k=1:numel(dirs), addpath(fullfile(repo,dirs{k}),'-begin'); end
out=[tempname '_T003_evidence']; mkdir(out); fprintf('T003_EVIDENCE=%s\n',out);
diary(fullfile(out,'matlab.log')); dc=onCleanup(@()diary('off'));
r=struct('status','STARTED','stage','admission','rc',1,'error','','head',expectedHead,'retry_count',0);
ids={'B0','B1','B2','B3'}; modes={'ZERO','PAPER_OPPOSING'}; hs=[.01,.005,.0025];
cases=cell(8,1); long=cell(24,1); q=0; n=0;
for i=1:4, for j=1:2
    q=q+1; cases{q}=struct('ID',ids{i},'mode',modes{j},'h',.01,'T',.1,'status','BLOCKED_DEPENDENCY','label',sprintf('SMOKE_%s_%s',ids{i},modes{j}));
    for k=1:3
        n=n+1; long{n}=struct('ID',ids{i},'mode',modes{j},'h',hs(k),'T',50,'status','BLOCKED_DEPENDENCY','label',sprintf('LONG_%s_%s_H%d',ids{i},modes{j},k));
    end
end,end
try
    assert(numel(expectedHead)==40,'T003:Head','Exact head required.');
    r.command=sprintf('t003_run(''%s'',''%s'',''%s'')',owner,pdf,expectedHead);
    root=[char(java.io.File(repo).getCanonicalPath()) filesep];
    for a={owner,pdf}, assert(~startsWith([char(java.io.File(a{1}).getCanonicalPath()) filesep],root,'IgnoreCase',true),'T003:Private','Inputs outside repo required.'); end
    r.original_pre=t002_inventory(owner,pdf); r.git_pre=gitReceipt(repo,expectedHead,dirs);
    r.matlab=version; r.os=system_dependent('getos'); r.products=ver;
    p=wmm_config('PAPER_FULLTRACK'); fixtures=t003_fixtures(p);
    save(fullfile(out,'frozen_config_fixtures.mat'),'p','fixtures','cases','long','hs');
    r.config_fixture_sha256=t002_sha256(fullfile(out,'frozen_config_fixtures.mat'));
    r.stage='units'; r.controller_units=t003_unit(out,p,fixtures); r.metric_units=t003_metric_tests(out);
    assert(r.controller_units.pass&&r.metric_units.pass,'T003:UnitGate','Unit test failures; smoke and long held.');
    r.stage='smoke';
    for i=1:8
        a=cases{i}; cases{i}=t003_case(out,p,a.ID,a.mode,a.h,a.T,a.label);
        t003_json(fullfile(out,'smoke_ledger.json'),cases);
    end
    r.stage='long';
    for i=1:24
        a=long{i}; dep=ceil(i/3);
        if strcmp(cases{dep}.status,'PASS'), long{i}=t003_case(out,p,a.ID,a.mode,a.h,a.T,a.label); end
        t003_json(fullfile(out,'long_ledger.json'),long);
    end
    r.stage='refinement'; refinement=cell(16,1); kk=0;
    for i=1:8
        fine=long{3*i}; 
        for j=1:2
            kk=kk+1; a=long{3*i-3+j}; row=struct('coarse',a.label,'fine',fine.label,'pass',false,'status','HOLD_INCOMPLETE');
            if strcmp(a.status,'PASS')&&strcmp(fine.status,'PASS')
                v=[a.metrics.J,a.metrics.RMSE_aggregate,a.metrics.U2]; w=[fine.metrics.J,fine.metrics.RMSE_aggregate,fine.metrics.U2];
                row.relative=abs(v-w)./max(abs(w),1e-12); row.ratio_diff=abs(a.metrics.raw_max_ratio-fine.metrics.raw_max_ratio);
                row.pass=all(row.relative<=.01)&&row.ratio_diff<=.01; row.status='PASS'; if ~row.pass, row.status='HOLD_REFINEMENT'; end
            end
            refinement{kk}=row;
        end
    end
    t003_json(fullfile(out,'refinement.json'),refinement); save(fullfile(out,'refinement.mat'),'refinement');
    % A full ledger is not G3 acceptance. Evaluate mandatory B3 gates.
    b3=long(19:24); b3ok=all(cellfun(@(a)strcmp(a.status,'PASS')&&~a.metrics.raw_observed_violation&&a.metrics.raw_peak_applied<=60,b3));
    refineOK=all(cellfun(@(a)a.pass,refinement(13:16)));
    r.B3_gate=b3ok&&refineOK; r.status='RUNTIME_RECORDED_G3_HOLD'; r.rc=0;
    if ~r.B3_gate||any(~cellfun(@(a)strcmp(a.status,'PASS'),cases)), r.status='RUNTIME_RECORDED_PREREQUISITE_OR_B3_HOLD'; r.rc=1; end
catch E
    r.status='STOP'; r.error=getReport(E,'extended','hyperlinks','off'); r.rc=1;
end
r.smoke=cases; r.long=long;
try
    caseCSV(fullfile(out,'case_metrics.csv'),[cases;long]);
catch E, r.status='STOP_EVIDENCE'; r.rc=1; r.csv_error=getReport(E,'extended','hyperlinks','off'); end
try
    r.original_post=t002_inventory(owner,pdf); r.git_post=gitReceipt(repo,expectedHead,dirs);
    assert(isequal(r.original_pre,r.original_post)&&isequal(r.git_pre,r.git_post),'T003:Integrity','Pre/post differ.');
catch E, r.status='STOP_INTEGRITY'; r.rc=1; r.integrity_error=getReport(E,'extended','hyperlinks','off'); end
t003_json(fullfile(out,'receipt.json'),r);
% Close log before computing payload inventory (outer stdout/rc captured separately).
fprintf('T003_STATUS=%s\nT003_EVIDENCE=%s\n',r.status,out); diary off;
d=dir(fullfile(out,'*')); d=d(~[d.isdir]); inv=struct('name',{},'bytes',{},'sha256',{});
for k=1:numel(d), inv(end+1)=struct('name',d(k).name,'bytes',d(k).bytes,'sha256',t002_sha256(fullfile(out,d(k).name))); end
t003_json(fullfile(out,'artifact_manifest.json'),inv);
if r.rc~=0, error('T003:Stopped','%s; see evidence.',r.status); end
end
function g=gitReceipt(repo,head,dirs)
[rc,a]=system('git rev-parse HEAD'); assert(rc==0&&strcmp(strtrim(a),head),'T003:Head','Wrong HEAD.');
[rc,s]=system('git status --porcelain --untracked-files=all'); assert(rc==0&&isempty(strtrim(s)),'T003:Dirty','Clean checkout required.');
% Entire pinned base immutable (including prior model and evidence); only added T003 paths admitted.
[rc,d]=system('git diff --name-status 7c2c18f778399fc36f73630a0ec461381877f9ea HEAD'); assert(rc==0);
lines=splitlines(strtrim(d));
for k=1:numel(lines)
    assert(~isempty(regexp(char(lines{k}),'^A\s+(Source/controllers/baseline/|Source/experiments/T003/|Source/metrics/|Tests/controllers/baseline/|Tests/metrics/T003/|Results/T003/)','once')),'T003:Scope','Unexpected base diff.');
end
[rc,v]=system('git ls-files'); assert(rc==0); paths=splitlines(strtrim(v));
inv=struct('name',{},'sha256',{},'blob',{}); whichs=struct('name',{},'resolved',{});
for k=1:numel(paths)
    n=char(paths{k}); assert(isempty(regexp(n,'["%&|<>]','once')));
    [rc,b]=system(sprintf('git rev-parse "HEAD:%s"',n)); assert(rc==0);
    [rc,l]=system(sprintf('git hash-object --no-filters -- "%s"',n)); assert(rc==0&&strcmp(strtrim(b),strtrim(l)),'T003:Blob','Working bytes differ: %s',n);
    inv(end+1)=struct('name',n,'sha256',t002_sha256(fullfile(repo,n)),'blob',strtrim(b));
    [folder,name,ext]=fileparts(n); folder=strrep(folder,'\','/');
    if strcmp(ext,'.m')&&any(strcmp(folder,dirs))
        expected=char(java.io.File(fullfile(repo,n)).getCanonicalPath()); actual=which(name);
        assert(~isempty(actual),'T003:Path','Missing %s',name);
        actual=char(java.io.File(actual).getCanonicalPath());
        if ispc, match=strcmpi(actual,expected); else, match=strcmp(actual,expected); end
        assert(match,'T003:Path','Shadowed %s',name);
        whichs(end+1)=struct('name',name,'resolved',actual);
    end
end
g=struct('head',head,'status',s,'base_diff',d,'source',inv,'which',whichs);
end

function caseCSV(file,cases)
fid=fopen(file,'w','n','UTF-8'); assert(fid>=0); c=onCleanup(@()fclose(fid));
fprintf(fid,'label,ID,mode,h,requested_T,status,completed_T,E2,DE2,U2,J,RMSE_vector,RMSE_aggregate,RMSE_1,RMSE_2,RMSE_3,RMSE_4,DU2,max_ratio,min_margin,peak_cmd,peak_applied,sat_fraction,violation_duration,max_weight_norm\n');
for k=1:numel(cases)
    a=cases{k}; T=NaN; if isfield(a,'T'), T=a.T; else, T=a.requested_T; end
    fprintf(fid,'%s,%s,%s,%.17g,%.17g,%s',a.label,a.ID,a.mode,a.h,T,a.status);
    vals=NaN(1,19);
    if isfield(a,'metrics')
        m=a.metrics;
        vals=[m.T,m.E2,m.DE2,m.U2,m.J,m.RMSE_vector,m.RMSE_aggregate,m.RMSE_axis(:)',m.DU2,m.raw_max_ratio,m.raw_min_margin,m.raw_peak_cmd,m.raw_peak_applied,m.sat_fraction_any,m.violation_duration_any,m.raw_max_weight_norm];
    end
    fprintf(fid,',%.17g',vals); fprintf(fid,'\n');
end
end

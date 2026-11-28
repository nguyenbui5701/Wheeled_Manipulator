function evidence = t001_run_l20(owner)
% Owner-side admission + compile + immutable L20 + fresh repeat.
% Later diagnostic cases remain held until this evidence is inspected.
if nargin==0
    owner=uigetdir(pwd,'Select folder containing the four exact Owner originals');
    if isequal(owner,0), error('T001:Cancelled','No input folder selected.'); end
end
assert(ispc,'T001:Platform','This launcher is for Owner Windows MATLAB.');
owner=char(java.io.File(char(owner)).getCanonicalPath());
wrapper=fileparts(mfilename('fullpath'));
repo=fileparts(fileparts(wrapper));
root=[char(java.io.File(repo).getCanonicalPath()) filesep];
assert(~strcmpi(owner,root(1:end-1)) && ~startsWith([owner filesep],root,'IgnoreCase',true),...
    'T001:InputInsideRepo','Originals must be outside the Git checkout.');
evidence=[tempname '_T001_evidence']; mkdir(evidence);
scratch=[tempname '_T001_private']; mkdir(scratch);
private=fullfile(scratch,'inputs'); mkdir(private);
fprintf('T001_EVIDENCE=%s\nT001_PRIVATE=%s\n',evidence,scratch);
ledger=struct('status','STARTED','owner_pre',[],'owner_post',[],'scratch_pre',[],...
 'scratch_post',[],'cases',struct('id',{'COMPILE','L20','L20_REPEAT','L50','L50_CAP60'},...
 'status',repmat({'NOT_RUN'},1,5),'rc',repmat({[]},1,5),'command',repmat({''},1,5)),...
 'rights','UNRESOLVED_NO_REDISTRIBUTION','error','');
ledger.cases(4).status='HELD_PENDING_L20_REVIEW';
ledger.cases(5).status='HELD_PENDING_L20_REVIEW';
try
    ledger.owner_pre=t001_inventory(owner);
    for k=1:numel(ledger.owner_pre)
        n=ledger.owner_pre(k).name;
        [ok,msg]=copyfile(fullfile(owner,n),fullfile(private,n));
        assert(ok,'T001:Copy','%s',msg);
        [ok,msg]=fileattrib(fullfile(private,n),'-w');
        assert(ok,'T001:ReadOnly','%s',msg);
        [ok,a]=fileattrib(fullfile(private,n));
        assert(ok && ~a.UserWrite,'T001:ReadOnly','Scratch file is writable: %s',n);
    end
    ledger.scratch_pre=t001_inventory(private);
    exe=fullfile(matlabroot,'bin','matlab.exe');
    assert(isfile(exe),'T001:MatlabExe','MATLAB executable missing.');
    % Avoid CMD metacharacter expansion in quoted batch arguments.
    paths={exe,wrapper,private,scratch,evidence};
    for k=1:numel(paths)
        assert(isempty(regexp(paths{k},'[%!&^"|<>]','once')),'T001:Path','Unsupported shell metacharacter in path.');
    end
    for i=1:3
        id=ledger.cases(i).id; out=fullfile(evidence,id); mkdir(out);
        batch=sprintf('addpath(''%s''); t001_l20_worker(''%s'',''%s'',''%s'',''%s'')',...
          esc(wrapper),esc(private),esc(scratch),esc(out),id);
        cmd=sprintf('"%s" -wait -sd "%s" -logfile "%s" -batch "%s"',...
          exe,scratch,fullfile(out,'matlab.log'),batch);
        ledger.cases(i).command=cmd;
        ledger.cases(i).status='LAUNCHED';
        t001_json(fullfile(evidence,'ledger.json'),ledger);
        fprintf('\n===== %s =====\n%s\n',id,cmd);
        [rc,console]=system(cmd);
        fid=fopen(fullfile(out,'console.txt'),'w','n','UTF-8');
        assert(fid>=0); fprintf(fid,'%s',console); fclose(fid);
        ledger.cases(i).rc=rc;
        receipt=fullfile(out,'receipt.json');
        if rc~=0 || ~isfile(receipt)
            ledger.cases(i).status='FAILED_OR_MISSING_RECEIPT';
            error('T001:Worker','%s stopped, rc=%d; inspect logs.',id,rc);
        end
        rr=jsondecode(fileread(receipt));
        assert(strcmp(rr.status,'PASS') && strcmp(rr.case_id,id),'T001:Receipt','Invalid worker receipt.');
        ledger.cases(i).status='PASS';
        t001_inventory(owner); t001_inventory(private);
        t001_json(fullfile(evidence,'ledger.json'),ledger);
    end
    a=load(fullfile(evidence,'L20','raw.mat'));
    b=load(fullfile(evidence,'L20_REPEAT','raw.mat'));
    names={'t','tout','y','y1','utol','q_dq'};
    repeat=struct;
    for k=1:numel(names)
        n=names{k}; x=a.(n); z=b.(n);
        repeat.(n)=struct('same_size',isequal(size(x),size(z)),...
            'exact_equal',isequal(x,z),'max_abs_difference',[]);
        if isequal(size(x),size(z))
            repeat.(n).max_abs_difference=max(abs(x(:)-z(:)));
        end
    end
    t001_json(fullfile(evidence,'repeat.json'),repeat);
    ledger.status='L20_PAIR_RECORDED_PENDING_SA_REVIEW';
catch ME
    ledger.status='STOP'; ledger.error=getReport(ME,'extended','hyperlinks','off');
    for k=1:numel(ledger.cases)
        if any(strcmp(ledger.cases(k).status,{'NOT_RUN','HELD_PENDING_L20_REVIEW'}))
            ledger.cases(k).status='BLOCKED_DEPENDENCY';
        end
    end
end
try
    ledger.owner_post=t001_inventory(owner);
    if ~isempty(ledger.scratch_pre), ledger.scratch_post=t001_inventory(private); end
catch ME
    ledger.status='STOP_INTEGRITY';
    ledger.error=[ledger.error newline getReport(ME,'extended','hyperlinks','off')];
end
t001_json(fullfile(evidence,'ledger.json'),ledger);
fprintf('\nT001_STATUS=%s\nT001_EVIDENCE=%s\n',ledger.status,evidence);
fprintf('Return the evidence folder only; never return or commit T001_PRIVATE.\n');
if startsWith(ledger.status,'STOP'), error('T001:Stopped','%s; see ledger.json',ledger.status); end
end
function s=esc(s)
s=strrep(s,'''','''''');
end

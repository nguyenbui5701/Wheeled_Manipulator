function evidence=t001_run_l50(owner,prior)
% Owner-side continuation gated by the independently reviewed L20 receipts.
assert(ispc,'T001:Platform','Owner Windows launcher.');
owner=canon(owner); prior=canon(prior);
wrapper=fileparts(mfilename('fullpath')); repo=fileparts(fileparts(wrapper));
root=[canon(repo) filesep];
assert(~startsWith([owner filesep],root,'IgnoreCase',true),'T001:InputInsideRepo','Originals must be outside repo.');
evidence=[tempname '_T001_L50_evidence']; mkdir(evidence);
scratch=[tempname '_T001_L50_private']; mkdir(scratch);
inputs=fullfile(scratch,'inputs'); mkdir(inputs);
fprintf('T001_EVIDENCE=%s\nT001_PRIVATE=%s\n',evidence,scratch);
ids={'METRIC_TESTS','L20_POST','L20_REPEAT_POST','L50_COMPILE','L50','L50_CAP60_COMPILE','L50_CAP60'};
ledger=struct('status','STARTED','owner_pre',[],'owner_post',[],'scratch_pre',[],'scratch_post',[],...
    'cases',struct('id',ids,'status',repmat({'NOT_RUN'},1,numel(ids)),...
    'rc',repmat({[]},1,numel(ids)),'command',repmat({''},1,numel(ids))),...
    'prior_receipts',[],'error','');
try
    ledger.owner_pre=t001_inventory(owner);
    % Exact prior receipt and raw data hashes from independently checked upload.
    paths={'ledger.json','repeat.json','COMPILE/receipt.json','L20/receipt.json','L20_REPEAT/receipt.json','L20/raw.mat','L20_REPEAT/raw.mat'};
    expected={'0acad928f690ebea7e9738f26c76039b9c11682066b7ad4f6951634bef3f34ee',...
        'ef47ea1c523e4db8cfde5c3a60e8813ed25b9d6f1158a58ef5b88e199cfd750c',...
        '8dd921b6a39e8f04aadf2533e18e02388d8fb2a6ba1c3059d4e063a4b826535f',...
        '2087556bc227e837c3be7904f980728eb096c90c1c1e6c01ddde70945720ee5b',...
        'c6d6d6f84964286a0c185c4d03e30f0c7e5c6c343dc0e3a3c6778610b8a77160',...
        '2870e739089aa4b58b3f90dad016ecc5a572ed90186f3f1211301d7533fdbe2b',...
        '67f30cdf053af332fd2d4561bd4f7ede2da2dd9d8043c4e14cd4d88dae580fce'};
    ledger.prior_receipts=repmat(struct('name','','sha256',''),1,numel(paths));
    for k=1:numel(paths)
        h=t001_sha256(fullfile(prior,paths{k}));
        assert(strcmp(h,expected{k}),'T001:PriorHash','Prior evidence mismatch: %s',paths{k});
        ledger.prior_receipts(k).name=paths{k}; ledger.prior_receipts(k).sha256=h;
    end
    for k=1:numel(ledger.owner_pre)
        n=ledger.owner_pre(k).name;
        [ok,msg]=copyfile(fullfile(owner,n),fullfile(inputs,n)); assert(ok,'T001:Copy','%s',msg);
        [ok,msg]=fileattrib(fullfile(inputs,n),'-w'); assert(ok,'T001:ReadOnly','%s',msg);
        [ok,a]=fileattrib(fullfile(inputs,n)); assert(ok&&~a.UserWrite,'T001:ReadOnly','Writable input.');
    end
    ledger.scratch_pre=t001_inventory(inputs);
    exe=fullfile(matlabroot,'bin','matlab.exe'); assert(isfile(exe));
    for p={exe,wrapper,inputs,scratch,evidence,prior}
        assert(isempty(regexp(p{1},'[%!&^"|<>]','once')),'T001:Path','Unsupported shell metacharacter.');
    end
    modelHash=''; modeldir='';
    for i=1:numel(ids)
        id=ids{i}; out=fullfile(evidence,id); mkdir(out);
        if i<=3
            rawFile='';
            if i==2, rawFile=fullfile(prior,'L20','raw.mat'); end
            if i==3, rawFile=fullfile(prior,'L20_REPEAT','raw.mat'); end
            batch=sprintf('addpath(''%s''); t001_review_worker(''%s'',''%s'',''%s'',''%s'',''%s'')',...
                esc(wrapper),esc(inputs),esc(scratch),esc(out),id,esc(rawFile));
        else
            if endsWith(id,'_COMPILE'), modeldir=fullfile(scratch,id); mkdir(modeldir); modelHash=''; end
            batch=sprintf('addpath(''%s''); t001_l50_worker(''%s'',''%s'',''%s'',''%s'',''%s'',''%s'')',...
                esc(wrapper),esc(inputs),esc(scratch),esc(out),id,esc(modeldir),modelHash);
        end
        cmd=sprintf('"%s" -wait -sd "%s" -logfile "%s" -batch "%s"',exe,scratch,fullfile(out,'matlab.log'),batch);
        ledger.cases(i).command=cmd; ledger.cases(i).status='LAUNCHED';
        t001_json(fullfile(evidence,'ledger.json'),ledger);
        fprintf('\n===== %s =====\n%s\n',id,cmd);
        [rc,console]=system(cmd);
        ledger.cases(i).rc=rc;
        fid=fopen(fullfile(out,'console.txt'),'w','n','UTF-8'); assert(fid>=0); fprintf(fid,'%s',console); fclose(fid);
        receipt=fullfile(out,'receipt.json');
        if rc~=0 || ~isfile(receipt)
            ledger.cases(i).status='FAILED_OR_MISSING_RECEIPT';
            error('T001:Worker','%s stopped rc=%d; inspect logs.',id,rc);
        end
        rr=jsondecode(fileread(receipt));
        assert(strcmp(rr.status,'PASS')&&strcmp(rr.case_id,id),'T001:Receipt','Invalid worker receipt.');
        if endsWith(id,'_COMPILE'), modelHash=rr.model_sha256; end
        t001_inventory(owner); t001_inventory(inputs);
        ledger.cases(i).status='PASS'; t001_json(fullfile(evidence,'ledger.json'),ledger);
    end
    ledger.status='L50_PAIR_RECORDED_PENDING_SA_REVIEW';
catch ME
    ledger.status='STOP'; ledger.error=getReport(ME,'extended','hyperlinks','off');
    for i=1:numel(ids)
        if strcmp(ledger.cases(i).status,'NOT_RUN'), ledger.cases(i).status='BLOCKED_DEPENDENCY'; end
        if strcmp(ledger.cases(i).status,'LAUNCHED'), ledger.cases(i).status='FAILED_OR_UNVERIFIED'; end
    end
end
try
    ledger.owner_post=t001_inventory(owner);
    if ~isempty(ledger.scratch_pre), ledger.scratch_post=t001_inventory(inputs); end
catch ME
    ledger.status='STOP_INTEGRITY'; ledger.error=[ledger.error newline getReport(ME,'extended','hyperlinks','off')];
end
t001_json(fullfile(evidence,'ledger.json'),ledger);
fprintf('\nT001_STATUS=%s\nT001_EVIDENCE=%s\n',ledger.status,evidence);
fprintf('Return evidence only; never return T001_PRIVATE.\n');
if startsWith(ledger.status,'STOP'), error('T001:Stopped','%s; see ledger.json',ledger.status); end
end
function s=canon(s)
s=char(java.io.File(char(s)).getCanonicalPath());
end
function s=esc(s)
s=strrep(s,'''','''''');
end

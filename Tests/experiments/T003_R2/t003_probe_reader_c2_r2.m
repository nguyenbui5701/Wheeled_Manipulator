function out=t003_probe_reader_c2_r2(src,outputRoot,expectedHead,owner,pdf,authorization,outerDir)
% Held reader-only probe. No scientific evaluation, integration or writer test.
assert(strcmp(authorization,'SA_R2A_C2_READER_PROBE_GO'),'R2C2:Held','Distinct SA/Owner exact-source C2 probe release required');
repo=fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));
canon=@(x)char(java.io.File(x).getCanonicalPath());
assert(strcmpi(canon(pwd),canon(repo)));
src=canon(src); outputRoot=canon(outputRoot); owner=canon(owner); pdf=canon(pdf);
assert(strcmpi(outputRoot,'D:\dktn\Results\T003_R2A')&&isfolder(outputRoot)&&isfolder(src));
assert(~startsWith([outputRoot filesep],[canon(repo) filesep],'IgnoreCase',true)&&~startsWith([outputRoot filesep],[src filesep],'IgnoreCase',true));
assert(~startsWith([src filesep],[canon(repo) filesep],'IgnoreCase',true)&&~startsWith([owner filesep],[canon(repo) filesep],'IgnoreCase',true)&&~startsWith([pdf filesep],[canon(repo) filesep],'IgnoreCase',true));
outerDir=canon(outerDir); assert(strcmpi(fileparts(outerDir),outputRoot)&&startsWith(string(outerDir),string([outputRoot filesep 'C2_preflight_'])));
outerMarker=fullfile(outputRoot,['CONSUMED_C2_OUTER_' expectedHead '.marker']);
assert(isfile(outerMarker),'R2C2:OuterMarker','Missing outer one-use admission marker');
outerReceipt=jsondecode(fileread(fullfile(outerDir,'invocation_started.json')));
assert(strcmp(outerReceipt.head,expectedHead)&&strcmp(outerReceipt.authorization,authorization)&&strcmp(outerReceipt.outer_marker,outerMarker));
out=fullfile(outputRoot,['C2_probe_' char(java.util.UUID.randomUUID())]); assert(java.io.File(out).mkdir());
diary(fullfile(out,'probe.log')); dc=onCleanup(@()diary('off'));
local=datetime('now','TimeZone','local');
report=struct('status','STOP_NOT_INVOKED','head',expectedHead,'cwd',pwd,'src',src,'output',out,'matlab',version,'os',system_dependent('getos'),'utc_start',char(datetime('now','TimeZone','UTC')),'local_start',char(local),'timezone',char(local.TimeZone),'utc_offset',char(tzoffset(local)),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','retry_count',0,'scientific_trajectories',0,'full_recovery_invoked',false,'writer_verification_invoked',false,'probe_invoked',false,'smoke',{{}},'fixtures',{{}},'records_verified',0,'first_failure','');
report.command=sprintf('t003_probe_reader_c2_r2(''%s'',''%s'',''%s'',''%s'',''%s'',''%s'',''%s'')',src,outputRoot,expectedHead,owner,pdf,authorization,outerDir);
report.outer_marker=outerMarker; report.outer_directory=outerDir; report.io_gate_pass=false; report.reader_scope_started=false;
labels={'SMOKE_B0_PAPER_OPPOSING','SMOKE_B0_ZERO','SMOKE_B1_PAPER_OPPOSING','SMOKE_B1_ZERO','SMOKE_B2_PAPER_OPPOSING','SMOKE_B2_ZERO','SMOKE_B3_PAPER_OPPOSING','SMOKE_B3_ZERO'};
hashes={'01874a39c3afadc26fc92a3067dc5a9a6ff9063b85647774f80d9c67046efdc2','438cfa590244b5b5737ce648e0666e7fd4706981d94d94297d3640d35d48ac91','9d4dc03225a0ef9750752cd360bf7ea0c04df30625201fa5840509df7c176186','fcaefd278ac047f2e1fa713f1c20cf0e44f6c306915220c0ed22da2bcc70ff47','3b1a9f2e1bc6af5d613d376fda12e5195070f6bc27d2d1a6d871b386f14ecb60','d5ff4f517a79cb211614a122efa7c6ac55bec9a9df42672727c0912c5286ca24','aaa0f90e691067bf3ee8064df1c7ba7f5ea116e22d682b8601c4af50c66dd189','368a76209856e6c2f43d5087aaff1d687486b8ec0ab55729a453a74aa5630751'};
plan=struct('labels',{labels},'sha256',{hashes},'records_per_file',51,'expected_records',408,'native_max_bytes',2000000,'fixtures',{{'NATIVE_POSITIVE','MISSING_CLASS','BAD_CLASS','BAD_EMPTY_FLAG','BAD_EMPTY_DIMS','NULL_REF','INVALID_REF','TRUNCATED_FILE','CLOSED_OBJECT'}},'H3_signature_scan',true);
t003_json_atomic_r2(fullfile(out,'probe_manifest.json'),plan);
t003_json_atomic_r2(fullfile(out,'PREFLIGHT_STARTED.json'),report);
try
    report.source_pre=sourceCheck(repo,expectedHead);
    report.original_pre=t003_c2_originals_r2(owner,pdf);
    report.free_bytes=double(java.io.File(outputRoot).getUsableSpace()); [~,mem]=memory; report.available_ram=mem.PhysicalMemory.Available;
    assert(report.free_bytes>=100e6&&report.available_ram>=256*2^20,'R2C1:Resources','Insufficient bounded probe resources');
    [ma,mi,re]=H5.get_libversion(); report.HDF5=[ma mi re];
    att=input('Confirm no active writer, no other C2 attempt, and distinct C2 probe authorization: type C2_READ_ONLY_CONFIRMED: ','s');
    report.owner_attestation=att; assert(strcmp(att,'C2_READ_ONLY_CONFIRMED'));
    t003_json_atomic_r2(fullfile(out,'preflight_receipt.json'),report);
    lock=fullfile(outputRoot,['CONSUMED_C2_INNER_' expectedHead '.marker']);
    assert(java.io.File(lock).createNewFile(),'R2C2:Consumed','Probe authorization already consumed');
    report.marker=lock; report.status='STARTED';
    t003_json_atomic_r2(fullfile(out,'STARTED.json'),report);
    report.probe_invoked=true;
    [report.io_fixtures,report.io_gate_pass]=t003_c2_io_fixtures_r2(out);
    assert(report.io_gate_pass,'R2C2:IOGate','Binary I/O fixture gate failed; reader scope not started');
    report.smoke_pre=cell(8,1);
    for k=1:8
        file=fullfile(src,[labels{k} '_raw.mat']); id=t003_reader_file_identity_r2(file,hashes{k});
        assert(id.bytes<=plan.native_max_bytes&&strcmp(id.sha256,hashes{k}),'R2C1:SmokeIdentity','Stored smoke mismatch');
        report.smoke_pre{k}=id;
    end
    report.ledger_pre=t003_reader_file_identity_r2(fullfile(src,'long_ledger.json'));
    assert(strcmp(report.ledger_pre.sha256,'857bc19902696ca164d4120a4031c245ddf2134435767331ed96222a991822d7'));
    prior=jsondecode(fileread(fullfile(src,'long_ledger.json'))); assert(numel(prior)==24);
    if isstruct(prior), prior=num2cell(prior); end
    report.historical_artifacts_pre=historical(src,prior);
    report.reader_scope_started=true;
    template=[];
    for k=1:8
        row=struct('label',labels{k},'status','FAIL','coverage',0,'attempted',0,'records',{{}});
        try
            file=report.smoke_pre{k}.path; native=load(file,'nodes','stages','p','result');
            assert(isequal(size(native.nodes),[11 1])&&isequal(size(native.stages),[10 4]));
            [get,p,res,meta,cl]=t003_old_reader_r2(file);
            row.metadata=meta;
            assert(isequal(meta.nodes,[11 1])&&isequal(meta.stages,[10 4]));
            t003_compare_r2(native.p,p,true); t003_compare_r2(native.result,res,true);
            for i=0:10
                if i==0, stages=0; else, stages=[1:4 0]; end
                for j=stages
                    row.attempted=row.attempted+1; row.last_attempt=struct('step',i,'stage',j);
                    if j==0, v=native.nodes{i+1}; else, v=native.stages{i,j}; end
                    w=get(i,j); t003_compare_r2(v,w,true);
                    row.coverage=row.coverage+1;
                    row.records{end+1}=struct('step',i,'stage',j,'status','BIT_EXACT');
                end
            end
            assert(row.coverage==51); clear get cl
            row.status='PASS';
            if strcmp(labels{k},'SMOKE_B0_ZERO'), template=native; end
        catch E
            clear get cl
            row.error_id=E.identifier; row.error=getReport(E,'extended','hyperlinks','off');
            if isempty(report.first_failure), report.first_failure=row.error; end
        end
        report.records_verified=report.records_verified+row.coverage;
        report.smoke{end+1}=row;
        t003_json(fullfile(out,'smoke_receipts.json'),report.smoke);
        fprintf('%s %s %d/51\n',labels{k},row.status,row.coverage);
    end
    if ~isempty(template)
        try, report.fixtures=t003_reader_fixtures_r2(out,template);
        catch E, report.fixture_error_id=E.identifier; report.fixture_error=getReport(E,'extended','hyperlinks','off'); if isempty(report.first_failure), report.first_failure=report.fixture_error; end
        end
    else, report.fixture_error='Bounded native B0 ZERO template unavailable'; end
    try
        report.h3=t003_h3_diagnostic_r2(fullfile(src,'LONG_B0_PAPER_OPPOSING_H3_raw.mat'));
    catch E
        report.h3=struct('status','RECOVERY_PENDING_DIAGNOSTIC_HOLD','error_id',E.identifier,'error',getReport(E,'extended','hyperlinks','off'));
    end
    t003_json(fullfile(out,'H3_diagnostic.json'),report.h3);
    reconciled=cell(24,1);
    for k=1:24
        q=prior{k}; row=struct('index',k,'label',q.label,'original_status',q.status,'new_scientific_records',0,'status','HOLD');
        if k<=5, row.status='COMPLETED_REPORTED_RAW_REVIEW_PENDING';
        elseif k==6, row.status=report.h3.status;
        else
            hits=dir(fullfile(src,[q.label '*'])); row.artifacts={hits.name};
            if isempty(hits), row.status='NO_CASE_ARTIFACT_AT_ATTESTED_LOCATION_HOLD'; else, row.status='UNCERTAIN_ATTEMPT_HOLD'; end
        end
        reconciled{k}=row;
    end
    t003_json(fullfile(out,'reconciled_ledger_C2.json'),reconciled);
    report.historical_B0_ZERO_U2_refinement='FAIL_2.155185_PERCENT_RETAINED';
    report.status='PROBE_RECORDED_HOLD';
    ok=report.records_verified==408&&numel(report.fixtures)==9;
    if ok
        ok=strcmp(report.fixtures{1}.status,'PASS')&&all(cellfun(@(x)strcmp(x.status,'EXPECTED_REJECT'),report.fixtures(2:end)));
    end
    report.reader_checks_pass=ok;
catch E
    report.error_id=E.identifier; report.error=getReport(E,'extended','hyperlinks','off');
    if isempty(report.first_failure), report.first_failure=report.error; end
    if isfield(report,'marker'), report.status='PROBE_HOLD'; else, report.status='STOP_NOT_INVOKED'; end
end
try
    report.source_post=sourceCheck(repo,expectedHead);
    report.original_post=t003_c2_originals_r2(owner,pdf);
    assert(isequal(report.source_pre,report.source_post)&&isequal(report.original_pre,report.original_post));
    assert(report.reader_scope_started,'R2C2:IOGate','Reader-scope integrity not completed');
    report.smoke_post=cell(8,1);
    for k=1:8, report.smoke_post{k}=t003_reader_file_identity_r2(fullfile(src,[labels{k} '_raw.mat'])); end
    assert(isequal(report.smoke_pre,report.smoke_post));
    report.ledger_post=t003_reader_file_identity_r2(fullfile(src,'long_ledger.json'));
    assert(isequal(report.ledger_pre,report.ledger_post));
    report.historical_artifacts_post=historical(src,prior);
    assert(isequal(report.historical_artifacts_pre,report.historical_artifacts_post));
    report.integrity_pass=true;
catch E
    report.integrity_pass=false; report.post_error_id=E.identifier; report.post_error=getReport(E,'extended','hyperlinks','off');
end
if report.io_gate_pass&&report.integrity_pass&&isfield(report,'reader_checks_pass')&&report.reader_checks_pass&&isfield(report,'h3')&&isfield(report.h3,'post')&&isfield(report.h3,'scan_complete')&&report.h3.scan_complete
    report.status='READER_COMPATIBILITY_RECORDED_PENDING_SA';
elseif report.probe_invoked
    report.status='PROBE_HOLD';
end
report.utc_end=char(datetime('now','TimeZone','UTC')); report.G3='HOLD';
t003_json_atomic_r2(fullfile(out,'probe_receipt.json'),report);
fprintf('C2_STATUS=%s COVERAGE=%d/408\n',report.status,report.records_verified); diary off
z=[out '.zip']; ff=dir(fullfile(out,'*')); ff=ff(~[ff.isdir]);
names={ff.name}; % unique directory includes only probe receipts/logs and synthetic fixtures.
try, t003_c2_archive_r2(z,names,out);
catch E, t003_json([z '.packaging_failure.json'],struct('status','HOLD_RAW_PRESERVED','error_id',E.identifier,'error',getReport(E,'extended','hyperlinks','off'))); fprintf('PACKAGING_HOLD=%s\n',E.message);
end
fprintf('C2_EVIDENCE=%s\n',out);
end
function inv=sourceCheck(repo,head)
[rc,x]=system('git rev-parse HEAD'); assert(rc==0&&strcmp(strtrim(x),head));
[rc,x]=system('git symbolic-ref -q HEAD'); assert(rc==1&&isempty(strtrim(x)));
[rc,x]=system('git status --porcelain --untracked-files=all'); assert(rc==0&&isempty(strtrim(x)));
[rc,x]=system('git config --local --get core.autocrlf'); assert(rc==0&&strcmp(strtrim(x),'false'));
[rc,x]=system('git ls-files'); assert(rc==0); paths=splitlines(strtrim(x)); inv=cell(numel(paths),1);
dirs={'Source/model','Source/reference','Source/paper_alignment','Source/controllers/baseline','Source/experiments/T003','Source/metrics','Tests/controllers/baseline','Tests/metrics/T003','Tests/experiments/T003_R2'};
for i=1:numel(paths)
    n=char(paths{i}); [rc,a]=system(sprintf('git rev-parse "HEAD:%s"',n)); assert(rc==0);
    [rc,b]=system(sprintf('git hash-object --no-filters -- "%s"',n)); assert(rc==0&&strcmp(strtrim(a),strtrim(b)));
    id=t003_reader_file_identity_r2(fullfile(repo,n));
    inv{i}=struct('path',n,'blob',strtrim(a),'sha256',id.sha256);
    [folder,name,ext]=fileparts(n); folder=strrep(folder,'\','/');
    if strcmp(ext,'.m')&&any(strcmp(folder,dirs))
        v=which(name); assert(~isempty(v)&&strcmpi(char(java.io.File(v).getCanonicalPath()),char(java.io.File(fullfile(repo,n)).getCanonicalPath())));
        inv{i}.which=v;
    end
end
end
function rows=historical(src,prior)
rows={};
for i=1:5
    q=prior{i}; assert(strcmp(q.status,'PASS'));
    for suffix={'_metrics.mat','_receipt.json'}
        rows{end+1}=t003_reader_file_identity_r2(fullfile(src,[q.label suffix{1}]));
    end
end
end

function out=t003_recovery_r2(src,outputRoot,expectedHead,owner,pdf)
% Read-only R2A. No case runner or new trajectory. All original files remain untouched.
repo=fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));
assert(strcmpi(char(java.io.File(pwd).getCanonicalPath()),repo));
for n={'t003_recovery_r2','t003_old_reader_r2','t003_compare_r2','t003_metrics_r2','t003_eval','t002_inventory','t002_sha256','wmm_config'}
    assert(startsWith(char(java.io.File(which(n{1})).getCanonicalPath()),[repo filesep],'IgnoreCase',true));
end
[rc,v]=system('git rev-parse HEAD'); assert(rc==0&&strcmp(strtrim(v),expectedHead));
[rc,v]=system('git status --porcelain --untracked-files=all'); assert(rc==0&&isempty(strtrim(v)));
[rc,v]=system('git symbolic-ref -q HEAD'); assert(rc==1&&isempty(strtrim(v)));
assert(isfolder(src)&&isfolder(outputRoot));
src=char(java.io.File(src).getCanonicalPath()); outputRoot=char(java.io.File(outputRoot).getCanonicalPath());
assert(strcmpi(outputRoot,'D:\dktn\Results\T003_R2A'));
assert(~startsWith([outputRoot filesep],[repo filesep],'IgnoreCase',true));
assert(~startsWith([outputRoot filesep],[src filesep],'IgnoreCase',true));
out=fullfile(outputRoot,['recovery_' char(java.util.UUID.randomUUID())]);
assert(java.io.File(out).mkdir());
diary(fullfile(out,'recovery.log')); c=onCleanup(@()diary('off'));
audit=struct('head',expectedHead,'source',src,'version',version,'os',system_dependent('getos'),'cwd',pwd,'command',sprintf('t003_recovery_r2(''%s'',''%s'',''%s'',''%s'',''%s'')',src,outputRoot,expectedHead,owner,pdf),'utc',char(datetime('now','TimeZone','UTC')),'outer_process_rc','NOT_APPLICABLE_INTERACTIVE','status','STARTED','new_trajectories',0);
t003_json(fullfile(out,'recovery_receipt.json'),audit);
try
answ=input('Confirm no active writer and no other T003 attempt: type READ_ONLY_CONFIRMED: ','s');
audit.attestation=answ; assert(strcmp(answ,'READ_ONLY_CONFIRMED'));
audit.original_pre=t002_inventory(owner,pdf); audit.git_pre=sourceCheck(repo);
audit.ledger_sha256_pre=t002_sha256(fullfile(src,'long_ledger.json'));
ledger=jsondecode(fileread(fullfile(src,'long_ledger.json'))); assert(numel(ledger)==24); if isstruct(ledger), ledger=num2cell(ledger); end
inventory=dir(fullfile(src,'**','*')); inventory=inventory(~[inventory.isdir]);
inv=struct('path',{},'bytes',{},'mtime',{});
for k=1:numel(inventory)
    inv(k)=struct('path',fullfile(inventory(k).folder,inventory(k).name),'bytes',inventory(k).bytes,'mtime',inventory(k).datenum);
end
t003_json(fullfile(out,'inventory.json'),inv);
p0=wmm_config('PAPER_FULLTRACK');
rows=cell(24,1); mm=cell(6,1);
for i=1:24
    ID=sprintf('B%d',floor((i-1)/6)); modes={'ZERO','PAPER_OPPOSING'}; mode=modes{1+mod(floor((i-1)/3),2)};
    hs=[.01,.005,.0025]; j=1+mod(i-1,3); h=hs(j); N=round(50/h);
    label=sprintf('LONG_%s_%s_H%d',ID,mode,j);
    assert(strcmp(ledger{i}.label,label));
    file=fullfile(src,[label '_raw.mat']);
    row=struct('index',i,'label',label,'original_status',ledger{i}.status,'status','HOLD','coverage',0,'source',file,'expected_steps',N);
    if i>6
        hits=dir(fullfile(src,[label '*']));
        row.artifacts={hits.name};
        if isempty(hits)&&strcmp(ledger{i}.status,'BLOCKED_DEPENDENCY'), row.status='NO_CASE_ARTIFACT_AT_ATTESTED_LOCATION'; else, row.status='UNCERTAIN_ATTEMPT_HOLD'; end
    else
        try
            d=dir(file); assert(numel(d)==1&&~d.isdir);
            row.bytes=d.bytes; row.mtime=d.datenum;
            row.sha256_pre=t002_sha256(file);
            fid=fopen(file,'rb'); assert(fid>=0); fc=onCleanup(@()fclose(fid));
            header=fread(fid,1024,'*uint8'); row.header_hex=reshape(dec2hex(header,2).',1,[]); clear fc
            row.hdf_signature_at_512=numel(header)>=520&&isequal(header(513:520)',uint8([137 72 68 70 13 10 26 10]));
            assert(row.hdf_signature_at_512,'R2:Header','MAT v7.3 HDF5 signature missing');
            [get,p,res,meta,closeReader]=t003_old_reader_r2(file);
            row.hdf=meta;
            assert(t003_compare_r2(p,p0,true)==0);
            assert(strcmp(res.ID,ID)&&strcmp(res.mode,mode)&&res.h==h&&res.requested_T==50&&strcmp(res.label,label));
            assert(res.completed==N&&strcmp(res.status,'PASS')&&isempty(res.failure));
            assert(isequal(meta.nodes,[N+1 1])&&isequal(meta.stages,[N 4]));
            prev=get(0,0); assert(prev.ok&&isequal(prev.x,p0.x0)&&isequal(size(prev.W),[0 4]));
            maxres=check(prev,0,0,0,p,ID,mode); maxrk=0; row.coverage=1;
            for n=1:N
                y=prev.x; tt=(n-1)*h; q=cell(1,4); ks=cell(1,4);
                for stage=1:4
                    q{stage}=get(n,stage); z=q{stage};
                    times=[tt tt+h/2 tt+h/2 tt+h];
                    maxres=max(maxres,check(z,n,stage,times(stage),p,ID,mode));
                    ks{stage}=z.rhs; row.coverage=row.coverage+1;
                    if stage==1, yy=y; elseif stage==2, yy=y+h*ks{1}/2; elseif stage==3, yy=y+h*ks{2}/2; else, yy=y+h*ks{3}; end
                    maxrk=max(maxrk,t003_compare_r2(z.x,yy,false));
                end
                next=get(n,0); maxres=max(maxres,check(next,n,0,n*h,p,ID,mode));
                maxrk=max(maxrk,t003_compare_r2(next.x,y+h*(ks{1}+2*ks{2}+2*ks{3}+ks{4})/6,false));
                prev=next; row.coverage=row.coverage+1;
                row.last_verified_step=n;
                if mod(n,256)==0, fprintf('%s %d/%d read-only\n',label,n,N); drawnow limitrate; end
            end
            row.max_algebra=maxres; row.max_rk4=maxrk;
            assert(row.coverage==5*N+1);
            metrics=t003_metrics_r2(get,N,h,50);
            if i<=5
                saved=load(fullfile(src,[label '_metrics.mat']),'metrics','result');
                row.metrics_residual=t003_compare_r2(metrics,saved.metrics,false);
                assert(strcmp(saved.result.status,'PASS')&&saved.result.completed==N);
                old=jsondecode(fileread(fullfile(src,[label '_receipt.json'])));
                assert(strcmp(old.label,label)&&strcmp(old.status,'PASS')&&old.completed==N);
                fns=fieldnames(saved.metrics);
                for fi=1:numel(fns), nme=fns{fi}; av=saved.metrics.(nme); bv=old.metrics.(nme); if isnumeric(av)||islogical(av), t003_compare_r2(av(:),cast(bv(:),'like',av),false); end; end
                frozenJ=[19.468948908967064 19.275617597330097 19.28752061691629 667.0263731503787 666.858794327381];
                frozenU=[90.70476109172061 88.66777284161931 88.79114785578783 4050.106747668878 4048.3410791533256];
                t003_compare_r2(saved.metrics.J,frozenJ(i),true); t003_compare_r2(saved.metrics.U2,frozenU(i),true);
                row.original_receipt_sha256=t002_sha256(fullfile(src,[label '_receipt.json']));
                row.original_metrics_sha256=t002_sha256(fullfile(src,[label '_metrics.mat']));
                row.status='COMPLETED_RAW_VERIFIED_PENDING_SA';
            else
                row.status='RECOVERED_COMPLETE_PENDING_SA';
            end
            clear closeReader get
            d=dir(file); row.sha256_post=t002_sha256(file);
            assert(strcmp(row.sha256_pre,row.sha256_post)&&d.bytes==row.bytes&&d.datenum==row.mtime);
            row.derived_metrics=metrics;
            % Compact numeric accepted-node plot arrays, no whole raw cell load.
            plotdata=zeros(N+1,25);
            [get,~,~,~,closeReader]=t003_old_reader_r2(file);
            for ii=0:N, z=get(ii,0); plotdata(ii+1,:)=[z.t z.X' z.Xd' z.e' z.kb' z.tau_cmd' z.tau_log']; end
            clear closeReader get
            save(fullfile(out,[label '_derived_plotdata.mat']),'plotdata');
            try, t003_r2_plot(out,[label '_derived'],plotdata,metrics,zeros(N+1,1)); catch plotError, row.plot_error=getReport(plotError,'extended','hyperlinks','off'); row.status='RECOVERY_EVIDENCE_HOLD'; end
            d=dir(file); row.sha256_post=t002_sha256(file);
            assert(strcmp(row.sha256_pre,row.sha256_post)&&d.bytes==row.bytes&&d.datenum==row.mtime);
            mm{i}=metrics;
            save(fullfile(out,[label '_derived_metrics.mat']),'metrics','row');
        catch E
            clear closeReader get
            row.status='RECOVERY_INCOMPLETE';
            row.error_id=E.identifier; row.error=getReport(E,'extended','hyperlinks','off');
            if isfile(file), row.sha256_post=t002_sha256(file); d=dir(file); row.bytes_post=d.bytes; row.mtime_post=d.datenum; end
            fprintf('%s %s\n',label,row.error);
        end
    end
    rows{i}=row; t003_json(fullfile(out,'reconciled_ledger.json'),rows);
end
ref=cell(4,1); k=0;
for i=[1 4], for j=0:1
    k=k+1; x=mm{i+j}; y=mm{i+2}; a=struct('coarse',i+j,'fine',i+2,'status','HOLD_INCOMPLETE');
    if ~isempty(x)&&~isempty(y)
        v=[x.J x.RMSE_aggregate x.U2]; w=[y.J y.RMSE_aggregate y.U2];
        a.relative=abs(v-w)./max(abs(w),1e-12); a.ratio_diff=abs(x.raw_max_ratio-y.raw_max_ratio);
        if all(a.relative<=.01)&&a.ratio_diff<=.01, a.status='PASS'; else, a.status='HOLD_REFINEMENT'; end
    end
    ref{k}=a;
end,end
t003_json(fullfile(out,'derived_refinement.json'),ref);
[rc,v]=system('git rev-parse HEAD'); assert(rc==0&&strcmp(strtrim(v),expectedHead));
[rc,v]=system('git status --porcelain --untracked-files=all'); assert(rc==0&&isempty(strtrim(v)));
audit.original_post=t002_inventory(owner,pdf); audit.git_post=sourceCheck(repo);
audit.ledger_sha256_post=t002_sha256(fullfile(src,'long_ledger.json'));
assert(strcmp(audit.ledger_sha256_pre,audit.ledger_sha256_post));
assert(isequal(audit.git_pre,audit.git_post)&&isequal(audit.original_pre,audit.original_post));
audit.status='RECOVERY_RECORDED_G3_HOLD'; audit.utc_end=char(datetime('now','TimeZone','UTC'));
t003_json(fullfile(out,'recovery_receipt.json'),audit);
catch E
    audit.status='RECOVERY_STOP_HOLD'; audit.error_id=E.identifier; audit.error=getReport(E,'extended','hyperlinks','off'); audit.utc_end=char(datetime('now','TimeZone','UTC'));
    t003_json(fullfile(out,'recovery_receipt.json'),audit); fprintf('%s\n',audit.error);
end
fprintf('R2A_EVIDENCE=%s\n',out); diary off
files=dir(fullfile(out,'*')); files=files(~[files.isdir]); manifest=struct('path',{},'bytes',{},'sha256',{});
for k=1:numel(files), manifest(k)=struct('path',files(k).name,'bytes',files(k).bytes,'sha256',t002_sha256(fullfile(out,files(k).name))); end
t003_json(fullfile(out,'artifact_manifest.json'),manifest);
z=[out '.zip'];
try
    t003_zip_r2(z,[{files.name} {'artifact_manifest.json'}],out); fprintf('R2A_ZIP=%s\n',z);
catch E
    t003_json([z '.packaging_failure.json'],struct('status','PACKAGING_HOLD_RAW_PRESERVED','error_id',E.identifier,'error',getReport(E,'extended','hyperlinks','off')));
    fprintf('PACKAGING_HOLD=%s\n',E.message);
end
end
function residual=check(r,i,j,t,p,ID,mode)
assert(isstruct(r)&&r.ok&&r.step==i&&r.stage==j&&r.t==t&&isempty(r.error_id)&&isempty(r.error));
assert(isequal(size(r.x),[9 1])&&isequal(size(r.W),[0 4])&&isequal(size(r.rhs),[9 1]));
assert(all(isfinite([r.x;r.rhs;r.tau_cmd;r.tau_log;r.D]))&&isequal(r.tau_log,min(max(r.tau_cmd,-60),60)));
if strcmp(mode,'ZERO'), D=zeros(4,1); else, D=[2*sin(3*t);2*cos(3*t);5*sin(1.5*t)-5;5*cos(1.5*t)+5]; end
residual=t003_compare_r2(r.D,D,false);
% Re-evaluate only stored state. Does not advance physical state.
[expected,~]=t003_eval(t,r.x,p,ID,mode,i,j);
residual=max(residual,t003_compare_r2(r,expected,false));
end
function inv=sourceCheck(repo)
[rc,ls]=system('git ls-files'); assert(rc==0); names=splitlines(strtrim(ls)); inv=cell(numel(names),1);
for k=1:numel(names)
    n=char(names{k}); [rc,a]=system(sprintf('git rev-parse "HEAD:%s"',n)); assert(rc==0);
    [rc,b]=system(sprintf('git hash-object --no-filters -- "%s"',n)); assert(rc==0&&strcmp(strtrim(a),strtrim(b)));
    inv{k}=struct('path',n,'blob',strtrim(a),'sha256',t002_sha256(fullfile(repo,n)));
    [folder,name,ext]=fileparts(n); folder=strrep(folder,'\','/');
    dirs={'Source/model','Source/reference','Source/paper_alignment','Source/controllers/baseline','Source/experiments/T003','Source/metrics','Tests/controllers/baseline','Tests/metrics/T003','Tests/experiments/T003_R2'};
    if strcmp(ext,'.m')&&any(strcmp(folder,dirs)), resolved=which(name); assert(~isempty(resolved)&&strcmpi(char(java.io.File(resolved).getCanonicalPath()),char(java.io.File(fullfile(repo,n)).getCanonicalPath()))); inv{k}.which=resolved; end
end
end

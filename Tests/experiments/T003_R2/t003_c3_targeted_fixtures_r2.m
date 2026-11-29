function [rows,pass]=t003_c3_targeted_fixtures_r2(out)
plan=t003_c3_fixture_manifest_r2(); rows={}; pass=false;
t003_json_atomic_r2(fullfile(out,'C3_targeted_manifest.json'),plan);
entry=sort(fopen('all')); sentinelFile=fullfile(out,'C3_SENTINEL.bin');
create(sentinelFile,uint8(99)); sentinel=fopen(sentinelFile,'rb'); assert(sentinel>=0);
try
    for k=1:numel(plan)
        q=plan{k}; row=struct('id',q.id,'expected',q.expected,'status','FAIL','handles_before',sort(fopen('all')));
        lastwarn('');
        try
            if k<=37
                [raw,observed]=normalInput(q.id);
                row.raw_class=class(raw); row.raw_size=size(raw);
                if startsWith(q.expected,'R2')
                    E=reject(@()t003_c3_normalize_class_r2(raw,observed),q.expected);
                    row.error_id=E.identifier; row.error=getReport(E,'extended','hyperlinks','off'); row.status='EXPECTED_REJECT';
                else
                    [v,meta]=t003_c3_normalize_class_r2(raw,observed);
                    assert(isrow(v)&&strcmp(v,q.expected)); row.normalization=meta; row.status='PASS';
                end
            elseif isfield(q,'size')
                f=fullfile(out,[q.id '.bin']); create(f,uint8(mod(0:q.size-1,251)));
                row.identity=t003_reader_file_identity_r2(f,q.sha256);
                assert(row.identity.total_read==q.size&&row.identity.read_calls==q.reads&&row.identity.eof_sentinel_reads==0); row.status='PASS';
            else
                f=fullfile(out,[q.id '.bin']);
                switch q.id
                    case 'STALE_SNAPSHOT'
                        create(f,uint8(1)); snap=dir(f);
                        fid=fopen(f,'ab'); assert(fid>=0);
                        try, n=fwrite(fid,uint8(2),'uint8'); assert(n==1); catch E, t003_c3_close_owned_r2(fid,E); end
                        t003_c3_close_owned_r2(fid);
                        E=reject(@()t003_c2_hash_snapshot_r2(f,snap,''),q.expected);
                    case 'SHORT_READ'
                        create(f,uint8(42)); fid=fopen(f,'rb'); assert(fid>=0);
                        try
                            E=reject(@()t003_c2_read_exact_r2(fid,2,0),q.expected); row.position=ftell(fid); assert(row.position==1);
                        catch X, t003_c3_close_owned_r2(fid,X); end
                        t003_c3_close_owned_r2(fid);
                    case 'DIGEST_MISMATCH'
                        create(f,uint8(1)); E=reject(@()t003_reader_file_identity_r2(f,repmat('0',1,64)),q.expected);
                    case 'CLOSED_HANDLE'
                        create(f,uint8(1)); fid=fopen(f,'rb'); assert(fid>=0); t003_c3_close_owned_r2(fid);
                        E=reject(@()t003_c2_read_exact_r2(fid,1,0),q.expected);
                    case 'INVALID_HANDLE'
                        E=reject(@()t003_c2_read_exact_r2(-1,1,0),q.expected);
                    case 'SIGNATURE_SIZE_MISMATCH'
                        create(f,uint8(1)); E=reject(@()t003_c2_signature_scan_r2(f,2),q.expected);
                    case {'SIGNATURE_TAIL','SIGNATURE_FULL'}
                        N=519; if strcmp(q.id,'SIGNATURE_FULL'), N=520; end
                        b=zeros(1,N,'uint8'); sig=uint8([137 72 68 70 13 10 26 10]); b(513:end)=sig(1:N-512); create(f,b);
                        [scan,found]=t003_c2_signature_scan_r2(f,N); assert(numel(scan)==2&&scan{2}.bytes_read==N-512&&scan{2}.position_after==N);
                        if N==519, assert(isempty(found)&&scan{2}.legal_tail); else, assert(isequal(found,512)&&~scan{2}.legal_tail); end
                        row.scan=scan; row.found=found; row.status='PASS';
                    case 'PRIMARY_AND_CLOSE_CAUSE'
                        % Inject an invalid owned-ID condition without closing any unrelated handle.
                        E=reject(@()primaryFailure(),q.expected);
                        assert(numel(E.cause)==1&&strcmp(E.cause{1}.identifier,'R2C3:Ownership'));
                        row.close_failure_id=E.cause{1}.identifier; row.close_failure=getReport(E.cause{1},'extended','hyperlinks','off');
                end
                if exist('E','var'), row.error_id=E.identifier; row.error=getReport(E,'extended','hyperlinks','off'); row.status='EXPECTED_REJECT'; clear E; end
            end
        catch X
            clear E
            row.status='FAIL'; row.test_error_id=X.identifier; row.test_error=getReport(X,'extended','hyperlinks','off');
        end
        row.handles_after=sort(fopen('all')); [row.warning,row.warning_id]=lastwarn;
        row.sentinel_open=ismember(sentinel,row.handles_after);
        row.sentinel_position=ftell(sentinel);
        if ~isequal(row.handles_before,row.handles_after)||~row.sentinel_open||row.sentinel_position~=0||~isempty(row.warning), row.status='FAIL'; end
        rows{end+1}=row; t003_json(fullfile(out,'C3_targeted_receipts.json'),rows);
        fprintf('C3_TARGETED %s %s\n',q.id,row.status);
    end
catch X
    t003_c3_close_owned_r2(sentinel,X);
end
t003_c3_close_owned_r2(sentinel);
pass=isequal(entry,sort(fopen('all')))&&numel(rows)==numel(plan);
for k=1:numel(plan)
    want='PASS'; if startsWith(plan{k}.expected,'R2'), want='EXPECTED_REJECT'; end
    pass=pass&&strcmp(rows{k}.id,plan{k}.id)&&strcmp(rows{k}.status,want);
end
t003_json(fullfile(out,'C3_handle_gate.json'),struct('entry',entry,'exit',sort(fopen('all')),'sentinel',sentinel,'pass',pass));
end
function create(f,b)
assert(~isfile(f)&&~isfolder(f)); fid=fopen(f,'wb'); assert(fid>=0);
try, n=fwrite(fid,b,'uint8'); assert(n==numel(b)); catch E, t003_c3_close_owned_r2(fid,E); end
t003_c3_close_owned_r2(fid);
end
function E=reject(fn,id)
try, fn(); catch E, assert(strcmp(E.identifier,id),'R2C3:WrongFailure','Expected %s got %s',id,E.identifier); return; end
error('R2C3:UnexpectedAcceptance','Expected %s',id);
end
function primaryFailure()
try, error('R2C3:InjectedPrimary','Synthetic primary failure');
catch E, t003_c3_close_owned_r2(-1,E); end
end
function [raw,obs]=normalInput(id)
obs=false; tokens={'double','logical','char','struct','canonical empty'};
if startsWith(id,'ROW_'), raw=tokens{str2double(id(5:end))}; return; end
if startsWith(id,'COLUMN_'), raw=tokens{str2double(id(8:end))}'; return; end
switch id
    case 'SCALAR_STRING', raw="double";
    case 'NUL_PAD', raw=['logical' char([0 0])];
    case 'SPACE_PAD', raw='char  ';
    case 'SINGLETON_CELL', raw={'struct'};
    case 'NUMERIC_OBSERVED_ROW', raw=uint8('double'); obs=true;
    case 'NUMERIC_OBSERVED_COLUMN', raw=uint8('double')'; obs=true;
    case 'CHAR_MATRIX', raw=['do';'ub'];
    case 'NUMERIC_MATRIX', raw=uint8([100 111;117 98]); obs=true;
    case 'STRING_ARRAY', raw=["double" "char"];
    case 'MISSING_STRING', raw=string(missing);
    case 'EMPTY', raw='';
    case 'COMPLEX', raw=[100+1i 111]; obs=true;
    case 'NAN', raw=[100 NaN]; obs=true;
    case 'INF', raw=[100 Inf]; obs=true;
    case 'FRACTION', raw=[100 111.5]; obs=true;
    case 'NEGATIVE_UNIT', raw=[100 -1]; obs=true;
    case 'OUT_OF_RANGE', raw=[100 128]; obs=true;
    case 'NONASCII_CHAR', raw=char([100 256]);
    case 'INTERIOR_NUL', raw=['dou' char(0) 'ble'];
    case 'LEADING_SPACE', raw=' double';
    case 'LEADING_NUL', raw=[char(0) 'double'];
    case 'MIXED_PAD', raw=['double ' char(0)];
    case 'TAB_PAD', raw=['double' char(9)];
    case 'UNSUPPORTED_CLASS', raw='single';
    case 'MALFORMED_CELL', raw={'double','char'};
    case 'NESTED_CELL', raw={{'double'}};
    case 'NUMERIC_UNOBSERVED', raw=uint8('double');
    otherwise, error('R2C3:Fixture','Unknown normalization fixture');
end
end

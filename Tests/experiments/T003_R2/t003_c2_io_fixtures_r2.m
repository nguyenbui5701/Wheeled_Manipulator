function [rows,pass]=t003_c2_io_fixtures_r2(out)
% All writes restricted to fresh private synthetic C2 probe folder.
root=char(java.io.File(out).getCanonicalPath()); parent=fileparts(root);
assert(strcmpi(parent,'D:\dktn\Results\T003_R2A')&&startsWith(string(root),string([parent filesep 'C2_probe_']))&&isfolder(root));
plan=t003_c2_io_manifest_r2(); rows=cell(1,numel(plan));
t003_json_atomic_r2(fullfile(root,'C2_io_manifest.json'),plan);
for k=1:numel(plan)
    q=plan{k}; row=struct('id',q.id,'expected',q.expected,'status','FAIL','phase','SETUP');
    try
        if k<=7
            f=fullfile(root,[q.id '.bin']); create(f,uint8(mod(0:q.size-1,251)));
            row.phase='HASH'; id=t003_reader_file_identity_r2(f,q.sha256);
            assert(id.bytes==q.size&&id.total_read==q.size&&id.read_calls==q.reads&&id.eof_sentinel_reads==0);
            row.identity=id; row.status='PASS';
        else
            switch q.id
                case 'SHORT_READ'
                    f=fullfile(root,'SHORT_READ.bin'); create(f,uint8(42));
                    fid=fopen(f,'rb'); assert(fid>=0); c=onCleanup(@()fclose(fid));
                    row.phase='EXACT_READ'; E=reject(@()t003_c2_read_exact_r2(fid,2,0),q.expected);
                    row.actual_position=ftell(fid); assert(row.actual_position==1); clear c
                case 'MUTATION_APPEND'
                    f=fullfile(root,'MUTATION_APPEND.bin'); create(f,uint8(1));
                    d=dir(f); row.snapshot_bytes=d.bytes; fid=fopen(f,'ab'); assert(fid>=0);
                    count=fwrite(fid,uint8(2),'uint8'); rc=fclose(fid); assert(count==1&&rc==0);
                    d2=dir(f); row.actual_bytes=d2.bytes; assert(d2.bytes==2);
                    row.phase='HANDLE_SIZE'; E=reject(@()t003_c2_hash_snapshot_r2(f,d,''),q.expected);
                case 'DIGEST_MISMATCH'
                    f=fullfile(root,'DIGEST_MISMATCH.bin'); create(f,uint8(1));
                    row.phase='EXPECTED_DIGEST'; E=reject(@()t003_reader_file_identity_r2(f,plan{2}.sha256),q.expected);
                case 'CLOSED_HANDLE'
                    fid=fopen(fullfile(root,'SIZE_1.bin'),'rb'); assert(fid>=0); assert(fclose(fid)==0);
                    row.phase='HANDLE'; E=reject(@()t003_c2_read_exact_r2(fid,1,0),q.expected);
                case 'MISSING_FILE'
                    f=fullfile(root,'NEVER_CREATED.bin'); assert(~isfile(f)&&~isfolder(f));
                    row.phase='PATH'; E=reject(@()t003_reader_file_identity_r2(f),q.expected);
                case {'TAIL_513','TAIL_519','VALID_SIGNATURE','ABSENT_SIGNATURE'}
                    N=520; if strcmp(q.id,'TAIL_513'), N=513; elseif strcmp(q.id,'TAIL_519'), N=519; end
                    b=zeros(1,N,'uint8'); sig=uint8([137 72 68 70 13 10 26 10]);
                    if ~strcmp(q.id,'ABSENT_SIGNATURE'), b(513:end)=sig(1:N-512); end
                    f=fullfile(root,[q.id '.bin']); create(f,b);
                    row.phase='SIGNATURE'; [scan,found]=t003_c2_signature_scan_r2(f,N);
                    assert(numel(scan)==2&&scan{1}.offset==0&&scan{2}.offset==512&&scan{2}.bytes_read==N-512&&scan{2}.position_after==N);
                    assert(scan{2}.legal_tail==(N<520));
                    if strcmp(q.id,'VALID_SIGNATURE'), assert(isequal(found,512)); else, assert(isempty(found)); end
                    row.scan=scan; row.found=found; row.status='PASS';
                case 'ARCHIVE_ROUNDTRIP'
                    pack=fullfile(root,'C2_pack_fixture'); assert(java.io.File(pack).mkdir());
                    names={'SIZE_0.bin','SIZE_1.bin','SIZE_1048576.bin'};
                    for j=1:numel(names), [ok,msg]=copyfile(fullfile(root,names{j}),fullfile(pack,names{j})); assert(ok,'%s',msg); end
                    z=fullfile(root,'C2_archive_fixture.zip');
                    row.phase='ARCHIVE'; row.archive=t003_c2_archive_r2(z,names,pack); row.status='PASS';
                case {'ARCHIVE_DIGEST_MISMATCH','ARCHIVE_TRUNCATED'}
                    pack=fullfile(root,'C2_pack_fixture'); z=fullfile(root,'C2_archive_fixture.zip');
                    names={'SIZE_0.bin','SIZE_1.bin','SIZE_1048576.bin','archive_manifest.json'};
                    ids=cellfun(@(n)t003_reader_file_identity_r2(fullfile(pack,n)),names,'UniformOutput',false);
                    before=t003_reader_file_identity_r2(z);
                    if strcmp(q.id,'ARCHIVE_DIGEST_MISMATCH')
                        ids{2}.sha256=plan{1}.sha256;
                        row.phase='EXTRACTED_DIGEST';
                        E=reject(@()t003_c2_verify_zip_r2(z,names,ids,fullfile(root,'C2_bad_digest_verify')),q.expected);
                    else
                        bad=fullfile(root,'C2_truncated_archive.zip'); create(bad,uint8([80 75 3 4 0 0 0 0]));
                        row.phase='ZIP_OPEN'; E=rejectZipOpen(bad);
                        % Exercise production verification on the exact corrupt file as well.
                        err2=rejectZipVerify(bad,names,ids,fullfile(root,'C2_bad_zip_verify'));
                        row.verify_error_id=err2.identifier; row.verify_error=getReport(err2,'extended','hyperlinks','off');
                        assert(~isfile([bad '.sha256']));
                    end
                    assert(isequal(before,t003_reader_file_identity_r2(z)));
                    for j=1:numel(names)
                        original=t003_reader_file_identity_r2(fullfile(pack,names{j}));
                        if strcmp(q.id,'ARCHIVE_DIGEST_MISMATCH')&&j==2, assert(strcmp(original.sha256,plan{2}.sha256)); else, assert(isequal(original,ids{j})); end
                    end
            end
            if exist('E','var')
                row.error_id=E.identifier; row.error=getReport(E,'extended','hyperlinks','off'); row.status='EXPECTED_REJECT'; clear E
            end
        end
    catch failure
        clear E c
        row.status='FAIL'; row.error_id=failure.identifier; row.error=getReport(failure,'extended','hyperlinks','off');
    end
    rows{k}=row; t003_json(fullfile(root,'C2_io_receipts.json'),rows(1:k));
    fprintf('C2_IO %s %s\n',q.id,row.status);
end
pass=numel(rows)==19;
for k=1:numel(plan)
    if strcmp(plan{k}.expected,'PASS'), want='PASS'; else, want='EXPECTED_REJECT'; end
    pass=pass&&strcmp(rows{k}.id,plan{k}.id)&&strcmp(rows{k}.status,want);
end
end
function create(f,b)
assert(~isfile(f)&&~isfolder(f)); fid=fopen(f,'wb'); assert(fid>=0);
c=onCleanup(@closeOnError);
n=fwrite(fid,b,'uint8'); rc=fclose(fid); fid=-1;
assert(n==numel(b)&&rc==0); clear c
    function closeOnError()
        if fid>=0, fclose(fid); end
    end
end
function E=reject(call,id)
try, call(); catch E, assert(strcmp(E.identifier,id),'R2C2:WrongFailure','Expected %s, got %s: %s',id,E.identifier,E.message); return; end
error('R2C2:UnexpectedAcceptance','Expected %s',id);
end
function E=rejectZipOpen(file)
try, jf=java.util.zip.ZipFile(java.io.File(file)); jf.close();
catch E, assert(contains(getReport(E,'extended','hyperlinks','off'),'ZipException'),'R2C2:WrongFailure','Expected ZIP format error'); return
end
error('R2C2:UnexpectedAcceptance','Truncated ZIP opened');
end
function E=rejectZipVerify(file,names,ids,verify)
try, t003_c2_verify_zip_r2(file,names,ids,verify);
catch E, assert(contains(getReport(E,'extended','hyperlinks','off'),'ZipException'),'R2C2:WrongFailure','Expected ZIP format error in production verifier'); return
end
error('R2C2:UnexpectedAcceptance','Corrupt ZIP accepted');
end

function rows=t003_reader_fixtures_c3_r2(out,old)
% Synthetic bounded MAT fixtures only, created exclusively in new probe folder.
% Never modify stored smoke or original evidence.
rows={}; pos=struct('fixture','NATIVE_POSITIVE','status','FAIL','records',0,'handles_before',sort(fopen('all')),'hdf_before',t003_c3_h5_inventory_r2()); lastwarn('');
try
base=fullfile(out,'SYN_READER_POSITIVE.mat');
r=old.nodes{1}; r.W=zeros(0,4); r.Wdot=zeros(0,4); r.d.phi=zeros(0,4);
r.error=char(uint16([82 50 32 272 55357 56832])); r.error_id='';
r.ok=false; r.d.finite=false; r.rcondJ=typecast(bitor(bitshift(uint64(hex2dec('7ff80000')),32),uint64(66)),'double');
r.rhs=[typecast(bitshift(uint64(1),63),'double');Inf;-Inf]; r.d.Cmix=reshape(1:16,4,4);
nodes={r;[]}; stages={r,[],r,[]}; p=old.p; result=old.result;
assert(~isfile(base)); save(base,'nodes','stages','p','result','-v7.3');
before=t003_reader_file_identity_r2(base);
native=load(base,'nodes','stages','p','result');
[sent,baseline]=t003_c3_h5_sentinel_r2(base); sentOpen=true;
[get,q,s,meta,cl]=t003_old_reader_r2(base);
assert(isequal(meta.nodes,[2 1])&&isequal(meta.stages,[1 4]));
t003_compare_r2(native.p,q,true); t003_compare_r2(native.result,s,true);
t003_compare_r2(r,native.nodes{1},true);
for i=0:1, t003_compare_r2(native.nodes{i+1},get(i,0),true); end
for j=1:4, t003_compare_r2(native.stages{1,j},get(1,j),true); end
clear get cl
sentOpen=false; pos.hdf_owned=t003_c3_h5_finish_r2(sent,baseline);
assert(isequal(before,t003_reader_file_identity_r2(base)));
pos.status='PASS'; pos.records=6; pos.source=before;
catch E
    clear get cl
    if exist('sentOpen','var')&&sentOpen
        sentOpen=false;
        try, pos.hdf_owned=t003_c3_h5_finish_r2(sent,baseline); catch C, E=addCause(E,C); end
    end
    pos.error_id=E.identifier; pos.error=getReport(E,'extended','hyperlinks','off'); pos.status='FAIL';
end
pos=ownership(pos); rows{end+1}=pos;
t003_json(fullfile(out,'fixture_receipts.json'),rows);
if ~strcmp(pos.status,'PASS'), return; end
names={'MISSING_CLASS','BAD_CLASS','BAD_EMPTY_FLAG','BAD_EMPTY_DIMS','NULL_REF','INVALID_REF','TRUNCATED_FILE','CLOSED_OBJECT'};
expected={'R2C1:MissingClass','R2C1:ClassAttribute','R2C1:EmptyAttribute','R2C1:EmptyDimensions','R2C1:NullRef','','',''};
for i=1:numel(names)
    row=struct('fixture',names{i},'status','FAIL','phase','SETUP','expected_error_id',expected{i});
    row.handles_before=sort(fopen('all')); row.hdf_before=t003_c3_h5_inventory_r2(); lastwarn(''); sentOpen=false;
    file=fullfile(out,['SYN_READER_' names{i} '.mat']);
    try
        if strcmp(names{i},'CLOSED_OBJECT')
            row.phase='ENUMERATION';
            f=H5F.open(base,'H5F_ACC_RDONLY','H5P_DEFAULT'); cf=onCleanup(@()H5F.close(f));
            obj=H5D.open(f,'/nodes'); assert(H5I.is_valid(obj)>0); H5D.close(obj); row.closed_object_invalid=H5I.is_valid(obj)==0; assert(row.closed_object_invalid);
            err=expectClosed(obj);
            row.error_id=err.identifier; row.error=getReport(err,'extended','hyperlinks','off');
            clear cf
            row.closed_file_invalid=H5I.is_valid(f)==0; assert(row.closed_file_invalid);
        else
            assert(~isfile(file)); [ok,msg]=copyfile(base,file); assert(ok,msg);
            mutate(file,names{i});
            row.identity_pre=t003_reader_file_identity_r2(file);
            if strcmp(names{i},'TRUNCATED_FILE')
                row.phase='OPEN';
                err=expectOpen(file);
            else
                [sent,baseline]=t003_c3_h5_sentinel_r2(file); sentOpen=true;
                [get,~,~,~,cl]=t003_old_reader_r2(file);
                row.phase='DECODE';
                err=expectRecord(get);
                clear get cl
                sentOpen=false; row.hdf_owned=t003_c3_h5_finish_r2(sent,baseline);
            end
            row.error_id=err.identifier; row.error=getReport(err,'extended','hyperlinks','off');
            row.identity_post=t003_reader_file_identity_r2(file);
            assert(isequal(row.identity_pre,row.identity_post));
            if ~isempty(expected{i}), assert(strcmp(err.identifier,expected{i}),'R2C1:WrongError','Unexpected reader error');
            elseif strcmp(names{i},'INVALID_REF'), assert(contains(row.error,'H5R.dereference'),'R2C1:WrongError','Invalid reference was not rejected at dereference');
            end
        end
        row.status='EXPECTED_REJECT';
    catch E
        clear get cl cf
        if sentOpen, sentOpen=false; try, row.hdf_owned=t003_c3_h5_finish_r2(sent,baseline); catch C, E=addCause(E,C); end; end
        row.status='FAIL'; row.test_error_id=E.identifier; row.test_error=getReport(E,'extended','hyperlinks','off');
    end
    row=ownership(row); rows{end+1}=row;
    t003_json(fullfile(out,'fixture_receipts.json'),rows);
    fprintf('FIXTURE %s %s\n',names{i},row.status);
end
end
function mutate(file,name)
if strcmp(name,'TRUNCATED_FILE')
    fid=fopen(file,'rb'); assert(fid>=0);
    try, b=t003_c2_read_exact_r2(fid,1024,0); catch E, t003_c3_close_owned_r2(fid,E); end
    t003_c3_close_owned_r2(fid);
    fid=fopen(file,'wb'); assert(fid>=0);
    try, assert(fwrite(fid,b,'uint8')==1024); catch E, t003_c3_close_owned_r2(fid,E); end
    t003_c3_close_owned_r2(fid); return
end
f=H5F.open(file,'H5F_ACC_RDWR','H5P_DEFAULT'); cf=onCleanup(@()H5F.close(f));
d=H5D.open(f,'/nodes'); cd=onCleanup(@()H5D.close(d));
refs=H5D.read(d,'H5T_STD_REF_OBJ','H5S_ALL','H5S_ALL','H5P_DEFAULT');
assert(isnumeric(refs)&&size(refs,1)==8&&numel(refs)==16);
if strcmp(name,'NULL_REF')||strcmp(name,'INVALID_REF')
    if strcmp(name,'NULL_REF'), refs(:,1)=0; else, refs(:,1)=255; end
    H5D.write(d,'H5T_STD_REF_OBJ','H5S_ALL','H5S_ALL','H5P_DEFAULT',refs); return
end
obj=H5R.dereference(d,'H5R_OBJECT',refs(:,1)); co=onCleanup(@()H5O.close(obj));
if strcmp(name,'MISSING_CLASS')
    H5A.delete(obj,'MATLAB_class');
elseif strcmp(name,'BAD_CLASS')
    path=H5I.get_name(obj); H5A.delete(obj,'MATLAB_class');
    clear co cd cf
    h5writeatt(file,path,'MATLAB_class','bogus!');
else
    w=H5D.open(obj,'W'); cw=onCleanup(@()H5D.close(w));
    if strcmp(name,'BAD_EMPTY_FLAG')
        at=H5A.open(w,'MATLAB_empty'); ca=onCleanup(@()H5A.close(at)); H5A.write(at,'H5ML_DEFAULT',uint8(2));
    else
        v=H5D.read(w); v(:)=[1;4]; H5D.write(w,'H5ML_DEFAULT','H5S_ALL','H5S_ALL','H5P_DEFAULT',v);
    end
end
end
function err=expectRecord(get)
try
    get(0,0);
catch E
    err=E; return
end
error('R2C1:UnexpectedAcceptance','Malformed record was accepted');
end
function err=expectClosed(obj)
try
    t003_reader_attrs_r2(obj);
catch E
    err=E; return
end
error('R2C1:UnexpectedAcceptance','Closed object treated as absent');
end
function err=expectOpen(file)
try
    f=H5F.open(file,'H5F_ACC_RDONLY','H5P_DEFAULT'); H5F.close(f);
catch E
    err=E; return
end
error('R2C1:UnexpectedAcceptance','Truncated fixture opened');
end
function row=ownership(row)
row.handles_after=sort(fopen('all')); row.hdf_after=t003_c3_h5_inventory_r2(); [row.warning,row.warning_id]=lastwarn;
if ~isequal(row.handles_before,row.handles_after)||~isempty(row.warning)||row.hdf_before.supported~=row.hdf_after.supported||(row.hdf_before.supported&&row.hdf_before.count~=row.hdf_after.count), row.status='FAIL'; end
end

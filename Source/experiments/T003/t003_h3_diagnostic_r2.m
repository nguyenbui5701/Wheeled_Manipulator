function row=t003_h3_diagnostic_r2(file)
% Separate conventional read-only diagnostic. No header repair, no MAT load.
row=struct('status','HOLD','expected_sha256','fb14db40ea43b60cafd88ba8ee845e9cfc99a528561652a93bfd72bae55c0ede','expected_bytes',1401110095,'scan',{{}},'open_ok',false,'metadata_ok',false,'scientific_coverage',0);
row.pre=t003_reader_file_identity_r2(file);
assert(row.pre.bytes==row.expected_bytes&&strcmp(row.pre.sha256,row.expected_sha256),'R2C1:H3Identity','H3 identity differs from prior receipt');
try
    [row.scan,row.signature_offsets]=t003_c2_signature_scan_r2(file,row.pre.bytes);
    row.scan_complete=true;
catch E
    row.scan_complete=false; row.scan_error_id=E.identifier; row.scan_error=getReport(E,'extended','hyperlinks','off');
end
% Attempt H5F.open even when no signature was found.
try
    f=H5F.open(file,'H5F_ACC_RDONLY','H5P_DEFAULT'); cf=onCleanup(@()H5F.close(f)); row.open_ok=true;
    row.hdf_file_bytes=H5F.get_filesize(f);
    row.nodes=dataset(f,'/nodes'); row.stages=dataset(f,'/stages');
    row.metadata_ok=isequal(row.nodes.matlab_dims,[20001 1])&&isequal(row.stages.matlab_dims,[20000 4])&&row.nodes.reference&&row.stages.reference;
    clear cf
catch E
    clear cf
    row.open_or_metadata_error_id=E.identifier; row.open_or_metadata_error=getReport(E,'extended','hyperlinks','off');
end
row.post=t003_reader_file_identity_r2(file);
assert(isequal(row.pre,row.post),'R2C1:H3Changed','H3 bytes or metadata changed');
if row.scan_complete&&isempty(row.signature_offsets)&&~row.open_ok
    row.status='CONVENTIONAL_READ_ONLY_RECOVERY_UNAVAILABLE';
elseif row.open_ok&&row.metadata_ok
    row.status='METADATA_READABLE_FULL_RECOVERY_HELD';
else
    row.status='RECOVERY_PENDING_DIAGNOSTIC_HOLD';
end
end
function meta=dataset(f,path)
d=H5D.open(f,path); cd=onCleanup(@()H5D.close(d));
s=H5D.get_space(d); cs=onCleanup(@()H5S.close(s));
[~,dims,~]=H5S.get_simple_extent_dims(s);
t=H5D.get_type(d); ct=onCleanup(@()H5T.close(t));
meta=struct('matlab_dims',fliplr(double(dims)),'reference',H5T.get_class(t)==H5ML.get_constant_value('H5T_REFERENCE'),'attributes',{t003_reader_attrs_r2(d)});
end

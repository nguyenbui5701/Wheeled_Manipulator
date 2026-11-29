function [cls,receipt]=t003_c3_read_class_r2(obj,diagnostic)
% Exact HDF5 STRING attribute; bounded metadata captured before conversion.
% Diagnostic catch records failure only; production never substitutes a class.
receipt=struct('status','FAIL','attribute','MATLAB_class'); cls='';
try
    a=H5A.open(obj,'MATLAB_class'); ca=onCleanup(@()H5A.close(a));
    t=H5A.get_type(a); ct=onCleanup(@()H5T.close(t));
    receipt.hdf_type=H5T.get_class(t);
    assert(receipt.hdf_type==H5ML.get_constant_value('H5T_STRING'),'R2C1:ClassAttribute','MATLAB_class must be HDF5 string');
    receipt.type_bytes=double(H5T.get_size(t));
    sp=H5A.get_space(a); cs=onCleanup(@()H5S.close(sp));
    [rank,dims,~]=H5S.get_simple_extent_dims(sp);
    receipt.hdf_rank=rank; receipt.hdf_dims=double(dims);
    receipt.points=double(H5S.get_simple_extent_npoints(sp));
    receipt.padding_type=H5T.get_strpad(t);
    assert(receipt.points==1&&receipt.type_bytes>=1&&receipt.type_bytes<=64,'R2C1:ClassAttribute','Expected bounded scalar string attribute');
    raw=H5A.read(a);
    receipt.wrapper_class=class(raw); receipt.wrapper_size=size(raw);
    value=raw;
    if iscell(raw)&&isscalar(raw), value=raw{1}; end
    receipt.raw_class=class(value); receipt.raw_size=size(value);
    if isstring(value)&&isscalar(value)&&~ismissing(value), units=double(char(value));
    elseif (ischar(value)||isnumeric(value))&&numel(value)<=64, units=double(value);
    else, units=[]; end
    if numel(units)<=64&&isreal(units), receipt.raw_code_units=units; else, receipt.raw_code_units=[]; end
    % Numeric representation admitted only when actually returned by validated H5A.read STRING.
    [cls,receipt.normalization]=t003_c3_normalize_class_r2(raw,isnumeric(value));
    pad=receipt.normalization.padding_code;
    assert(pad==-1||(pad==0&&any(receipt.padding_type==[0 1]))||(pad==32&&receipt.padding_type==2),'R2C1:ClassAttribute','Padding conflicts with HDF5 string datatype');
    receipt.status='PASS';
    clear cs ct ca
catch E
    clear cs ct ca
    if ~diagnostic, rethrow(E); end
    receipt.error_id=E.identifier; receipt.error=getReport(E,'extended','hyperlinks','off');
end
end

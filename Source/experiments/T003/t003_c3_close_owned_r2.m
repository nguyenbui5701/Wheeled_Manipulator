function t003_c3_close_owned_r2(fid,primary)
% Exactly one close attempt by owner. Preserve primary exception and close cause.
if nargin<2, primary=[]; end
failure=[];
try
    assert(ismember(fid,fopen('all')),'R2C3:Ownership','Owned handle is not open');
    rc=fclose(fid);
    assert(rc==0,'R2C2:Close','Owned file close failed: fid=%d rc=%d',fid,rc);
catch E
    failure=E;
end
if ~isempty(primary)
    if ~isempty(failure), primary=addCause(primary,failure); end
    rethrow(primary);
end
if ~isempty(failure), rethrow(failure); end
end

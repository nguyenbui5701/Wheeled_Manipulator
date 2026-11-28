function plan=t003_c2_io_manifest_r2()
% Frozen Section 8 deterministic byte pattern b[i]=mod(i,251), i starts at 0.
sizes=[0 1 1048575 1048576 1048577 2097152 2097169];
hashes={'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855','6e340b9cffb37a989ca544e6bb780a2c78901d3fb33738768511a30617afa01d','8b55c6a2d3444092a316985030e00c1e6f8608eaf912c896dee7c374d440ed11','631b84027d6b9e52b539c4e8373622d23032dfadc64d60af87339c9037e4f769','5769f52bc3eef28afa39c6fc68cadb7d0bd69812ae3a3d71452f519ec3c7aa56','1e075c8d478ad21844e33e830a695ef03a4d2488b69ee275bd8947618bb1be1e','b057f26faa652e9916aa08eed7e50906151f83de0e878173e9d06e359c0dd75e'};
plan=cell(1,19);
for k=1:7, plan{k}=struct('id',sprintf('SIZE_%d',sizes(k)),'size',sizes(k),'sha256',hashes{k},'reads',ceil(sizes(k)/1048576),'expected','PASS'); end
ids={'SHORT_READ','MUTATION_APPEND','DIGEST_MISMATCH','CLOSED_HANDLE','MISSING_FILE','TAIL_513','TAIL_519','VALID_SIGNATURE','ABSENT_SIGNATURE','ARCHIVE_ROUNDTRIP','ARCHIVE_DIGEST_MISMATCH','ARCHIVE_TRUNCATED'};
expected={'R2C2:ShortRead','R2C2:HandleSize','R2C2:DigestMismatch','R2C2:Handle','R2C2:File','PASS','PASS','PASS','PASS','PASS','R2C2:DigestMismatch','ZIP_OPEN_REJECT'};
for k=1:numel(ids), plan{k+7}=struct('id',ids{k},'expected',expected{k}); end
end

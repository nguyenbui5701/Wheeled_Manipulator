function plan=t003_c3_fixture_manifest_r2()
% Frozen ordered targeted cases. The original 408 + nine reader cases are separate.
tokens={'double','logical','char','struct','canonical empty'};
plan={};
for k=1:5
    plan{end+1}=struct('id',['ROW_' num2str(k)],'expected',tokens{k});
    plan{end+1}=struct('id',['COLUMN_' num2str(k)],'expected',tokens{k});
end
ids={'SCALAR_STRING','NUL_PAD','SPACE_PAD','SINGLETON_CELL','NUMERIC_OBSERVED_ROW','NUMERIC_OBSERVED_COLUMN','CHAR_MATRIX','NUMERIC_MATRIX','STRING_ARRAY','MISSING_STRING','EMPTY','COMPLEX','NAN','INF','FRACTION','NEGATIVE_UNIT','OUT_OF_RANGE','NONASCII_CHAR','INTERIOR_NUL','LEADING_SPACE','LEADING_NUL','MIXED_PAD','TAB_PAD','UNSUPPORTED_CLASS','MALFORMED_CELL','NESTED_CELL','NUMERIC_UNOBSERVED'};
expected=[{'double','logical','char','struct','double','double'},repmat({'R2C1:ClassAttribute'},1,numel(ids)-6)];
expected{strcmp(ids,'MALFORMED_CELL')}='R2C1:AttributeShape';
for k=1:numel(ids), plan{end+1}=struct('id',ids{k},'expected',expected{k}); end
io=t003_c2_io_manifest_r2();
for k=1:7, plan{end+1}=io{k}; end
ids={'STALE_SNAPSHOT','SHORT_READ','DIGEST_MISMATCH','CLOSED_HANDLE','INVALID_HANDLE','SIGNATURE_SIZE_MISMATCH','SIGNATURE_TAIL','SIGNATURE_FULL','PRIMARY_AND_CLOSE_CAUSE'};
expected={'R2C2:HandleSize','R2C2:ShortRead','R2C2:DigestMismatch','R2C2:Handle','R2C2:Handle','R2C2:HandleSize','PASS','PASS','R2C3:InjectedPrimary'};
for k=1:numel(ids), plan{end+1}=struct('id',ids{k},'expected',expected{k}); end
end

function inv=t003_c2_originals_r2(owner,pdf)
% Preserve original inventory contract and independently strictly rehash the five files.
inv=t002_inventory(owner,pdf);
assert(numel(inv)==5&&all([inv.match]));
for k=1:5
    if k==5, file=pdf; else, file=fullfile(owner,inv(k).name); end
    id=t003_reader_file_identity_r2(file,inv(k).sha256);
    assert(id.bytes==inv(k).bytes);
    inv(k).strict_identity=id;
end
end

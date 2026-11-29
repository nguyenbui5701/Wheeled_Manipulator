function t003_zip_r2(z,names,root)
% Metadata-only archive, verify via independent extraction and SHA256.
assert(~isfile(z)&&~isfolder(z)&&~isempty(names));
names=unique(names,'stable'); inv=cell(numel(names),1);
for i=1:numel(names)
 f=fullfile(root,names{i}); assert(isfile(f));
 a=char(java.io.File(f).getCanonicalPath()); assert(startsWith(a,[char(java.io.File(root).getCanonicalPath()) filesep],'IgnoreCase',true));
 info=dir(f); inv{i}=struct('path',names{i},'bytes',info.bytes,'sha256',t002_sha256(f));
end
manifest=fullfile(root,'archive_manifest.json'); assert(~isfile(manifest)); t003_json_atomic_r2(manifest,inv);
names=[names {'archive_manifest.json'}]; zip(z,names,root);
verify=[z '_verify']; assert(java.io.File(verify).mkdir()); unzip(z,verify);
for i=1:numel(names)
 a=fullfile(root,names{i}); b=fullfile(verify,names{i}); assert(isfile(b));
 da=dir(a); db=dir(b); assert(da.bytes==db.bytes&&strcmp(t002_sha256(a),t002_sha256(b)));
end
h=t002_sha256(z); writelines(string(h),[z '.sha256']);
fprintf('ARCHIVE_VERIFIED=%s SHA256=%s\n',z,h);
end

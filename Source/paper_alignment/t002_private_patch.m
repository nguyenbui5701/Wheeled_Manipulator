function receipt=t002_private_patch(owner,pdf,dest)
% Generate private controller copy only; never execute it or redistribute.
t002_inventory(owner,pdf);
repo=fileparts(fileparts(fileparts(mfilename('fullpath'))));
dest=char(java.io.File(dest).getCanonicalPath()); owner=char(java.io.File(owner).getCanonicalPath());
root=[char(java.io.File(repo).getCanonicalPath()) filesep];
assert(~startsWith([dest filesep],root,'IgnoreCase',true)&&~strcmpi(dest,owner)&&~startsWith([dest filesep],[owner filesep],'IgnoreCase',true),'T002:PrivatePath','Unsafe destination.');
assert(~isfolder(dest)&&~isfile(dest),'T002:PrivateExists','Destination must not exist.');
mkdir(dest);
src=fullfile(owner,'controller.m');
fid=fopen(src,'rb'); assert(fid>=0); bytes=fread(fid,Inf,'*uint8'); fclose(fid);
s=char(bytes.'); % ASCII substitutions only; preserve non-ASCII original bytes.
old={'dXd = [0.2; -0.040*pi*cos(0.2*pi*t); 0.2; 0];','ddXd = [0; +0.008*pi^2*sin(0.2*pi*t); 0; 0];',...
 'width_a1 = 1; width_a2 = 1; width_a3 = 1; width_a4 = 1;', 'lra1=1; lra2=1; lra3=1.5; lra4=2.5;'};
new={'dXd = [0.2; -0.020*pi*cos(0.2*pi*t); 0.2; 0];','ddXd = [0; +0.004*pi^2*sin(0.2*pi*t); 0; 0];',...
 'width_a1 = 1.1; width_a2 = 1.1; width_a3 = 1.1; width_a4 = 1.1;', 'lra1=1; lra2=1; lra3=1; lra4=1;'};
counts=[2 2 1 1];
for k=1:4
 pat=['(?m)^([ \t]*)' regexptranslate('escape',old{k})];
 assert(numel(regexp(s,pat,'start'))==counts(k),'T002:PatchCount','Unexpected active count %d',k);
 s=regexprep(s,pat,['$1' new{k}]);
end
target=fullfile(dest,'controller.m'); fid=fopen(target,'wb'); assert(fid>=0);
fwrite(fid,uint8(s),'uint8'); fclose(fid);
receipt=struct('status','PRIVATE_COPY_NOT_EXECUTED','original_sha256',t002_sha256(src),...
 'private_sha256',t002_sha256(target),'counts',counts,'source_mutation',false);
t002_inventory(owner,pdf);
end

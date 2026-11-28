function out=t002_run(owner,pdf,expectedHead)
% Run from exact clean checkout. Evidence and private patch separate.
repo=fileparts(fileparts(fileparts(mfilename('fullpath'))));
old=pwd; c=onCleanup(@()cd(old)); cd(repo);
addpath(fullfile(repo,'Source','model'),fullfile(repo,'Source','reference'),...
 fullfile(repo,'Source','paper_alignment'),fullfile(repo,'Tests','model'),fullfile(repo,'Tests','paper_alignment'));
out=[tempname '_T002_evidence']; mkdir(out);
private=[tempname '_T002_private']; fprintf('T002_EVIDENCE=%s\nT002_PRIVATE=%s\n',out,private);
diary(fullfile(out,'matlab.log')); d=onCleanup(@()diary('off'));
r=struct('status','STARTED','stage','admission','error','','expected_head',expectedHead);
try
 root=[char(java.io.File(repo).getCanonicalPath()) filesep];
 for z={owner,pdf}
  assert(~startsWith([char(java.io.File(z{1}).getCanonicalPath()) filesep],root,'IgnoreCase',true),'T002:PrivateInput','Inputs outside repo required.');
 end
 r.pre=t002_inventory(owner,pdf);
 r.git_pre=gitReceipt(expectedHead);
 r.path_pre=pathReceipt(repo,r.git_pre.source);
 r.matlab=version; r.os=system_dependent('getos'); r.products=ver;
 r.command=sprintf('t002_run(''%s'',''%s'',''%s'')',owner,pdf,expectedHead);
 r.configurations={wmm_config('PAPER_FULLTRACK'),wmm_config('SOURCE_HALFTRACK'),wmm_config('LEGACY_GEOMETRY')};
 r.protocol=struct('seeds',22001:22003,'fixtures_per_config',100,'analytic_tol',1e-10,'relative_tol',1e-7,...
  'derivative_tol',1e-6,'derivative_steps',[1e-4 1e-5 1e-6],'openloop_steps',[.01 .005 .0025],...
  'energy_absolute_tol',1e-6,'RK4_min_ratio',8,'roundoff_floor',1e-9);
 save(fullfile(out,'config.mat'),'-struct','r','configurations','protocol');
 r.config_sha256=t002_sha256(fullfile(out,'config.mat'));
 r.stage='private_patch'; r.patch=t002_private_patch(owner,pdf,private);
 r.stage='reference'; r.reference=t002_reference_tests();
 r.stage='regular_and_edge'; r.regular=t002_verify(owner,out);
 r.stage='openloop'; r.openloop=t002_openloop(out);
 r.status='OWNER_TESTS_PASS_PENDING_SA'; r.rc=0;
catch E
 r.status='STOP'; r.error=getReport(E,'extended','hyperlinks','off'); r.rc=1;
end
try
 r.post=t002_inventory(owner,pdf); r.git_post=gitReceipt(expectedHead); r.path_post=pathReceipt(repo,r.git_post.source);
 assert(isfield(r,'pre')&&isequal(r.pre,r.post)&&isequal(r.git_pre,r.git_post)&&isequal(r.path_pre,r.path_post),'T002:Integrity','Pre/post differ.');
catch E
 r.status='STOP_INTEGRITY'; r.rc=1; r.integrity_error=getReport(E,'extended','hyperlinks','off');
end
a=dir(fullfile(out,'*')); a=a(~[a.isdir]); r.artifacts=struct('name',{},'sha256',{});
for k=1:numel(a)
 if ~strcmp(a(k).name,'matlab.log'), r.artifacts(end+1)=struct('name',a(k).name,'sha256',t002_sha256(fullfile(out,a(k).name))); end
end
fid=fopen(fullfile(out,'receipt.json'),'w','n','UTF-8'); assert(fid>=0);
fprintf(fid,'%s\n',jsonencode(r,'PrettyPrint',true)); fclose(fid);
fprintf('T002_STATUS=%s\nT002_EVIDENCE=%s\n',r.status,out);
if r.rc~=0, error('T002:Stopped','%s: inspect receipt.json',r.status); end
end
function paths=pathReceipt(repo,source)
paths=struct('name',{},'resolved',{});
for k=1:numel(source)
 [~,n,ext]=fileparts(source(k).name);
 if ~strcmp(ext,'.m'), continue; end
 expected=char(java.io.File(fullfile(repo,source(k).name)).getCanonicalPath());
 resolved=which(n);
 assert(~isempty(resolved),'T002:PathMissing','Missing MATLAB function %s',n);
 actual=char(java.io.File(resolved).getCanonicalPath());
 if ispc, match=strcmpi(expected,actual); else, match=strcmp(expected,actual); end
 assert(match,'T002:PathShadow','Wrong function resolution: %s',n);
 paths(end+1)=struct('name',n,'resolved',actual);
end
end
function s=gitReceipt(expected)
[rc,h]=system('git rev-parse HEAD'); assert(rc==0&&strcmp(strtrim(h),expected),'T002:Head','Unexpected checkout.');
[rc,status]=system('git status --porcelain --untracked-files=all'); assert(rc==0&&isempty(strtrim(status)),'T002:GitDirty','Checkout must be clean.');
[rc,paths]=system('git ls-files Source/model Source/reference Source/paper_alignment Tests/model Tests/paper_alignment');
assert(rc==0,'T002:Git','Cannot list tracked source.');
paths=splitlines(strtrim(paths)); inv=struct('name',{},'sha256',{});
for k=1:numel(paths)
 n=char(paths{k}); inv(k)=struct('name',n,'sha256',t002_sha256(n));
end
s=struct('head',strtrim(h),'status',status,'source',inv);
end

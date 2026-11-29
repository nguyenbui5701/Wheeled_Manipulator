function inv=t003_fv_source_r2(repo,head)
[rc,x]=system('git rev-parse HEAD'); assert(rc==0&&strcmp(strtrim(x),head));
[rc,x]=system('git symbolic-ref -q HEAD'); assert(rc==1&&isempty(strtrim(x)));
[rc,x]=system('git status --porcelain --untracked-files=all'); assert(rc==0&&isempty(strtrim(x)));
[rc,x]=system('git config --local --get core.autocrlf'); assert(rc==0&&strcmp(strtrim(x),'false'));
[rc,x]=system('git ls-files'); assert(rc==0); paths=splitlines(strtrim(x)); inv=cell(numel(paths),1);
dirs={'Source/model','Source/reference','Source/paper_alignment','Source/controllers/baseline','Source/experiments/T003','Source/metrics','Tests/controllers/baseline','Tests/metrics/T003','Tests/experiments/T003_R2'};
for i=1:numel(paths)
    n=char(paths{i}); [rc,a]=system(sprintf('git rev-parse "HEAD:%s"',n)); assert(rc==0);
    [rc,b]=system(sprintf('git hash-object --no-filters -- "%s"',n)); assert(rc==0&&strcmp(strtrim(a),strtrim(b)));
    id=t003_reader_file_identity_r2(fullfile(repo,n));
    inv{i}=struct('path',n,'blob',strtrim(a),'sha256',id.sha256);
    [folder,name,ext]=fileparts(n); folder=strrep(folder,'\','/');
    if strcmp(ext,'.m')&&any(strcmp(folder,dirs))
        v=which(name); assert(~isempty(v)&&strcmpi(char(java.io.File(v).getCanonicalPath()),char(java.io.File(fullfile(repo,n)).getCanonicalPath())));
        inv{i}.which=v;
    end
end
end

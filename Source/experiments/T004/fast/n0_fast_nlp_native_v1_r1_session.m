function out=n0_fast_nlp_native_v1_r1_session(action,varargin)
% Capture raw resolutions and explicit absence. Do not clear classes/MEX,
% suppress warnings, normalize arbitrary path text, or claim DLL unloading.
switch action
 case 'capture'
  cas='D:\dktn\Dependencies\casadi-3.7.2-windows64-matlab2018b';
  [w,wi]=lastwarn; out=struct('path',path,'cwd',pwd,'handles',sort(fopen('all')),'warning',w,'warning_id',wi,'diary',get(0,'Diary'));
  names={'casadi.Function','casadi.Callback','casadi.MX','casadi.DM','casadi.Sparsity','casadi.nlpsol','casadi.has_nlpsol','casadi.CasadiMeta','casadiMEX'};
  out.resolutions=cell(numel(names),1); out.absent=true;
  roots=[{pwd} strsplit(path,pathsep)];
  for k=1:numel(names)
   name=names{k}; one=which(name); many=which(name,'-all');
   noOne=absent(one); noMany=absent(many);
   physical={}; rel=strrep(name,'casadi.',['+casadi' filesep]);
   for j=1:numel(roots)
    if isempty(roots{j}), continue; end
    for ext={'.m','.p',['.' mexext]}
     candidate=fullfile(roots{j},[rel ext{1}]);
     if isfile(candidate), physical{end+1,1}=char(java.io.File(candidate).getCanonicalPath()); end %#ok<AGROW>
    end
   end
   row=struct('name',name,'which_class',class(one),'which_size',size(one),'which_raw',{one},'all_class',class(many),'all_size',size(many),'all_raw',{many},'physical_paths',{physical},'absent',noOne&&noMany&&isempty(physical));
   out.resolutions{k}=row; out.absent=out.absent&&row.absent;
  end
  [m,x,c]=inmem('-completenames');
  out.inmem_m=casadiOnly(m); out.inmem_mex=casadiOnly(x); out.inmem_class=casadiOnly(c);
  out.residency_paths_valid=true;
  all=[out.inmem_m(:);out.inmem_mex(:);out.inmem_class(:)];
  for j=1:numel(all)
   v=all{j};
   if contains(v,'\')||contains(v,'/')
    out.residency_paths_valid=out.residency_paths_valid&&startsWith(lower(v),[lower(cas) '\'])&&strcmpi(char(java.io.File(v).getCanonicalPath()),v);
   else
    % Bare inmem class/MEX identities are residency metadata, not paths.
    out.residency_paths_valid=out.residency_paths_valid&&~isempty(regexp(v,'^(casadi(\.[A-Za-z0-9_]+)*|casadiMEX)$','once'));
   end
  end
  [wa,wia]=lastwarn; out.capture_warning_unchanged=strcmp(w,wa)&&strcmp(wi,wia);
  out.unload_verified=false;
 case 'equal'
  a=varargin{1}; b=varargin{2}; out=false;
  keys={'path','cwd','handles','warning','warning_id','diary'};
  for j=1:numel(keys), k=keys{j}; if ~isequaln(a.(k),b.(k)), return; end; end
  out=a.absent&&b.absent&&a.residency_paths_valid&&b.residency_paths_valid&&a.capture_warning_unchanged&&b.capture_warning_unchanged;
 case 'absence'
  out=absent(varargin{1});
 otherwise
  error('NATIVE:SessionAction','Unsupported session action');
end
end
function ok=absent(v)
% Only observed empty/sentinel representations; actual resolution is
% independently disproved by which -all and physical MATLAB path scan.
if ischar(v), ok=isempty(v)||isequal(v,'Not on MATLAB path');
elseif iscell(v), ok=all(cellfun(@(x)ischar(x)&&(isempty(x)||isequal(x,'Not on MATLAB path')),v(:)));
else, ok=false;
end
end
function v=casadiOnly(v)
v=cellstr(string(v(:))); v=v(contains(v,'casadi','IgnoreCase',true));
end

function ch=n0_fast_nlp_native_v1_r3_channel(pub,stage)
% Only fatal-ledger receipt failure is caught at the callback I/O boundary.
% The frozen ledger has already latched and retains the first reason.
% Other writes fail closed; no error can reset the latch.
io=@n0_fast_nlp_native_v1_r3_io; % captured for post-restore stage receipts
jsonAttempts=0; matAttempts=0; logAttempts=0;
q0=contains(fileparts(stage),'FAST_Q5B_NLP_NATIVE_V1_R3_Q0_'); events={}; overflowNames={};
jsonLimit=97; matLimit=11; logLimit=3; if q0, jsonLimit=140; matLimit=12; logLimit=4; end
fault=struct('present',false,'id','','message','','first',[]);
ch=struct('emit',@emit,'raw',@raw,'log',@logwrite,'fault',@snapshot,'collect',@collect,'stage',stage,'sized',@sized,'frozen',@frozen,'summary',@summary);
 function id=emit(name,obj)
  try
   id=track('json',name,obj,2^16);
  catch E
   if ~endsWith(name,'_fatal.json'), rethrow(E); end
   if ~fault.present
    fault=struct('present',true,'id',E.identifier,'message',E.message,'first',obj);
    % Separate bounded recovery receipt; never overwrite the first file.
    try
     track('json',[name '_publication_failure.json'],fault,2^16);
    catch W
     fprintf(2,'FATAL_PUBLICATION=%s SECONDARY=%s\n',E.identifier,W.identifier);
    end
   end
   id=[];
  end
 end
 function id=raw(name,obj), id=track('mat',name,obj,2^20); end
 function id=logwrite(name,obj), id=track('log',name,obj,2^21); end
 function id=sized(name,obj,cap), assert(q0); id=track('json',name,obj,cap); end
 function id=frozen(name,obj), assert(q0); id=track('frozen',name,obj,2^16); end
 function id=track(kind,name,obj,cap)
  if strcmp(kind,'mat'), assert(matAttempts<matLimit,'R3:MATCount','MAT attempt cap'); matAttempts=matAttempts+1;
  elseif strcmp(kind,'log'), assert(logAttempts<logLimit,'R3:LogCount','Log attempt cap'); logAttempts=logAttempts+1;
  else, assert(jsonAttempts<jsonLimit,'R3:JSONCount','JSON attempt cap'); jsonAttempts=jsonAttempts+1; end
  status=''; err='';
  try
   if strcmp(kind,'frozen')
    % Negative fixtures still exercise the frozen publisher directly,
    % with the same Q0 stage reservation and aggregate count.
    io('reserve',pub,stage,name,[],cap);
    id=pub('json',fullfile(stage,name),obj);
   elseif strcmp(kind,'json'), id=io(kind,pub,stage,name,obj,cap);
   else, id=io(kind,pub,stage,name,obj); end
   status='WRITTEN';
  catch E
   status='REJECTED'; err=E.identifier;
   if strcmp(kind,'log')&&isfile(fullfile(stage,[name '_overflow.json'])), overflowNames{end+1}=[name '_overflow.json']; end
   if q0, events{end+1}=struct('kind',kind,'name',name,'status',status,'error',err); end
   rethrow(E)
  end
  if q0, events{end+1}=struct('kind',kind,'name',name,'status',status,'error',err); end
 end
 function v=summary()
  assert(q0); d=dir(fullfile(stage,'*')); d=d(~ismember({d.name},{'.','..'})); assert(~any([d.isdir]));
  names=sort({d.name}); expected=overflowNames;
  for j=1:numel(events), if strcmp(events{j}.status,'WRITTEN'), expected{end+1}=events{j}.name; end; end
  assert(numel(unique(expected))==numel(expected)&&isequal(sort(expected(:)),sort(names(:)))&&~any(endsWith(names,{'.partial','.work.mat','.partial.zip'})),'R3:Q0Inventory','Unexpected retained/temporary file');
  assert(numel(events)==jsonAttempts+matAttempts+logAttempts&&numel(names)<=154&&sum([d.bytes])<=24*2^20-2^18);
  v=struct('json_attempts',jsonAttempts,'mat_attempts',matAttempts,'log_attempts',logAttempts,'overflow_count',numel(overflowNames),'events',{events},'retained_names',{names},'retained_count',numel(names),'retained_bytes',sum([d.bytes]),'temporary_count',0,'manifest_reserved_bytes',2^18,'stage_cap',24*2^20);
 end
 function v=snapshot(), v=fault; end
 function [values,errors,first]=collect(tasks)
  % Shared production/Q0 boundary. Exactly one independent attempt per
  % raw/account/log task, never rerun successful or failed publication.
  assert(iscell(tasks)&&numel(tasks)==3&&all(cellfun(@(x)isa(x,'function_handle'),tasks)));
  values=cell(1,3); errors=cell(1,3); first=[];
  for k=1:3
   try, values{k}=tasks{k}(); catch E
    errors{k}=struct('id',E.identifier,'message',E.message);
    if isempty(first), first=E; end
   end
  end
 end
end

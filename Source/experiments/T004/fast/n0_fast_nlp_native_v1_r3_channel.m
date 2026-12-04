function ch=n0_fast_nlp_native_v1_r3_channel(pub,stage)
% Only fatal-ledger receipt failure is caught at the callback I/O boundary.
% The frozen ledger has already latched and retains the first reason.
% Other writes fail closed; no error can reset the latch.
jsonAttempts=0; matAttempts=0; logAttempts=0;
fault=struct('present',false,'id','','message','','first',[]);
ch=struct('emit',@emit,'raw',@raw,'log',@logwrite,'fault',@snapshot,'collect',@collect);
 function id=emit(name,obj)
  try
   jsonAttempts=jsonAttempts+1; assert(jsonAttempts<=97,'R3:JSONCount','Routine JSON attempt cap (three reserved for log overflow)');
   id=n0_fast_nlp_native_v1_r3_io('json',pub,stage,name,obj);
  catch E
   if ~endsWith(name,'_fatal.json'), rethrow(E); end
   if ~fault.present
    fault=struct('present',true,'id',E.identifier,'message',E.message,'first',obj);
    % Separate bounded recovery receipt; never overwrite the first file.
    try
     jsonAttempts=jsonAttempts+1; assert(jsonAttempts<=97,'R3:JSONCount','Routine JSON attempt cap');
     n0_fast_nlp_native_v1_r3_io('json',pub,stage,[name '_publication_failure.json'],fault);
    catch W
     fprintf(2,'FATAL_PUBLICATION=%s SECONDARY=%s\n',E.identifier,W.identifier);
    end
   end
   id=[];
  end
 end
 function id=raw(name,obj), matAttempts=matAttempts+1; assert(matAttempts<=11,'R3:MATCount','Typed MAT attempt cap'); id=n0_fast_nlp_native_v1_r3_io('mat',pub,stage,name,obj); end
 function id=logwrite(name,obj), logAttempts=logAttempts+1; assert(logAttempts<=3,'R3:LogCount','Log attempt cap'); id=n0_fast_nlp_native_v1_r3_io('log',pub,stage,name,obj); end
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

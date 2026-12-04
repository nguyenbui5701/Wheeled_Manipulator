function out=n0_fast_nlp_native_v1_r3_first(emit,name,primary,context)
% Best effort independent receipt; NEVER replace the primary MException.
out=struct('primary_id',primary.identifier,'primary_message',primary.message,'written',false,'secondary_id','','secondary_message','');
try
 row=struct('id',primary.identifier,'message',primary.message,'phase',context);
 out.receipt=emit(name,row); out.written=true;
catch W
 out.secondary_id=W.identifier; out.secondary_message=W.message;
 fprintf(2,'PRIMARY=%s SECONDARY_PUBLICATION=%s\n',primary.identifier,W.identifier);
end
end

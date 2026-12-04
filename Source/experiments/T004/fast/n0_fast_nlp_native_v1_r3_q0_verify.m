function v=n0_fast_nlp_native_v1_r3_q0_verify(pub,id,source)
assert(isequaln(pub('hash',id.path),id)); v=pub('readjson',id.path);
assert(v.checks_recorded&&strcmp(v.schema,'R3_Q0_SUITE_V1')&&strcmp(v.classification,'INFRASTRUCTURE_ONLY')&&v.decoder_count==24&&v.other_count==32&&v.total_count==56&&v.actual_casadi_calls==0&&v.actual_graph_calls==0&&v.actual_optimizer_calls==0);
assert(n0_fast_nlp_native_v1_r3_decoder('verify',pub,v.decoder,source));
ids=[arrayfun(@(k)sprintf('Q0_I%02d',k),1:5,'UniformOutput',false),arrayfun(@(k)sprintf('Q0_J%02d',k),1:7,'UniformOutput',false),arrayfun(@(k)sprintf('Q0_S%02d',k),1:13,'UniformOutput',false),{'Q0_M01','Q0_M02','Q0_L01','Q0_L02','Q0_F01','Q0_F02','Q0_F03'}];
assert(isequal(cellstr(string(v.other_ids(:))),ids(:)));
rows=v.other_links; if isstruct(rows), rows=num2cell(rows); end
assert(iscell(rows)&&numel(rows)==numel(ids));
for k=1:numel(ids)
 a=rows{k}; assert(strcmpi(a.path,fullfile(fileparts(id.path),[ids{k} '_result.json']))&&isequaln(pub('hash',a.path),a));
 q=pub('readjson',a.path); assert(q.pass&&strcmp(q.id,ids{k})&&strcmp(q.classification,'SYNTHETIC_SCHEMA_FIXTURE'));
 if k<=5
  wanted='NATIVE:Inventory'; if k==1, wanted=''; end
  assert(strcmp(q.expected_error,wanted)&&strcmp(q.actual_error,wanted)); check(pub,q.raw); check(pub,q.normalized);
  raw=pub('readjson',q.raw.path); norm=pub('readjson',q.normalized.path); assert(norm.valid==(k==1));
  M=n0_fast_nlp_native_v1_r3_decoder('matrix'); A=char(M); expected={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
  inputs={A,cat(3,A,A),expected,string(expected)};
  if k<=4, assert(raw.input.complete&&isequaln(n0_fast_nlp_native_v1_r3_typed('unpack',raw.input.typed),inputs{k})); else, assert(~raw.input.complete&&strcmp(raw.input.reason,'R3:TypedBound')&&isequal(raw.input.shape(:),[40;40])); end
 elseif k<=11
  assert(strcmp(q.frozen_error,'FASTPUB:Plain')&&~isempty(q.adapter_error)&&q.destination_absent);
 elseif k==12
  assert(strcmp(q.error,'R3:JSONBound')&&q.destination_absent&&q.input_count==65536);
 elseif k<=25
  w=[true false true false false false true false false true false true false]; j=k-12;
  assert(q.input_index==j&&q.actual==w(j)&&q.expected==w(j)); check(pub,q.typed_inputs);
  x=load(q.typed_inputs.path,'payload'); assert(strcmp(x.payload.classification,'SYNTHETIC_SCHEMA_FIXTURE')&&isequal(x.payload.expected,w)&&strcmp(q.action,x.payload.actions{j}));
 elseif k==26
  check(pub,q.typed); assert(q.bit_roundtrip);
 elseif k==27
  assert(strcmp(q.error,'R3:MATBound')&&q.destination_absent&&q.input_count==130000);
 elseif k==28
  check(pub,q.log); assert(strcmp(fileread(q.log.path),sprintf('SYNTHETIC_SCHEMA_FIXTURE\n')));
 elseif k==29
  check(pub,q.overflow); x=pub('readjson',q.overflow.path); assert(strcmp(q.error,'NATIVE:TranscriptBound')&&x.bytes==2^21+1&&~x.full_transcript_published);
 elseif k==30
  check(pub,q.unchanged); assert(strcmp(q.first.primary_id,'Q0:Primary')&&strcmp(q.first.secondary_id,'FASTPUB:Exists')&&~q.first.written);
 elseif k==31
  check(pub,q.unchanged); check(pub,q.secondary); assert(q.fault.present&&strcmp(q.fault.first.reason,'Q0:Primary')&&strcmp(q.fault.id,'FASTPUB:Exists'));
 elseif k==32
  check(pub,q.raw_unchanged); check(pub,q.account); check(pub,q.log); assert(q.no_retry&&strcmp(q.first_error,q.raw_error.id)&&strcmp(q.first_error,'R3:MATExists')&&strcmp(fileread(q.log.path),'SYNTHETIC_SCHEMA_FIXTURE'));
 end
end
end
function check(pub,id), assert(isequaln(pub('hash',id.path),id)); end

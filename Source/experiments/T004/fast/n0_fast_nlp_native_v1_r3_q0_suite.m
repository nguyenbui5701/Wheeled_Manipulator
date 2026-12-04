function out=n0_fast_nlp_native_v1_r3_q0_suite(pub,ch,source)
% PURE MATLAB infrastructure only. All non-decoder payloads are explicitly
% synthetic schema fixtures, never native solver outputs or scientific data.
stage=ch.stage; emit=ch.emit; raw=ch.raw; logwrite=ch.log;
decoder=n0_fast_nlp_native_v1_r3_decoder('run',emit,source);
assert(n0_fast_nlp_native_v1_r3_decoder('verify',pub,decoder,source));
expected={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
M=n0_fast_nlp_native_v1_r3_decoder('matrix'); A=char(M);
ids={}; links={};
inputs={A,cat(3,A,A),expected,string(expected),repmat('x',40,40)};
for k=1:5
 prefix=sprintf('Q0_I%02d',k); x=inputs{k}; got='';
 try, n0_fast_nlp_native_v1_r3_schema('inventory',x,expected,emit,prefix); catch E, got=E.identifier; end
 want='NATIVE:Inventory'; if k==1, want=''; end
 assert(strcmp(got,want)); rp=fullfile(stage,[prefix '_inventory_raw.json']); np=fullfile(stage,[prefix '_inventory_normalized.json']);
 v=pub('readjson',rp); normv=pub('readjson',np); assert(normv.valid==(k==1));
 if k<=4, assert(v.input.complete&&isequaln(n0_fast_nlp_native_v1_r3_typed('unpack',v.input.typed),x)); else, assert(~v.input.complete&&strcmp(v.input.reason,'R3:TypedBound')&&isequal(v.input.shape(:),[40;40])); end
 record(prefix,struct('expected_error',want,'actual_error',got,'raw',pub('hash',rp),'normalized',pub('hash',np)));
end
% Negative publisher payloads: frozen plain() is the authority; the same
% production I/O boundary must also reject without creating a target.
bad={zeros(2,2,2),NaN,1+2i,sparse(1),uint64(2^53),string(missing)};
for k=1:6
 prefix=sprintf('Q0_J%02d',k); x=bad{k}; f=[prefix '_bad.json']; g=[prefix '_pub_bad.json'];
 p=reject(@()ch.frozen(g,x)); q=reject(@()emit(f,x));
 assert(strcmp(p,'FASTPUB:Plain')&&~isempty(q)&&~isfile(fullfile(stage,f))&&~isfile(fullfile(stage,g))&&~isfile(fullfile(stage,[f '.partial']))&&~isfile(fullfile(stage,[g '.partial'])));
 record(prefix,struct('frozen_error',p,'adapter_error',q,'destination_absent',true,'input_class',class(x),'input_shape',size(x)));
end
prefix='Q0_J07'; x=repmat('x',1,65536); q=reject(@()emit([prefix '_overflow.json'],x)); assert(strcmp(q,'R3:JSONBound')&&~isfile(fullfile(stage,[prefix '_overflow.json']))); record(prefix,struct('error',q,'input_count',numel(x),'destination_absent',true));
% Typed native schema analogues are deliberately not solver results.
row=struct('requested','nlp_f','name','nlp_f','type','CallbackInternal','n_in',2,'n_out',1,'expected_n_in',2,'expected_n_out',1,'input',{{struct('exact',true),struct('exact',true)}},'output',{{struct('exact',true)}});
badrow=row; badrow.type='MXFunction';
stats=struct();
for j=1:5, stats.(['n_call_' expected{j}])=1; stats.(['t_wall_' expected{j}])=.001; stats.(['t_proc_' expected{j}])=.001; end
missingStats=rmfield(stats,'t_proc_nlp_f'); fraction=stats; fraction.n_call_nlp_f=0.5; extra=stats; extra.n_call_nlp_unknown=1;
ret=struct('x',[0;1],'f',2,'g',0,'lam_x',[0;0],'lam_g',2); missingRet=rmfield(ret,'g'); nonfinite=ret; nonfinite.f=NaN;
ledger=struct('T',[1 1 1 1 1],'A',[1 1 1 1 1],'R',zeros(1,5),'success',[1 1 1 1 1],'failed',zeros(1,5)); badLedger=ledger; badLedger.R(1)=1;
terminal=struct('status','SYNTHETIC_SCHEMA_FIXTURE','cleanup_pass',true,'post_identity_pass',true,'retry_count',0); badTerminal=terminal; badTerminal.retry_count=1;
actions={'registration','registration','stats','stats','stats','stats','return','return','return','ledger','ledger','terminal','terminal'};
vals={row,badrow,stats,missingStats,fraction,extra,ret,missingRet,nonfinite,ledger,badLedger,terminal,badTerminal};
want=[true false true false false false true false false true false true false];
sid=raw('Q0_schema_inputs.mat',struct('classification','SYNTHETIC_SCHEMA_FIXTURE','actions',{actions},'inputs',{vals},'expected',want));
for k=1:13
 if strcmp(actions{k},'return'), got=n0_fast_nlp_native_v1_r3_schema(actions{k},vals{k},2,1); else, got=n0_fast_nlp_native_v1_r3_schema(actions{k},vals{k}); end
 assert(islogical(got)&&isscalar(got)&&got==want(k)); record(sprintf('Q0_S%02d',k),struct('action',actions{k},'expected',want(k),'actual',got,'input_index',k,'typed_inputs',sid));
end
v=struct('classification','SYNTHETIC_SCHEMA_FIXTURE','D22',cat(3,A,A),'uint16',M,'string',string(expected),'cell',{expected},'numeric',[NaN Inf -Inf -0.0]);
id=raw('Q0_M01_typed.mat',v); w=load(id.path,'payload'); assert(isequaln(w.payload,v)&&isequal(typecast(w.payload.numeric,'uint64'),typecast(v.numeric,'uint64'))); record('Q0_M01',struct('typed',id,'bit_roundtrip',true));
x=zeros(1,130000); q=reject(@()raw('Q0_M02_overflow.mat',x)); assert(strcmp(q,'R3:MATBound')&&~isfile(fullfile(stage,'Q0_M02_overflow.mat'))&&~isfile(fullfile(stage,'Q0_M02_overflow.mat.work.mat'))); record('Q0_M02',struct('error',q,'destination_absent',true,'input_count',numel(x)));
id=logwrite('Q0_L01.log',sprintf('SYNTHETIC_SCHEMA_FIXTURE\n')); assert(strcmp(fileread(id.path),sprintf('SYNTHETIC_SCHEMA_FIXTURE\n'))); record('Q0_L01',struct('log',id));
x=repmat('x',1,2^21+1); q=reject(@()logwrite('Q0_L02.log',x)); assert(strcmp(q,'NATIVE:TranscriptBound')&&~isfile(fullfile(stage,'Q0_L02.log'))); ov=pub('readjson',fullfile(stage,'Q0_L02.log_overflow.json')); assert(ov.bytes==2^21+1&&~ov.full_transcript_published); record('Q0_L02',struct('error',q,'overflow',pub('hash',fullfile(stage,'Q0_L02.log_overflow.json'))));
% Deterministic secondary writer failure: existing new Q0 fixture only.
id=emit('Q0_F01_existing.json',struct('classification','SYNTHETIC_SCHEMA_FIXTURE')); first=MException('Q0:Primary','Primary synthetic fault');
f=n0_fast_nlp_native_v1_r3_first(emit,'Q0_F01_existing.json',first,'SYNTHETIC_SCHEMA_FIXTURE');
assert(strcmp(f.primary_id,'Q0:Primary')&&strcmp(f.secondary_id,'FASTPUB:Exists')&&~f.written&&isequaln(pub('hash',id.path),id)); record('Q0_F01',struct('first',f,'unchanged',id));
id=emit('Q0_F02_fatal.json',struct('classification','SYNTHETIC_SCHEMA_FIXTURE'));
first=struct('reason','Q0:Primary','oracle',1,'T',[1 0 0 0 0],'A',[1 0 0 0 0],'R',zeros(1,5),'success',zeros(1,5),'failed',[1 0 0 0 0]);
z=ch.emit('Q0_F02_fatal.json',first); fault=ch.fault(); assert(isempty(z)&&fault.present&&strcmp(fault.first.reason,'Q0:Primary')&&strcmp(fault.id,'FASTPUB:Exists')&&isequaln(pub('hash',id.path),id)); record('Q0_F02',struct('fault',fault,'unchanged',id,'secondary',pub('hash',fullfile(stage,'Q0_F02_fatal.json_publication_failure.json'))));
% Exercise the exact production three-way independent publication helper:
% raw failure must not stop account/log, and first error is retained.
sentinel=raw('Q0_F03_raw.mat',struct('classification','SYNTHETIC_SCHEMA_FIXTURE'));
[values,errors,first]=ch.collect({@()raw('Q0_F03_raw.mat',struct('replacement_forbidden',true)),@()emit('Q0_F03_account.json',struct('classification','SYNTHETIC_SCHEMA_FIXTURE','not_solver_account',true)),@()logwrite('Q0_F03.log','SYNTHETIC_SCHEMA_FIXTURE')});
assert(~isempty(first)&&strcmp(first.identifier,'R3:MATExists')&&strcmp(first.identifier,errors{1}.id)&&isempty(values{1})&&isempty(errors{2})&&isempty(errors{3})&&isequaln(pub('hash',sentinel.path),sentinel)&&isequaln(pub('hash',values{2}.path),values{2})&&isequaln(pub('hash',values{3}.path),values{3}));
record('Q0_F03',struct('first_error',first.identifier,'raw_error',errors{1},'raw_unchanged',sentinel,'account',values{2},'log',values{3},'no_retry',true));
% Seven focused additions (all original56 still unexecuted).
% Full production typed registration, not a native registration claim.
for k=1:2
 id=sprintf('Q0_R%02d',k); spec=n0_fast_nlp_native_v1_r3_q0_verify('recipe',id,[]);
 row=spec.payload; link=n0_fast_nlp_native_v1_r3_schema('publish',emit,[id '_registration.json'],row);
 read=pub('readjson',link.path); got=n0_fast_nlp_native_v1_r3_schema('registration_readback',read);
 assert(got==spec.expected); record(id,struct('registration',link,'actual',got,'expected',spec.expected));
end
% Full production account+diagnostic payloads linked to bit-exact MAT.
% All use synthetic already-latched reason, never a native solver or callback.
log=logwrite('Q0_projection.log',sprintf('SYNTHETIC_SCHEMA_FIXTURE\nError in NATIVE:FixtureTrial\n'));
for k=1:7
 id=sprintf('Q0_P%02d',k); spec=n0_fast_nlp_native_v1_r3_q0_verify('recipe',id,[]);
 p=spec.payload; p.projection.gate=n0_fast_nlp_native_v1_r3_schema('projection',p.stats,p.projection);
 % Deterministic synthetic adapter supplies full snapshots to the SAME
 % production reconcile helper. It records the sole allowed latch.
 [a,latches]=fixtureAccount(p);
 assert(a.ok==spec.account.eligible&&latches==double(k==7));
 a=a.account;
 aId=n0_fast_nlp_native_v1_r3_schema('publish',emit,[id '_account.json'],a);
 av=pub('readjson',aId.path); assert(n0_fast_nlp_native_v1_r3_schema('account_readback',av,p.stats,p.ledger));
 rawId=raw([id '_return.mat'],p);
 observed=n0_fast_nlp_native_v1_r3_schema('diagnostic',fileread(log.path),p.warning,p.warning_id,a.ledger,p.diagnostic_prefix); assert(isequaln(observed,spec.diagnostic));
 d=struct('diagnostic',observed,'projection',p.projection.gate,'raw',rawId,'account',aId,'log',log);
 dId=n0_fast_nlp_native_v1_r3_schema('publish',emit,[id '_diagnostics.json'],d);
 actual=n0_fast_nlp_native_v1_r3_schema('projection_readback',pub,rawId,aId,log,dId);
 assert(actual==spec.expected&&p.projection.gate.pass==spec.projection_expected);
 % Mutations are subchecks of affected fixtures, no additional writer.
 mutations=[];
 if k==1||k==6
  bad=av; bad.ledger.elapsed_s=1; backwards=~n0_fast_nlp_native_v1_r3_schema('account_readback',bad,p.stats,p.ledger);
  bad=av; bad.ledger.T(2)=2; bad.ledger.A(2)=2; bad.ledger.success(2)=2; stable=~n0_fast_nlp_native_v1_r3_schema('account_readback',bad,p.stats,p.ledger);
  bad=av; if k==1, bad.ledger.first.oracle=2; else, bad.ledger.fatal=true; bad.ledger.reason='Q0:MutatedFatal'; bad.ledger.eligible=false; bad.ledger.first=struct('reason',bad.ledger.reason,'oracle',0,'T',bad.ledger.T,'A',bad.ledger.A,'R',bad.ledger.R,'success',bad.ledger.success,'failed',bad.ledger.failed); end
  fatal=~n0_fast_nlp_native_v1_r3_schema('account_readback',bad,p.stats,p.ledger);
  mutations=struct('backwards_rejected',backwards,'stable_rejected',stable,'fatal_rejected',fatal); assert(backwards&&stable&&fatal);
 end
 record(id,struct('raw',rawId,'account',aId,'diagnostic',dId,'log',log,'expected',spec.expected,'actual',actual,'reconcile_latches',latches,'mutations',mutations));
end
% Two evidence-only session pairs; no session capture/API or R1 replay.
for k=1:2
 id=sprintf('Q0_E%02d',k); spec=n0_fast_nlp_native_v1_r3_q0_verify('recipe',id,[]);
 actual=n0_fast_nlp_native_v1_r3_q0_gate('session_pair',pub,jsondecode(jsonencode(spec.a)),jsondecode(jsonencode(spec.b)));
 assert(actual==spec.expected);
 record(id,struct('a',spec.a,'b',spec.b,'actual',actual,'expected',spec.expected));
end
assert(numel(ids)==43&&numel(unique(ids))==43);
out=struct('schema','R3_Q0_SUITE_V1','classification','INFRASTRUCTURE_ONLY','decoder',decoder,'decoder_count',24,'other_ids',{ids},'other_links',{links},'other_count',43,'total_count',67,'actual_casadi_calls',0,'actual_graph_calls',0,'actual_optimizer_calls',0,'checks_recorded',true);
out.receipt=emit('Q0_SUITE.json',out);
n0_fast_nlp_native_v1_r3_q0_verify(pub,out.receipt,source);
 function record(id,row)
  row.classification='SYNTHETIC_SCHEMA_FIXTURE'; row.id=id; row.pass=true;
  link=emit([id '_result.json'],row);
  v=pub('readjson',link.path); assert(v.pass&&strcmp(v.id,id)&&strcmp(v.classification,'SYNTHETIC_SCHEMA_FIXTURE')&&isequaln(pub('hash',link.path),link));
  ids{end+1}=id; links{end+1}=link;
 end
end
function id=reject(fn)
id=''; try, fn(); catch E, id=E.identifier; end
end

function [a,latches]=fixtureAccount(p)
% Synthetic deterministic clock samples ONLY for infrastructure fixtures.
% Frozen reconcile invokes snapshot and, if needed, latch. No live guard,
% oracle, native solver or historical fixture is executed.
v=p.ledger; v.elapsed_s=1.75; latches=0;
L=struct('snapshot',@snapshot,'fatal',v.fatal,'latch',@latch);
a=n0_fast_nlp_native_v1_r3_schema('reconcile',L,p.stats,p.ledger);
 function x=snapshot(), x=v; end
 function latch(reason,oracle)
  assert(~v.fatal&&latches==0&&strcmp(reason,'ACCOUNTING_OR_NATIVE_STATUS_HOLD')&&oracle==0);
  latches=latches+1; v.fatal=true; v.reason=reason; v.eligible=false; v.elapsed_s=2;
  v.first=struct('reason',reason,'oracle',oracle,'T',v.T,'A',v.A,'R',v.R,'success',v.success,'failed',v.failed);
 end
end

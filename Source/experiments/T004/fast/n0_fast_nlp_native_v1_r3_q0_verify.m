function v=n0_fast_nlp_native_v1_r3_q0_verify(pub,id,source)
if ischar(pub)&&strcmp(pub,'recipe'), v=recipe(id); return; end
assert(isequaln(pub('hash',id.path),id)); v=pub('readjson',id.path);
assert(v.checks_recorded&&strcmp(v.schema,'R3_Q0_SUITE_V1')&&strcmp(v.classification,'INFRASTRUCTURE_ONLY')&&v.decoder_count==24&&v.other_count==43&&v.total_count==67&&v.actual_casadi_calls==0&&v.actual_graph_calls==0&&v.actual_optimizer_calls==0);
assert(n0_fast_nlp_native_v1_r3_decoder('verify',pub,v.decoder,source));
ids=[arrayfun(@(k)sprintf('Q0_I%02d',k),1:5,'UniformOutput',false),arrayfun(@(k)sprintf('Q0_J%02d',k),1:7,'UniformOutput',false),arrayfun(@(k)sprintf('Q0_S%02d',k),1:13,'UniformOutput',false),{'Q0_M01','Q0_M02','Q0_L01','Q0_L02','Q0_F01','Q0_F02','Q0_F03','Q0_R01','Q0_R02','Q0_P01','Q0_P02','Q0_P03','Q0_P04','Q0_P05','Q0_P06','Q0_P07','Q0_E01','Q0_E02'}];
assert(isequal(cellstr(string(v.other_ids(:))),ids(:)));
rows=v.other_links; if isstruct(rows), rows=num2cell(rows); end
assert(iscell(rows)&&numel(rows)==numel(ids));
for k=1:numel(ids)
 a=rows{k}; assert(strcmpi(a.path,fullfile(fileparts(id.path),[ids{k} '_result.json']))&&isequaln(pub('hash',a.path),a));
 q=pub('readjson',a.path); assert(q.pass&&strcmp(q.id,ids{k})&&strcmp(q.classification,'SYNTHETIC_SCHEMA_FIXTURE'));
 if k<=5
  wanted='NATIVE:Inventory'; if k==1, wanted=''; end
  assert(strcmp(q.expected_error,wanted)&&strcmp(q.actual_error,wanted)); check(pub,q.raw); check(pub,q.normalized);
  assert(strcmpi(q.raw.path,fullfile(fileparts(id.path),[ids{k} '_inventory_raw.json']))&&strcmpi(q.normalized.path,fullfile(fileparts(id.path),[ids{k} '_inventory_normalized.json'])));
  raw=pub('readjson',q.raw.path); norm=pub('readjson',q.normalized.path); assert(norm.valid==(k==1)&&norm.supported==(k==1)&&strcmp(raw.schema,'R3_INVENTORY_V1')); expectedReceipt=[1 22 20 19 21]; assert(isequaln(norm,n0_fast_nlp_native_v1_r3_decoder('expected',expectedReceipt(k))));
  M=n0_fast_nlp_native_v1_r3_decoder('matrix'); A=char(M); expected={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
  inputs={A,cat(3,A,A),expected,string(expected)};
  if k<=4, assert(raw.input.complete&&n0_fast_nlp_native_v1_r3_typed('exact',{n0_fast_nlp_native_v1_r3_typed('unpack',raw.input.typed),inputs{k}})); else, assert(~raw.input.complete&&strcmp(raw.input.reason,'R3:TypedBound')&&isequal(raw.input.shape(:),[40;40])); end
 elseif k<=11
  assert(strcmp(q.frozen_error,'FASTPUB:Plain')&&~isempty(q.adapter_error)&&q.destination_absent);
  bad={zeros(2,2,2),NaN,1+2i,sparse(1),uint64(2^53),string(missing)}; b=bad{k-5};
  assert(strcmp(q.input_class,class(b))&&isequal(q.input_shape(:),reshape(size(b),[],1)));
  absent(fileparts(id.path),[ids{k} '_bad.json']); absent(fileparts(id.path),[ids{k} '_pub_bad.json']);
 elseif k==12
  assert(strcmp(q.error,'R3:JSONBound')&&q.destination_absent&&q.input_count==65536); absent(fileparts(id.path),'Q0_J07_overflow.json');
 elseif k<=25
  w=[true false true false false false true false false true false true false]; j=k-12;
  assert(q.input_index==j&&q.actual==w(j)&&q.expected==w(j)); check(pub,q.typed_inputs);
  x=load(q.typed_inputs.path,'payload'); expected=recipe('S'); assert(strcmpi(q.typed_inputs.path,fullfile(fileparts(id.path),'Q0_schema_inputs.mat'))&&n0_fast_nlp_native_v1_r3_typed('exact',{x.payload,expected})&&strcmp(q.action,expected.actions{j}));
 elseif k==26
  check(pub,q.typed); x=load(q.typed.path,'payload'); expected=recipe('M'); assert(strcmpi(q.typed.path,fullfile(fileparts(id.path),'Q0_M01_typed.mat'))&&q.bit_roundtrip&&n0_fast_nlp_native_v1_r3_typed('exact',{x.payload,expected})&&isequal(typecast(x.payload.numeric,'uint64'),typecast(expected.numeric,'uint64')));
 elseif k==27
  assert(strcmp(q.error,'R3:MATBound')&&q.destination_absent&&q.input_count==130000); absent(fileparts(id.path),'Q0_M02_overflow.mat'); assert(~isfile(fullfile(fileparts(id.path),'Q0_M02_overflow.mat.work.mat')));
 elseif k==28
  check(pub,q.log); assert(strcmpi(q.log.path,fullfile(fileparts(id.path),'Q0_L01.log'))&&strcmp(fileread(q.log.path),sprintf('SYNTHETIC_SCHEMA_FIXTURE\n')));
 elseif k==29
  check(pub,q.overflow); assert(strcmpi(q.overflow.path,fullfile(fileparts(id.path),'Q0_L02.log_overflow.json'))); x=pub('readjson',q.overflow.path); assert(strcmp(q.error,'NATIVE:TranscriptBound')&&x.bytes==2^21+1&&~x.full_transcript_published&&strcmp(x.status,'HOLD')&&strcmp(x.sha256,digest(repmat(uint8(120),1,2^21+1)))); absent(fileparts(id.path),'Q0_L02.log');
 elseif k==30
  check(pub,q.unchanged); assert(strcmpi(q.unchanged.path,fullfile(fileparts(id.path),'Q0_F01_existing.json'))); assert(strcmp(q.first.primary_id,'Q0:Primary')&&strcmp(q.first.primary_message,'Primary synthetic fault')&&strcmp(q.first.secondary_id,'FASTPUB:Exists')&&~isempty(q.first.secondary_message)&&~q.first.written); sentinel(pub,q.unchanged);
 elseif k==31
  check(pub,q.unchanged); check(pub,q.secondary); assert(strcmpi(q.unchanged.path,fullfile(fileparts(id.path),'Q0_F02_fatal.json'))&&strcmpi(q.secondary.path,fullfile(fileparts(id.path),'Q0_F02_fatal.json_publication_failure.json'))); assert(q.fault.present&&strcmp(q.fault.first.reason,'Q0:Primary')&&strcmp(q.fault.id,'FASTPUB:Exists')&&isequaln(pub('readjson',q.secondary.path),q.fault)); sentinel(pub,q.unchanged); z=q.fault.first; assert(z.oracle==1&&isequal(z.T(:),[1;0;0;0;0])&&isequal(z.A(:),z.T(:))&&isequal(z.failed(:),z.T(:))&&all(z.R(:)==0)&&all(z.success(:)==0));
 elseif k==32
  check(pub,q.raw_unchanged); check(pub,q.account); check(pub,q.log); assert(strcmpi(q.raw_unchanged.path,fullfile(fileparts(id.path),'Q0_F03_raw.mat'))&&strcmpi(q.account.path,fullfile(fileparts(id.path),'Q0_F03_account.json'))&&strcmpi(q.log.path,fullfile(fileparts(id.path),'Q0_F03.log'))); assert(q.no_retry&&strcmp(q.first_error,q.raw_error.id)&&strcmp(q.first_error,'R3:MATExists')&&strcmp(fileread(q.log.path),'SYNTHETIC_SCHEMA_FIXTURE'));
  x=load(q.raw_unchanged.path,'payload'); assert(n0_fast_nlp_native_v1_r3_typed('exact',{x.payload,struct('classification','SYNTHETIC_SCHEMA_FIXTURE')}));
  a=pub('readjson',q.account.path); assert(isequaln(a,struct('classification','SYNTHETIC_SCHEMA_FIXTURE','not_solver_account',true)));
 elseif k<=34
  spec=recipe(ids{k}); check(pub,q.registration); assert(strcmpi(q.registration.path,fullfile(fileparts(id.path),[ids{k} '_registration.json']))&&q.expected==spec.expected&&q.actual==spec.expected);
  assert(isequaln(pub('readjson',q.registration.path),jsondecode(jsonencode(spec.payload))));
 elseif k<=41
  spec=recipe(ids{k}); check(pub,q.raw); check(pub,q.account); check(pub,q.log); check(pub,q.diagnostic);
  assert(strcmpi(q.raw.path,fullfile(fileparts(id.path),[ids{k} '_return.mat']))&&strcmpi(q.account.path,fullfile(fileparts(id.path),[ids{k} '_account.json']))&&strcmpi(q.diagnostic.path,fullfile(fileparts(id.path),[ids{k} '_diagnostics.json']))&&strcmpi(q.log.path,fullfile(fileparts(id.path),'Q0_projection.log')));
  x=load(q.raw.path,'payload'); p=x.payload; g=p.projection.gate; p.projection=rmfield(p.projection,'gate');
  assert(n0_fast_nlp_native_v1_r3_typed('exact',{p,spec.payload})&&q.expected==spec.expected&&q.actual==spec.expected&&g.pass==spec.projection_expected);
  % Independent frozen expectations, not reexecution of fixture predicates.
  assert(g.native_read==spec.payload.projection.native_read&&g.forwarded_read==spec.payload.projection.forwarded_read&&g.reported_equal==spec.payload.projection.equal&&g.exact_equal==spec.projection_expected&&g.native_schema==(k~=38)&&g.forwarded_schema==any(k==[35 36 38 40 41])&&g.native_error.present==~isempty(spec.payload.projection.native_error)&&g.forwarded_error.present==~isempty(spec.payload.projection.forwarded_error)&&~g.equality_error.present&&~g.comparison_error.present);
  a=pub('readjson',q.account.path); expectedAccount=spec.account;
  assert(isequaln(a,jsondecode(jsonencode(expectedAccount)))&&q.reconcile_latches==double(k==41)&&a.ledger.elapsed_s>p.ledger.elapsed_s);
  if any(k==[35 40]), assert(isequaln(q.mutations,struct('backwards_rejected',true,'stable_rejected',true,'fatal_rejected',true))); else, assert(isempty(q.mutations)); end
  d=pub('readjson',q.diagnostic.path); expectedDiagnostic=struct('diagnostic',spec.diagnostic,'projection',g,'raw',q.raw,'account',q.account,'log',q.log);
  assert(isequaln(d,jsondecode(jsonencode(expectedDiagnostic)))&&strcmp(fileread(q.log.path),sprintf('SYNTHETIC_SCHEMA_FIXTURE\nError in NATIVE:FixtureTrial\n')));
  if g.forwarded_error.present, assert(strcmp(g.forwarded_error.id,'Q0:Forwarded')&&strcmp(g.forwarded_error.message,'Synthetic forwarded read failure')); end
  if g.native_error.present, assert(strcmp(g.native_error.id,'Q0:Native')&&strcmp(g.native_error.message,'Synthetic native read failure')); end
 else
  spec=recipe(ids{k}); assert(q.actual==spec.expected&&q.expected==spec.expected&&isequaln(q.a,jsondecode(jsonencode(spec.a)))&&isequaln(q.b,jsondecode(jsonencode(spec.b))));
 end
end
end
function check(pub,id), assert(isequaln(pub('hash',id.path),id)); end
function absent(folder,name)
assert(~isfile(fullfile(folder,name))&&~isfolder(fullfile(folder,name))&&~isfile(fullfile(folder,[name '.partial'])));
end
function sentinel(pub,id)
assert(isequaln(pub('readjson',id.path),struct('classification','SYNTHETIC_SCHEMA_FIXTURE')));
end
function h=digest(b)
md=java.security.MessageDigest.getInstance('SHA-256'); md.update(typecast(b(:),'int8')); h=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[]));
end
function x=recipe(id)
% Deterministic expected fixture inputs. No CasADi/API, no solver results.
names={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
M=n0_fast_nlp_native_v1_r3_decoder('matrix'); A=char(M);
stats=struct(); for k=1:5, stats.(['n_call_' names{k}])=1; stats.(['t_wall_' names{k}])=.001; stats.(['t_proc_' names{k}])=.001; end
switch id
 case 'M'
  x=struct('classification','SYNTHETIC_SCHEMA_FIXTURE','D22',cat(3,A,A),'uint16',M,'string',string(names),'cell',{names},'numeric',[NaN Inf -Inf -0.0]);
 case 'S'
  row=struct('requested','nlp_f','name','nlp_f','type','CallbackInternal','n_in',2,'n_out',1,'expected_n_in',2,'expected_n_out',1,'input',{{struct('exact',true),struct('exact',true)}},'output',{{struct('exact',true)}});
  badrow=row; badrow.type='MXFunction'; missingStats=rmfield(stats,'t_proc_nlp_f'); fraction=stats; fraction.n_call_nlp_f=.5; extra=stats; extra.n_call_nlp_unknown=1;
  ret=struct('x',[0;1],'f',2,'g',0,'lam_x',[0;0],'lam_g',2); missingRet=rmfield(ret,'g'); nonfinite=ret; nonfinite.f=NaN;
  ledger=struct('T',ones(1,5),'A',ones(1,5),'R',zeros(1,5),'success',ones(1,5),'failed',zeros(1,5)); badLedger=ledger; badLedger.R(1)=1;
  term=struct('status','SYNTHETIC_SCHEMA_FIXTURE','cleanup_pass',true,'post_identity_pass',true,'retry_count',0); badTerm=term; badTerm.retry_count=1;
  actions={'registration','registration','stats','stats','stats','stats','return','return','return','ledger','ledger','terminal','terminal'};
  vals={row,badrow,stats,missingStats,fraction,extra,ret,missingRet,nonfinite,ledger,badLedger,term,badTerm};
  x=struct('classification','SYNTHETIC_SCHEMA_FIXTURE','actions',{actions},'inputs',{vals},'expected',[true false true false false false true false false true false true false]);
 case {'Q0_R01','Q0_R02'}
  d=@(v)n0_fast_nlp_native_v1_r3_typed('diagnostic',v);
  row=struct('requested','nlp_f','name','nlp_f','type','CallbackInternal','n_in',2,'n_out',1,'expected_n_in',2,'expected_n_out',1,'input',{{}},'output',{{}},'pass',true,'raw_name',d('nlp_f'),'raw_type',d('CallbackInternal'),'raw_arity',{{d(2),d(1),d(2),d(1)}});
  for j=1:3
   n={'x','p','f'}; dims={[2 1],[1 1],[1 1]}; q=struct('name',n{j},'expected_name',n{j},'size',dims{j},'nnz',prod(dims{j}),'exact',true,'raw_name',d(n{j}),'raw_expected',d(n{j}),'raw_equal',d(true),'raw_dims',d(dims{j}),'raw_nnz',d(prod(dims{j})));
   if j<3, row.input{j}=q; else, row.output{1}=q; end
  end
  if strcmp(id,'Q0_R02'), row.input{1}.raw_name=d(string('x')); row.pass=false; end
  x=struct('payload',row,'expected',strcmp(id,'Q0_R01'));
 case {'Q0_E01','Q0_E02'}
  % Full capture schema, evidence-only: two verified absence representations.
  a=struct('path','SYNTHETIC_PATH','cwd','SYNTHETIC_CWD','handles',[],'warning','','warning_id','','diary','off','resolutions',{{}},'absent',true,'inmem_m',{{}},'inmem_mex',{{}},'inmem_class',{{}},'residency_paths_valid',true,'capture_warning_unchanged',true,'unload_verified',false);
  names={'casadi.Function','casadi.Callback','casadi.MX','casadi.DM','casadi.Sparsity','casadi.nlpsol','casadi.has_nlpsol','casadi.CasadiMeta','casadiMEX'};
  for j=1:9, a.resolutions{j}=struct('name',names{j},'which_class','char','which_size',[0 0],'which_raw','','all_class','char','all_size',[0 0],'all_raw','','physical_paths',{{}},'absent',true); end
  b=a; b.resolutions{1}.which_raw='Not on MATLAB path'; b.resolutions{1}.which_size=size(b.resolutions{1}.which_raw);
  if strcmp(id,'Q0_E02'), b.cwd='SYNTHETIC_CHANGED_CWD'; end
  x=struct('a',a,'b',b,'expected',strcmp(id,'Q0_E01'));
 otherwise
  assert(any(strcmp(id,{'Q0_P01','Q0_P02','Q0_P03','Q0_P04','Q0_P05','Q0_P06','Q0_P07'})));
  k=str2double(id(end)); stats.success=false; stats.return_status='SYNTHETIC_SCHEMA_FIXTURE'; stats.iter_count=1; stats.iterations=struct('obj',[2;1]);
  L=struct('T',ones(1,5),'A',ones(1,5),'R',zeros(1,5),'success',[0 1 1 1 1],'failed',[1 0 0 0 0],'fatal',true,'reason','NATIVE:FixtureTrial','first',[],'started',true,'elapsed_s',1.25,'reconciled',true,'eligible',false);
  L.first=struct('reason',L.reason,'oracle',1,'T',[1 0 0 0 0],'A',[1 0 0 0 0],'R',zeros(1,5),'success',zeros(1,5),'failed',[1 0 0 0 0]);
  if k>=6, L.fatal=false; L.reason=''; L.first=[]; L.success=ones(1,5); L.failed=zeros(1,5); L.eligible=true; end
  if k==7, stats.n_call_nlp_f=2; end
  p=struct('native_read',true,'forwarded_read',true,'equal',true,'native_error',[],'forwarded_error',[],'equality_error',[],'forwarded',stats);
  err=@(name,msg)struct('id',name,'message',msg,'report',msg,'stack',struct('file',{},'name',{},'line',{}));
  if k==2, p.forwarded.t_wall_nlp_f=.002; p.equal=false;
  elseif k==3, p.forwarded_read=false; p.equal=false; p.forwarded=struct(); p.forwarded_error=err('Q0:Forwarded','Synthetic forwarded read failure');
  elseif k==4, p.native_read=false; p.equal=false; stats=struct(); p.native_error=err('Q0:Native','Synthetic native read failure');
  elseif k==5, p.forwarded=rmfield(p.forwarded,'t_proc_nlp_f'); p.equal=false;
  end
  known=k~=4; n=double(known)*ones(1,5); t=.001*n; post=L; post.elapsed_s=1.75; transition='UNCHANGED';
  if k==7
   n(1)=2; post.fatal=true; post.reason='ACCOUNTING_OR_NATIVE_STATUS_HOLD'; post.eligible=false; post.elapsed_s=2;
   post.first=struct('reason',post.reason,'oracle',0,'T',L.T,'A',L.A,'R',L.R,'success',L.success,'failed',L.failed); transition='RECONCILE_HOLD';
  end
  account=struct('ledger',post,'stats_known',known,'fields_present',repmat(known,5,3),'native_calls',n,'native_wall_s',t,'native_cpu_s',t,'unexpected_paths',{{}},'counts_match',known&&k~=7,'eligible',k==6,'ledger_phase','POST_RECONCILE','transition',transition);
  diagnostic=struct('controlled_fault',k<=5,'diagnostic_lines',1,'known_fault_lines',double(k<=5),'unclassified_lines',double(k>=6),'unclassified_warning_lines',0,'requires_sa_warning_disposition',false,'warning','','warning_id','','policy_changed',false);
  x=struct('payload',struct('classification','SYNTHETIC_SCHEMA_FIXTURE','stats',stats,'projection',p,'ledger',L,'ledger_phase','POST_CALL_PRE_RECONCILE','diagnostic_prefix','fixture_native_1','warning','','warning_id',''),'expected',any(k==[1 6]),'projection_expected',any(k==[1 6 7]),'account',account,'diagnostic',diagnostic);
end
end

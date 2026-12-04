function result=n0_fast_nlp_native_v1_r3_invoke(solver,owners,ledger,z,p,lb,ub,lbg,ubg,emit,raw,logwrite,prefix,channel)
% One actual invocation; no retries. Native transcript is captured before
% publication (no unbounded native writes into the evidence diary).
% CasADi 3.7.2 leaves lam_p NaN when calc_lam_p=false. Request only the
% five approved numerical outputs through ONE non-inlined MX call node.
% Native stats are forwarded by MXFunction::get_stats to dep.stats(1).
inNames={'x0','p','lbx','ubx','lbg','ubg','lam_x0','lam_g0'};
outNames={'x','f','g','lam_x','lam_g','lam_p'};
ni=solver.n_in(); no=solver.n_out();
assert(isnumeric(ni)&&isscalar(ni)&&ni==8&&isnumeric(no)&&isscalar(no)&&no==6);
namesIn=cell(1,8); namesOut=cell(1,6); rawIn=cell(1,8); rawOut=cell(1,6); namesOK=true;
for k=1:8
 x=solver.name_in(k-1); rawIn{k}=n0_fast_nlp_native_v1_r3_typed('diagnostic',x);
 namesOK=namesOK&&ischar(x)&&isrow(x)&&strcmp(x,inNames{k}); if ischar(x)&&isrow(x), namesIn{k}=x; else, namesIn{k}=''; end
end
for k=1:6
 x=solver.name_out(k-1); rawOut{k}=n0_fast_nlp_native_v1_r3_typed('diagnostic',x);
 namesOK=namesOK&&ischar(x)&&isrow(x)&&strcmp(x,outNames{k}); if ischar(x)&&isrow(x), namesOut{k}=x; else, namesOut{k}=''; end
end
row=struct('names_in',{namesIn},'names_out',{namesOut},'raw_in',{rawIn},'raw_out',{rawOut},'pass',namesOK);
if ~namesOK
 primary=MException('NATIVE:ProjectionNames','Unexpected scalar name binding');
 try, emit([prefix '_projection_names.json'],row); catch W, n0_fast_nlp_native_v1_r3_first(emit,[prefix '_projection_names_failure.json'],primary,W.identifier); end
 throw(primary);
end
emit([prefix '_projection_names.json'],row);
tProjection=tic;
args=solver.mx_in();
emit([prefix '_projection_inputs.json'],struct('class',class(args),'shape',size(args),'count',numel(args)));
assert(iscell(args)&&numel(args)==8,'NATIVE:ProjectionInput','Unexpected MX vector binding');
allout=solver.call(args,false,true);
emit([prefix '_projection_outputs.json'],struct('class',class(allout),'shape',size(allout),'count',numel(allout)));
assert(iscell(allout)&&numel(allout)==6,'NATIVE:ProjectionOutput','Unexpected MX vector binding');
projected=casadi.Function('native_return_projection',args,allout(1:5),inNames,outNames(1:5),struct('jit',false,'regularity_check',true,'error_on_fail',false));
clear args allout
assert(projected.n_in()==8&&projected.n_out()==5&&sum(ledger.T)==0&&~ledger.fatal);
projection_s=toc(tProjection);
emit([prefix '_projection.json'],struct('input_names',{inNames},'output_names',{outNames(1:5)},'omitted_output','lam_p','native_memory_index',1,'construction_s',projection_s,'regularity_check',true,'numeric_calls',0));
emit([prefix '_intent.json'],struct('attempt',1,'z',z,'p',p,'lbx',lb,'ubx',ub,'lbg','NEGATIVE_INFINITY','ubg',ubg,'lam_x0',zeros(size(z)),'lam_g0',zeros(size(ubg))));
assert(isequal(size(lbg),size(ubg))&&all(lbg==-inf)&&numel(owners)==5);
ledger.start(); wall=tic; cpu=cputime;
diaryWasOn=strcmp(get(0,'Diary'),'on');
if diaryWasOn, diary off; end
restore=onCleanup(@()restoreDiary(diaryWasOn));
transcript=evalc('[ret,stats,exception,confirmed,projection]=callOnce(projected,solver,z,p,lb,ub,lbg,ubg,ledger);');
clear restore
wall_s=toc(wall); cpu_s=cputime-cpu;
[w,wi]=lastwarn;
% Only copying stored return data below, no oracle call.
h=owners{5};
result=struct('return',ret,'stats',stats,'projection',projection,'ledger',ledger.snapshot(),'ledger_phase','POST_CALL_PRE_RECONCILE','diagnostic_prefix',prefix,'exception',exception,'confirmed',confirmed,'wall_s',wall_s,'cpu_s',cpu_s,'hessian_attempts',h.hess_attempts,'hessian_success',h.hess_success,'hessian_s',h.hess_s,'warning',w,'warning_id',wi,'projection_s',projection_s,'lam_p_requested',false,'native_stats_memory',1);
% Keep independent publication outcomes even if an earlier writer fails.
result.raw=[]; result.account_receipt=[]; result.transcript=[]; result.account=[];
[values,errors,first]=channel.collect({@()raw([prefix '_return.mat'],result),@()publishAccount(ledger,stats,result.ledger,emit,prefix),@()logwrite([prefix '_native.log'],transcript)});
result.raw=values{1}; result.transcript=values{3};
if isempty(errors{2}), a=values{2}; ok=a.ok; result.account=a.account; result.account_receipt=a.receipt; end
publication=struct('raw_error',{errors{1}},'account_error',{errors{2}},'transcript_error',{errors{3}});
pf=channel.fault();
if pf.present&&isempty(first), first=MException('NATIVE:FatalPublication','Fatal ledger receipt failed: %s',pf.id); end
if ~isempty(first)
 ss=[]; tm=[]; metadata_error_id='';
 try, ss=statsSummary(stats); catch ME, metadata_error_id=ME.identifier; end
 try, tm=transcriptMeta(transcript); catch ME, metadata_error_id=[metadata_error_id ' ' ME.identifier]; end
 n0_fast_nlp_native_v1_r3_first(emit,[prefix '_publication_failure.json'],first,struct('original_exception',exception,'fatal_publication',pf,'ledger',ledger.snapshot(),'publication',publication,'stats_summary',ss,'transcript_metadata',tm,'metadata_error_id',metadata_error_id,'projection',projection.gate,'raw',result.raw,'account',result.account_receipt,'transcript',result.transcript));
 if ledger.fatal
  reason=ledger.reason;
  if ~isempty(regexp(reason,'^[A-Za-z]\w*(:[A-Za-z]\w*)+$','once')), error(reason,'%s',reason); end
  error('NATIVE:FirstFatal','%s',reason);
 end
 if ~isempty(exception)&&~isempty(exception.id), error(exception.id,'%s',exception.message); end
 rethrow(first)
end
result.log_text=transcript;
try, result.diagnostic_classification=n0_fast_nlp_native_v1_r3_schema('diagnostic',transcript,w,wi,result.account.ledger,prefix);
 result.diagnostic_receipt=n0_fast_nlp_native_v1_r3_schema('publish',emit,[prefix '_diagnostics.json'],struct('diagnostic',result.diagnostic_classification,'projection',projection.gate,'raw',result.raw,'account',result.account_receipt,'log',result.transcript)); catch E
 n0_fast_nlp_native_v1_r3_first(emit,[prefix '_diagnostics_failure.json'],E,struct('ledger',ledger.snapshot(),'original_exception',exception,'raw',result.raw,'account',result.account_receipt,'transcript',result.transcript));
 if ledger.fatal, error('NATIVE:FirstFatal','%s',ledger.reason); end
 rethrow(E)
end
result.acceptable_account=ok&&confirmed&&isempty(exception)&&projection.gate.pass;
result.adapter_flag=n0_fast_nlp_native_v1_status(stats);
result.log_failure=result.diagnostic_classification.requires_sa_warning_disposition||~isempty(w)||~isempty(wi)||~isempty(regexp(transcript,'(?mi)IpoptUserClass::eval_[a-z_]+ failed|Error in .*nlp_(f|g|grad_f|jac_g|hess_l)|NaN detected|Inf detected','once'));
if result.log_failure&&~ledger.fatal, ledger.latch('NATIVE_ORACLE_ERROR_REPORTED',0); end
result.acceptable_account=result.acceptable_account&&~ledger.fatal&&~result.log_failure;
if ~result.acceptable_account, result.adapter_flag=0; end
try
 result.final_ledger=emit([prefix '_ledger_final.json'],ledger.snapshot());
 pf=channel.fault(); assert(~pf.present,'NATIVE:FatalPublication','Fatal receipt publication failed');
catch E
 n0_fast_nlp_native_v1_r3_first(emit,[prefix '_ledger_publication_failure.json'],E,struct('ledger',ledger.snapshot(),'original_exception',exception,'raw',result.raw,'account',result.account_receipt,'transcript',result.transcript));
 if ledger.fatal, error('NATIVE:FirstFatal','%s',ledger.reason); end
 rethrow(E)
end
end
function [ret,stats,exception,confirmed,projection]=callOnce(projected,solver,z,p,lb,ub,lbg,ubg,ledger)
ret=struct(); stats=struct(); exception=[]; confirmed=false;
try
 v=projected('x0',z,'p',p,'lbx',lb,'ubx',ub,'lbg',lbg,'ubg',ubg,'lam_x0',zeros(size(z)),'lam_g0',zeros(size(ubg)));
 assert(isstruct(v)&&isscalar(v)&&isequal(sort(fieldnames(v)),sort({'x';'f';'g';'lam_x';'lam_g'})),'NATIVE:ProjectedReturn','Unexpected projected fields');
 confirmed=true;
 for n={'x','f','g','lam_x','lam_g'}, if isfield(v,n{1}), ret.(n{1})=full(v.(n{1})); end; end
 assert(n0_fast_nlp_native_v1_r3_schema('return',ret,numel(z),numel(ubg)),'NATIVE:ProjectedShape','Invalid projected numeric shape');
catch E
 exception=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack);
 if ~ledger.fatal, ledger.latch('NATIVE_INVOCATION_EXCEPTION',0); end
end
% Independent reads: even when first callback fatal is already latched.
forwarded=struct(); nativeOK=false; forwardedOK=false; nativeError=[]; forwardedError=[]; equalityError=[];
try, stats=solver.stats(1); nativeOK=true; catch E, nativeError=errorData(E); end
try, forwarded=projected.stats(); forwardedOK=true; catch E, forwardedError=errorData(E); end
equal=false;
if nativeOK&&forwardedOK
 try, equal=n0_fast_nlp_native_v1_r3_typed('exact',{stats,forwarded}); catch E, equalityError=errorData(E); end
end
projection=struct('native_read',nativeOK,'forwarded_read',forwardedOK,'equal',equal,'native_error',nativeError,'forwarded_error',forwardedError,'equality_error',equalityError,'forwarded',forwarded);
projection.gate=n0_fast_nlp_native_v1_r3_schema('projection',stats,projection);
if ~projection.gate.pass&&~ledger.fatal, ledger.latch('NATIVE_STATS_EXCEPTION',0); end
% Never replace original callback/return exception or first fatal reason.
end
function v=errorData(E)
v=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack);
end
end
function restoreDiary(on), if on, diary on; end; end
function a=publishAccount(ledger,stats,pre,emit,prefix)
a=n0_fast_nlp_native_v1_r3_schema('reconcile',ledger,stats,pre);
assert((n0_fast_nlp_native_v1_r3_schema('stats',stats)&&n0_fast_nlp_native_v1_r3_schema('ledger',a.account.ledger))||~a.ok);
a.receipt=n0_fast_nlp_native_v1_r3_schema('publish',emit,[prefix '_account.json'],a.account);
v=n0_fast_pub('readjson',a.receipt.path); assert(n0_fast_nlp_native_v1_r3_schema('account_readback',v,stats,pre));
end
function v=statsSummary(s)
% Bounded metadata when the full typed MAT or account receipt failed.
v=struct('class',class(s),'scalar_struct',isstruct(s)&&isscalar(s),'fields',{{}});
if ~v.scalar_struct, return; end
names={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
keys={'success','return_status','iter_count'};
for k=1:5, for p={'n_call_','t_wall_','t_proc_'}, keys{end+1}=[p{1} names{k}]; end; end %#ok<AGROW>
for k=1:numel(keys)
 key=keys{k}; present=isfield(s,key); a=struct('key',key,'present',present,'value',[]);
 if present, a.value=n0_fast_nlp_native_v1_r3_typed('diagnostic',s.(key)); end
 v.fields{end+1}=a;
end
end
function v=transcriptMeta(s)
b=uint8(unicode2native(s,'UTF-8')); md=java.security.MessageDigest.getInstance('SHA-256');
if ~isempty(b), md.update(typecast(b(:),'int8')); end
v=struct('bytes',numel(b),'sha256',lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[])),'full_text_in_metadata',false);
end

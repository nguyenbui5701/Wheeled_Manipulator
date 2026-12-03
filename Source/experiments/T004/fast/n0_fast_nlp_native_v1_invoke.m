function result=n0_fast_nlp_native_v1_invoke(solver,owners,ledger,z,p,lb,ub,lbg,ubg,emit,raw,logwrite,prefix)
% One actual invocation; no retries. Native transcript is captured before
% publication (no unbounded native writes into the evidence diary).
% CasADi 3.7.2 leaves lam_p NaN when calc_lam_p=false. Request only the
% five approved numerical outputs through ONE non-inlined MX call node.
% Native stats are forwarded by MXFunction::get_stats to dep.stats(1).
inNames={'x0','p','lbx','ubx','lbg','ubg','lam_x0','lam_g0'};
outNames={'x','f','g','lam_x','lam_g','lam_p'};
assert(solver.n_in()==8&&solver.n_out()==6);
for k=1:8, assert(strcmp(char(solver.name_in(k-1)),inNames{k})); end
for k=1:6, assert(strcmp(char(solver.name_out(k-1)),outNames{k})); end
tProjection=tic;
args=solver.mx_in(); allout=solver.call(args,false,true);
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
transcript=evalc('[ret,stats,exception,confirmed]=callOnce(projected,solver,z,p,lb,ub,lbg,ubg,ledger);');
clear restore
wall_s=toc(wall); cpu_s=cputime-cpu;
[w,wi]=lastwarn;
% Only copying stored return data below, no oracle call.
h=owners{5};
result=struct('return',ret,'stats',stats,'exception',exception,'confirmed',confirmed,'wall_s',wall_s,'cpu_s',cpu_s,'hessian_attempts',h.hess_attempts,'hessian_success',h.hess_success,'hessian_s',h.hess_s,'warning',w,'warning_id',wi,'projection_s',projection_s,'lam_p_requested',false,'native_stats_memory',1);
result.raw=raw([prefix '_return.mat'],result);
[ok,account]=n0_fast_nlp_native_v1_reconcile(ledger,stats);
result.account=account; result.account_receipt=emit([prefix '_account.json'],account);
result.transcript=logwrite([prefix '_native.log'],transcript);
result.log_text=transcript;
result.acceptable_account=ok&&confirmed&&isempty(exception);
result.adapter_flag=n0_fast_nlp_native_v1_status(stats);
result.log_failure=~isempty(w)||~isempty(wi)||~isempty(regexp(transcript,'(?mi)IpoptUserClass::eval_[a-z_]+ failed|Error in .*nlp_(f|g|grad_f|jac_g|hess_l)|NaN detected|Inf detected','once'));
if result.log_failure&&~ledger.fatal, ledger.latch('NATIVE_ORACLE_ERROR_REPORTED',0); end
result.acceptable_account=result.acceptable_account&&~ledger.fatal&&~result.log_failure;
if ~result.acceptable_account, result.adapter_flag=0; end
result.final_ledger=emit([prefix '_ledger_final.json'],ledger.snapshot());
end
function [ret,stats,exception,confirmed]=callOnce(projected,solver,z,p,lb,ub,lbg,ubg,ledger)
ret=struct(); stats=struct(); exception=[]; confirmed=false;
try
 v=projected('x0',z,'p',p,'lbx',lb,'ubx',ub,'lbg',lbg,'ubg',ubg,'lam_x0',zeros(size(z)),'lam_g0',zeros(size(ubg)));
 confirmed=true;
 for n={'x','f','g','lam_x','lam_g'}, if isfield(v,n{1}), ret.(n{1})=full(v.(n{1})); end; end
catch E
 exception=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack);
 if ~ledger.fatal, ledger.latch('NATIVE_INVOCATION_EXCEPTION',0); end
end
try, stats=solver.stats(1); forwarded=projected.stats(); assert(isequaln(stats,forwarded),'NATIVE:StatsProjection','Projected/native statistics differ'); catch E
 if isempty(exception), exception=struct('id',E.identifier,'message',E.message,'report',getReport(E,'extended','hyperlinks','off'),'stack',E.stack); end
 if ~ledger.fatal, ledger.latch('NATIVE_STATS_EXCEPTION',0); end
end
end
function restoreDiary(on), if on, diary on; end; end

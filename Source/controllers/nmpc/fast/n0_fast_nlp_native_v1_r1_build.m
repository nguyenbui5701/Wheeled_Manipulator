function [solver,owners,proof,options]=n0_fast_nlp_native_v1_r1_build(nx,np,ng,provider,H,ledger,emit,prefix)
% Exact native path registration. The NLP metadata itself is also guarded:
% no unguarded fallback f/g graph in solver. All five registered Functions
% are callbacks, not generated derivatives of a callback.
import casadi.*
names={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
owners=cell(5,1); solver=[]; phase='callback_construction'; requested='';
try
for k=1:5
 owners{k}=n0_fast_nlp_native_v1_oracle(names{k},k,nx,np,ng,ledger,provider,H);
end
z=MX.sym('x',nx,1); p=MX.sym('p',np,1);
ff=owners{1}.call({z,p}); gg=owners{2}.call({z,p});
nlp=struct('x',z,'p',p,'f',ff{1},'g',gg{1});
ip=struct('max_iter',100,'max_cpu_time',30,'tol',1e-6,'dual_inf_tol',1e-6,'constr_viol_tol',1e-8,'compl_inf_tol',1e-6,'acceptable_iter',0,'bound_relax_factor',0,'honor_original_bounds','no','hessian_approximation','exact','nlp_scaling_method','gradient-based','nlp_scaling_max_gradient',100,'warm_start_init_point','no','linear_solver','mumps','print_level',5,'option_file_name','');
options=struct('ipopt',ip,'error_on_fail',false,'regularity_check',true,'eval_errors_fatal',true,'iteration_callback_ignore_errors',false,'expand',false,'jit',false,'detect_simple_bounds',false,'calc_lam_p',false,'calc_lam_x',false,'calc_f',false,'calc_g',false,'no_nlp_grad',true,'calc_multipliers',false,'bound_consistency',false,'convexify_strategy','none','clip_inactive_lam',false,'pass_nonlinear_variables',false);
opts=options; opts.cache=struct('nlp_f',owners{1},'nlp_g',owners{2});
opts.grad_f=owners{3}; opts.jac_g=owners{4}; opts.hess_lag=owners{5};
assert(has_nlpsol('ipopt'));
phase='nlpsol_construction';
 solver=nlpsol('native_solver','ipopt',nlp,opts);
% No numeric calls here. Exact registered function inventory, types, names,
% arities and sparsities checked BEFORE any solver invocation.
phase='inventory_query'; actual=solver.get_function(); phase='inventory_receipt';
% First durable receipt preserves exact UTF-16 code units and matrix shape.
bounded=ischar(actual)&&ismatrix(actual)&&size(actual,1)<=16&&size(actual,2)<=64;
raw=struct('class',class(actual),'size',size(actual),'values_recorded',bounded,'char_codes',[],'raw_rows',{{}},'expected',{names},'unsupported_value_reason','');
if bounded
 raw.char_codes=uint16(actual); raw.raw_rows=cell(size(actual,1),1);
 for j=1:size(actual,1), raw.raw_rows{j}=actual(j,:); end
elseif iscell(actual)&&numel(actual)<=16&&all(cellfun(@(x)ischar(x)&&isrow(x)&&numel(x)<=64,actual(:)))
 raw.raw_rows=actual; raw.values_recorded=true;
elseif isstring(actual)&&numel(actual)<=16&&~any(ismissing(actual(:)))&&all(strlength(actual(:))<=64)
 raw.raw_rows=cellstr(actual); raw.values_recorded=true;
else
 raw.unsupported_value_reason='UNSUPPORTED_OR_OVERSIZE_NO_UNBOUNDED_SERIALIZATION';
end
emit([prefix '_inventory_raw.json'],raw); phase='inventory_validation';
[~,inv]=n0_fast_nlp_native_v1_r1_inventory(actual,names);
emit([prefix '_inventory_normalized.json'],inv);
assert(bounded&&inv.supported&&inv.valid,'NATIVE:Inventory','Exact five-oracle inventory required');
proof=cell(5,1);
for k=1:5
 phase='named_registration'; requested=names{k}; f=solver.get_function(names{k}); cb=owners{k};
 row=struct('requested',names{k},'name',char(f.name()),'type',char(f.class_name()),'n_in',f.n_in(),'n_out',f.n_out(),'expected_n_in',cb.n_in(),'expected_n_out',cb.n_out(),'input',{{}},'output',{{}},'pass',false);
 if row.n_in==cb.n_in()&&row.n_out==cb.n_out()
  for j=0:f.n_in()-1
   sp=f.sparsity_in(j); wanted=cb.sparsity_in(j);
   row.input{j+1}=struct('name',char(f.name_in(j)),'expected_name',char(cb.name_in(j)),'size',[sp.size1() sp.size2()],'nnz',sp.nnz(),'exact',logical(sp.is_equal(wanted))&&strcmp(char(f.name_in(j)),char(cb.name_in(j))));
  end
  for j=0:f.n_out()-1
   sp=f.sparsity_out(j); wanted=cb.sparsity_out(j);
   row.output{j+1}=struct('name',char(f.name_out(j)),'expected_name',char(cb.name_out(j)),'size',[sp.size1() sp.size2()],'nnz',sp.nnz(),'exact',logical(sp.is_equal(wanted))&&strcmp(char(f.name_out(j)),char(cb.name_out(j))));
  end
  row.pass=strcmp(row.name,names{k})&&strcmp(row.type,'CallbackInternal')&&all(cellfun(@(x)x.exact,row.input))&&all(cellfun(@(x)x.exact,row.output));
 end
 emit(sprintf('%s_registration_%d.json',prefix,k),row);
 assert(row.pass,'NATIVE:Registration','Invalid named native registration: %s',names{k});
 proof{k}=row;
end
assert(sum(ledger.T)==0&&~ledger.fatal);
catch E
 clear solver; clear opts nlp ff gg f cb; clear owners;
 emit([prefix '_build_failure.json'],struct('id',E.identifier,'message',E.message,'phase',phase,'requested',requested,'ledger',ledger.snapshot(),'owned_solver_and_callbacks_cleared',true,'unload_verified',false));
 rethrow(E)
end
end

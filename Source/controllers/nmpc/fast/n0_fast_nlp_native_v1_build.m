function [solver,owners,proof,options]=n0_fast_nlp_native_v1_build(nx,np,ng,provider,H,ledger)
% Exact native path registration. The NLP metadata itself is also guarded:
% no unguarded fallback f/g graph in solver. All five registered Functions
% are callbacks, not generated derivatives of a callback.
import casadi.*
names={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
owners=cell(5,1);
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
solver=[];
try
 solver=nlpsol('native_solver','ipopt',nlp,opts);
% No numeric calls here. Exact registered function inventory, types, names,
% arities and sparsities checked BEFORE any solver invocation.
actual=solver.get_function(); actual=cellstr(string(actual(:))); assert(isequal(sort(actual(:)),sort(names(:))));
proof=cell(5,1);
for k=1:5
 f=solver.get_function(names{k}); cb=owners{k};
 assert(strcmp(char(f.name()),names{k})&&strcmp(char(f.class_name()),'CallbackInternal')&&f.n_in()==cb.n_in()&&f.n_out()==cb.n_out());
 for j=0:f.n_in()-1
  sp=f.sparsity_in(j); assert(sp.is_equal(cb.sparsity_in(j)));
 end
 for j=0:f.n_out()-1
  sp=f.sparsity_out(j); assert(sp.is_equal(cb.sparsity_out(j)));
 end
 proof{k}=struct('name',names{k},'type','CallbackInternal','n_in',f.n_in(),'n_out',f.n_out());
end
assert(sum(ledger.T)==0&&~ledger.fatal);
catch E
 clear solver; clear opts nlp ff gg f cb; clear owners; rethrow(E)
end
end

function [solver,owners,proof,options]=n0_fast_nlp_native_v1_r3_build(nx,np,ng,provider,H,ledger,emit,prefix)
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
phase='inventory_validation'; inv=n0_fast_nlp_native_v1_r3_schema('inventory',actual,names,emit,prefix); %#ok<NASGU>
proof=cell(5,1);
for k=1:5
 phase='named_registration'; requested=names{k}; emit(sprintf('%s_registration_intent_%d.json',prefix,k),struct('requested',requested,'attempt',1)); f=solver.get_function(names{k}); cb=owners{k};
 rawName=f.name(); rawType=f.class_name(); ni=f.n_in(); no=f.n_out(); ei=cb.n_in(); eo=cb.n_out();
 row=struct('requested',names{k},'name','','type','','n_in',[],'n_out',[],'expected_n_in',[],'expected_n_out',[],'input',{{}},'output',{{}},'pass',false,'raw_name',n0_fast_nlp_native_v1_r3_typed('diagnostic',rawName),'raw_type',n0_fast_nlp_native_v1_r3_typed('diagnostic',rawType),'raw_arity',{{n0_fast_nlp_native_v1_r3_typed('diagnostic',ni),n0_fast_nlp_native_v1_r3_typed('diagnostic',no),n0_fast_nlp_native_v1_r3_typed('diagnostic',ei),n0_fast_nlp_native_v1_r3_typed('diagnostic',eo)}});
 if ischar(rawName)&&isrow(rawName), row.name=rawName; end
 if ischar(rawType)&&isrow(rawType), row.type=rawType; end
 if validArity(ni)&&validArity(no)&&validArity(ei)&&validArity(eo)
  row.n_in=ni; row.n_out=no; row.expected_n_in=ei; row.expected_n_out=eo;
  if ni==ei&&no==eo
   for j=0:ni-1
    sp=f.sparsity_in(j); wanted=cb.sparsity_in(j);
    row.input{j+1}=namedSparsity(sp,wanted,f.name_in(j),cb.name_in(j));
   end
   for j=0:no-1
    sp=f.sparsity_out(j); wanted=cb.sparsity_out(j);
    row.output{j+1}=namedSparsity(sp,wanted,f.name_out(j),cb.name_out(j));
   end
   row.pass=n0_fast_nlp_native_v1_r3_schema('registration',row);
  end
 end
 if ~row.pass
  primary=MException('NATIVE:Registration','Invalid named native registration: %s',names{k});
  try, emit(sprintf('%s_registration_%d.json',prefix,k),row); catch W, n0_fast_nlp_native_v1_r3_first(emit,sprintf('%s_registration_%d_failure.json',prefix,k),primary,W.identifier); end
  throw(primary);
 end
 % Keep individual durable registration receipts; the build summary links
 % them instead of duplicating five nested raw typed rows into one JSON.
 id=n0_fast_nlp_native_v1_r3_schema('publish',emit,sprintf('%s_registration_%d.json',prefix,k),row);
 zrow=n0_fast_pub('readjson',id.path);
 assert(zrow.pass&&n0_fast_nlp_native_v1_r3_schema('registration_readback',zrow)&&isequaln(n0_fast_pub('hash',id.path),id));
 proof{k}=id;
end
assert(sum(ledger.T)==0&&~ledger.fatal);
catch E
 clear solver; clear opts nlp ff gg f cb; clear owners;
 n0_fast_nlp_native_v1_r3_first(emit,[prefix '_build_failure.json'],E,struct('phase',phase,'requested',requested,'ledger',ledger.snapshot(),'owned_solver_and_callbacks_cleared',true,'unload_verified',false));
 rethrow(E)
end
end
function ok=validArity(x)
ok=isnumeric(x)&&isreal(x)&&isscalar(x)&&isfinite(x)&&x>=0&&x<=16&&x==fix(x);
end
function row=namedSparsity(sp,wanted,name,expected)
same=sp.is_equal(wanted); dims=[sp.size1() sp.size2()]; nnzv=sp.nnz();
row=struct('name','','expected_name','','size',[],'nnz',[],'exact',false,'raw_name',n0_fast_nlp_native_v1_r3_typed('diagnostic',name),'raw_expected',n0_fast_nlp_native_v1_r3_typed('diagnostic',expected),'raw_equal',n0_fast_nlp_native_v1_r3_typed('diagnostic',same),'raw_dims',n0_fast_nlp_native_v1_r3_typed('diagnostic',dims),'raw_nnz',n0_fast_nlp_native_v1_r3_typed('diagnostic',nnzv));
if ischar(name)&&isrow(name), row.name=name; end
if ischar(expected)&&isrow(expected), row.expected_name=expected; end
if isnumeric(dims)&&isreal(dims)&&isequal(size(dims),[1 2])&&all(isfinite(dims))&&all(dims>=0&dims==fix(dims))&&isnumeric(nnzv)&&isreal(nnzv)&&isscalar(nnzv)&&isfinite(nnzv)&&nnzv>=0&&nnzv==fix(nnzv)
 row.size=dims; row.nnz=nnzv;
 row.exact=islogical(same)&&isscalar(same)&&same&&~isempty(row.name)&&strcmp(row.name,row.expected_name);
end
end

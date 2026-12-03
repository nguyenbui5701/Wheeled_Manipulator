function H=n0_fast_nlp_native_v1_hessian(graph)
% Symbolic only: differentiate original frozen Function before any callback.
import casadi.*
z=MX.sym('z',80,1); p=MX.sym('p',265,1);
sigma=MX.sym('sigma',1,1); lam=MX.sym('lambda',160,1);
q=graph.eval.call({z,p(1:9),p(10:13),reshape(p(14:97),4,21),reshape(p(98:181),4,21),reshape(p(182:265),4,21)});
L=sigma*q{1}+lam'*q{2};
hh=hessian(L,z);
H=Function('native_exact_hessian',{z,p,sigma,lam},{hh},struct('jit',false,'regularity_check',true));
assert(H.size1_out(0)==80&&H.size2_out(0)==80);
end

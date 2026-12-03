classdef n0_fast_nlp_native_v1_oracle < casadi.Callback
 % One opaque output-producing Callback per native oracle. No numeric
 % NLP/derivative instruction exists outside this admission boundary.
 properties (Access=private)
  kind; nx; np; ng; ledger; provider; H; Hsp
 end
 properties (SetAccess=private)
  hess_attempts=0; hess_success=0; hess_s=0;
 end
 methods
  function self=n0_fast_nlp_native_v1_oracle(name,k,nx,np,ng,ledger,provider,H)
   self@casadi.Callback(); self.kind=k; self.nx=nx; self.np=np; self.ng=ng;
   self.ledger=ledger; self.provider=provider; self.H=H;
   self.Hsp=casadi.Sparsity.upper(nx);
   construct(self,name,struct('enable_fd',false,'enable_forward',false,'enable_reverse',false,'enable_jacobian',false,'regularity_check',true));
  end
  function n=get_n_in(self), n=2+2*(self.kind==5); end
  function n=get_n_out(self), n=1+double(any(self.kind==[3 4])); end
  function s=get_sparsity_in(self,i)
   n=[self.nx self.np 1 self.ng]; s=casadi.Sparsity.dense(n(i+1),1);
  end
  function s=get_sparsity_out(self,i)
   switch self.kind
    case 1, s=casadi.Sparsity.dense(1,1);
    case 2, s=casadi.Sparsity.dense(self.ng,1);
    case 3
     if i==0, s=casadi.Sparsity.dense(1,1); else, s=casadi.Sparsity.dense(self.nx,1); end
    case 4
     if i==0, s=casadi.Sparsity.dense(self.ng,1); else, s=casadi.Sparsity.dense(self.ng,self.nx); end
    case 5, s=self.Hsp;
   end
  end
  function n=get_name_in(~,i), names={'x','p','lam_f','lam_g'}; n=names{i+1}; end
  function n=get_name_out(self,i)
   names={{'f'},{'g'},{'f','grad_f_x'},{'g','jac_g_x'},{'triu_hess_gamma_x_x'}};
   n=names{self.kind}{i+1};
  end
  function res=eval(self,arg)
   k=self.kind;
   self.ledger.enter(k);
   try
    z=full(arg{1}); p=full(arg{2});
    q=self.provider(z,p); % original full guard on miss, exact bit cache on hit
    self.ledger.checkLive();
    switch k
     case 1, res={casadi.DM(q.J)};
     case 2, res={casadi.DM(q.c)};
     case 3, res={casadi.DM(q.J),casadi.DM(q.grad)};
     case 4, res={casadi.DM(q.c),casadi.DM(q.GC')};
     case 5
      sigma=full(arg{3}); lam=full(arg{4});
      assert(isa(sigma,'double')&&isreal(sigma)&&isscalar(sigma)&&isfinite(sigma)&&isa(lam,'double')&&isreal(lam)&&isequal(size(lam),[self.ng 1])&&all(isfinite(lam)));
      self.hess_attempts=self.hess_attempts+1; t=tic;
      try, HH=full(self.H(z,p,sigma,lam)); catch E, self.hess_s=self.hess_s+toc(t); rethrow(E); end
      self.hess_s=self.hess_s+toc(t);
      assert(isa(HH,'double')&&isreal(HH)&&isequal(size(HH),[self.nx self.nx])&&all(isfinite(HH(:))),'NATIVE:Hessian','Invalid exact Hessian');
      % Explicit upper triangular sparsity, values in column-major order.
      mask=triu(true(self.nx)); res={casadi.DM(self.Hsp,casadi.DM(HH(mask)))};
      self.hess_success=self.hess_success+1;
    end
    % Validate all outputs, not just native non-null output pointers.
    for j=1:numel(res)
     v=full(res{j}); sp=self.get_sparsity_out(j-1);
     assert(isequal(size(v),[sp.size1() sp.size2()])&&isreal(v)&&all(isfinite(v(:))));
    end
    if k==5, hs=res{1}.sparsity(); assert(hs.is_triu()); end
    self.ledger.complete(k);
   catch E
    self.ledger.fail(k,E); rethrow(E)
   end
  end
 end
end

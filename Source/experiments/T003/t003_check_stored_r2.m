function s=t003_check_stored_r2(get,N,h,p,ID,mode)
% Only existing records, no simulated trajectory. Recompute RHS per stored state.
maxAlg=0; maxRK=0; cap=0; r=get(0,0);
check(r,0,0,0); y=[r.x;r.W(:)]; assert(isequal(r.x,p.x0)&&all(r.W(:)==0));
for i=1:N
 t=(i-1)*h; times=[t t+h/2 t+h/2 t+h]; k=cell(4,1);
 for j=1:4
  r=get(i,j); check(r,i,j,times(j)); k{j}=r.rhs;
  if j==1, z=y; elseif j==2, z=y+h*k{1}/2; elseif j==3, z=y+h*k{2}/2; else, z=y+h*k{3}; end
  maxRK=max(maxRK,t003_compare_r2([r.x;r.W(:)],z,false));
 end
 r=get(i,0); check(r,i,0,i*h);
 maxRK=max(maxRK,t003_compare_r2([r.x;r.W(:)],y+h*(k{1}+2*k{2}+2*k{3}+k{4})/6,false));
 y=[r.x;r.W(:)];
end
s=struct('cap_count',cap,'steps',N,'max_RK4_residual',maxRK,'max_stored_eval_residual',maxAlg);
 function check(r,i,j,t)
  assert(r.ok&&r.t==t&&r.step==i&&r.stage==j);
  assert(isequal(r.tau_log,min(max(r.tau_cmd,-60),60))); cap=cap+1;
  if strcmp(mode,'ZERO'), d=zeros(4,1); else, d=[2*sin(3*t);2*cos(3*t);5*sin(1.5*t)-5;5*cos(1.5*t)+5]; end
  maxAlg=max(maxAlg,t003_compare_r2(r.D,d,false));
  [a,~]=t003_eval(t,[r.x;r.W(:)],p,ID,mode,i,j);
  maxAlg=max(maxAlg,t003_compare_r2(r,a,false));
 end
end

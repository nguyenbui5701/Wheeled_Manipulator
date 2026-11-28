function s=n0_solve(tk,x,uPrev,p,cfg,previous)
% No truth argument, no retry, no hidden fallback. Preserve returned candidate even if rejected.
s=n0_solver_call(@fmincon,tk,x,uPrev,p,cfg,previous);
end

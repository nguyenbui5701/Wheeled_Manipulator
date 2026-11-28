function J=n0_cost(z,tk,x,uPrev,p,cfg)
assert(isnumeric(uPrev)&&isreal(uPrev)&&isequal(size(uPrev),[4 1])&&all(isfinite(uPrev))&&all(abs(uPrev)<=60),'N0:PreviousTorque','Invalid previous applied torque');
a=n0_predict(tk,x,z,p,cfg);
du=diff([uPrev a.U],1,2)/cfg.Ts; e=a.e(:,1:20); ev=a.ev(:,1:20);
J=cfg.Ts*sum(sum(e.*(cfg.Qp*e)+ev.*(cfg.Qv*ev)+a.U.*(cfg.Ru*a.U)+du.*(cfg.Rd*du)))+a.e(:,21)'*cfg.P*a.e(:,21);
assert(isfinite(J)&&isreal(J),'N0:Cost','Invalid cost');
end

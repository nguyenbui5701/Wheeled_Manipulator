function m=t001_metrics(t,X,dX,Xd,dXdLegacy,kb,tau,T)
% Raw strict alignment; no deduplication, no command fallback.
assert(isnumeric(t)&&isreal(t)&&iscolumn(t)&&numel(t)>=2&&all(isfinite(t))&&...
    all(diff(t)>0)&&abs(t(1))<=1e-9&&abs(t(end)-T)<=1e-9,'T001:Horizon','Incomplete/invalid horizon.');
n=numel(t);
for a={X,dX,Xd,dXdLegacy,kb,tau}
    v=a{1}; assert(isnumeric(v)&&isreal(v)&&isequal(size(v),[n 4])&&all(isfinite(v(:))),...
        'T001:Dimensions','Missing/nonfinite or wrong dimensions.');
end
assert(all(kb(:)>0),'T001:Bounds','Nonpositive bounds.');
assert(abs(T/.01-round(T/.01))<=1e-9,'T001:Grid','Horizon must align to 0.01 grid.');
g=linspace(0,T,round(T/.01)+1)';
m.raw=calc(t,X,dX,Xd,dXdLegacy,kb,tau);
m.grid=calc(g,interp1(t,X,g),interp1(t,dX,g),interp1(t,Xd,g),...
    interp1(t,dXdLegacy,g),interp1(t,kb,g),interp1(t,tau,g));
u=interp1(t,tau,g);
m.DU2_control_grid=sum(sum(diff(u).^2,2))/.01;
m.DU2_historical_gradient=m.grid.DU2_gradient;
m.note='Trapezoidal sample metrics, strict BLF ratio >=1; duration is indicator trapezoid estimate, not intersample certification. Uncapped torque 60 Nm is reference only.';
end
function a=calc(t,X,dX,Xd,dl,kb,u)
T=t(end)-t(1);
xa=[.2*t+.65,-.1*sin(.2*pi*t)+.75,.2*t+.4,.1+zeros(size(t))];
da=[.2+zeros(size(t)),-.02*pi*cos(.2*pi*t),.2+zeros(size(t)),zeros(size(t))];
e=X-xa; el=X-Xd; ev=dX-da; evl=dX-dl;
r=abs(e)./kb; peak=max(abs(u),[],1);
a.reference_max_abs_difference=max(abs(xa-Xd),[],1);
a.E2=trapz(t,sum(e.^2,2)); a.DE2=trapz(t,sum(ev.^2,2));
a.E2_legacy=trapz(t,sum(el.^2,2)); a.DE2_legacy=trapz(t,sum(evl.^2,2));
a.RMSE_axis=sqrt(trapz(t,e.^2,1)/T);
a.RMSE_vector=sqrt(a.E2/T); a.RMSE_aggregate=sqrt(a.E2/(4*T));
a.IAE=trapz(t,abs(e),1); a.ITAE=trapz(t,t.*abs(e),1);
a.BLF_ratio_axis=max(r,[],1); a.BLF_ratio=max(r(:)); a.BLF_violation=any(r(:)>=1);
a.BLF_clearance_axis=min(kb-abs(e),[],1);
a.BLF_excess_axis=max(max(abs(e)-kb,0),[],1);
a.BLF_duration_axis=trapz(t,double(r>=1),1);
a.BLF_duration_any=trapz(t,double(any(r>=1,2)));
a.torque_peak_axis=peak; a.torque_peak=max(peak);
a.torque_ratio=a.torque_peak/60; a.torque_excess_axis=max(peak-60,0);
a.torque_exceeds_60=any(peak>60);
a.torque_duration_axis=trapz(t,double(abs(u)>60),1);
a.torque_duration_any=trapz(t,double(any(abs(u)>60,2)));
a.U2=trapz(t,sum(u.^2,2)); a.J=500*a.E2+.1*a.U2;
du=zeros(size(u));
for k=1:4, du(:,k)=gradient(u(:,k),t); end
a.DU2_gradient=trapz(t,sum(du.^2,2));
end

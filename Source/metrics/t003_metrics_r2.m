function m=t003_metrics_r2(get,N,h,requested)
% get(step,stage): [] for missing; stage=0 accepted/failed node. No trajectory integration.
% RK4 stage quadrature and independent common-grid torque slew.
E=zeros(4,1); DE=E; IAE=E; ITAE=E; U2=0; sat=E; viol=E; excess=E; satAny=0; violAny=0;
Jcum=zeros(N+1,1); w=[1,2,2,1]*h/6;
for i=1:N
    for j=1:4
        r=get(i,j); assert(r.ok&&all(isfinite([r.e;r.ev;r.tau_cmd;r.tau_log;r.kb])));
        assert(isequal(r.tau_log,min(max(r.tau_cmd,-60),60)),'T003:MetricTorque','Applied torque mismatch.');
        E=E+w(j)*r.e.^2; DE=DE+w(j)*r.ev.^2; IAE=IAE+w(j)*abs(r.e);
        ITAE=ITAE+w(j)*r.t*abs(r.e); U2=U2+w(j)*sum(r.tau_log.^2);
        s=abs(r.tau_cmd)>60; v=abs(r.e)>=r.kb;
        sat=sat+w(j)*s; viol=viol+w(j)*v;
        excess=excess+w(j)*max(abs(r.e)-r.kb,0);
        satAny=satAny+w(j)*any(s); violAny=violAny+w(j)*any(v);
    end
    Jcum(i+1)=500*sum(E)+.1*U2;
end
T=N*h; m=struct('T',T,'requested_T',requested,'full_horizon',abs(T-requested)<1e-12,...
    'E2',sum(E),'DE2',sum(DE),'E2_axis',E,'DE2_axis',DE,'IAE',IAE,'ITAE',ITAE,'U2',U2,...
    'J',500*sum(E)+.1*U2,'J_cumulative',Jcum,'RMSE_axis',NaN(4,1),'RMSE_vector',NaN,'RMSE_aggregate',NaN,...
    'sat_duration_axis',sat,'sat_duration_any',satAny,'sat_fraction_axis',NaN(4,1),'sat_fraction_any',NaN,...
    'violation_duration_axis',viol,'violation_duration_any',violAny,'violation_excess_integral_axis',excess,...
    'raw_max_ratio',NaN,'raw_min_margin',NaN,'raw_max_excess',NaN,'raw_peak_cmd_axis',NaN(4,1),'raw_peak_applied_axis',NaN(4,1),...
    'raw_max_weight_norm',NaN,'raw_observed_violation',false,'raw_failed_evaluations',0,'DU2',NaN,'grid_samples',0);
if T>0
    m.RMSE_axis=sqrt(E/T); m.RMSE_vector=sqrt(sum(E)/T); m.RMSE_aggregate=sqrt(sum(E)/(4*T));
    m.sat_fraction_axis=sat/T; m.sat_fraction_any=satAny/T;
end
% Include all attempted raw evaluations, including failed-stage measured quantities where present.
for j=0:4
for i=double(j~=0):N+1
    r=get(i,j); if isempty(r), continue; end
    m.raw_failed_evaluations=m.raw_failed_evaluations+double(~r.ok);
    if ~isempty(r.e)&&~isempty(r.kb)&&all(isfinite([r.e;r.kb]))&&all(r.kb>0)
        ratio=max(abs(r.e)./r.kb); margin=min(r.kb-abs(r.e));
        m.raw_max_ratio=max([m.raw_max_ratio,ratio],[],'omitnan');
        m.raw_min_margin=min([m.raw_min_margin,margin],[],'omitnan');
        m.raw_observed_violation=m.raw_observed_violation||ratio>=1;
        m.raw_max_excess=max([m.raw_max_excess,max(max(abs(r.e)-r.kb,0))],[],'omitnan');
    end
    if ~isempty(r.tau_cmd)&&all(isfinite(r.tau_cmd))
        m.raw_peak_cmd_axis=max([m.raw_peak_cmd_axis,abs(r.tau_cmd)],[],2,'omitnan');
    end
    if ~isempty(r.tau_log)&&all(isfinite(r.tau_log))
        m.raw_peak_applied_axis=max([m.raw_peak_applied_axis,abs(r.tau_log)],[],2,'omitnan');
    end
    if isfinite(r.weight_norm), m.raw_max_weight_norm=max([m.raw_max_weight_norm,r.weight_norm],[],'omitnan'); end
end
end
m.raw_peak_cmd=max(m.raw_peak_cmd_axis); m.raw_peak_applied=max(m.raw_peak_applied_axis);
stride=round(.01/h); assert(abs(stride*h-.01)<1e-12);
first=get(0,0);
if ~isempty(first)&&first.ok
    idx=1:stride:N+1; U=zeros(numel(idx),4);
    for k=1:numel(idx)
        r=get(idx(k)-1,0); assert(r.ok&&abs(r.t-(idx(k)-1)*h)<1e-10);
        U(k,:)=r.tau_log';
    end
    m.grid_samples=numel(idx); m.DU2=sum(diff(U,1,1).^2,'all')/.01;
end
end

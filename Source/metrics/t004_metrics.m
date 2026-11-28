function m=t004_metrics(m,action,varargin)
% Streaming common metrics; separate observed raw extrema and completed-step quadrature.
switch action
 case 'init'
  m=struct('steps',0,'T',0,'axisE2',zeros(4,1),'axisDE2',zeros(4,1),'IAE',zeros(4,1),'ITAE',zeros(4,1),...
   'U2',0,'DU2',0,'J',0,'min_margin',[],'max_ratio',[],'violation_duration',0,'saturation_duration',0,...
   'peak_command',zeros(4,1),'peak_applied',zeros(4,1),'observed',0,'equality',0,'violations',0,'max_excess',0,'last_applied',[],'control_ticks',0);
 case 'observe'
  a=varargin{1}; assert(all(isfinite([a.e;a.kb]))&&all(a.kb>0));
  margin=min(a.kb-abs(a.e)); ratio=max(abs(a.e)./a.kb);
  if isempty(m.min_margin), m.min_margin=margin; m.max_ratio=ratio; else, m.min_margin=min(m.min_margin,margin); m.max_ratio=max(m.max_ratio,ratio); end
  m.observed=m.observed+1; m.equality=m.equality+double(any(abs(a.e)==a.kb)); m.violations=m.violations+double(margin<0); m.max_excess=max(m.max_excess,max(0,-margin));
 case 'control'
  cmd=varargin{1}; u=varargin{2}; Ts=varargin{3}; assert(isequal(size(u),[4 1])&&all(isfinite(u))&&all(abs(u)<=60)&&isequal(cmd,u));
  if ~isempty(m.last_applied), m.DU2=m.DU2+sum((u-m.last_applied).^2)/Ts; end
  m.last_applied=u; m.control_ticks=m.control_ticks+1; m.peak_command=max(m.peak_command,abs(cmd)); m.peak_applied=max(m.peak_applied,abs(u));
 case 'step'
  a=varargin{1}; u=varargin{2}; h=varargin{3};
  assert(numel(a)==4&&all(abs(u)<=60)); w=h*[1 2 2 1]/6;
  for i=1:4
   m.axisE2=m.axisE2+w(i)*a(i).e.^2; m.axisDE2=m.axisDE2+w(i)*a(i).ev.^2;
   m.IAE=m.IAE+w(i)*abs(a(i).e); m.ITAE=m.ITAE+w(i)*a(i).t*abs(a(i).e);
   m.violation_duration=m.violation_duration+w(i)*double(any(abs(a(i).e)>a(i).kb));
  end
  m.steps=m.steps+1; m.T=m.steps*h; m.U2=m.U2+h*sum(u.^2); m.J=500*sum(m.axisE2)+.1*m.U2;
  m.saturation_duration=m.saturation_duration+h*double(any(abs(u)==60));
 case 'final'
  horizon=varargin{1}; m.full_horizon=abs(m.T-horizon)<=1e-12; m.E2=sum(m.axisE2); m.DE2=sum(m.axisDE2);
  if m.T>0, m.RMSE_axis=sqrt(m.axisE2/m.T); m.RMSE_vector=sqrt(m.E2/m.T); m.RMSE_aggregate=sqrt(m.E2/(4*m.T)); else, m.RMSE_axis=[]; m.RMSE_vector=[]; m.RMSE_aggregate=[]; end
 otherwise, error('T004:MetricAction','Unknown metric action');
end
end

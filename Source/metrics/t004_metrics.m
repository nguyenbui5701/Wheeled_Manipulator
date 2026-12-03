function m=t004_metrics(m,action,varargin)
% Streaming common metrics; separate observed raw extrema and completed-step quadrature.
switch action
 case 'init'
  m=struct('steps',0,'T',0,'axisE2',zeros(4,1),'axisDE2',zeros(4,1),'IAE',zeros(4,1),'ITAE',zeros(4,1),...
   'U2',0,'DU2',0,'J',0,'min_margin',[],'max_ratio',[],'violation_duration',0,'saturation_duration',0,...
   'peak_command',zeros(4,1),'peak_applied',zeros(4,1),'observed',0,'equality',0,'violations',0,'max_excess',0,'last_applied',[],'control_ticks',0,'command_ticks',0,'attempted_ticks',0,'last_attempted',[],'attempted_DU2',0,'peak_completed_applied',zeros(4,1));
 case 'observe'
  a=varargin{1}; assert(all(isfinite([a.e;a.kb]))&&all(a.kb>0));
  margin=min(a.kb-abs(a.e)); ratio=max(abs(a.e)./a.kb);
  if isempty(m.min_margin), m.min_margin=margin; m.max_ratio=ratio; else, m.min_margin=min(m.min_margin,margin); m.max_ratio=max(m.max_ratio,ratio); end
  m.observed=m.observed+1; m.equality=m.equality+double(any(abs(a.e)==a.kb)); m.violations=m.violations+double(margin<0); m.max_excess=max(m.max_excess,max(0,-margin));
 case 'control'
  cmd=varargin{1}; u=varargin{2}; Ts=varargin{3}; assert(isequal(size(u),[4 1])&&all(isfinite(u))&&all(abs(u)<=60)&&isequal(cmd,u));
  if ~isempty(m.last_applied), m.DU2=m.DU2+sum((u-m.last_applied).^2)/Ts; end
  m.last_applied=u; m.control_ticks=m.control_ticks+1; m.peak_command=max(m.peak_command,abs(cmd)); m.peak_applied=max(m.peak_applied,abs(u));
 case 'command'
  cmd=varargin{1}; assert(isequal(size(cmd),[4 1])&&all(isfinite(cmd))&&all(abs(cmd)<=60));
  m.command_ticks=m.command_ticks+1; m.peak_command=max(m.peak_command,abs(cmd));
 case 'attempt'
  u=varargin{1}; Ts=varargin{2}; assert(isequal(size(u),[4 1])&&all(isfinite(u))&&all(abs(u)<=60)&&Ts==.05);
  if ~isempty(m.last_attempted), m.attempted_DU2=m.attempted_DU2+sum((u-m.last_attempted).^2)/Ts; end
  m.last_attempted=u; m.attempted_ticks=m.attempted_ticks+1; m.peak_applied=max(m.peak_applied,abs(u));
 case 'completed_control'
  u=varargin{1}; Ts=varargin{2}; assert(isequal(size(u),[4 1])&&all(isfinite(u))&&all(abs(u)<=60)&&Ts==.05);
  if ~isempty(m.last_applied), m.DU2=m.DU2+sum((u-m.last_applied).^2)/Ts; end
  m.last_applied=u; m.control_ticks=m.control_ticks+1; m.peak_completed_applied=max(m.peak_completed_applied,abs(u));
 case 'interval'
  k=varargin{1}; cmd=varargin{2}; u=varargin{3}; attempted=varargin{4}; n=varargin{5}; phase=varargin{6};
  assert(isnumeric(k)&&isscalar(k)&&isfinite(k)&&k>=0&&k==fix(k)&&islogical(attempted)&&isscalar(attempted)&&isnumeric(n)&&isscalar(n)&&n==fix(n)&&n>=0&&n<=5&&ischar(phase));
  assert((isempty(cmd)&&isempty(u)&&~attempted&&n==0)||(isequal(size(cmd),[4 1])&&all(isfinite(cmd))&&all(abs(cmd)<=60)&&isequal(cmd,u)));
  assert(n==0||attempted); assert(strcmp(phase,'COMPLETE')==(n==5));
  actual=[]; if attempted, actual=u; end
  status='NO_ACCEPTED_DURATION'; if n==5, status='COMPLETE'; elseif n>0, status='PARTIAL'; end
  m=struct('tick',k,'t_start',k*.05,'t_planned_end',(k+1)*.05,'t_accepted_end',(5*k+n)*.01,'completed_substeps',n,'completed_duration',n*.01,'command',cmd,'applied',actual,'attempted',attempted,'status',status,'phase',phase);
 case 'plot_data'
  I=varargin{1};
  m=struct('t',zeros(0,1),'command',zeros(0,4),'applied',zeros(0,4),'tc',zeros(0,1),'cc',zeros(0,4),'ta',zeros(0,1),'aa',zeros(0,4));
  for j=1:numel(I)
   v=I{j};
   if v.completed_duration>0
    assert(v.attempted&&~isempty(v.command)&&~isempty(v.applied));
    if ~isempty(m.t)&&abs(m.t(end)-v.t_start)>1e-12
     m.t(end+1,1)=NaN; m.command(end+1,:)=NaN; m.applied(end+1,:)=NaN;
    end
    m.t=[m.t;v.t_start;v.t_accepted_end]; m.command=[m.command;v.command';v.command']; m.applied=[m.applied;v.applied';v.applied'];
   else
    if ~isempty(v.command), m.tc(end+1,1)=v.t_start; m.cc(end+1,:)=v.command'; end
    if v.attempted, m.ta(end+1,1)=v.t_start; m.aa(end+1,:)=v.applied'; end
   end
  end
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

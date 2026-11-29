function report=t003_metric_tests(out)
% Small exact analytic fixtures exercise production metric function.
h=.01; z=zeros(4,1); b=ones(4,1); r=struct('ok',true,'t',0,'e',z,'ev',z,'kb',b,'tau_cmd',z,'tau_log',z,'weight_norm',0);
records={}; names={'constant','linear','stage_spike','partial','equality','grid_DU2'};
for k=1:numel(names)
    nodes={r;r;r}; nodes{2}.t=h; nodes{3}.t=2*h; stages=repmat({r},2,4); N=2; T=2*h;
    offset=[0,.5,.5,1]; for i=1:2, for j=1:4, stages{i,j}.t=(i-1)*h+offset(j)*h; end, end
    % Each case specifies explicit expected metrics independently.
    switch names{k}
        case 'constant'
            for i=1:2, for j=1:4, stages{i,j}.e=.25*b; stages{i,j}.ev=2*b; stages{i,j}.tau_cmd=3*b; stages{i,j}.tau_log=3*b; end,end
            expected=[4*.25^2*T,4*4*T,4*9*T,500*(4*.25^2*T)+.1*(4*9*T),0];
        case 'linear'
            for i=1:2, for j=1:4, stages{i,j}.e=stages{i,j}.t*b; end,end
            expected=[4*T^3/3,0,0,500*4*T^3/3,0];
        case 'stage_spike'
            stages{1,2}.tau_cmd=[100;0;0;0]; stages{1,2}.tau_log=[60;0;0;0];
            expected=[0,0,h/3*3600,.1*h/3*3600,0];
        case 'partial'
            N=1; expected=[0,0,0,0,0]; stages{2,1}.ok=false; stages{2,1}.e=2*b;
        case 'equality'
            stages{1,2}.e=b; expected=[4*h/3,0,0,500*4*h/3,0];
        case 'grid_DU2'
            nodes{2}.tau_cmd=b; nodes{2}.tau_log=b; nodes{3}.tau_cmd=2*b; nodes{3}.tau_log=2*b;
            expected=[0,0,0,0,8/h];
    end
    a=struct('id',names{k},'nodes',{nodes},'stages',{stages},'N',N,'h',h,'requested',T,'expected',expected,'passed',false);
    try
        m=t003_metrics(nodes,stages,N,h,T); v=[m.E2,m.DE2,m.U2,m.J,m.DU2];
        ok=norm(v-expected)<=1e-10*max(1,norm(expected));
        if k==3, ok=ok&&m.raw_peak_cmd==100&&m.raw_peak_applied==60&&abs(m.sat_duration_any-h/3)<1e-12; end
        if k==4, ok=ok&&~m.full_horizon&&m.T==h&&m.raw_observed_violation&&m.raw_failed_evaluations==1; end
        if k==5, ok=ok&&m.raw_observed_violation&&m.raw_max_ratio==1&&abs(m.violation_duration_any-h/3)<1e-12; end
        a.actual=m; a.residual=v-expected; a.passed=ok;
    catch E, a.error=getReport(E,'extended','hyperlinks','off'); end
    records{end+1}=a;
end
save(fullfile(out,'metric_unit_raw.mat'),'records'); report=struct('count',numel(records),'failures',sum(~cellfun(@(r)r.passed,records)));
report.pass=report.failures==0; t003_json(fullfile(out,'metric_unit_summary.json'),report);
end

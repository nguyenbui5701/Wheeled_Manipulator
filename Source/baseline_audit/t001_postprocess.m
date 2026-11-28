function t001_postprocess(inputs,rawFile,out,id,T)
% Run historical script unchanged in function-local workspace and child process.
before=t001_inventory(inputs);
raw=load(rawFile);
t=raw.t; y=raw.y; y1=raw.y1; utol=raw.utol;
assert(numel(t)==round(T/.01)+1&&isequal(t,raw.tout)&&...
    max(abs(t-(0:round(T/.01))'*.01))<=1e-9,'T001:PostHorizon','Invalid full grid.');
if contains(id,'CAP60')
    tau_log=raw.tau_log; applied=tau_log; command=raw.tau_cmd;
    assert(isequal(command,utol)&&isequal(applied,min(max(command,-60),60)));
else
    applied=utol; command=utol;
end
m=t001_metrics(t,y(:,1:4),y(:,5:8),y1(:,11:14),y1(:,15:18),y1(:,[19 19 20 20]),applied,T);
assert(max(abs(m.raw.reference_max_abs_difference))<=1e-10,'T001:Reference','Position reference mismatch.');
kbExpected=.4*exp(-2*t)+.1;
assert(max(abs(y1(:,19:20)-kbExpected),[],'all')<=1e-10,'T001:BoundLog','Bound mismatch.');
oldvis=get(groot,'DefaultFigureVisible'); set(groot,'DefaultFigureVisible','off');
cleanup=onCleanup(@()set(groot,'DefaultFigureVisible',oldvis));
% Do not set J_REF or edit SAVE_RESULTS. Export historical outputs independently.
run(fullfile(inputs,'plot_result.m'));
assert(hasTorque&&T_end==T&&T_start==0,'T001:Historical','Historical evaluation incomplete.');
expected=[m.grid.E2_legacy,m.grid.DE2_legacy,m.grid.U2,m.DU2_historical_gradient,...
    500*m.grid.E2_legacy+.1*m.grid.U2];
actual=[E2,DE2,U2,DU2,J_cost_finite];
assert(all(abs(expected-actual)<=1e-8.*max(1,abs(expected))),'T001:HistoricalMismatch','Historical and independent metrics differ.');
writetable(summaryTable,fullfile(out,'historical_summary.csv'));
writetable(axisMetrics,fullfile(out,'historical_axes.csv'));
for k=1:4
    exportgraphics(figure(k),fullfile(out,sprintf('historical_%d.png',k)),'Resolution',120);
end
for k=1:4, close(figure(k)); end
% Independent figures from raw trace; no use of command for applied metrics.
Xraw=y(:,1:4); ref=[.2*t+.65,-.1*sin(.2*pi*t)+.75,.2*t+.4,.1+zeros(size(t))];
e=Xraw-ref; labels={'xee','yee','xm','ym'};
fig=figure('Visible','off'); tiledlayout(2,2);
for k=1:4
    nexttile; plot(t,Xraw(:,k),t,ref(:,k),'--'); grid on; title(labels{k}); xlabel('s'); ylabel('m'); legend('Actual','Reference');
end
exportgraphics(fig,fullfile(out,'tracking.png'),'Resolution',120); close(fig);
fig=figure('Visible','off'); tiledlayout(2,2);
for k=1:4
    nexttile; plot(t,e(:,k),t,kbExpected,'r--',t,-kbExpected,'r--'); grid on; title(labels{k}); xlabel('s'); ylabel('m');
end
exportgraphics(fig,fullfile(out,'error_bounds.png'),'Resolution',120); close(fig);
fig=figure('Visible','off'); tiledlayout(2,2);
for k=1:4
    nexttile; plot(t,command(:,k),'--',t,applied(:,k)); yline(60,':'); yline(-60,':'); grid on; title(sprintf('Torque %d',k)); xlabel('s'); ylabel('Nm'); legend('Command','Applied');
end
exportgraphics(fig,fullfile(out,'torque_cmd_applied.png'),'Resolution',120); close(fig);
fig=figure('Visible','off'); plot(t,cumtrapz(t,500*sum(e.^2,2)+.1*sum(applied.^2,2))); grid on; xlabel('s'); ylabel('Cumulative J');
exportgraphics(fig,fullfile(out,'cumulative_J.png'),'Resolution',120); close(fig);
m.command_peak_axis=max(abs(command),[],1); m.command_peak=max(m.command_peak_axis);
t001_json(fullfile(out,'independent_metrics.json'),m);
after=t001_inventory(inputs); assert(isequal(before,after),'T001:Integrity','Input changed.');
d=dir(fullfile(out,'*.png')); hashes=struct('name',{},'sha256',{});
for k=1:numel(d), hashes(k)=struct('name',d(k).name,'sha256',t001_sha256(fullfile(out,d(k).name))); end
t001_json(fullfile(out,'postprocess_receipt.json'),struct('status','PASS','case_id',id,'raw_sha256',t001_sha256(rawFile),...
    'historical_torque_source',torqueSource,'historical_actual',actual,'historical_expected',expected,'plots',hashes,'pre',before,'post',after));
end

function t003_plots(out,label,nodes,m,N,h)
if isempty(nodes)||~nodes{1}.ok, return; end
t=(0:N)'*h; X=zeros(N+1,4); Xd=X; e=X; kb=X; u=X; a=X; W=zeros(N+1,1);
for i=1:N+1
    r=nodes{i}; X(i,:)=r.X'; Xd(i,:)=r.Xd'; e(i,:)=r.e'; kb(i,:)=r.kb';
    u(i,:)=r.tau_cmd'; a(i,:)=r.tau_log'; W(i)=r.weight_norm;
end
data={X,Xd;e,kb;u,a}; names={'tracking','error_bounds','torque'};
for j=1:3
    f=figure('Visible','off'); c=onCleanup(@()close(f)); tiledlayout(2,2);
    for i=1:4
        nexttile;
        if j==2, plot(t,e(:,i),t,kb(:,i),'r--',t,-kb(:,i),'r--');
        else, plot(t,data{j,1}(:,i),t,data{j,2}(:,i),'--'); end
        grid on; xlabel('s'); title(sprintf('%s axis %d',names{j},i),'Interpreter','none');
    end
    exportgraphics(f,fullfile(out,[label '_' names{j} '.png']),'Resolution',100); clear c
end
f=figure('Visible','off'); c=onCleanup(@()close(f)); tiledlayout(2,1);
nexttile; plot(t,m.J_cumulative); grid on; ylabel('Cumulative J');
nexttile; plot(t,W); grid on; ylabel('||W||_F'); xlabel('s');
exportgraphics(f,fullfile(out,[label '_cost_weights.png']),'Resolution',100);
end

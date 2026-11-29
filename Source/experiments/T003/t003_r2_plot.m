function t003_r2_plot(out,label,A,m,W)
% Compact accepted-node numeric plots; columns t X Xd e kb cmd applied.
if isempty(A), return; end
t=A(:,1); pairs=[2 6;10 14;18 22]; names={'tracking','error_bounds','torque'};
for j=1:3
 f=figure('Visible','off'); c=onCleanup(@()close(f)); tiledlayout(2,2);
 for i=1:4
  nexttile; a=A(:,pairs(j,1)+i-1); b=A(:,pairs(j,2)+i-1);
  if j==2, plot(t,a,t,b,'r--',t,-b,'r--'); else, plot(t,a,t,b,'--'); end
  grid on; xlabel('s'); title(sprintf('%s axis %d',names{j},i),'Interpreter','none');
 end
 exportgraphics(f,fullfile(out,[label '_' names{j} '.png']),'Resolution',100); clear c
end
f=figure('Visible','off'); c=onCleanup(@()close(f)); tiledlayout(2,1);
nexttile; plot(t,m.J_cumulative); grid on; ylabel('Cumulative J');
nexttile; plot(t,W); grid on; ylabel('||W||_F'); xlabel('s');
exportgraphics(f,fullfile(out,[label '_cost_weights.png']),'Resolution',100);
end

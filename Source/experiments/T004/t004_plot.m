function t004_plot(out,P,I)
% Accepted grid only. Partial horizon clearly named by terminal receipt.
assert(size(P,2)==26&&size(P,1)>=1); if nargin<3, I={}; end
names={'tracking','bounds','torque','cost'};
for k=1:4
 fig=figure('Visible','off'); cleanup=onCleanup(@()close(fig));
 switch k
  case 1, plot(P(:,1),P(:,2:5),'-',P(:,1),P(:,6:9),'--'); ylabel('X and Xd (m)');
  case 2, plot(P(:,1),P(:,10:13),'-',P(:,1),P(:,14:17),'--',P(:,1),-P(:,14:17),'--'); ylabel('e and bounds (m)');
  case 3
   g=t004_metrics([],'plot_data',I); plot(g.t,g.command,'-'); hold on; plot(g.t,g.applied,'--');
   if ~isempty(g.tc), plot(g.tc,g.cc,'x','LineStyle','none'); end
   if ~isempty(g.ta), plot(g.ta,g.aa,'o','LineStyle','none'); end
   ylabel('command / applied (Nm); x command, o attempted');
  case 4, plot(P(:,1),P(:,26)); ylabel('Common cumulative J');
 end
 xlabel('Time (s)'); grid on; exportgraphics(fig,fullfile(out,[names{k} '.png'])); clear cleanup
end
end

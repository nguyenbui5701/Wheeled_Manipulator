function spec=t004_clusters(cluster)
% Q12 permanently closed. Later tokens require separate exact-head SA release.
switch cluster
 case {'Q1','Q2','Q1_REMAINDER_R1','Q2_R1','Q4'}, error('T004:Retired','Historical admission closed or superseded');
 case 'Q3', T=0; mode=''; prereq='Q12_SCOPED_ACCEPTED';
 case 'Q5a', T=5; mode='ZERO'; prereq='Q3';
 case 'Q5b', T=5; mode='PAPER_OPPOSING'; prereq='Q5a';
 case {'Q6_ZERO','Q6_PAPER_OPPOSING'}, error('T004:Held','Q6 requires separate scientific release');
 otherwise, error('T004:Cluster','Unknown cluster');
end
spec=struct('kind',cluster,'T',T,'mode',mode,'prereq',prereq,'token',['SA_T004_Q34_R1_' upper(cluster) '_GO'],'min_free',2e9,'min_ram',2*2^30);
end

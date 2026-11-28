function spec=t004_clusters(cluster)
% Prospective independent runtime admissions; no token granted by this source.
switch cluster
 case {'Q1','Q2'}, error('T004:Retired','Old Q1/Q2 authorization permanently retired');
 case 'Q1_REMAINDER_R1', T=0; mode=''; prereq='';
 case 'Q2_R1', T=0; mode=''; prereq='Q1_COMBINED_R1';
 case 'Q3', T=0; mode=''; prereq='Q2';
 case 'Q4', T=1; mode='ZERO'; prereq='Q3';
 case 'Q5a', T=5; mode='ZERO'; prereq='Q4';
 case 'Q5b', T=5; mode='PAPER_OPPOSING'; prereq='Q4';
 case 'Q6_ZERO', T=50; mode='ZERO'; prereq='Q5a';
 case 'Q6_PAPER_OPPOSING', T=50; mode='PAPER_OPPOSING'; prereq='Q5b';
 otherwise, error('T004:Cluster','Unknown cluster');
end
spec=struct('kind',cluster,'T',T,'mode',mode,'prereq',prereq,'token',['SA_T004_' upper(cluster) '_GO'],'min_free',2e9,'min_ram',2*2^30);
end

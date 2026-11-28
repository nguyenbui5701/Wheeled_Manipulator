function rows=t003_fv_metric_probe_r2(inputs)
% Affected metric adapter only, no repeated compatibility probe.
rows=cell(1,8);
for k=1:8
 a=load(inputs.smoke{k}.path,'nodes','stages','result');
 assert(isequal(size(a.nodes),[11 1])&&isequal(size(a.stages),[10 4]));
 A=zeros(23,51); A(:,1)=t003_fv_cache_r2(a.nodes{1});
 for i=1:10
  for j=1:4, A(:,1+5*(i-1)+j)=t003_fv_cache_r2(a.stages{i,j}); end
  A(:,1+5*i)=t003_fv_cache_r2(a.nodes{i+1});
 end
 h=a.result.h; x=t003_metrics(a.nodes,a.stages,10,h,10*h);
 y=t003_metrics_r2(@(i,j)t003_fv_metric_record_r2(A,10,i,j),10,h,10*h);
 rows{k}=struct('label',a.result.label,'residual',t003_compare_r2(x,y,false),'status','PASS');
end
end

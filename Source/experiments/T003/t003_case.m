function result=t003_case(out,p,ID,mode,h,T,label)
% One independent predeclared trajectory; no retries or numerical fallback.
assert(any(strcmp(mode,{'ZERO','PAPER_OPPOSING'}))&&any(h==[.01,.005,.0025])&&any(T==[.1,50]));
N=round(T/h); assert(abs(N*h-T)<1e-12);
y=p.x0; if any(strcmp(ID,{'B2','B3'})), y=[y;zeros(100,1)]; end
nodes=cell(N+1,1); stages=cell(N,4); failure=[]; completed=0;
[nodes{1},~]=t003_eval(0,y,p,ID,mode,0,0);
if ~nodes{1}.ok, failure=nodes{1}; end
for i=1:N
    if ~isempty(failure), break; end
    t=(i-1)*h;
    [stages{i,1},k1]=t003_eval(t,y,p,ID,mode,i,1);
    if ~stages{i,1}.ok, failure=stages{i,1}; break; end
    [stages{i,2},k2]=t003_eval(t+h/2,y+h*k1/2,p,ID,mode,i,2);
    if ~stages{i,2}.ok, failure=stages{i,2}; break; end
    [stages{i,3},k3]=t003_eval(t+h/2,y+h*k2/2,p,ID,mode,i,3);
    if ~stages{i,3}.ok, failure=stages{i,3}; break; end
    [stages{i,4},k4]=t003_eval(t+h,y+h*k3,p,ID,mode,i,4);
    if ~stages{i,4}.ok, failure=stages{i,4}; break; end
    candidate=y+h*(k1+2*k2+2*k3+k4)/6;
    [nodes{i+1},~]=t003_eval(i*h,candidate,p,ID,mode,i,0);
    if ~nodes{i+1}.ok, failure=nodes{i+1}; break; end
    y=candidate; completed=i;
end
nodes=nodes(~cellfun(@isempty,nodes));
last=find(any(~cellfun(@isempty,stages),2),1,'last');
if isempty(last), last=0; end
stages=stages(1:last,:);
status='PASS'; if completed~=N||~isempty(failure), status='FAIL'; end
result=struct('ID',ID,'mode',mode,'h',h,'requested_T',T,'completed',completed,'status',status,'label',label,'failure',failure);
% Save raw before metrics/plots; never count a failed step in quadrature.
save(fullfile(out,[label '_raw.mat']),'nodes','stages','result','p','-v7.3');
try
    metrics=t003_metrics(nodes,stages,completed,h,T); result.metrics=metrics;
    save(fullfile(out,[label '_metrics.mat']),'metrics','result');
    t003_json(fullfile(out,[label '_receipt.json']),result);
    t003_plots(out,label,nodes,metrics,completed,h);
catch E
    % Retain the already written raw trace and distinguish evidence failure.
    result.status='FAIL_EVIDENCE'; result.evidence_error=getReport(E,'extended','hyperlinks','off');
    t003_json(fullfile(out,[label '_receipt.json']),result);
end
end

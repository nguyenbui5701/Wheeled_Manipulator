function result=t003_case_r2(outputRoot,p,ID,mode,h,T,label,provenance)
% Scientific entrypoint intentionally held. Separate future release must review guard.
error('R2:ScientificHeld','No scientific trajectory authorization.');
assert(any(strcmp(mode,{'ZERO','PAPER_OPPOSING'}))&&any(h==[.01,.005,.0025])&&any(T==[.1,50]));
N=round(T/h); assert(abs(N*h-T)<1e-12);
meta=struct('schema',1,'p',p,'ID',ID,'mode',mode,'h',h,'T',T,'label',label,'N',N,'x0',p.x0,'W0',zeros(0,4),'provenance',provenance);
if any(strcmp(ID,{'B2','B3'})), meta.W0=zeros(25,4); end
writer=t003_writer_r2(outputRoot,meta);
y=p.x0; if any(strcmp(ID,{'B2','B3'})), y=[y;zeros(100,1)]; end
failure=[]; completed=0;
[record0,~]=t003_eval(0,y,p,ID,mode,0,0); writer.append(record0);
if ~record0.ok, failure=record0; end
for i=1:N
    if ~isempty(failure), break; end
    t=(i-1)*h;
    [record1,k1]=t003_eval(t,y,p,ID,mode,i,1); writer.append(record1);
    if ~record1.ok, failure=record1; break; end
    [record2,k2]=t003_eval(t+h/2,y+h*k1/2,p,ID,mode,i,2); writer.append(record2);
    if ~record2.ok, failure=record2; break; end
    [record3,k3]=t003_eval(t+h/2,y+h*k2/2,p,ID,mode,i,3); writer.append(record3);
    if ~record3.ok, failure=record3; break; end
    [record4,k4]=t003_eval(t+h,y+h*k3,p,ID,mode,i,4); writer.append(record4);
    if ~record4.ok, failure=record4; break; end
    candidate=y+h*(k1+2*k2+2*k3+k4)/6;
    [recordN,~]=t003_eval(i*h,candidate,p,ID,mode,i,0); writer.append(recordN);
    if ~recordN.ok, failure=recordN; break; end
    y=candidate; completed=i;
end
writer.finish();
[get,summary]=t003_chunk_reader_r2(writer.root);
assert(summary.completed==completed&&strcmp(summary.status,'RAW_COMMITTED'));
result=struct('ID',ID,'mode',mode,'h',h,'requested_T',T,'completed',completed,'status','FAIL','label',label,'failure',failure);
if completed==N&&isempty(failure), result.status='PASS'; end
try
 metrics=t003_metrics_r2(get,completed,h,T); result.metrics=metrics;
 A=zeros(completed+1,25); W=zeros(completed+1,1);
 if ~isempty(get(0,0))&&getNodeOK(get)
 for i=0:completed, z=get(i,0); A(i+1,:)=[z.t z.X' z.Xd' z.e' z.kb' z.tau_cmd' z.tau_log']; W(i+1)=z.weight_norm; end
 t003_r2_plot(writer.root,label,A,metrics,W);
 end
 save(fullfile(writer.root,'metrics.mat'),'metrics','result');
 result.evidence_status='METRICS_PLOTS_PUBLISHED_PENDING_SA';
 t003_json_atomic_r2(fullfile(writer.root,'FINAL.json'),result);
catch E
 result.evidence_status='FAIL_EVIDENCE'; result.evidence_error=getReport(E,'extended','hyperlinks','off');
 t003_json_atomic_r2(fullfile(writer.root,'POSTPROCESS_FAILURE.json'),result);
end
end
function b=getNodeOK(get), z=get(0,0); b=z.ok; end

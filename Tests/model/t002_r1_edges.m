function summary=t002_r1_edges(out)
% Preserve every near-singular input and method, before any final gate.
names={'PAPER_FULLTRACK','SOURCE_HALFTRACK','LEGACY_GEOMETRY'};
records=cell(12,1); singular=cell(6,1); k=0; j=0;
for cfg=1:3
 p=wmm_config(names{cfg});
 for moving=0:1
  for disturbed=0:1
   k=k+1; x=p.x0; x(5)=1e-5; u=ones(4,1); D=zeros(4,1);
   if moving, x(6:9)=[.4;-.2;.3;-.2]; end
   if disturbed, D=.2*(1:4)'; end
   a=struct('config',names{cfg},'parameters',p,'x',x,'u',u,'D',D,'moving',logical(moving),'disturbed',logical(disturbed),'error','','forms',[],'gate',false);
   try
    f=wmm_task_forms(x,u,p,D); a.forms=f;
    a.gate=all(f.pass([3 4 5]))&&f.qr_reconstruction<=1e-10&&f.qr_orthogonality<=1e-10;
   catch E
    a.error=getReport(E,'extended','hyperlinks','off');
   end
   records{k}=a;
  end
 end
 for q2=[0 pi]
  j=j+1; x=p.x0; x(5)=q2; u=ones(4,1); D=zeros(4,1);
  a=struct('config',names{cfg},'parameters',p,'x',x,'u',u,'D',D,'reduced_finite',false,'rejected',false,'error','','gate',false);
  try
   a.reduced_finite=all(isfinite(wmm_reduced(x,u,p)));
   try, wmm_task_forms(x,u,p,D);
   catch E, a.rejected=strcmp(E.identifier,'WMM:SingularJ'); a.error=E.identifier; end
   a.gate=a.reduced_finite&&a.rejected;
  catch E
   a.error=getReport(E,'extended','hyperlinks','off');
  end
  singular{j}=a;
 end
end
save(fullfile(out,'edge_raw.mat'),'records','singular');
summary=struct('count',k,'singular_count',j,'gate',all(cellfun(@(a)a.gate,records))&&all(cellfun(@(a)a.gate,singular)));
fid=fopen(fullfile(out,'edge_receipt.json'),'w','n','UTF-8'); assert(fid>=0);
fprintf(fid,'%s\n',jsonencode(struct('records',{records},'singular',{singular},'summary',summary),'PrettyPrint',true)); fclose(fid);
end

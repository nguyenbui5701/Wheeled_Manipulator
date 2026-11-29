function [r,k]=t003_eval(t,y,p,ID,mode,step,stage)
% Always return an attempted evaluation receipt, including rejected stages.
nn=any(strcmp(ID,{'B2','B3'})); x=y(1:9);
if nn, W=reshape(y(10:end),25,4); else, W=zeros(0,4); end
r=struct('t',t,'step',step,'stage',stage,'x',x,'W',W,'weight_norm',norm(W,'fro'),...
    'ok',false,'error_id','','error','','d',[],'X',[],'Xd',[],'e',[],'ev',[],'kb',[],...
    'rcondJ',NaN,'tau_cmd',[],'tau_log',[],'D',[],'Wdot',[],'rhs',[]);
k=[];
try
    % Capture measured output/bounds even if controller subsequently rejects.
    m=wmm_matrices(x,p); [Xd,vd]=wmm_reference(t); kb=wmm_bound(t);
    r.X=m.X; r.Xd=Xd; r.e=m.X-Xd; r.ev=m.dX-vd; r.kb=kb; r.rcondJ=rcond(m.J);
    [cmd,wd,d]=t003_controller(t,x,W,p,ID);
    r.d=d; r.tau_cmd=cmd; r.Wdot=wd;
    [ap,lg]=wmm_boundary(cmd,true); r.tau_log=lg.tau_log;
    [dx,~,D]=wmm_truth(t,x,ap,p,mode); r.D=D;
    k=[dx;wd(:)]; r.rhs=k;
    assert(all(isfinite(k))&&all(abs(ap)<=60),'T003:Finite','Invalid derivative or applied cap.');
    r.ok=true;
catch E
    r.error_id=E.identifier; r.error=getReport(E,'extended','hyperlinks','off');
end
end

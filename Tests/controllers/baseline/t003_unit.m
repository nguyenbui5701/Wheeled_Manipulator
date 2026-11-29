function report=t003_unit(out,p,fixtures)
ids={'B0','B1','B2','B3'}; steps=[1e-4,1e-5,1e-6]; W0=zeros(25,4); W1=.01*sin((1:25)'+(1:4));
rows=cell(72,1); n=0;
for k=1:12
    f=fixtures{k}; t=f.t; x=f.x; m=wmm_matrices(x,p); dx=[m.position_rate;zeros(4,1)];
    for i=1:4
        ID=ids{i}; nn=i>=3; blf=mod(i,2)==0;
        Ws={zeros(0,4)}; if nn, Ws={W0,W1}; end
        for z=1:numel(Ws)
            W=Ws{z}; n=n+1; r=struct('fixture',k,'ID',ID,'t',t,'x',x,'W',W,'passed',false,'error_id','','error','');
            try
                [u,wd,d]=t003_controller(t,x,W,p,ID);
                % Independent reference and FK from explicit geometry, not controller.
                [Xd,vd,ad,kb,kd,kdd]=ref(t);
                X=fk(x,p); e=X-Xd; ev=m.J*x(6:9)-vd;
                rho=zeros(4,1); drho=rho; g=50*e;
                if blf, rho=kd./kb; drho=kdd./kb-rho.^2; g=e./(kb.^2-e.^2); end
                a=vd-50*e+rho.*e; at=ad-50*ev+rho.*ev+drho.*e; zv=m.J*x(6:9)-a;
                P=zeros(0,4); F=zeros(4,1); wdExp=zeros(0,4);
                if nn
                    P=zeros(25,4);
                    for j=1:25, for l=1:4, P(j,l)=exp(-(zv(l)-(-6+.5*(j-1)))^2/1.21); end, end
                    F=sum(W.*P,1)'; wdExp=-P.*zv';
                end
                A=m.J\(at-5*zv); B=m.J\a;
                expected=-g+m.Mn*A+m.Cn*B-m.Mn*(m.J\(m.dJ*B))+F;
                fd=zeros(4,3);
                for j=1:3
                    h=steps(j); fd(:,j)=(alphaRef(t+h,x+h*dx,p,blf)-alphaRef(t-h,x-h*dx,p,blf))/(2*h);
                end
                [~,~]=t003_controller(t+.001,x,W,p,ID);
                [u2,wd2,d2]=t003_controller(t,x,W,p,ID);
                zeroeq=true; leak=0; delta=[]; expectedDelta=[];
                if nn
                    if z==1
                        uBase=t003_controller(t,x,zeros(0,4),p,ids{i-2}); zeroeq=isequal(u,uBase);
                    end
                    V=W; V(:,3)=V(:,3)+.01;
                    delta=t003_controller(t,x,V,p,ID)-u;
                    expectedDelta=[0;0;.01*sum(P(:,3));0];
                    leak=rel(delta,expectedDelta);
                end
                % Truth evaluations must not affect controller output.
                [ap,~]=wmm_boundary(u,true); [truth0,~,D0]=wmm_truth(t,x,ap,p,'ZERO');
                [truthD,~,DD]=wmm_truth(t,x,ap,p,'PAPER_OPPOSING');
                [u3,wd3,d3]=t003_controller(t,x,W,p,ID);
                repeat=isequal(u,u2,u3)&&isequal(wd,wd2,wd3)&&isequal(d,d2,d3);
                residual=[rel(u,expected),rel(d.X,f.expected_X),rel(d.Xd,Xd),rel(d.vd,vd),rel(d.kb,kb),...
                    rel(d.alpha,a),rel(d.adot,at),rel(d.z,zv),rel(d.g,g),rel(d.phi,P),rel(d.F,F),rel(wd,wdExp),leak];
                fdres=arrayfun(@(j)rel(fd(:,j),d.adot),1:3);
                r.actual=struct('tau',u,'Wdot',wd,'diag',d,'fd',fd,'delta',delta,'truth_zero',truth0,'truth_disturbed',truthD,'D0',D0,'DD',DD);
                r.expected=struct('tau',expected,'Wdot',wdExp,'phi',P,'alpha',a,'adot',at,'z',zv,'g',g,'F',F,'delta',expectedDelta);
                r.analytic=residual; r.fd=fdres; r.zeroeq=zeroeq; r.repeat=repeat;
                r.passed=all(residual<=1e-10)&&all(fdres<=1e-6)&&zeroeq&&repeat&&isequal(size(wd),size(wdExp));
            catch E
                r.error_id=E.identifier; r.error=getReport(E,'extended','hyperlinks','off');
            end
            rows{n}=r;
        end
    end
end
save(fullfile(out,'controller_unit_raw.mat'),'rows','fixtures','steps','W0','W1');
edges={}; x=fixtures{1}.x; z=zeros(4,1); kb=.5*ones(4,1);
for i=1:4
    ID=ids{i}; W=zeros(0,4); if i>=3, W=W0; end
    for q=[0,pi,1e-13]
        y=x; y(5)=q; edges{end+1}=reject([ID '_singular'],struct('t',0,'x',y,'W',W,'ID',ID),@()t003_controller(0,y,W,p,ID),'T003:SingularJ');
    end
    y=x; y(2)=NaN; edges{end+1}=reject([ID '_invalid_x'],struct('t',0,'x',y,'W',W),@()t003_controller(0,y,W,p,ID),'T003:Input');
    edges{end+1}=reject([ID '_invalid_t'],struct('t',NaN,'x',x,'W',W),@()t003_controller(NaN,x,W,p,ID),'T003:Input');
    bad=ones(2,2); edges{end+1}=reject([ID '_invalid_W'],struct('x',x,'W',bad),@()t003_controller(0,x,bad,p,ID),'T003:Weight');
    % regular near-singular guard at q2=1e-5, use B0 or B2 with no BLF domain stop.
    if mod(i,2)==1
        y=x; y(5)=1e-5; r=struct('id',[ID '_near_admit'],'input',struct('x',y,'W',W),'passed',false);
        try, [a,b,c]=t003_controller(0,y,W,p,ID); r.actual=struct('tau',a,'Wdot',b,'rcondJ',c.rcondJ); r.expected='finite and rcondJ>1e-10'; r.passed=all(isfinite([a;b(:)]))&&c.rcondJ>1e-10;
        catch E, r.error=E.message; end
        edges{end+1}=r;
    end
end
for s=[-1,1]
    e=z; e(1)=s*kb(1);
    edges{end+1}=reject('BLF_equality',struct('e',e,'kb',kb),@()t003_virtual(e,z,z,z,kb,z,z,true),'T003:BLFDomain');
    e(1)=s*.51;
    edges{end+1}=reject('BLF_outside',struct('e',e,'kb',kb),@()t003_virtual(e,z,z,z,kb,z,z,true),'T003:BLFDomain');
end
for c=-6:.5:6
    [P,F,wd]=t003_rbf(c*ones(4,1),W1); row=round((c+6)*2)+1;
    edges{end+1}=struct('id','Gaussian_center','input',c,'actual',P(row,:),'expected',ones(1,4),'passed',isequal(P(row,:),ones(1,4)));
end
cmd=[61;-61;60;-60]; [ap,lg]=wmm_boundary(cmd,true);
edges{end+1}=struct('id','physical_cap','input',cmd,'actual',lg,'expected',[60;-60;60;-60],'passed',isequal(ap,[60;-60;60;-60])&&isequal(lg.tau_log,ap)&&isequal(lg.tau_cmd,cmd));
% Full-controller outside-domain and non-BLF observation.
y=x; y(1)=y(1)+1;
for i=[2,4]
    W=zeros(0,4); if i==4, W=W0; end
    edges{end+1}=reject([ids{i} '_outside'],struct('t',0,'x',y,'W',W),@()t003_controller(0,y,W,p,ids{i}),'T003:BLFDomain');
end
for i=[1,3]
    W=zeros(0,4); if i==3, W=W0; end
    r=struct('id',[ids{i} '_outside_observed'],'input',struct('x',y,'W',W),'passed',false);
    try, [u,wd,d]=t003_controller(0,y,W,p,ids{i}); r.actual=struct('u',u,'wd',wd,'ratio',d.ratio); r.expected='finite; ratio>=1'; r.passed=all(isfinite([u;wd(:)]))&&any(d.ratio>=1);
    catch E, r.error=E.message; end
    edges{end+1}=r;
end
save(fullfile(out,'controller_edges_raw.mat'),'edges'); t003_json(fullfile(out,'controller_edges.json'),edges);
report=struct('regular_fixtures',12,'controller_evaluations',n,'regular_failures',sum(~cellfun(@(r)r.passed,rows)),...
    'edge_count',numel(edges),'edge_failures',sum(~cellfun(@(r)r.passed,edges)));
report.pass=report.regular_failures==0&&report.edge_failures==0; t003_json(fullfile(out,'controller_unit_summary.json'),report);
end
function r=reject(id,input,fn,expected)
r=struct('id',id,'input',input,'expected',expected,'actual','NO_ERROR','passed',false);
try, fn(); catch E, r.actual=E.identifier; r.error=E.message; end
r.passed=strcmp(r.actual,expected);
end
function v=rel(a,b)
v=norm(a-b,'fro')/max(1,norm(b,'fro'));
end
function X=fk(x,p)
e=@(a)[cos(a);sin(a)]; pm=x(1:2)+p.d*e(x(3));
X=[pm+p.l1*e(x(3)+x(4))+p.l2*e(x(3)+x(4)+x(5));pm];
end
function [X,v,a,k,kd,kdd]=ref(t)
% Analytic continuation at t=-h only for central difference at t=0.
X=[.2*t+.65;-.1*sin(.2*pi*t)+.75;.2*t+.4;.1];
v=[.2;-.02*pi*cos(.2*pi*t);.2;0]; a=[0;.004*pi^2*sin(.2*pi*t);0;0];
k=(.4*exp(-2*t)+.1)*ones(4,1); kd=-.8*exp(-2*t)*ones(4,1); kdd=1.6*exp(-2*t)*ones(4,1);
end
function a=alphaRef(t,x,p,blf)
[X,v,~,k,kd]=ref(t); e=fk(x,p)-X; a=v-50*e;
if blf, a=a+kd./k.*e; end
end

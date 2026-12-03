function report=t004_fixtures(cluster,out,manifest)
% Prospective actual MATLAB fixtures. One durable outcome per ordered ID.
offset=0;
if strcmp(cluster,'Q1_REMAINDER_R1'), expected=manifest.Q1(3:8); offset=2;
elseif strcmp(cluster,'Q2_R1'), expected=manifest.Q2;
elseif strcmp(cluster,'Q3'), expected=manifest.Q3;
else, error('T004:Retired','Old or unknown fixture admission'); end
actual={}; report=struct('status','HOLD','cluster',cluster,'fixtures',{{}},'next_expected','');
for i=1:numel(expected)
 id=expected{i}; row=struct('id',id,'status','HOLD','detail',[]); handles=sort(fopen('all')); lastwarn('');
 try
  row.detail=runFixture(id,out); row.status='PASS';
 catch E
  row.error_id=E.identifier; row.error=getReport(E,'extended','hyperlinks','off'); row.stack=E.stack;
 end
 row.handles_before=handles; row.handles_after=sort(fopen('all')); [row.warning,row.warning_id]=lastwarn;
 if ~isequal(row.handles_before,row.handles_after)||~isempty(row.warning), row.status='HOLD'; end
 t004_io('json',fullfile(out,sprintf('fixture_%02d_%s.json',i+offset,id)),row);
 actual{end+1}=row; fprintf('%s %s %s\n',cluster,id,row.status);
 if ~strcmp(row.status,'PASS'), report.next_expected=id; break; end
end
report.fixtures=actual; report.count=numel(actual);
if numel(actual)==numel(expected)&&all(cellfun(@(x)strcmp(x.status,'PASS'),actual)), report.status='FIXTURES_RECORDED_PENDING_SA'; end
end
function q=runFixture(id,out)
cfg=n0_config(); p=wmm_config('PAPER_FULLTRACK'); x=p.x0; z=zeros(80,1); up=zeros(4,1);
x1=x+[.02;-.03;.1;-.05;.08;.1;-.2;.05;-.03];
z1=repmat([.12;-.08;.03;-.02],20,1)+(0:79)'*.0001; up1=[.01;-.02;.03;-.04]; tk=.1;
q=struct();
switch id
 case 'API_OPTIONS'
  assert(strcmp(version('-release'),'2023b')&&~isempty(ver('optim'))&&license('test','Optimization_Toolbox')&&~isempty(which('fmincon')),'T004:Toolbox','Optimization Toolbox required');
  o=n0_options(); assert(strcmp(o.Algorithm,'sqp')&&~o.UseParallel&&~o.SpecifyObjectiveGradient&&~o.SpecifyConstraintGradient&&strcmp(o.FiniteDifferenceType,'forward')&&o.FiniteDifferenceStepSize==sqrt(eps)&&isequal(o.TypicalX,60*ones(80,1))&&o.MaxIterations==100&&o.MaxFunctionEvaluations==20000&&o.ConstraintTolerance==1e-8&&o.OptimalityTolerance==1e-6&&o.StepTolerance==1e-10&&strcmp(o.Display,'off'));
  q=struct('version',version,'toolboxes',ver,'fmincon',which('fmincon'),'algorithm',o.Algorithm,'TypicalX',o.TypicalX,'max_iterations',o.MaxIterations,'max_evals',o.MaxFunctionEvaluations,'constraint_tolerance',o.ConstraintTolerance,'optimality_tolerance',o.OptimalityTolerance,'step_tolerance',o.StepTolerance,'finite_difference',o.FiniteDifferenceType,'fd_step',o.FiniteDifferenceStepSize);
 case 'ANALYTIC_SQP'
  o=n0_options(); o.TypicalX=60*ones(2,1);
  [v,f,flag,output,lambda]=fmincon(@(a)(a(1)-2)^2+(a(2)-1)^2,[1;0],[],[],[],[],zeros(2,1),3*ones(2,1),@analyticConstraint,o);
  stationarity=2*(v-[2;1])+[1;1]*lambda.ineqnonlin-lambda.lower+lambda.upper;
  assert(flag>0&&norm(v-[1.5;.5],inf)<=1e-5&&abs(f-.5)<=1e-5&&sum(v)-2<=1e-8&&all(v>=0&v<=3)&&norm(stationarity,inf)<=1e-5);
  q=struct('solution',v,'cost',f,'exitflag',flag,'output',output,'lambda',lambda,'stationarity',stationarity);
 case 'JSON_BOUNDARIES'
  sizes=[0 1 262143 262144 262145 1048576]; q=struct('positive',{{}},'negative',{{}});
  empty=struct('payload','','unicode',char([65 9731])); overhead=numel(unicode2native([jsonencode(empty,'PrettyPrint',true) newline],'UTF-8'));
  for i=1:numel(sizes)
   n=sizes(i); if i>=3, n=n-overhead; end; assert(n>=0);
   v=struct('payload',repmat('x',1,n),'unicode',char([65 9731]));
   file=fullfile(out,sprintf('json_%d.json',sizes(i)));
   d=struct('id',sprintf('JSON_BOUNDARY_%d',sizes(i)),'status','HOLD','phase','WRITE','expected_payload_length',n);
   try
    a=t004_io('json',file,v); d.identity=a; d.phase='READ_UTF8'; b=t004_io('readjson',file);
    d.phase='SEMANTIC'; d.predicates=textPredicates(b,v); d.actual_bytes=a.bytes;
    d.expected_bytes=numel(unicode2native([jsonencode(v,'PrettyPrint',true) newline],'UTF-8'));
    d.byte_count_match=a.bytes==d.expected_bytes;
    d.boundary_match=i<3||a.bytes==sizes(i);
    d.status='PASS';
    if ~allText(d.predicates)||~d.byte_count_match||~d.boundary_match, d.status='HOLD'; end
   catch E
    d.error_id=E.identifier; d.error=getReport(E,'extended','hyperlinks','off'); d.stack=E.stack;
   end
   t004_io('json',fullfile(out,[d.id '_receipt.json']),d);
   assert(strcmp(d.status,'PASS'),'T004:JSONBoundary','Failed %s at %s',d.id,d.phase); q.positive{end+1}=d;
  end
  ids={'JSON_WRONG_TEXT','JSON_WRONG_TYPE','JSON_NULL','JSON_MALFORMED','JSON_TRUNCATED','JSON_INVALID_UTF8'};
  expected={'T004:JSONSemantic','T004:JSONSemantic','T004:JSONSemantic','T004:JSONParse','T004:JSONParse','T004:UTF8'};
  raw={unicode2native(jsonencode(struct('payload','wrong','unicode',char([65 9731]))),'UTF-8'),...
       unicode2native(jsonencode(struct('payload',1,'unicode',char([65 9731]))),'UTF-8'),...
       unicode2native(['{"payload":null,"unicode":"' char([65 9731]) '"}'],'UTF-8'),uint8('{"payload":,}'),uint8('{"payload":"x"'),...
       [uint8('{"payload":"') uint8([195 40]) uint8('","unicode":"A"}')]};
  for i=1:numel(ids)
   file=fullfile(out,[ids{i} '.bin']); d=struct('id',ids{i},'status','HOLD','expected_identifier',expected{i});
   try
    d.phase='WRITE'; d.identity=t004_io('bytes',file,uint8(raw{i})); d.phase='READ_UTF8';
    b=t004_io('readjson',file); d.phase='SEMANTIC'; d.predicates=textPredicates(b,empty);
    if i<=3
     assert(d.predicates.object&&d.predicates.fields&&~d.predicates.payload_match&&d.predicates.unicode_match,'T004:JSONIsolation','Expected isolated payload mismatch');
    end
    assert(allText(d.predicates),'T004:JSONSemantic','Wrong semantic value');
   catch E
    d.actual_identifier=E.identifier; d.error=getReport(E,'extended','hyperlinks','off'); d.stack=E.stack;
    if i<=3, phase='SEMANTIC'; else, phase='READ_UTF8'; end
    d.expected_phase=phase;
    isolated=i>3||(isfield(d,'predicates')&&d.predicates.object&&d.predicates.fields&&~d.predicates.payload_match&&d.predicates.unicode_match);
    if strcmp(E.identifier,expected{i})&&strcmp(d.phase,phase)&&isolated, d.status='PASS'; end
   end
   if ~isfield(d,'identity'), d.status='HOLD'; end
   t004_io('json',fullfile(out,[ids{i} '_receipt.json']),d);
   assert(strcmp(d.status,'PASS'),'T004:JSONNegative','Unexpected outcome %s',ids{i}); q.negative{end+1}=d;
  end
 case 'BINARY_BOUNDARIES'
  sizes=[0 1 1048575 1048576 1048577]; q=cell(1,5);
  for i=1:5
   v=uint8(mod(0:sizes(i)-1,251)); q{i}=t004_io('bytes',fullfile(out,sprintf('bin_%d.bin',sizes(i))),v);
   assert(q{i}.bytes==sizes(i));
  end
 case 'MAT_ROUNDTRIP'
  v=struct('a',zeros(0,4),'b',reshape(1:80,4,20),'c',-0.0);
  q=t004_io('mat',fullfile(out,'flat.mat'),v); a=load(q.path,'payload'); assert(isequal(typecast(a.payload.c,'uint64'),typecast(v.c,'uint64')));
 case 'ARCHIVE_AND_OWNERSHIP'
  root=fullfile(out,'api_archive'); assert(java.io.File(root).mkdir());
  t004_io('json',fullfile(root,'a.json'),struct('value',3)); t004_io('bytes',fullfile(root,'b.bin'),uint8([0 255]));
  q=t004_io('archive',root,fullfile(out,'api_fixture.zip')); assert(isfile(fullfile(out,'api_fixture.zip.sha256')));
 case 'PLOT_API'
  P=zeros(3,26); P(:,1)=[0;.01;.02]; P(:,14:17)=.5; P(:,26)=[0;1;2]; t004_plot(out,P);
  q=struct('files',{{'tracking.png','bounds.png','torque.png','cost.png'}}); assert(all(cellfun(@(n)isfile(fullfile(out,n)),q.files)));
 case 'IO_NEGATIVES'
  file=fullfile(out,'existing.bin'); before=t004_io('bytes',file,uint8(7));
  q.duplicate=reject(@()t004_io('bytes',file,uint8(8)),'T004:Exists');
  q.missing=reject(@()t004_io('hash',fullfile(out,'missing.bin')),'T004:Identity');
  q.parent=reject(@()t004_io('archive',out,fullfile(file,'no.zip')),'T004:ArchivePath');
  assert(isequal(before,t004_io('hash',file))&&~isfile(fullfile(file,'no.zip')));
 case 'MODEL_FK_DYNAMICS'
  states=[x x1 [0;0;0;0;0;.1;-.2;.03;.04]]; q=cell(1,3);
  for i=1:3
   y=states(:,i); u=z1(1:4); [d,X,V,M,C,J]=t004_oracle(y,u,p); [d0,m]=wmm_reduced(y,u,p);
   q{i}=struct('state',y,'u',u,'rhs',d0,'residual',max([near(d,d0) near(X,m.X) near(V,m.dX) near(M,m.Mn) near(C,m.Cn) near(J,m.J) near(m.En,eye(4))]),'min_eigen',min(eig(m.Mn)),'rank_J',rank(m.J));
   assert(q{i}.min_eigen>0); near(wmm_truth(.2,y,u,p,'ZERO'),d0);
  end
  assert(q{3}.rank_J<4);
  a=t004_observe(0,x,p); near(a.e,[.069;-.30486294245479856;-.3;-.1]); n0_admission(0,x,up,p,cfg);
 case 'REFERENCE_DERIVATIVE'
  q=cell(1,3); times=[0 .3 50.2];
  for i=1:3
   t=times(i); [a,b,c]=wmm_reference(t); h=1e-5;
   expected=[.2*t+.65;.75-.1*sin(.2*pi*t);.2*t+.4;.1]; near(a,expected);
   [ap,bp]=wmm_reference(t+h); [am,bm]=wmm_reference(t-h);
   assert(norm((ap-am)/(2*h)-b,inf)<1e-6&&norm((bp-bm)/(2*h)-c,inf)<1e-6);
   near(wmm_bound(t),(.4*exp(-2*t)+.1)*ones(4,1)); q{i}=struct('t',t,'X',a,'dX',b,'ddX',c);
  end
 case 'PREDICTION_COST_CONSTRAINTS'
  a=n0_predict(tk,x1,z1,p,cfg); [A,J,c]=t004_oracle_prediction(tk,x1,z1,up1,p); [c0,ceq]=n0_constraints(z1,tk,x1,p,cfg);
  assert(isequal(size(a.state),[9 21])&&isequal(size(a.X),[4 21])&&isequal(size(a.U),[4 20])&&isequal(a.U(:),z1)&&isequal(size(c0),[160 1])&&isempty(ceq));
  q.state_residual=near(a.state,A); q.cost_residual=near(n0_cost(z1,tk,x1,up1,p,cfg),J); q.constraint_residual=near(c0,c);
  q.cost=J; q.final_state=A(:,end); q.max_c=max(c); near(J,283.88737697135326);
  near(A(:,end),[.04016551475800299;-.020865783557156656;.6803732314970325;.5802741907512204;-1.296469324465295;2.9322073594488165;-.9086403917361691;-.9415847707326851;-.510179189974727]);
  near(max(c),.35777942397345563);
 case 'PREVIEW_ABA'
  a=n0_predict(49.95,x,z,p,cfg); assert(a.t(end)>50); near(a.t,49.95+(0:20)*.05); near(a.Xd(:,end),wmm_reference(50.95));
  b=n0_predict(tk,x1,z1,p,cfg); a2=n0_predict(49.95,x,z,p,cfg); assert(isequal(a,a2)&&~isequal(a,b)); q=struct('times',a.t,'terminal_reference',a.Xd(:,end));
 case 'DIRECTIONAL_FD'
  d=sin((1:80)'); q=zeros(3,3); steps=[1e-4 1e-5 1e-6];
  for i=1:3
   h=steps(i); [~,jp,cp]=t004_oracle_prediction(tk,x1,z1+h*d,up1,p); [~,jm,cm]=t004_oracle_prediction(tk,x1,z1-h*d,up1,p);
   j0=(n0_cost(z1+h*d,tk,x1,up1,p,cfg)-n0_cost(z1-h*d,tk,x1,up1,p,cfg))/(2*h);
   c0=(n0_constraints(z1+h*d,tk,x1,p,cfg)-n0_constraints(z1-h*d,tk,x1,p,cfg))/(2*h);
   q(i,:)=[h fdnear(j0,(jp-jm)/(2*h)) fdnear(c0,(cp-cm)/(2*h))];
  end
 case 'METRIC_ANALYTIC'
  m=t004_metrics([],'init'); u=[1;2;3;4]; m=t004_metrics(m,'control',u,u,.05);
  a=struct('e',ones(4,1),'ev',2*ones(4,1),'kb',ones(4,1),'t',0); a=repmat(a,1,4);
  for j=1:4, a(j).t=[0 .005 .005 .01]*unit(j); m=t004_metrics(m,'observe',a(j)); end
  m=t004_metrics(m,'step',a,u,.01); m=t004_metrics(m,'control',2*u,2*u,.05); m=t004_metrics(m,'final',.05);
  near(m.E2,.04); near(m.DE2,.16); near(m.IAE,.01*ones(4,1)); near(m.ITAE,.00005*ones(4,1)); near(m.U2,.3); near(m.DU2,600); near(m.J,20.03); assert(~m.full_horizon&&m.equality==4&&m.violations==0);
  q.constant=m; m=t004_metrics([],'init'); u=zeros(4,1);
  for j=1:4, a(j).e=a(j).t*ones(4,1); a(j).ev=ones(4,1); end
  m=t004_metrics(m,'step',a,u,.01); m=t004_metrics(m,'final',.01);
  near(m.E2,4*.01^3/3); near(m.IAE,.01^2/2*ones(4,1)); near(m.ITAE,.01^3/3*ones(4,1)); assert(m.full_horizon); q.linear=m;
 case 'ADMISSION_NEGATIVES'
  q.exit=n0_verify_solution(z,0,0,0,0,x,up,p,cfg); assert(strcmp(q.exit.status,'EXITFLAG'));
  zz=z; zz(1)=NaN; q.nan=n0_verify_solution(zz,0,1,0,0,x,up,p,cfg); assert(strcmp(q.nan.status,'DECISION'));
  q.shape=n0_verify_solution(z',0,1,0,0,x,up,p,cfg); assert(strcmp(q.shape.status,'DECISION'));
  zz=z; zz(1)=60+eps(60); q.bound=n0_verify_solution(zz,0,1,0,0,x,up,p,cfg); assert(strcmp(q.bound.status,'TORQUE_BOUND'));
  q.positive=n0_verify_solution(z,n0_cost(z,0,x,up,p,cfg),1,max([0;n0_constraints(z,0,x,p,cfg)]),0,x,up,p,cfg); assert(strcmp(q.positive.status,'PREDICTION_INFEASIBLE')&&q.positive.max_c>0);
  bad=x; bad(1)=bad(1)+2; q.bad_report=n0_verify_solution(z,NaN,1,0,0,x,up,p,cfg); assert(strcmp(q.bad_report.status,'SOLVER_REPORT'));
  q.initial=reject(@()n0_admission(0,bad,up,p,cfg),'N0:InitialConstraint');
  q.malformed_reports=malformedReports(out,x,up,p,cfg);
  q.affected_evidence=affectedEvidence(out);
 case 'WARM_AND_EXCEPTION'
  assert(isequal(n0_warm_start([]),z)); v=(1:80)'/2; shifted=n0_warm_start(v); assert(isequal(shifted,[v(5:end);v(end-3:end)])); q.shifted=shifted;
  a=n0_solver_call(@injected,0,x,up,p,cfg,[]); assert(~a.accepted&&strcmp(a.error_id,'T004:InjectedSolver')&&isempty(a.u)&&strcmp(a.status,'EXCEPTION')); q.exception=a;
 case 'SINGLE_SOLVE'
  a=n0_solve(0,x,up,p,cfg,[]); t004_io('mat',fullfile(out,'single_solve.mat'),a);
  assert(a.accepted&&a.exitflag>0&&all(abs(a.u)<=60)&&a.verification.max_c<=0,'T004:SingleSolve','Solver not independently admitted'); q=struct('exitflag',a.exitflag,'wall_s',a.wall_s,'cost',a.fval,'verification',a.verification,'output',a.output);
 otherwise, error('T004:Fixture','Unknown fixture');
end
end
function v=unit(j)
v=zeros(4,1); v(j)=1;
end
function r=near(a,b)
assert(isequal(size(a),size(b))); r=max(abs(a(:)-b(:)))/max([1;abs(a(:));abs(b(:))]); assert(r<=1e-10,'T004:Oracle','Algebra mismatch');
end
function r=fdnear(a,b)
r=max(abs(a(:)-b(:)))/max([1;abs(a(:));abs(b(:))]); assert(r<=1e-6,'T004:FD','FD mismatch');
end
function q=reject(f,id)
try, f(); catch E, assert(strcmp(E.identifier,id),'T004:WrongRejection','Unexpected %s',E.identifier); q=struct('identifier',E.identifier,'stack',E.stack,'message',E.message); return; end
error('T004:UnexpectedAcceptance','Expected %s',id);
end
function varargout=injected(varargin) %#ok<STOUT,INUSD>
error('T004:InjectedSolver','Deliberate adapter exception');
end
function [c,ceq]=analyticConstraint(a)
c=a(1)+a(2)-2; ceq=[];
end
function p=textPredicates(a,b)
p=struct('object',isstruct(a)&&isscalar(a),'fields',false,'payload_class','','payload_shape',[],'payload_empty',false,'payload_codes',[],'payload_length',0,'payload_match',false,'unicode_class','','unicode_shape',[],'unicode_empty',false,'unicode_codes',[],'unicode_match',false);
if ~p.object, return; end
p.fields=isequal(sort(fieldnames(a)),sort(fieldnames(b))); if ~p.fields, return; end
p.payload_class=class(a.payload); p.payload_shape=size(a.payload); p.payload_empty=isempty(a.payload); p.payload_length=numel(a.payload);
p.unicode_class=class(a.unicode); p.unicode_shape=size(a.unicode); p.unicode_empty=isempty(a.unicode);
% Exact code-unit comparison, canonical empty char is permitted, numeric empty/null is not.
if ischar(a.payload)
 p.payload_codes=double(a.payload(1:min(16,numel(a.payload)))); % bounded prefix; full comparison below
 p.payload_match=(isempty(b.payload)&&isempty(a.payload)&&any(all(size(a.payload)==[0 0;1 0],2)))||(~isempty(b.payload)&&isrow(a.payload)&&isequal(a.payload,b.payload));
end
if ischar(a.unicode), p.unicode_codes=double(a.unicode(:)'); p.unicode_match=isequal(a.unicode,b.unicode); end
end
function yes=allText(p)
yes=p.object&&p.fields&&p.payload_match&&p.unicode_match;
end
function q=malformedReports(out,x,up,p,cfg)
good=struct('iterations',0,'funcCount',1,'constrviolation',0);
bad={[],repmat(good,1,2),rmfield(good,'iterations'),rmfield(good,'funcCount'),rmfield(good,'constrviolation')};
for f={'iterations','funcCount'}
 for v={NaN,Inf,-1,.5,[1 2],1+1i,'1',true}
  b=good; b.(f{1})=v{1}; bad{end+1}=b;
 end
end
for v={NaN,Inf,-1,[1 2],1+1i,'0'}
 b=good; b.constrviolation=v{1}; bad{end+1}=b;
end
q=cell(numel(bad)+1,1); raw=q;
for i=1:numel(bad)
 b=bad{i}; s=n0_solver_call(@(varargin)deal(zeros(80,1),0,1,b),0,x,up,p,cfg,[]);
 assert(~s.accepted&&strcmp(s.status,'SOLVER_REPORT')&&strcmp(s.error_id,'N0:SolverReport')&&~s.report_check.valid&&isempty(s.u)&&isempty(s.prediction)&&isfinite(s.wall_s)&&s.wall_s>=0);
 raw{i}=s; q{i}=struct('index',i,'status',s.status,'reason',s.report_check.reason,'wall_s',s.wall_s);
end
s=n0_solver_call(@(varargin)deal(zeros(80,1),0,0,good),0,x,up,p,cfg,[]);
assert(s.report_check.valid&&~s.accepted&&strcmp(s.status,'EXITFLAG'));
q{end}=struct('index',numel(q),'status','VALID_REPORT_EXITFLAG_REJECTED','reason','PASS','wall_s',s.wall_s);
raw{end}=s; t004_io('mat',fullfile(out,'q34_malformed_reports.mat'),raw);
end
function q=affectedEvidence(out)
u=[1;2;3;4]; v=2*u; w=3*u;
a=t004_metrics([],'interval',0,u,u,true,5,'COMPLETE');
b=t004_metrics([],'interval',1,v,v,true,2,'ACTUAL_STAGE_VIOLATION');
c=t004_metrics([],'interval',2,w,w,true,0,'ACTUAL_STAGE_VIOLATION');
d=t004_metrics([],'interval',2,w,w,false,0,'ACTUAL_STAGE_VIOLATION');
I={a,b,c}; g=t004_metrics([],'plot_data',I);
near(g.t,[0;.05;.05;.07]); assert(isequal(g.command,[u';u';v';v'])&&isequal(g.applied,g.command)&&g.tc==.1&&g.ta==.1&&isequal(g.cc,w')&&isequal(g.aa,w'));
assert(d.completed_duration==0&&isempty(d.applied)&&strcmp(c.status,'NO_ACCEPTED_DURATION'));
m=t004_metrics([],'init'); obs=struct('e',ones(4,1),'ev',zeros(4,1),'kb',ones(4,1),'t',0); obs=repmat(obs,1,4);
for k=1:3
 z=I{k}; m=t004_metrics(m,'command',z.command); m=t004_metrics(m,'attempt',z.applied,.05);
 for l=1:z.completed_substeps
  if l==1, m=t004_metrics(m,'completed_control',z.applied,.05); end
  m=t004_metrics(m,'step',obs,z.applied,.01);
 end
end
near(m.U2,.05*sum(u.^2)+.02*sum(v.^2)); near(m.DU2,sum((v-u).^2)/.05); near(m.attempted_DU2,(sum((v-u).^2)+sum((w-v).^2))/.05); near(m.J,500*4*.07+.1*m.U2);
assert(m.steps==7&&m.control_ticks==2&&m.command_ticks==3&&m.attempted_ticks==3);
sentinel=typecast(bitor(bitshift(uint64(hex2dec('7ff80000')),32),uint64(17)),'double');
payload=struct('numeric',[-0.0 sentinel Inf -Inf],'empty',zeros(0,4),'single',single([1 -0.0]),'cells',{{uint8([0 255]),true}});
mid=t004_io('mat',fullfile(out,'q34_bit_fixture.mat'),payload); l=load(mid.path,'payload'); assert(t004_io('bit_equal',payload,l.payload));
changed=payload; changed.numeric(1)=0; assert(~t004_io('bit_equal',payload,changed));
changed=payload; changed.numeric(2)=NaN; assert(~t004_io('bit_equal',payload,changed));
j=struct('tick',0,'previous_sha256','GENESIS','mat',mid,'rows',2,'completed_substeps',0,'phase','ACTUAL_STAGE_VIOLATION','accepted_steps',0,'accepted_ticks',0,'J',0,'interval',t004_metrics([],'interval',0,u,u,true,0,'ACTUAL_STAGE_VIOLATION'));
ji=t004_io('journal',fullfile(out,'q34_journal_fixture.json'),j);
bad=j; bad.rows='0'; neg=reject(@()t004_io('validate_journal',bad),'T004:JournalType');
q=struct('intervals',{{a,b,c,d}},'metrics',m,'mat',mid,'journal',ji,'typed_negative',neg,'plot_times',g.t);
end

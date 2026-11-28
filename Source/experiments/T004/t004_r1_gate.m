function result=t004_r1_gate(action,varargin)
% Explicit Section 9 continuation; never executes historical fixture bodies.
switch action
 case 'historical', result=historical(varargin{:});
 case 'combine', result=combine(varargin{:});
 case 'prerequisite', result=prerequisite(varargin{:});
 case 'stage', result=stage(varargin{:});
 otherwise, error('T004:R1Action','Unknown continuation action');
end
end
function h=historical(repo,sm,source)
cm=fullfile(repo,'Results','T004','Q12_R1_CONTINUATION.json'); ci=t004_io('hash',cm);
assert(strcmp(ci.sha256,sm.continuation_sha256),'T004:HistoricalPin','Continuation manifest mismatch');
c=t004_io('readjson',cm); root='D:\dktn\Results\T004';
assert(strcmp(c.old_head,'35803bc69527d2c758f938fb6016606d416ef3cb')&&strcmp(c.old_Q1,'CLOSED_CONSUMED')&&strcmp(c.old_Q2,'RETIRED_NOT_INVOKED'));
h=struct('contract',ci,'old_head',c.old_head,'old_Q1',c.old_Q1,'old_Q2',c.old_Q2,'files',{{}},'dependencies',{{}},'accepted',{{}});
for k=1:numel(c.evidence)
 e=c.evidence(k); id=t004_io('hash',fullfile(root,e.path)); assert(strcmp(id.sha256,e.sha256),'T004:HistoricalPin','Historical file mismatch %s',e.path);
 h.files{end+1}=id;
end
old=fullfile(root,c.old_attempt); oldOuter=fullfile(root,c.old_outer);
marker=fullfile(root,'Q1',['CONSUMED_Q1_' c.old_head '.marker']);
assert(isfile(marker)&&isempty(dir(fullfile(root,'Q2','CONSUMED_*.marker'))),'T004:HistoricalMarker','Old marker contract mismatch');
h.marker=t004_io('hash',marker); assert(h.marker.bytes==0);
d=t004_io('readjson',[old '_final_disposition.json']); t=t004_io('readjson',fullfile(old,'terminal.json'));
outer=t004_io('readjson',fullfile(oldOuter,'terminal.json')); od=t004_io('readjson',[oldOuter '_final_disposition.json']);
assert(strcmp(d.head,c.old_head)&&strcmp(d.status,'FIXTURE_HOLD')&&isequal(d.consumed,true)&&isequal(d.integrity,true)&&isequal(d.archive_ok,true)&&isequal(d.shared_safe,true)&&isequaln(d,outer.Q1_returned));
assert(strcmp(t.head,c.old_head)&&strcmp(t.token,'SA_T004_Q1_GO')&&strcmp(t.marker,marker)&&isequal(t.consumed,true)&&isequal(t.marker_present,true)&&isequal(t.function_called,true)&&isequal(t.function_returned,true)&&t.retry_count==0);
assert(isequal(outer.Q1_called,true)&&isequal(outer.Q2_called,false)&&strcmp(od.status,'Q1_HOLD_Q2_NOT_ADMITTED'));
assert(strcmp(strtrim(fileread([old '.zip.sha256'])),d.archive.sha256)&&strcmp(strtrim(fileread([oldOuter '.zip.sha256'])),od.archive.sha256));
pre=t004_io('readjson',fullfile(old,'source_pre.json')); post=t004_io('readjson',fullfile(old,'source_post.json'));
assert(numel(pre)==88&&isequaln(pre,post)&&isequaln(pre,outer.source_pre),'T004:HistoricalSource','Old source receipts mismatch');
if isstruct(pre), pre=num2cell(pre); end
for k=1:numel(c.dependencies)
 e=c.dependencies(k); a=find(cellfun(@(x)strcmp(x.path,e.path),pre)); b=find(cellfun(@(x)strcmp(x.path,e.path),source));
 assert(isscalar(a)&&isscalar(b)&&strcmp(pre{a}.blob,e.blob)&&strcmp(source{b}.blob,e.blob)&&strcmp(pre{a}.sha256,source{b}.sha256)&&pre{a}.bytes==source{b}.bytes,'T004:Dependency','Changed dependency %s',e.path);
 h.dependencies{end+1}=e;
end
% Static block proof pinned by exact new fixture source hash; also verify old/current text projection using Git.
[rc,oldText]=system(sprintf('git show %s:Tests/controllers/T004/t004_fixtures.m',c.old_head)); assert(rc==0);
[rc,newText]=system('git show HEAD:Tests/controllers/T004/t004_fixtures.m'); assert(rc==0);
oldText=strrep(oldText,char(13),''); newText=strrep(newText,char(13),'');
for k=1:numel(c.blocks)
 b=c.blocks(k); a=block(oldText,b.begin,b.end_anchor); n=block(newText,b.begin,b.end_anchor);
 assert(strcmp(a,n),'T004:Dependency','Accepted fixture block changed: %s',b.name);
end
assert(contains(oldText,sprintf('function [c,ceq]=analyticConstraint(a)\nc=a(1)+a(2)-2; ceq=[];\nend'))&&contains(newText,sprintf('function [c,ceq]=analyticConstraint(a)\nc=a(1)+a(2)-2; ceq=[];\nend')),'T004:Dependency','Analytic callback changed');
body=t004_io('readjson',fullfile(old,'body_terminal.json')); rows=asCells(body.fixtures);
assert(numel(rows)==3&&strcmp(rows{3}.id,'JSON_BOUNDARIES')&&strcmp(rows{3}.status,'HOLD'));
for k=1:2
 n=sprintf('fixture_%02d_%s.json',k,c.accepted_ids{k}); path=fullfile(old,n); v=t004_io('readjson',path); id=t004_io('hash',path);
 assert(strcmp(v.id,c.accepted_ids{k})&&strcmp(v.status,'PASS')&&isequaln(v,rows{k})&&isempty(v.warning)&&isequal(v.handles_before,v.handles_after));
 h.accepted{k}=struct('index',k,'id',v.id,'status','ACCEPTED_CARRY_FORWARD','newly_executed',false,'head',c.old_head,'receipt',id);
end
api=rows{1}.detail; opt=ver('optim'); oldOpt=api.toolboxes(strcmp({api.toolboxes.Name},'Optimization Toolbox'));
assert(strcmp(version,api.version)&&strcmpi(strrep(which('fmincon'),'\','/'),strrep(api.fmincon,'\','/'))&&isscalar(opt)&&isscalar(oldOpt)&&strcmp(opt.Version,oldOpt.Version)&&strcmp(opt.Release,oldOpt.Release)&&license('test','Optimization_Toolbox'),'T004:Environment','Accepted solver environment changed');
h.environment=struct('matlab',version,'fmincon',which('fmincon'),'optimization',opt,'license_available',true);
for k=1:2
 if k==1, p=[old '_packaging.log']; else, p=[oldOuter '_packaging.log']; end
 if isfile(p), id=t004_io('hash',p); assert(id.bytes==0&&strcmp(id.sha256,c.empty_sha256)); h.(['packaging_log_' num2str(k)])=id;
 else, h.(['packaging_log_' num2str(k)])='ABSENT_EMPTY_LOG_SCOPED_SA_ACCEPTANCE'; end
end
end
function q=combine(disposition,head,fm,h,dst)
s=stage(disposition,head,fm,'Q1_REMAINDER_R1');
q=struct('status','COMBINED_Q1_RECORDED_PENDING_SA','head',head,'cluster','Q1_COMBINED_R1','coverage',8,'carried_forward',2,'newly_executed',6,'historical',h,'remainder',s,'rows',{{}});
q.rows=[h.accepted(:);s.rows(:)];
assert(isequal(cellfun(@(x)x.id,q.rows,'UniformOutput',false),fm.Q1(:)));
t004_io('json',dst,q);
end
function p=prerequisite(path,sha,head,fm,h)
p=t004_io('hash',path); assert(strcmp(p.sha256,sha));
v=t004_io('readjson',path);
assert(strcmp(v.head,head)&&strcmp(v.cluster,'Q1_COMBINED_R1')&&strcmp(v.status,'COMBINED_Q1_RECORDED_PENDING_SA')&&v.coverage==8&&v.carried_forward==2&&v.newly_executed==6&&isequaln(v.historical,decodedForm(h)));
s=stage(v.remainder.disposition.path,head,fm,'Q1_REMAINDER_R1');
assert(isequaln(v.remainder,decodedForm(s))&&isequaln(v.rows,decodedForm([h.accepted(:);s.rows(:)])));
end
function s=stage(path,head,fm,cluster)
id=t004_io('hash',path); d=t004_io('readjson',path);
assert(strcmp(d.cluster,cluster)&&strcmp(d.head,head)&&strcmp(d.status,'RECORDED_PENDING_SA')&&isequal(d.archive_ok,true)&&isequal(d.integrity,true)&&isequal(d.shared_safe,true)&&isequal(d.consumed,true),'T004:StageHold','Stage not admissible');
assert(isequaln(t004_io('hash',d.archive.path),d.archive)&&isequaln(t004_io('hash',d.sidecar.path),d.sidecar)&&strcmp(strtrim(fileread(d.sidecar.path)),d.archive.sha256)&&isequaln(t004_io('hash',d.terminal.path),d.terminal));
t=t004_io('readjson',d.terminal.path); body=t004_io('readjson',fullfile(d.attempt,'body_terminal.json')); rows=asCells(body.fixtures);
assert(strcmp(t.cluster,cluster)&&strcmp(t.head,head)&&isequal(t.function_called,true)&&isequal(t.function_returned,true)&&isequal(t.marker_present,true)&&isfile(t.marker)&&isequal(t.integrity,true)&&t.retry_count==0&&t.fixture_count==6&&body.count==6&&numel(rows)==6&&strcmp(body.status,'FIXTURES_RECORDED_PENDING_SA'));
if strcmp(cluster,'Q1_REMAINDER_R1'), expected=fm.Q1(3:8); offset=2; else, assert(strcmp(cluster,'Q2_R1')); expected=fm.Q2; offset=0; end
s=struct('disposition',id,'archive',d.archive,'terminal',d.terminal,'rows',{{}});
verify=[d.archive.path '.verify']; assert(isfolder(verify));
names={'terminal.json','body_terminal.json','preflight.json','STARTED.json','invocation_started.json','source_pre.json','source_post.json','historical_pre.json','preflight.log','runtime.log'};
assert(numel(dir(fullfile(d.attempt,'fixture_*.json')))==6);
for k=1:6
 n=sprintf('fixture_%02d_%s.json',k+offset,expected{k}); a=t004_io('readjson',fullfile(d.attempt,n));
 assert(strcmp(a.id,expected{k})&&strcmp(a.status,'PASS')&&isequaln(a,rows{k})&&isempty(a.warning)&&isequal(a.handles_before,a.handles_after));
 s.rows{k,1}=struct('index',k+offset,'id',a.id,'status','PASS','newly_executed',true,'head',head,'receipt',t004_io('hash',fullfile(d.attempt,n))); names{end+1}=n;
end
% Recheck all archive inventory entries against original and extracted bytes.
am=t004_io('readjson',fullfile(d.attempt,'archive_manifest.json')); am=asCells(am);
 an=cellfun(@(e)baseName(e.path),am,'UniformOutput',false); vd=dir(fullfile(verify,'*')); vd=vd(~[vd.isdir]); assert(numel(unique(an))==numel(an)&&isequal(sort({vd.name}'),sort([an;{'archive_manifest.json'}])));
 va=t004_io('hash',fullfile(verify,'archive_manifest.json')); aa=t004_io('hash',fullfile(d.attempt,'archive_manifest.json')); assert(strcmp(va.sha256,aa.sha256)&&va.bytes==aa.bytes);
for k=1:numel(am)
 e=am{k}; [~,n,ext]=fileparts(e.path); name=[n ext]; assert(strcmpi(e.path,fullfile(d.attempt,name)));
 a=t004_io('hash',e.path); b=t004_io('hash',fullfile(verify,name)); assert(isequaln(a,e)&&a.bytes==b.bytes&&strcmp(a.sha256,b.sha256));
end
for k=1:numel(names)
 a=t004_io('hash',fullfile(d.attempt,names{k})); b=t004_io('hash',fullfile(verify,names{k})); assert(a.bytes==b.bytes&&strcmp(a.sha256,b.sha256));
end
assert(isequaln(t004_io('readjson',fullfile(d.attempt,'source_pre.json')),t004_io('readjson',fullfile(d.attempt,'source_post.json'))));
assert(isequaln(t004_io('hash',d.packaging_log.path),d.packaging_log));
logs={fullfile(d.attempt,'preflight.log'),fullfile(d.attempt,'runtime.log'),d.packaging_log.path};
for k=1:numel(logs), assert(isempty(regexp(fileread(logs{k}),'(?mi)^\s*warning\s*:','once')),'T004:Warning','Warning in %s',logs{k}); end
assert(isequal(t.handles_before,t.handles_after));
sp=t004_clusters(cluster); assert(strcmp(t.token,sp.token));
if offset==2
 a=t004_io('readjson',fullfile(d.attempt,'fixture_03_JSON_BOUNDARIES.json')); assert(numel(a.detail.positive)==6&&numel(a.detail.negative)==6);
 pos=asCells(a.detail.positive); neg=asCells(a.detail.negative); sizes=[0 1 262143 262144 262145 1048576];
 ni={'JSON_WRONG_TEXT','JSON_WRONG_TYPE','JSON_NULL','JSON_MALFORMED','JSON_TRUNCATED','JSON_INVALID_UTF8'};
 for j=1:6
  p=pos{j}; n=neg{j}; assert(strcmp(p.id,sprintf('JSON_BOUNDARY_%d',sizes(j)))&&strcmp(p.status,'PASS')&&isequal(p.byte_count_match,true)&&isequal(p.boundary_match,true)&&strcmp(n.id,ni{j})&&strcmp(n.status,'PASS')&&strcmp(n.actual_identifier,n.expected_identifier));
  v=t004_io('readjson',fullfile(d.attempt,[p.id '_receipt.json'])); w=t004_io('readjson',fullfile(d.attempt,[n.id '_receipt.json'])); assert(isequaln(v,p)&&isequaln(w,n));
 end
end
end
function c=asCells(x)
if isstruct(x), c=num2cell(x); else, assert(iscell(x)); c=x; end
c=c(:);
end
function s=block(x,a,b)
i=strfind(x,a); j=strfind(x,b); assert(isscalar(i)&&isscalar(j)&&j>i); s=x(i:j-1);
end
function y=decodedForm(x)
y=jsondecode(jsonencode(x));
end
function n=baseName(p)
[~,a,b]=fileparts(p); n=[a b];
end

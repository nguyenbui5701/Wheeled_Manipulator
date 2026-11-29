function proof=t004_q34_gate(repo,source,sm,manifest,priorPath,priorSHA)
% Section14: accepted old identities and explicitly allowed source projection, no old entry calls.
root='D:\dktn\Results\T004'; old='124eca1d0f7cd8fe4d0e02716b4b36c4dfe2ce06';
pin=t004_io('hash',fullfile(repo,'Results','T004','Q34_R1_CARRY_FORWARD.json'));
assert(strcmp(pin.sha256,sm.q34_carry_sha256)); c=t004_io('readjson',pin.path);
assert(strcmp(c.accepted_head,old)&&strcmp(c.authorization_main,'1a5123a895a8763b2673e0e392c249c80011214f')&&strcmp(c.status,'Q12_SCOPED_ACCEPTED'));
proof=struct('status','Q12_SCOPED_ACCEPTED_CARRY_FORWARD','contract',pin,'accepted_head',old,'files',{{}},'source_projection',{{}});
for j=1:numel(c.files)
 e=c.files(j); f=fullfile(root,e.path); id=t004_io('hash',f);
 assert(strcmp(id.path,f)&&strcmp(id.sha256,e.sha256),'T004:Q12Pin','Accepted evidence changed %s',e.path); proof.files{j}=id;
end
outer=fullfile(root,c.outer); q2=fullfile(root,c.q2); combined=fullfile(root,c.combined);
idx=find(strcmp({c.files.path},[c.outer '_final_disposition.json']));
assert(isscalar(idx)&&strcmp(priorPath,[outer '_final_disposition.json'])&&strcmp(priorSHA,c.files(idx).sha256));
d=t004_io('readjson',priorPath); t=t004_io('readjson',fullfile(outer,'terminal.json'));
g=t004_io('readjson',fullfile(outer,'Q2_R1_outer_gate.json')); v=t004_io('readjson',combined);
q=t004_io('readjson',fullfile(q2,'terminal.json')); body=t004_io('readjson',fullfile(q2,'body_terminal.json'));
assert(strcmp(d.status,'Q1_COMBINED_Q2_R1_RECORDED_PENDING_SA')&&isequal(d.archive_ok,true)&&strcmp(t.head,old)&&~t.Q1_called&&t.Q2_called&&t.retry_count==0);
assert(isequaln(t004_io('hash',d.archive.path),d.archive)&&isequaln(t004_io('hash',d.terminal.path),d.terminal));
assert(strcmp(v.head,old)&&v.coverage==8&&v.carried_forward==2&&v.newly_executed==6&&isequaln(t.combined_Q1,t004_io('hash',combined))&&isequaln(q.prior,t.combined_Q1));
assert(strcmp(q.head,old)&&strcmp(q.cluster,'Q2_R1')&&strcmp(q.status,'RECORDED_PENDING_SA')&&q.consumed&&q.marker_present&&q.function_called&&q.function_returned&&q.integrity&&q.retry_count==0);
assert(strcmp(g.status,'PASS')&&g.fixture_count==6&&strcmp(g.proof.disposition.sha256,c.q2_disposition_sha256)&&isequaln(g.proof.archive,t.Q2_R1_returned.archive)&&isequaln(g.proof.terminal,t.Q2_R1_returned.terminal));
assert(isequaln(t004_io('hash',g.proof.archive.path),g.proof.archive)&&isequaln(t004_io('hash',g.proof.terminal.path),g.proof.terminal));
if isfile(g.proof.disposition.path), assert(isequaln(t004_io('hash',g.proof.disposition.path),g.proof.disposition)); end
assert(body.count==6&&strcmp(body.status,'FIXTURES_RECORDED_PENDING_SA'));
rows=body.fixtures; if isstruct(rows), rows=num2cell(rows); end
gr=g.proof.rows; if isstruct(gr), gr=num2cell(gr); end
for j=1:6
 f=fullfile(q2,sprintf('fixture_%02d_%s.json',j,manifest.Q2{j}));
 x=t004_io('readjson',f); assert(strcmp(x.id,manifest.Q2{j})&&strcmp(x.status,'PASS')&&isequaln(x,rows{j})&&isempty(x.warning)&&isequal(x.handles_before,x.handles_after)&&isequaln(t004_io('hash',f),gr{j}.receipt));
end
for cl={'Q1_REMAINDER_R1','Q2_R1'}
 marker=fullfile(root,cl{1},['CONSUMED_' cl{1} '_' old '.marker']);
 marks=dir(fullfile(root,cl{1},'CONSUMED_*.marker'));
 assert(numel(marks)==1&&strcmp(fullfile(marks.folder,marks.name),marker)&&isfile(marker)); mi=t004_io('hash',marker); assert(mi.bytes==0);
end
pre=t004_io('readjson',fullfile(q2,'source_pre.json')); post=t004_io('readjson',fullfile(q2,'source_post.json'));
assert(numel(pre)==91&&isequaln(pre,post)&&isequaln(pre,t.source_pre));
if isstruct(pre), pre=num2cell(pre); end
for j=1:numel(pre)
 e=pre{j}; k=find(cellfun(@(z)strcmp(z.path,e.path),source)); assert(isscalar(k)); n=source{k};
 [rc,blob]=system(sprintf('git rev-parse "%s:%s" 2>&1',old,e.path)); assert(rc==0&&strcmp(strtrim(blob),e.blob));
 if ~any(strcmp(e.path,c.changed_old_paths))
  assert(strcmp(n.blob,e.blob)&&strcmp(n.sha256,e.sha256)&&n.bytes==e.bytes,'T004:Q12Projection','Changed frozen dependency %s',e.path);
 end
 proof.source_projection{j}=struct('path',e.path,'old_blob',e.blob,'new_blob',n.blob,'changed',~strcmp(e.blob,n.blob));
end
assert(numel(source)==91+numel(c.new_paths));
for j=1:numel(c.new_paths), assert(any(cellfun(@(z)strcmp(z.path,c.new_paths{j}),source))); end
[rc,oldText]=system(sprintf('git show %s:Tests/controllers/T004/t004_fixtures.m',old)); assert(rc==0);
[rc,newText]=system('git show HEAD:Tests/controllers/T004/t004_fixtures.m'); assert(rc==0);
a=strfind(oldText,' case ''ADMISSION_NEGATIVES'''); b=strfind(newText,' case ''ADMISSION_NEGATIVES''');
assert(isscalar(a)&&isscalar(b)&&strcmp(oldText(1:a-1),newText(1:b-1)));
% Check the historical contract at original path, never normalize it to the new checkout.
hist=t004_io('readjson',fullfile(q2,'historical_pre.json')); assert(isequaln(hist,v.historical));
assert(isequaln(t004_io('hash',hist.contract.path),hist.contract)&&isequaln(t004_io('hash',hist.marker.path),hist.marker));
hf=hist.files; if isstruct(hf), hf=num2cell(hf); end
for j=1:numel(hf), assert(isequaln(t004_io('hash',hf{j}.path),hf{j})); end
assert(strcmp(version,hist.environment.matlab)&&strcmpi(which('fmincon'),hist.environment.fmincon)&&license('test','Optimization_Toolbox'));
opt=ver('optim'); assert(isscalar(opt)&&strcmp(opt.Version,hist.environment.optimization.Version)&&strcmp(opt.Release,hist.environment.optimization.Release));
proof.prior=t004_io('hash',priorPath); proof.combined=t004_io('hash',combined); proof.q2=g.proof;
proof.old_pid=q.pid; proof.old_checkout=q.cwd; proof.current_checkout=repo;
end

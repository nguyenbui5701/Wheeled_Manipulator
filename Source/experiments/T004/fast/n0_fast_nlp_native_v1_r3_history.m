function [v,traceId]=n0_fast_nlp_native_v1_r3_history(pub,root,writer,traceName)
% Section72: immutable history, distinct artifact roles, no extraction/replay.
% All predicates recorded before assert; a failed read preserves the active
% predicate and first exception. Only the new attempt's writer may write.
events={}; traceCharge=0; active='history_start'; lastCompleted=''; role='R2_RAW'; artifact=root; closed=false; failedPredicate='';
try
 v=runHistory();
catch E
 % Snapshot before diagnostic or publication changes scope.
 failure=struct('operation',active,'predicate',failedPredicate,'last_completed',lastCompleted,'role',role,'path',artifact);
 E=addCause(E,MException('R3:TraceFailure','%s',traceName));
 try
  fid=finish(false,E,failure); E=addCause(E,MException('R3:TraceIdentity','%s|%s|%d',traceName,fid.sha256,fid.bytes));
 catch W
  E=addCause(E,MException('R3:TraceSecondary','%s',traceName)); E=addCause(E,W);
  fprintf(2,'HISTORY_PRIMARY=%s HISTORY_TRACE_SECONDARY=%s\n',E.identifier,W.identifier);
 end
 rethrow(E)
end
traceId=finish(true,[],[]);
v.history_trace=struct('bytes',traceId.bytes,'sha256',traceId.sha256,'crc32',traceId.crc32);

 function v=runHistory()
beginOp('runHistory:L22');
d=fullfile(root,'FAST_Q5B_NLP_NATIVE_V1_R2_67cd43ac-6355-4431-9a82-61aa035ed133');
p={...
'LAUNCHER_RETURN.json',12148,'06e8207ba8f504f874f905f4f751a06967f17ccc91fa42d4b2be60e51aed0368';
'stage/terminal.json',22266,'5de3cd5e29ba74315c72314e0c59864ad23047fe80d6f0129c7205b10effcf7c';
'stage/runtime_error.json',4080,'4ce00b30f3cca486655ef8ba620beb1535574f16bc94910c703e0fc3b770530e';
'stage/fixture_direct_inherited.json',433,'cb442f3b36558ccebb5006e3850c6bec3a310af80dd6a7441d36bd662361ad44';
'stage/fixture_r1_inherited.json',743,'50d1b142d798a012f5fd98d0220dca8dd0db44e62c324674f81b37a95193c70e';
'stage/consumption.json',270,'d35832b0e2d26066e75856d0277634843b03b85be1d453a4c1d73489a647ffbb';
'stage/source_pre.json',80532,'7cb6e3cbfdd2fc834e445e550201f87994b489c445e54215a752ba665b345678';
'stage/markers_post.json',3622,'bf4c649df41031439e3cfb216ca51891c9573857119d5a7aa2c1272cffdf4d5f';
'stage/session_gate.json',82,'7ad701f93f596ff9126f047d2b6160fb9652cf95bb98faead23a055fda798a22';
'stage/identity_gate.json',74,'f5529270e39b28fb8de134d29d0140b10614ef048aa9e77d051d2c9898c0efbd';
'POST_PUBLICATION_COMPLETION.json',775,'809c3dce71bf79f2283a61e8c8b55a127bbcdca2a17e411e15ce163b80e4ac40';
'stage/worker_intent.json',81,'f611d7ed180de918d01ec4860def7205462ddd927c6d1fd91beb89a6d394c19d';
'stage/preflight.json',16155,'1a32406cc1fe5f5c3513c174fbd69e1b99f05f4e4b520f74f9e4bbe83bd581c5';
'stage/size_plan.json',461,'3d2ffe64c79e4a7f87aaafa0bfb1befb020b2c59a30d01a3723fe7ad973a5f47';
'stage/runtime.log',1832,'5b067eef4724480d90e921f4a8b3c201a0787316e2e1939709e0e119028b8dd8'};
beginOp('runHistory:L39');
ids=pins(d,p,'R2_RAW');
beginOp('runHistory:L40');
t=read(ids{2}); launch=read(ids{1});
beginOp('runHistory:L41');
e=struct('head','27bcc301306c739b820d8e043ab08e3ad59980da','main','e155a3da9c6a5a48c56388fd062b71ba607d8001','manifest_sha256','869a89924f69791b035ed70990827cf58f9b7d7fe919e86e5603a92f4ffe743f','token','SA_T004_FAST_Q5B_NLP_NATIVE_V1_R2_GO','pid',9740,'consumed',true,'cleanup_pass',true,'post_identity_pass',true,'status','NATIVE_STOP_PARTIAL','retry_count',0);
beginOp('runHistory:L42');
fields('r2_terminal',e,t);
beginOp('runHistory:L43');
fields('r2_launcher',struct('status',t.status,'entry_called',true,'entry_returned',true,'retry_count',0),launch);
beginOp('evaluate:r2_zero_counts');
check('r2_zero_counts','all zero / 31 parser',struct('counts',t.counts,'trajectories',t.actual_trajectories,'truth',t.truth_access,'application',t.candidate_application,'parser',numel(t.parser_receipts)),all(cell2mat(struct2cell(t.counts))==0)&&t.actual_trajectories==0&&t.truth_access==0&&t.candidate_application==0&&numel(t.parser_receipts)==31);
beginOp('runHistory:L45');
absent('r2_decoder_not_run',fullfile(d,'stage','fixture_decoder_regression.json'));
beginOp('runHistory:L46');
er=read(ids{3}); artifact=ids{3}.path; beginOp('evaluate:r2_error'); check('r2_error','FASTPUB:Plain / Unsupported numeric',er.id,strcmp(er.id,'FASTPUB:Plain')&&contains(er.message,'Unsupported numeric'));
beginOp('runHistory:L47');
sg=read(ids{9}); ig=read(ids{10}); pc=read(ids{11});
beginOp('runHistory:L48');
fields('r2_session_gate',struct('pass',true,'independent_of_identity',true,'unload_verified',false),sg);
beginOp('runHistory:L49');
fields('r2_identity_gate',struct('pass',true,'independent_of_session',true,'proof_pairs',11),ig);
beginOp('runHistory:L50');
fields('r2_completion',struct('postpublication_checks_completed',true,'cleanup_pass',true,'post_identity_pass',true,'status',t.status),pc);
beginOp('runHistory:L51');
marker=t.marker; markerReceipt=read(ids{6}); beginOp('evaluate:r2_marker_link'); check('r2_marker_link',fullfile(root,'FAST_A','CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R2_27bcc301306c739b820d8e043ab08e3ad59980da.marker'),marker,strcmpi(marker.path,fullfile(root,'FAST_A','CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R2_27bcc301306c739b820d8e043ab08e3ad59980da.marker'))&&isequaln(marker,markerReceipt));
beginOp('runHistory:L52');
pre=asRows(t.proof_pre); beginOp('r2_post_proof_rows'); post=asRows(t.proof_post);
beginOp('evaluate:r2_proof_count');
check('r2_proof_count',[11 11],[numel(pre) numel(post)],numel(pre)==11&&numel(post)==11);
beginOp('runHistory:L54');
names={'inputs','source','dependency','fa1','markers','v1','v2','v21','v22','native_v1','native_r1'};
beginOp('runHistory:L55');
for k=1:11
 beginOp('runHistory:L56');
 link(sprintf('r2_pre_%02d',k),pre{k},fullfile(d,'stage',[names{k} '_pre.json']),true);
 beginOp('runHistory:L57');
 link(sprintf('r2_post_%02d',k),post{k},fullfile(d,'stage',[names{k} '_post.json']),true);
 beginOp('runHistory:L58');
 check(sprintf('r2_pair_%02d',k),compact(pre{k}),compact(post{k}),pre{k}.bytes==post{k}.bytes&&strcmp(pre{k}.sha256,post{k}.sha256));
end
beginOp('evaluate:r2_source_link');
check('r2_source_link',compact(ids{7}),compact(pre{2}),isequaln(pre{2},ids{7}));
beginOp('evaluate:r2_markers_link');
check('r2_markers_link',compact(ids{8}),compact(post{5}),isequaln(post{5},ids{8}));
beginOp('runHistory:L62');
marks=asRows(read(ids{8})); beginOp('evaluate:r2_marker_count'); check('r2_marker_count',13,numel(marks),numel(marks)==13);
beginOp('runHistory:L63');
marks{14}=marker; folder=fullfile(root,'FAST_A'); nn=cell(14,1);
beginOp('runHistory:L64');
role='CONSUMED_MARKER';
beginOp('runHistory:L65');
for k=1:14
 beginOp('runHistory:L66');
 a=marks{k}; key=sprintf('marker_%02d',k); artifact=ids{8}.path; beginOp([key '_schema']); validateIdentity(a,true); beginOp([key '_path']); artifact=a.path;
 beginOp('runHistory:L67');
 check([key '_parent'],folder,fileparts(a.path),strcmpi(fileparts(a.path),folder));
 beginOp('runHistory:L68');
 link(key,a,a.path,true);
 beginOp('runHistory:L69');
 check([key '_empty'],struct('bytes',0,'crc32',0,'sha256',emptySHA()),compact(a),a.bytes==0&&a.crc32==0&&strcmp(a.sha256,emptySHA()));
 beginOp('runHistory:L70');
 [~,nm,ext]=fileparts(a.path); nn{k}=[nm ext];
end
beginOp('evaluate:marker_unique');
check('marker_unique',14,numel(unique(nn)),numel(unique(nn))==14);
beginOp('runHistory:L73');
role='R2_GENERATED_TRANSPORT'; artifact=[d '.zip'];
beginOp('runHistory:L74');
transport=struct('bytes',1620334,'sha256','3a3b7ab955dd735471bba3b4b53983ecf5f732046d99b21966b8494778a104ad','regular_members',167,'aggregate','57c77a8b41c2f091bef8f696f4ae4b86297faf546a49fc1a1a9cd9291ef113dd','host_present',isfile(artifact),'host_identity',[]);
beginOp('evaluate:r2_optional_transport_shape');
check('r2_optional_transport_shape','absent or regular file',isfolder(artifact),~isfolder(artifact));
beginOp('runHistory:L76');
if transport.host_present, transport.host_identity=pin('r2_transport',artifact,transport.bytes,transport.sha256); end

beginOp('runHistory:L78');
qdir=fullfile(root,'FAST_Q5B_NLP_NATIVE_V1_R3_Q0_db9bb672-bb11-4e3a-b721-53a8c4d09695');
qp={...
'LAUNCHER_RETURN.json',16994,'5d1aa85b22a6ca322c48863e241b070bfc7b17771a5db712e9a7726f953e6885';
'Q0_RETURN.json',978,'342157da1fc7e957d9dec9d6f9c0b5e5a9984935722c82b16e246926e84e6850';
'Q0_RESULT.json',3315,'d563451aa65c0135ce6ad8495a53cddfc1d12eab4b4bd9344faa86da19f3307f';
'launcher_preflight.json',15203,'4f5ef4fb029068e5c91a3edcff7e536e8165869b0c6d1617fc71259522f5c67f';
'launcher_entry_intent.json',15518,'39d4d86ae18b5558d9b3f4e5265f91b079927dc19da5bb860447f00800f194a7';
'stage/runtime_error.json',1047,'bf2d52ce8156ba09478568930b72c797dbf1121a98897bbf591a13f6da599b81';
'stage/terminal.json',2071,'416d962ff143695d9d8436d283088e9b26ceaef1c1966350c8d2d1a9b1a050ac';
'stage/session_initial.json',116680,'8da4f763c6b1ef2a087c00314e4aeab72c5597c75ecfc35d5d821b58abbb8443';
'stage/session_restored.json',116680,'8da4f763c6b1ef2a087c00314e4aeab72c5597c75ecfc35d5d821b58abbb8443';
'launcher_session_initial.json',116680,'8da4f763c6b1ef2a087c00314e4aeab72c5597c75ecfc35d5d821b58abbb8443';
'launcher_session_return.json',116680,'8da4f763c6b1ef2a087c00314e4aeab72c5597c75ecfc35d5d821b58abbb8443';
'stage.zip',33736,'4468f417210b12dbb46aaad85d1193e1830a655b6c46cb4de8bfbf945f15c1b5';
'outer.zip',1010,'53f23cd9d61616268d6bb09116c3f59d34d0194f048a5f5a9479a8f7879b9f93'};
cp={...
'LAUNCHER_RETURN.json',63004,'e54c93adae44644f538b020872b8fb63f64c7faea88aa06347c59f71c5229ca7';
'Q0_RETURN.json',986,'7858faae696e1174d9e02a1293d3086a6cb0492a22395367af9e2ed40976f307';
'Q0_RESULT.json',3335,'6974359b3bc0a7c460ccf4e4b0c7e617f0b5765aa6390564d2204d576e8cbe39';
'launcher_preflight.json',61193,'d6ec150d8d5fe3d40ca37d1df4ce9354bb6b80481a03f80e3b3c39ab6ddf0308';
'launcher_entry_intent.json',61510,'cf9b61f023f1d0d35b985b5e9f1e6d4f411ccd8532b70d5972a37c54de2345f9';
'stage/runtime_error.json',927,'20bb13feffda4a24d29eaa385af1582c22379eed34e1ab1b7b7ed50898066380';
'stage/terminal.json',2081,'5e73c4e9e4b5d07db1ae020ca2ee78b53700041de712b74ab272042038b59142';
'stage/session_initial.json',116680,'8da4f763c6b1ef2a087c00314e4aeab72c5597c75ecfc35d5d821b58abbb8443';
'stage/session_restored.json',116680,'8da4f763c6b1ef2a087c00314e4aeab72c5597c75ecfc35d5d821b58abbb8443';
'launcher_session_initial.json',116680,'8da4f763c6b1ef2a087c00314e4aeab72c5597c75ecfc35d5d821b58abbb8443';
'launcher_session_return.json',116680,'8da4f763c6b1ef2a087c00314e4aeab72c5597c75ecfc35d5d821b58abbb8443';
'stage.zip',33680,'23ede7c31d3b67cbd8c2dbf065bd6085d5c888f17e0e2d9d742e0f293da42400';
'outer.zip',1023,'4d67f1139525ab4d711b75658735875b270f2c8487c4cc3b7d687a97f0c7e141'};
beginOp('runHistory:L107');
cdir=fullfile(root,'FAST_Q5B_NLP_NATIVE_V1_R3_Q0_C1_84727cf0-9b99-4e3d-ae88-dbb2f3a9b95a');
beginOp('runHistory:L108');
qids=pins(qdir,qp,'RETIRED_Q0_RAW'); cids=pins(cdir,cp,'RETIRED_C1_RAW');
beginOp('runHistory:L109');
qgen=struct('bytes',48132,'sha256','a8a4fa2737a4166e0d086d719dae5cffe6a32a344a7f153551e99342b194509f');
beginOp('runHistory:L110');
combined=struct('bytes',267043,'sha256','a51f04132e0cf3e2110ac75370c591c2c27d006cb5daff60a4e06e7a56934358');
beginOp('runHistory:L111');
cgen=struct('bytes',53521,'sha256','8c1ddef876cad99eb2aad1fa2283e788e942d42bcd81c477cb190dee888c95f9');
beginOp('runHistory:L112');
retired=negative(qdir,qids,'Q0','b690407436a6d24928c5b69154df4a78d57620d1','781c7a5ae0af3a858a12ec297b914e4eb238561503d45d3d15c3a8f75f1727f2',16112,qgen,combined);
beginOp('runHistory:L113');
retiredC1=negative(cdir,cids,'Q0_C1','081b151b09b8a3d42114dcbdb08bfeddebfbb76a','e68cfd5496ae29b514b1263a195c2a1708c9345bd91fb43bf238084c179b6bde',7780,cgen,[]);
beginOp('runHistory:L114');
v=struct('retired_q0',retired,'retired_c1',retiredC1,'head',t.head,'pins',{ids},'proof_pre',{pre},'proof_post',{post},'source_pre',pre{2},'marker',marker,'markers',{marks},'marker_names',{nn},'status',t.status,'transport',transport);
 end
 function check(key,expected,actual,ok)
  beginOp(['predicate_record:' key]);
  primary=[]; if ~isscalar(ok)||~ok, primary=MException('R3:HistoryPredicate','%s',key); end
  try
   assert(numel(events)<1200,'R3:HistoryTraceBound','History predicate count');
   row=struct('id',key,'role',role,'path',bounded(artifact),'expected',{bounded(expected)},'actual',{bounded(actual)},'pass',logical(isscalar(ok)&&ok));
   rawRow=unicode2native(jsonencode(row,'PrettyPrint',true),'UTF-8');
   charge=numel(rawRow)+8*sum(rawRow==10)+32;
   if traceCharge+charge>2^20-2^15
    beginOp(['trace_budget:' key]); error('R3:HistoryTraceBound','Trace budget before %s',key);
   end
   traceCharge=traceCharge+charge; events{end+1}=row;
  catch W
   if isempty(primary), rethrow(W); end
   active=['predicate:' key]; failedPredicate=key; primary=addCause(primary,MException('R3:TraceSecondary','%s',traceName)); primary=addCause(primary,W); throw(primary)
  end
  active=['predicate:' key];
  if ~isempty(primary), failedPredicate=key; throw(primary); end
  lastCompleted=key; beginOp('between_predicates');
 end
 function beginOp(name)
  active=name; failedPredicate='';
 end
 function fields(key,expected,actual)
  % Capture each named field before rejection (missing fields fail closed).
  beginOp('fields:L135');
  fn=fieldnames(expected);
  beginOp('fields:L136');
  for j=1:numel(fn)
   beginOp('fields:L137');
   nm=fn{j}; beginOp([key '_field:' nm]); present=isstruct(actual)&&isscalar(actual)&&isfield(actual,nm);
   beginOp([key '_field_value:' nm]);
   if present, a=actual.(nm); else, a=struct('available',false,'reason','FIELD_ABSENT_OR_INVALID_CONTAINER'); end
   beginOp([key '_field_compare:' nm]);
   check([key '_' nm],expected.(nm),a,present&&isequaln(expected.(nm),a));
  end
 end
 function a=identity(key,path,cap,varargin)
  beginOp([key '_file_stat']); artifact=path;
  beginOp('identity:L144');
  expectedFile=struct('regular',true,'max_bytes',cap); if ~isempty(varargin), expectedFile.identity=varargin{1}; end
  beginOp([key '_stat_and_canonical']);
  f=dir(path); ok=numel(f)==1&&~f.isdir&&f.bytes<=cap&&strcmpi(char(java.io.File(path).getCanonicalPath()),path);
  beginOp('identity:L146');
  sz=struct('available',false,'reason','FILE_STAT_NOT_UNIQUE'); if numel(f)==1, sz=f.bytes; end
  beginOp('identity:L147');
  check([key '_file'],expectedFile,struct('regular',numel(f)==1&&~f.isdir,'bytes',sz),ok);
  beginOp([key '_hash']); a=pub('hash',path);
 end
 function a=pin(key,path,n,h)
  beginOp('pin:L151');
  a=identity(key,path,64*2^20,struct('bytes',n,'sha256',h));
  beginOp('pin:L152');
  check(key,struct('bytes',n,'sha256',h),compact(a),a.bytes==n&&strcmp(a.sha256,h));
 end
 function out=pins(dirPath,table,artifactRole)
  beginOp('pins:L155');
  role=artifactRole; out=cell(size(table,1),1);
  beginOp('pins:L156');
  for j=1:size(table,1)
   beginOp('pins:L157');
   out{j}=pin(sprintf('%s_pin_%02d',artifactRole,j),fullfile(dirPath,strrep(table{j,1},'/','\')),table{j,2},table{j,3});
  end
 end
 function x=read(a)
  beginOp('read_json_identity_schema'); validateIdentity(a,false);
  beginOp('read:L162');
  artifact=a.path; beginOp('read_json'); x=pub('readjson',a.path);
 end
 function absent(key,path)
  beginOp('absent:L165');
  artifact=path; check(key,'ABSENT',struct('file',isfile(path),'directory',isfolder(path)),~isfile(path)&&~isfolder(path));
 end
 function a=link(key,want,path,strict)
  artifact=path; beginOp([key '_identity_schema']); validateIdentity(want,strict); beginOp([key '_path_evaluate']); check([key '_path'],path,want.path,strcmpi(want.path,path));
  beginOp('link:L169');
  a=identity(key,path,64*2^20,compact(want));
  beginOp('link:L170');
  check(key,compact(want),compact(a),same(a,want)&&(~strict||isequaln(a,want)));
 end
 function out=negative(dirPath,raw,tag,head,ms,pid,gen,comb)
  beginOp('negative:L173');
  role=['RETIRED_' tag '_RECEIPT']; qr=read(raw{2}); ql=read(raw{1}); qt=read(raw{3});
  beginOp('negative:L174');
  expected=struct('status','STOP_NOT_INVOKED','consumed',false,'retry_count',0,'pid',pid,'cleanup_pass',true,'identity_pass',false,'postpublication_checks_completed',true,'head',head,'token',['SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_' tag '_GO'],'manifest_sha256',ms);
  beginOp('negative:L175');
  fields([tag '_return'],expected,qr);
  beginOp('negative:L176');
  fields([tag '_launcher'],struct('status',qr.status,'pid',pid,'head',head,'token',qr.token,'manifest_sha256',ms,'entry_called',true,'entry_returned',true,'retry_count',0),ql);
  beginOp('negative:L177');
  fields([tag '_result'],struct('status',qr.status,'pid',pid,'head',head,'token',qr.token,'manifest_sha256',ms,'consumed',false,'retry_count',0,'actual_casadi_calls',0,'actual_graph_calls',0,'actual_optimizer_calls',0,'actual_trajectories',0,'truth_access',0,'candidate_application',0,'cleanup_pass',true,'identity_pass',false),qt);
  beginOp('negative:L178');
  artifact=raw{2}.path;
  beginOp('negative:L179');
  check([tag '_result_link'],compact(raw{3}),compact(qr.result),same(qr.result,raw{3})&&strcmpi(qr.result.path,raw{3}.path));
  beginOp('negative:L180');
  check([tag '_launcher_return_link'],compact(raw{2}),compact(ql.result.return_receipt),same(ql.result.return_receipt,raw{2})&&strcmpi(ql.result.return_receipt.path,raw{2}.path));
  beginOp('negative:L181');
  check([tag '_launcher_archive_link'],compact(qr.archive),compact(ql.result.archive),isequaln(qr.archive,ql.result.archive));
  beginOp('negative:L182');
  check([tag '_generated_receipt_pin'],gen,compact(qr.archive),qr.archive.bytes==gen.bytes&&strcmp(qr.archive.sha256,gen.sha256)&&strcmpi(qr.archive.path,[dirPath '.zip']));
  beginOp('negative:L183');
  check([tag '_launcher_session_return'],compact(raw{11}),compact(ql.return_session),same(ql.return_session,raw{11})&&strcmpi(ql.return_session.path,raw{11}.path));
  beginOp('negative:L184');
  check([tag '_sessions_equal'],compact(raw{8}),{compact(raw{9}),compact(raw{10}),compact(raw{11})},all(cellfun(@(a)same(a,raw{8}),raw(9:11))));
  beginOp('negative:L185');
  for j=1:4
   beginOp('negative:L186');
   links={qt.session_initial,qt.session_restored,ql.initial_session,ql.return_session};
   beginOp('negative:L187');
   check(sprintf('%s_session_link_%d',tag,j),compact(raw{7+j}),compact(links{j}),same(raw{7+j},links{j})&&strcmpi(raw{7+j}.path,links{j}.path));
  end
  beginOp('negative:L189');
  check([tag '_launcher_preflight'],compact(raw{4}),compact(ql.preflight),same(raw{4},ql.preflight)&&strcmpi(raw{4}.path,ql.preflight.path));
  beginOp('negative:L190');
  check([tag '_launcher_intent'],compact(raw{5}),compact(ql.entry_intent),same(raw{5},ql.entry_intent)&&strcmpi(raw{5}.path,ql.entry_intent.path));
  beginOp('negative:L191');
  check([tag '_stage_terminal'],compact(raw{7}),compact(qt.stage_terminal),same(raw{7},qt.stage_terminal)&&strcmpi(raw{7}.path,qt.stage_terminal.path));
  beginOp('negative:L192');
  check([tag '_stage_archive'],compact(raw{12}),compact(qt.stage_archive),same(raw{12},qt.stage_archive)&&strcmpi(raw{12}.path,qt.stage_archive.path));
  beginOp('negative:L193');
  check([tag '_outer_archive'],compact(raw{13}),compact(qt.outer_archive),same(raw{13},qt.outer_archive)&&strcmpi(raw{13}.path,qt.outer_archive.path));
  beginOp('negative:L194');
  expectedMain='19d298b03d2cd7689f875d136c8eabd5b8f6ddb7'; if strcmp(tag,'Q0_C1'), expectedMain='c57abdf12184548e04e3632cbc1ac542bbb97585'; end
  beginOp('negative:L195');
  fields([tag '_launcher_main'],struct('main',expectedMain,'attempt',dirPath,'repo',qt.repo),ql);
  beginOp('negative:L196');
  fields([tag '_result_main'],struct('main',expectedMain,'attempt',dirPath),qt);
  beginOp('negative:L197');
  if strcmp(tag,'Q0_C1')
   beginOp('negative:L198');
   lc=asRows(ql.git_checks);
   beginOp('evaluate:C1_historical_launcher_count');
   check('C1_historical_launcher_count',115,numel(lc),numel(lc)==115&&all(cellfun(@(x)x.pass&&x.rc==x.expected_rc,lc)));
   beginOp('negative:L200');
   lp=read(raw{4}); li=read(raw{5});
   beginOp('evaluate:C1_historical_launcher_trace_pre');
   beginOp('C1_preflight_git_rows'); lpRows=asRows(lp.git_checks); artifact=raw{4}.path; beginOp('evaluate:C1_historical_launcher_trace_pre'); check('C1_historical_launcher_trace_pre','equal to return',numel(lpRows),isequaln(lp.git_checks,ql.git_checks));
   beginOp('evaluate:C1_historical_launcher_trace_intent');
   beginOp('C1_intent_git_rows'); liRows=asRows(li.git_checks); artifact=raw{5}.path; beginOp('evaluate:C1_historical_launcher_trace_intent'); check('C1_historical_launcher_trace_intent','equal to return',numel(liRows),isequaln(li.git_checks,ql.git_checks));
  end
  beginOp('negative:L204');
  check([tag '_runtime_error_link'],compact(raw{6}),compact(qt.error),same(raw{6},qt.error)&&strcmpi(raw{6}.path,qt.error.path));
  beginOp('negative:L205');
  runtime=read(raw{6}); beginOp([tag '_runtime_error_fields']); fields([tag '_runtime_error'],struct('id',qt.error_id,'message',qt.error_message),runtime);
  beginOp('negative:L206');
  outerReceipt=link([tag '_outer_terminal'],qt.outer_terminal,fullfile(dirPath,'outer','terminal.json'),false);
  beginOp('negative:L207');
  outerData=read(outerReceipt);
  beginOp('negative:L208');
  fields([tag '_outer_terminal_fields'],struct('status',qr.status,'cleanup_pass',true,'identity_pass',false,'stage_terminal',qt.stage_terminal,'stage_archive',qt.stage_archive),outerData);
  beginOp('negative:L209');
  term=read(raw{7}); beginOp([tag '_terminal_result_compare']); check([tag '_terminal_result_equal'],'result without archive fields',term.status,isequaln(term,rmfield(qt,{'stage_archive','outer_archive','stage_terminal','outer_terminal'})));
  beginOp('negative:L210');
  role='RETIRED_UNCONSUMED_MARKER'; oldMarker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R3_' tag '_' head '.marker']);
  beginOp('negative:L211');
  absent([tag '_marker_absence'],oldMarker);
  beginOp('negative:L212');
  role='HISTORICAL_SIBLING_UNCLASSIFIED'; path=[dirPath '.zip']; a=identity([tag '_sibling'],path,2^20,struct('generated',gen,'combined',comb));
  beginOp('negative:L213');
  isGen=a.bytes==gen.bytes&&strcmp(a.sha256,gen.sha256);
  beginOp('negative:L214');
  isComb=~isempty(comb)&&a.bytes==comb.bytes&&strcmp(a.sha256,comb.sha256);
  beginOp('negative:L215');
  check([tag '_sibling_role'],struct('generated',gen,'combined',comb),compact(a),xor(isGen,isComb));
  beginOp('negative:L216');
  if isGen, hostRole='GENERATED_TRANSPORT'; else, hostRole='COMBINED_UPLOAD'; end
  beginOp('negative:L217');
  role=hostRole; artifact=path;
  beginOp('negative:L218');
  check([tag '_classified'],role,compact(a),true);
  beginOp('negative:L219');
  if isGen, check([tag '_generated_crc'],qr.archive.crc32,a.crc32,qr.archive.crc32==a.crc32); end
  % Validate all three original manifests and both nested ZIPs against
  % their immutable host raw and verify copies, no extraction.
  beginOp('negative:L222');
  stage=fullfile(dirPath,'stage'); outer=fullfile(dirPath,'outer'); bundle=fullfile(dirPath,'bundle');
  beginOp('negative:L223');
  sf=flatArchive(raw{12}.path,stage,5,[raw{12}.path '.verify']);
  beginOp('negative:L224');
  of=flatArchive(raw{13}.path,outer,2,[raw{13}.path '.verify']);
  beginOp('negative:L225');
  b=manifest(bundle,9);
  % Bind every copied bundle payload to the original raw file, including sidecars.
  beginOp('negative:L227');
  role='HISTORICAL_BUNDLE_COPY';
  beginOp('negative:L228');
  for jj=1:numel(b)-1
   beginOp('negative:L229');
   [~,bnm,bext]=fileparts(b{jj}.path); nm=[bnm bext]; original=identity('bundle_raw_copy',fullfile(dirPath,nm),2^20);
   beginOp('evaluate:bundle_copy_exact');
   check('bundle_copy_exact',compact(original),compact(b{jj}),same(original,b{jj}));
  end
  beginOp('negative:L232');
  check([tag '_manifest_rows'],13,(numel(sf)-1)+(numel(of)-1)+(numel(b)-1),(numel(sf)-1)+(numel(of)-1)+(numel(b)-1)==13);
  beginOp('negative:L233');
  if isGen
   beginOp('negative:L234');
   flatZip(path,b,9,'GENERATED_TRANSPORT');
  else
   beginOp('negative:L236');
   combinedZip(path,dirPath,b);
  end
  % Rehash sibling after bounded verification; do not modify any history.
  beginOp('negative:L239');
  role=hostRole; link([tag '_sibling_readback'],a,path,true);
  beginOp('negative:L240');
  provenance='HOST_VERIFIED_COMBINED_MEMBER'; if isGen, provenance='HOST_VERIFIED_RECEIPT_PIN'; end
  beginOp('negative:L241');
  out=struct('status','RETIRED_UNCONSUMED','pid',pid,'token',qr.token,'head',head,'pins',{raw},'old_marker',oldMarker,'generated_transport',gen,'generated_byte_verified',isGen,'generated_receipt_pinned',true,'combined_upload',comb,'host_role',hostRole,'host_identity',a,'accepted_fixtures',0,'launcher_session_return_provenance',provenance);
 end
 function out=manifest(folder,count)
  beginOp('manifest:L244');
  artifact=fullfile(folder,'archive_manifest.json'); role='HISTORICAL_MANIFEST';
  beginOp('manifest:L245');
  a=identity('manifest_identity',artifact,2^18); rows=asRows(read(a));
  beginOp('evaluate:manifest_count');
  check('manifest_count',count-1,numel(rows),numel(rows)==count-1);
  beginOp('manifest:L247');
  out=cell(count,1); names=cell(count,1);
  beginOp('manifest:L248');
  for j=1:count-1
   beginOp('manifest:L249');
   artifact=fullfile(folder,'archive_manifest.json'); beginOp(sprintf('manifest_row_%02d_schema',j));
   x=rows{j}; validateIdentity(x,false);
   beginOp(sprintf('manifest_row_%02d_path',j)); [~,nm,ext]=fileparts(x.path); names{j}=[nm ext];
   beginOp('manifest:L252');
   artifact=x.path; beginOp(sprintf('manifest_row_%02d_parent',j)); check('manifest_member_parent',folder,fileparts(x.path),strcmpi(fileparts(x.path),folder));
   beginOp('manifest:L253');
   out{j}=link('manifest_member',x,fullfile(folder,names{j}),false);
  end
  beginOp('manifest:L255');
  names{count}='archive_manifest.json'; out{count}=a;
  beginOp('manifest:L256');
  dd=dir(fullfile(folder,'*')); dd=dd(~ismember({dd.name},{'.','..'}));
  beginOp('evaluate:manifest_exact_inventory');
  check('manifest_exact_inventory',sort(names),sort({dd.name}'),~any([dd.isdir])&&numel(unique(lower(string(names))))==count&&isequal(sort(names),sort({dd.name}')));
 end
 function out=flatArchive(zipPath,folder,count,verify)
  beginOp('flatArchive:L260');
  out=manifest(folder,count); role='NESTED_GENERATED_ARCHIVE';
  beginOp('flatArchive:L261');
  flatZip(zipPath,out,count,role);
  beginOp('flatArchive:L262');
  role='NESTED_GENERATED_ARCHIVE'; side=identity('nested_sidecar',[zipPath '.sha256'],1024); arc=identity('nested_archive',zipPath,2^20);
  beginOp('flatArchive:L263');
  artifact=side.path; beginOp('nested_sidecar_read'); sideText=strtrim(fileread(side.path));
  beginOp('evaluate:nested_sidecar_value');
  check('nested_sidecar_value',arc.sha256,sideText,strcmp(sideText,arc.sha256));
  beginOp('flatArchive:L265');
  names=cell(count,1);
  beginOp('flatArchive:L266');
  for j=1:count
   beginOp('flatArchive:L267');
   [~,nm,ext]=fileparts(out{j}.path); names{j}=[nm ext]; a=identity('nested_verify',fullfile(verify,names{j}),2^20);
   beginOp('evaluate:nested_verify_identity');
   check('nested_verify_identity',compact(out{j}),compact(a),same(a,out{j}));
  end
  beginOp('flatArchive:L270');
  dd=dir(fullfile(verify,'*')); dd=dd(~ismember({dd.name},{'.','..'})); artifact=verify;
  beginOp('evaluate:nested_verify_inventory');
  check('nested_verify_inventory',sort(names),sort({dd.name}'),~any([dd.isdir])&&isequal(sort(names),sort({dd.name}')));
 end
 function flatZip(path,expected,count,artifactRole)
  beginOp('flatZip:L274');
  role=artifactRole; artifact=path; beginOp('zip_open'); z=java.util.zip.ZipFile(path);
  try
  beginOp('flatZip:L276');
  names=cell(count,1); for j=1:count, [~,nm,ext]=fileparts(expected{j}.path); names{j}=[nm ext]; end
  beginOp('evaluate:zip_inventory_count');
  check('zip_inventory_count',count,double(z.size()),double(z.size())==count);
  beginOp('zip_entries_open');
  seen={}; en=z.entries(); total=0;
  beginOp('flatZip:L279');
  while hasEntry(en)
   beginOp('zip_next_entry');
   entry=en.nextElement(); nm=char(entry.getName()); idx=find(strcmp(nm,names));
   beginOp('evaluate:zip_member_name');
   check('zip_member_name','unique expected regular basename',nm,isscalar(idx)&&~entry.isDirectory()&&~any(strcmpi(nm,seen)));
   beginOp('flatZip:L282');
   seen{end+1}=nm; total=total+expected{idx}.bytes;
   beginOp('evaluate:zip_total_bound');
   check('zip_total_bound',8*2^20,total,total<=8*2^20);
   beginOp('flatZip:L284');
   member(z,entry,expected{idx});
  end
  beginOp('evaluate:zip_exact_names');
  check('zip_exact_names',sort(names),sort(seen(:)),isequal(sort(names),sort(seen(:))));
  catch E, closeOnFailure(z,E); end
  beginOp('flatZip:L288');
  artifact=path; beginOp('zip_close'); z.close();
 end
 function combinedZip(path,dirPath,b)
  beginOp('combinedZip:L291');
  role='COMBINED_UPLOAD'; artifact=path; beginOp('combined_open'); z=java.util.zip.ZipFile(path);
  try
  beginOp('evaluate:combined_total_entries');
  check('combined_total_entries',49,double(z.size()),double(z.size())==49);
  beginOp('combinedZip:L294');
  prefix=[char(java.io.File(dirPath).getName()) '/']; bn=cell(numel(b),1);
  beginOp('combinedZip:L295');
  for j=1:numel(b), [~,nm,ext]=fileparts(b{j}.path); bn{j}=[nm ext]; end
  beginOp('combined_entries_open');
  seen={}; top={}; raw={}; dirs={}; total=0; en=z.entries();
  beginOp('combinedZip:L297');
  while hasEntry(en)
   beginOp('combined_next_entry');
   e=en.nextElement(); nm=char(e.getName()); artifact=[path '::' nm];
   beginOp('evaluate:combined_safe_member');
   check('combined_safe_member','unique safe relative path',nm,numel(nm)<=512&&~isempty(regexp(nm,'^[A-Za-z0-9_. /-]+$','once'))&&~startsWith(nm,'/')&&~any(ismember(strsplit(nm,'/'),{'.','..'}))&&~contains(nm,'//')&&~any(strcmpi(nm,seen)));
   beginOp('combinedZip:L300');
   seen{end+1}=nm;
   beginOp('combined_entry_type');
   if e.isDirectory()
    beginOp('combinedZip:L302');
    allowed={prefix,[prefix 'stage/'],[prefix 'outer/'],[prefix 'bundle/'],[prefix 'stage.zip.verify/'],[prefix 'outer.zip.verify/']};
    beginOp('evaluate:combined_directory');
    check('combined_directory',allowed,nm,any(strcmp(nm,allowed))&&double(e.getSize())==0); dirs{end+1}=nm; continue
   end
   beginOp('combinedZip:L305');
   j=find(strcmp(nm,bn));
   beginOp('combinedZip:L306');
   if isscalar(j), a=b{j}; top{end+1}=nm;
   else
    beginOp('evaluate:combined_raw_prefix');
    check('combined_raw_prefix',prefix,nm,startsWith(nm,prefix));
    beginOp('combinedZip:L309');
    rel=nm(numel(prefix)+1:end); f=fullfile(dirPath,strrep(rel,'/','\'));
    beginOp('combinedZip:L310');
    a=identity('combined_host_raw',f,2^20); raw{end+1}=rel;
   end
   beginOp('combinedZip:L312');
   total=total+a.bytes; beginOp('evaluate:combined_total_bound'); check('combined_total_bound',8*2^20,total,total<=8*2^20);
   beginOp('combinedZip:L313');
   artifact=[path '::' nm]; member(z,e,a);
  end
  beginOp('evaluate:combined_counts');
  check('combined_counts',[43 6 9 34],[numel(top)+numel(raw) numel(dirs) numel(top) numel(raw)],numel(top)==9&&numel(raw)==34&&numel(dirs)==6);
  beginOp('evaluate:combined_top_names');
  check('combined_top_names',sort(bn),sort(top(:)),isequal(sort(bn),sort(top(:))));
  beginOp('combinedZip:L317');
  expectedRaw={'launcher_entry_intent.json','launcher_preflight.json','LAUNCHER_RETURN.json','launcher_session_initial.json','launcher_session_return.json','outer.zip','outer.zip.sha256','Q0_RESULT.json','Q0_RETURN.json','stage.zip','stage.zip.sha256','outer/archive_manifest.json','outer/terminal.json','outer.zip.verify/archive_manifest.json','outer.zip.verify/terminal.json','stage/archive_manifest.json','stage/runtime_error.json','stage/session_initial.json','stage/session_restored.json','stage/terminal.json','stage.zip.verify/archive_manifest.json','stage.zip.verify/runtime_error.json','stage.zip.verify/session_initial.json','stage.zip.verify/session_restored.json','stage.zip.verify/terminal.json'};
  beginOp('combinedZip:L318');
  expectedRaw=[expectedRaw(:);strcat('bundle/',bn)];
  beginOp('evaluate:combined_raw_names');
  check('combined_raw_names',sort(expectedRaw),sort(raw(:)),isequal(sort(expectedRaw),sort(raw(:))));
  catch E, closeOnFailure(z,E); end
  beginOp('combinedZip:L321');
  artifact=path; beginOp('combined_close'); z.close();
 end
 function member(z,e,a)
  beginOp('member:L324');
  key='zip_member_identity'; beginOp('zip_member_name_read'); artifact=[char(z.getName()) '::' char(e.getName())];
  beginOp('zip_member_metadata_read');
  beginOp('evaluate:zip_member_metadata');
  check('zip_member_metadata',compact(a),struct('bytes',double(e.getSize()),'crc32',double(e.getCrc())),a.bytes<=2^20&&double(e.getSize())==a.bytes&&double(e.getCrc())==a.crc32);
  beginOp('zip_digest_init'); md=java.security.MessageDigest.getInstance('SHA-256'); crc=java.util.zip.CRC32();
  beginOp('zip_stream_open'); stream=z.getInputStream(e);
  try
   beginOp('zip_channel_open'); ch=java.nio.channels.Channels.newChannel(stream);
  catch E, closeOnFailure(stream,E); end
  try
   beginOp('zip_buffer_allocate'); buf=java.nio.ByteBuffer.allocate(65536); pos=0;
   beginOp('member:L334');
   while true
    beginOp('zip_stream_read'); n=ch.read(buf); if n<0, break; end
    beginOp('zip_stream_bound_evaluate'); if ~(n>0&&pos+n<=a.bytes), check('zip_stream_bound',a.bytes,pos+n,false); end
    beginOp('zip_buffer_array'); x=buf.array();
    beginOp('zip_sha_update'); md.update(x,0,n);
    beginOp('zip_crc_update'); crc.update(x,0,n); pos=pos+n;
    beginOp('zip_buffer_clear'); buf.clear();
   end
  catch E, closeOnFailure(ch,E); end
  beginOp('zip_stream_close'); ch.close();
  beginOp('zip_sha_digest'); h=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[]));
  beginOp('zip_crc_digest'); observed=struct('bytes',pos,'sha256',h,'crc32',double(crc.getValue()));
  beginOp('member:L346');
  check(key,compact(a),observed,pos==a.bytes&&strcmp(h,a.sha256)&&observed.crc32==a.crc32);
 end
 function ok=hasEntry(en)
  beginOp('zip_enumeration_has_more'); ok=en.hasMoreElements();
 end
 function closeOnFailure(obj,E)
  % Cleanup cannot replace the failing operation or primary exception.
  saved=active; pred=failedPredicate; completed=lastCompleted;
  beginOp('zip_cleanup_close');
  try, obj.close(); catch W, E=addCause(E,W); end
  active=saved; failedPredicate=pred; lastCompleted=completed; rethrow(E)
 end
 function validateIdentity(x,strict)
  scope=active; required={'path','bytes','sha256','crc32'}; if strict, required{end+1}='mtime'; end
  beginOp([scope ':shape']);
  structural([scope ':shape'],'scalar identity struct',class(x),isstruct(x)&&isscalar(x));
  for k=1:numel(required)
   nm=required{k}; beginOp([scope ':field:' nm]);
   structural([scope ':field:' nm],'present',isfield(x,nm),isfield(x,nm));
  end
  beginOp([scope ':path_type']); structural([scope ':path_type'],'bounded nonempty char row',x.path,ischar(x.path)&&isrow(x.path)&&~isempty(x.path)&&numel(x.path)<=1024);
  beginOp([scope ':bytes_type']); structural([scope ':bytes_type'],'finite nonnegative integer',x.bytes,isnumeric(x.bytes)&&isscalar(x.bytes)&&isreal(x.bytes)&&isfinite(x.bytes)&&x.bytes>=0&&x.bytes<=flintmax&&fix(x.bytes)==x.bytes);
  beginOp([scope ':sha_type']); structural([scope ':sha_type'],'64 lowercase hex',x.sha256,ischar(x.sha256)&&isrow(x.sha256)&&~isempty(regexp(x.sha256,'^[0-9a-f]{64}$','once')));
  beginOp([scope ':crc_type']); structural([scope ':crc_type'],'uint32 range integer',x.crc32,isnumeric(x.crc32)&&isscalar(x.crc32)&&isreal(x.crc32)&&isfinite(x.crc32)&&x.crc32>=0&&x.crc32<=2^32-1&&fix(x.crc32)==x.crc32);
  if strict
   beginOp([scope ':mtime_type']); structural([scope ':mtime_type'],'finite numeric scalar',x.mtime,isnumeric(x.mtime)&&isscalar(x.mtime)&&isreal(x.mtime)&&isfinite(x.mtime));
  end
 end
 function structural(key,expected,actual,ok)
  % On success only update last completed predicate; no additional PASS row.
  % On failure use the same bounded predicate evidence and preserve exception.
  if ~isscalar(ok)||~ok, check(key,expected,actual,ok); end
  lastCompleted=key; beginOp('between_predicates');
 end
 function v=asRows(v)
  beginOp('asRows:L375');
  if isstruct(v), v=num2cell(v); end
  beginOp('evaluate:json_rows_shape');
  check('json_rows_shape','cell or struct rows',class(v),iscell(v)); v=v(:);
 end
 function x=bounded(x)
  % Never serialize arbitrary malformed input as a diagnostic value.
  % Preserve observed plain scalars and small ordinary identity structs.
  x=plainValue(x,0);
  b=unicode2native(jsonencode(x),'UTF-8');
  if numel(b)>8192, x=struct('available',false,'reason','DIAGNOSTIC_VALUE_EXCEEDS_BOUND','encoded_bytes',numel(b)); end
 end
 function y=plainValue(x,depth)
  y=struct('available',false,'reason','UNSUPPORTED_OR_BOUNDED_DIAGNOSTIC','observed_class',class(x));
  if depth>4, return; end
  if ischar(x)
   if isrow(x)||isempty(x), if numel(x)<=1024, y=x; end; end
  elseif isnumeric(x)||islogical(x)
   if numel(x)<=128&&isreal(x)&&~issparse(x)&&ndims(x)<=2&&all(isfinite(double(x(:))))&&all(abs(double(x(:)))<flintmax), y=x; end
  elseif iscell(x)&&numel(x)<=128&&ndims(x)<=2
   y=cell(size(x)); for k=1:numel(x), y{k}=plainValue(x{k},depth+1); end
  elseif isstruct(x)&&isscalar(x)
   f=fieldnames(x); if numel(f)>32, return; end
   y=struct(); for k=1:numel(f), y.(f{k})=plainValue(x.(f{k}),depth+1); end
  end
 end
 function id=finish(pass,E,failure)
  % Separate operation failure from trace publication/readback failure.
  try
   beginOp('history_trace_serialize'); assert(~closed); closed=true;
   first=''; message=''; failed=''; operation=''; completed=lastCompleted; failedRole=''; failedPath='';
   if ~pass
    first=E.identifier; message=E.message; message=message(1:min(end,1024)); failed=failure.predicate;
    operation=failure.operation; completed=failure.last_completed; failedRole=failure.role; failedPath=failure.path; if numel(failedPath)>1024, failedPath=failedPath(1:1024); end
   end
   x=struct('schema','R3_C2_HISTORY_TRACE_V2','pass',pass,'first_error_id',first,'first_error_message',message,'failed_predicate',failed,'failed_operation',operation,'last_completed_predicate',completed,'active_role',failedRole,'active_path',failedPath,'failure_value_policy','NO_UNOBSERVED_IDENTITY; SEE_RECORDED_PREDICATE_ROW_IF_AVAILABLE','checks',{events});
   cap=2^20; assert(numel(unicode2native([jsonencode(x,'PrettyPrint',true) newline],'UTF-8'))<=cap,'R3:HistoryTraceBound','History trace byte bound');
   beginOp('history_trace_write'); id=writer(traceName,x,cap);
  catch W
   W=addCause(W,MException('R3:TracePublication','%s',traceName)); rethrow(W)
  end
  try
   beginOp('history_trace_readback');
   assert(isequaln(pub('hash',id.path),id)&&isequaln(pub('readjson',id.path),jsondecode(jsonencode(x)))&&isequaln(pub('hash',id.path),id),'R3:HistoryTraceReadback','Trace readback differs');
  catch W
   W=addCause(W,MException('R3:TraceValidation','%s',traceName)); rethrow(W)
  end
 end
end
function v=compact(a)
v=struct('path',a.path,'bytes',a.bytes,'sha256',a.sha256,'crc32',a.crc32);
end
function ok=same(a,b)
ok=a.bytes==b.bytes&&a.crc32==b.crc32&&strcmp(a.sha256,b.sha256);
end
function h=emptySHA()
h='e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855';
end

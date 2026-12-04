function [v,traceId]=n0_fast_nlp_native_v1_r3_history(pub,root,writer,traceName)
% Section72: immutable history, distinct artifact roles, no extraction/replay.
% All predicates recorded before assert; a failed read preserves the active
% predicate and first exception. Only the new attempt's writer may write.
events={}; traceCharge=0; active='history_start'; role='R2_RAW'; artifact=root; closed=false;
try
 v=runHistory();
catch E
 try, finish(false,E); catch W, fprintf(2,'HISTORY_PRIMARY=%s HISTORY_TRACE_SECONDARY=%s\n',E.identifier,W.identifier); end
 rethrow(E)
end
traceId=finish(true,[]);
v.history_trace=struct('bytes',traceId.bytes,'sha256',traceId.sha256,'crc32',traceId.crc32);

 function v=runHistory()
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
ids=pins(d,p,'R2_RAW');
t=read(ids{2}); launch=read(ids{1});
e=struct('head','27bcc301306c739b820d8e043ab08e3ad59980da','main','e155a3da9c6a5a48c56388fd062b71ba607d8001','manifest_sha256','869a89924f69791b035ed70990827cf58f9b7d7fe919e86e5603a92f4ffe743f','token','SA_T004_FAST_Q5B_NLP_NATIVE_V1_R2_GO','pid',9740,'consumed',true,'cleanup_pass',true,'post_identity_pass',true,'status','NATIVE_STOP_PARTIAL','retry_count',0);
fields('r2_terminal',e,t);
fields('r2_launcher',struct('status',t.status,'entry_called',true,'entry_returned',true,'retry_count',0),launch);
check('r2_zero_counts','all zero / 31 parser',struct('counts',t.counts,'trajectories',t.actual_trajectories,'truth',t.truth_access,'application',t.candidate_application,'parser',numel(t.parser_receipts)),all(cell2mat(struct2cell(t.counts))==0)&&t.actual_trajectories==0&&t.truth_access==0&&t.candidate_application==0&&numel(t.parser_receipts)==31);
absent('r2_decoder_not_run',fullfile(d,'stage','fixture_decoder_regression.json'));
er=read(ids{3}); check('r2_error','FASTPUB:Plain / Unsupported numeric',er.id,strcmp(er.id,'FASTPUB:Plain')&&contains(er.message,'Unsupported numeric'));
sg=read(ids{9}); ig=read(ids{10}); pc=read(ids{11});
fields('r2_session_gate',struct('pass',true,'independent_of_identity',true,'unload_verified',false),sg);
fields('r2_identity_gate',struct('pass',true,'independent_of_session',true,'proof_pairs',11),ig);
fields('r2_completion',struct('postpublication_checks_completed',true,'cleanup_pass',true,'post_identity_pass',true,'status',t.status),pc);
marker=t.marker; check('r2_marker_link',fullfile(root,'FAST_A','CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R2_27bcc301306c739b820d8e043ab08e3ad59980da.marker'),marker,strcmpi(marker.path,fullfile(root,'FAST_A','CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R2_27bcc301306c739b820d8e043ab08e3ad59980da.marker'))&&isequaln(marker,read(ids{6})));
pre=asRows(t.proof_pre); post=asRows(t.proof_post);
check('r2_proof_count',[11 11],[numel(pre) numel(post)],numel(pre)==11&&numel(post)==11);
names={'inputs','source','dependency','fa1','markers','v1','v2','v21','v22','native_v1','native_r1'};
for k=1:11
 link(sprintf('r2_pre_%02d',k),pre{k},fullfile(d,'stage',[names{k} '_pre.json']),true);
 link(sprintf('r2_post_%02d',k),post{k},fullfile(d,'stage',[names{k} '_post.json']),true);
 check(sprintf('r2_pair_%02d',k),compact(pre{k}),compact(post{k}),pre{k}.bytes==post{k}.bytes&&strcmp(pre{k}.sha256,post{k}.sha256));
end
check('r2_source_link',compact(ids{7}),compact(pre{2}),isequaln(pre{2},ids{7}));
check('r2_markers_link',compact(ids{8}),compact(post{5}),isequaln(post{5},ids{8}));
marks=asRows(read(ids{8})); check('r2_marker_count',13,numel(marks),numel(marks)==13);
marks{14}=marker; folder=fullfile(root,'FAST_A'); nn=cell(14,1);
role='CONSUMED_MARKER';
for k=1:14
 a=marks{k}; artifact=a.path; key=sprintf('marker_%02d',k);
 check([key '_parent'],folder,fileparts(a.path),strcmpi(fileparts(a.path),folder));
 link(key,a,a.path,true);
 check([key '_empty'],struct('bytes',0,'crc32',0,'sha256',emptySHA()),compact(a),a.bytes==0&&a.crc32==0&&strcmp(a.sha256,emptySHA()));
 [~,nm,ext]=fileparts(a.path); nn{k}=[nm ext];
end
check('marker_unique',14,numel(unique(nn)),numel(unique(nn))==14);
role='R2_GENERATED_TRANSPORT'; artifact=[d '.zip'];
transport=struct('bytes',1620334,'sha256','3a3b7ab955dd735471bba3b4b53983ecf5f732046d99b21966b8494778a104ad','regular_members',167,'aggregate','57c77a8b41c2f091bef8f696f4ae4b86297faf546a49fc1a1a9cd9291ef113dd','host_present',isfile(artifact),'host_identity',[]);
check('r2_optional_transport_shape','absent or regular file',isfolder(artifact),~isfolder(artifact));
if transport.host_present, transport.host_identity=pin('r2_transport',artifact,transport.bytes,transport.sha256); end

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
cdir=fullfile(root,'FAST_Q5B_NLP_NATIVE_V1_R3_Q0_C1_84727cf0-9b99-4e3d-ae88-dbb2f3a9b95a');
qids=pins(qdir,qp,'RETIRED_Q0_RAW'); cids=pins(cdir,cp,'RETIRED_C1_RAW');
qgen=struct('bytes',48132,'sha256','a8a4fa2737a4166e0d086d719dae5cffe6a32a344a7f153551e99342b194509f');
combined=struct('bytes',267043,'sha256','a51f04132e0cf3e2110ac75370c591c2c27d006cb5daff60a4e06e7a56934358');
cgen=struct('bytes',53521,'sha256','8c1ddef876cad99eb2aad1fa2283e788e942d42bcd81c477cb190dee888c95f9');
retired=negative(qdir,qids,'Q0','b690407436a6d24928c5b69154df4a78d57620d1','781c7a5ae0af3a858a12ec297b914e4eb238561503d45d3d15c3a8f75f1727f2',16112,qgen,combined);
retiredC1=negative(cdir,cids,'Q0_C1','081b151b09b8a3d42114dcbdb08bfeddebfbb76a','e68cfd5496ae29b514b1263a195c2a1708c9345bd91fb43bf238084c179b6bde',7780,cgen,[]);
v=struct('retired_q0',retired,'retired_c1',retiredC1,'head',t.head,'pins',{ids},'proof_pre',{pre},'proof_post',{post},'source_pre',pre{2},'marker',marker,'markers',{marks},'marker_names',{nn},'status',t.status,'transport',transport);
 end
 function check(key,expected,actual,ok)
  active=key;
  assert(numel(events)<1200,'R3:HistoryTraceBound','History predicate count');
  row=struct('id',key,'role',role,'path',artifact,'expected',{bounded(expected)},'actual',{bounded(actual)},'pass',logical(ok));
  rawRow=unicode2native(jsonencode(row,'PrettyPrint',true),'UTF-8');
  charge=numel(rawRow)+8*sum(rawRow==10)+32;
  if traceCharge+charge>2^20-2^15
   events{end+1}=struct('id',key,'role',role,'path',artifact,'expected','trace budget','actual',traceCharge+charge,'pass',false);
   if ~isscalar(ok)||~ok, error('R3:HistoryPredicate','%s',key); end
   error('R3:HistoryTraceBound','Trace budget before %s',key);
  end
  traceCharge=traceCharge+charge; events{end+1}=row;
  assert(isscalar(ok)&&ok,'R3:HistoryPredicate','%s',key);
 end
 function fields(key,expected,actual)
  % Capture each named field before rejection (missing fields fail closed).
  fn=fieldnames(expected);
  for j=1:numel(fn)
   nm=fn{j}; a=[]; present=isfield(actual,nm);
   if present, a=actual.(nm); end
   check([key '_' nm],expected.(nm),a,present&&isequaln(expected.(nm),a));
  end
 end
 function a=identity(key,path,cap,varargin)
  active=key; artifact=path;
  expectedFile=struct('regular',true,'max_bytes',cap); if ~isempty(varargin), expectedFile.identity=varargin{1}; end
  f=dir(path); ok=numel(f)==1&&~f.isdir&&f.bytes<=cap&&strcmpi(char(java.io.File(path).getCanonicalPath()),path);
  sz=-1; if numel(f)==1, sz=f.bytes; end
  check([key '_file'],expectedFile,struct('regular',numel(f)==1&&~f.isdir,'bytes',sz),ok);
  active=[key '_hash']; a=pub('hash',path);
 end
 function a=pin(key,path,n,h)
  a=identity(key,path,64*2^20,struct('bytes',n,'sha256',h));
  check(key,struct('bytes',n,'sha256',h),compact(a),a.bytes==n&&strcmp(a.sha256,h));
 end
 function out=pins(dirPath,table,artifactRole)
  role=artifactRole; out=cell(size(table,1),1);
  for j=1:size(table,1)
   out{j}=pin(sprintf('%s_pin_%02d',artifactRole,j),fullfile(dirPath,strrep(table{j,1},'/','\')),table{j,2},table{j,3});
  end
 end
 function x=read(a)
  artifact=a.path; active=['read_json_' char(java.io.File(a.path).getName())]; x=pub('readjson',a.path);
 end
 function absent(key,path)
  artifact=path; check(key,'ABSENT',struct('file',isfile(path),'directory',isfolder(path)),~isfile(path)&&~isfolder(path));
 end
 function a=link(key,want,path,strict)
  artifact=path; check([key '_path'],path,want.path,strcmpi(want.path,path));
  a=identity(key,path,64*2^20,compact(want));
  check(key,compact(want),compact(a),same(a,want)&&(~strict||isequaln(a,want)));
 end
 function out=negative(dirPath,raw,tag,head,ms,pid,gen,comb)
  role=['RETIRED_' tag '_RECEIPT']; qr=read(raw{2}); ql=read(raw{1}); qt=read(raw{3});
  expected=struct('status','STOP_NOT_INVOKED','consumed',false,'retry_count',0,'pid',pid,'cleanup_pass',true,'identity_pass',false,'postpublication_checks_completed',true,'head',head,'token',['SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_' tag '_GO'],'manifest_sha256',ms);
  fields([tag '_return'],expected,qr);
  fields([tag '_launcher'],struct('status',qr.status,'pid',pid,'head',head,'token',qr.token,'manifest_sha256',ms,'entry_called',true,'entry_returned',true,'retry_count',0),ql);
  fields([tag '_result'],struct('status',qr.status,'pid',pid,'head',head,'token',qr.token,'manifest_sha256',ms,'consumed',false,'retry_count',0,'actual_casadi_calls',0,'actual_graph_calls',0,'actual_optimizer_calls',0,'actual_trajectories',0,'truth_access',0,'candidate_application',0,'cleanup_pass',true,'identity_pass',false),qt);
  artifact=raw{2}.path;
  check([tag '_result_link'],compact(raw{3}),compact(qr.result),same(qr.result,raw{3})&&strcmpi(qr.result.path,raw{3}.path));
  check([tag '_launcher_return_link'],compact(raw{2}),compact(ql.result.return_receipt),same(ql.result.return_receipt,raw{2})&&strcmpi(ql.result.return_receipt.path,raw{2}.path));
  check([tag '_launcher_archive_link'],compact(qr.archive),compact(ql.result.archive),isequaln(qr.archive,ql.result.archive));
  check([tag '_generated_receipt_pin'],gen,compact(qr.archive),qr.archive.bytes==gen.bytes&&strcmp(qr.archive.sha256,gen.sha256)&&strcmpi(qr.archive.path,[dirPath '.zip']));
  check([tag '_launcher_session_return'],compact(raw{11}),compact(ql.return_session),same(ql.return_session,raw{11})&&strcmpi(ql.return_session.path,raw{11}.path));
  check([tag '_sessions_equal'],compact(raw{8}),{compact(raw{9}),compact(raw{10}),compact(raw{11})},all(cellfun(@(a)same(a,raw{8}),raw(9:11))));
  for j=1:4
   links={qt.session_initial,qt.session_restored,ql.initial_session,ql.return_session};
   check(sprintf('%s_session_link_%d',tag,j),compact(raw{7+j}),compact(links{j}),same(raw{7+j},links{j})&&strcmpi(raw{7+j}.path,links{j}.path));
  end
  check([tag '_launcher_preflight'],compact(raw{4}),compact(ql.preflight),same(raw{4},ql.preflight)&&strcmpi(raw{4}.path,ql.preflight.path));
  check([tag '_launcher_intent'],compact(raw{5}),compact(ql.entry_intent),same(raw{5},ql.entry_intent)&&strcmpi(raw{5}.path,ql.entry_intent.path));
  check([tag '_stage_terminal'],compact(raw{7}),compact(qt.stage_terminal),same(raw{7},qt.stage_terminal)&&strcmpi(raw{7}.path,qt.stage_terminal.path));
  check([tag '_stage_archive'],compact(raw{12}),compact(qt.stage_archive),same(raw{12},qt.stage_archive)&&strcmpi(raw{12}.path,qt.stage_archive.path));
  check([tag '_outer_archive'],compact(raw{13}),compact(qt.outer_archive),same(raw{13},qt.outer_archive)&&strcmpi(raw{13}.path,qt.outer_archive.path));
  expectedMain='19d298b03d2cd7689f875d136c8eabd5b8f6ddb7'; if strcmp(tag,'Q0_C1'), expectedMain='c57abdf12184548e04e3632cbc1ac542bbb97585'; end
  fields([tag '_launcher_main'],struct('main',expectedMain,'attempt',dirPath,'repo',qt.repo),ql);
  fields([tag '_result_main'],struct('main',expectedMain,'attempt',dirPath),qt);
  if strcmp(tag,'Q0_C1')
   lc=asRows(ql.git_checks);
   check('C1_historical_launcher_count',115,numel(lc),numel(lc)==115&&all(cellfun(@(x)x.pass&&x.rc==x.expected_rc,lc)));
   lp=read(raw{4}); li=read(raw{5});
   check('C1_historical_launcher_trace_pre','equal to return',numel(asRows(lp.git_checks)),isequaln(lp.git_checks,ql.git_checks));
   check('C1_historical_launcher_trace_intent','equal to return',numel(asRows(li.git_checks)),isequaln(li.git_checks,ql.git_checks));
  end
  check([tag '_runtime_error_link'],compact(raw{6}),compact(qt.error),same(raw{6},qt.error)&&strcmpi(raw{6}.path,qt.error.path));
  runtime=read(raw{6}); fields([tag '_runtime_error'],struct('id',qt.error_id,'message',qt.error_message),runtime);
  outerReceipt=link([tag '_outer_terminal'],qt.outer_terminal,fullfile(dirPath,'outer','terminal.json'),false);
  outerData=read(outerReceipt);
  fields([tag '_outer_terminal_fields'],struct('status',qr.status,'cleanup_pass',true,'identity_pass',false,'stage_terminal',qt.stage_terminal,'stage_archive',qt.stage_archive),outerData);
  term=read(raw{7}); check([tag '_terminal_result_equal'],'result without archive fields',term.status,isequaln(term,rmfield(qt,{'stage_archive','outer_archive','stage_terminal','outer_terminal'})));
  role='RETIRED_UNCONSUMED_MARKER'; oldMarker=fullfile(root,'FAST_A',['CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R3_' tag '_' head '.marker']);
  absent([tag '_marker_absence'],oldMarker);
  role='HISTORICAL_SIBLING_UNCLASSIFIED'; path=[dirPath '.zip']; a=identity([tag '_sibling'],path,2^20,struct('generated',gen,'combined',comb));
  isGen=a.bytes==gen.bytes&&strcmp(a.sha256,gen.sha256);
  isComb=~isempty(comb)&&a.bytes==comb.bytes&&strcmp(a.sha256,comb.sha256);
  check([tag '_sibling_role'],struct('generated',gen,'combined',comb),compact(a),xor(isGen,isComb));
  if isGen, hostRole='GENERATED_TRANSPORT'; else, hostRole='COMBINED_UPLOAD'; end
  role=hostRole; artifact=path;
  check([tag '_classified'],role,compact(a),true);
  if isGen, check([tag '_generated_crc'],qr.archive.crc32,a.crc32,qr.archive.crc32==a.crc32); end
  % Validate all three original manifests and both nested ZIPs against
  % their immutable host raw and verify copies, no extraction.
  stage=fullfile(dirPath,'stage'); outer=fullfile(dirPath,'outer'); bundle=fullfile(dirPath,'bundle');
  sf=flatArchive(raw{12}.path,stage,5,[raw{12}.path '.verify']);
  of=flatArchive(raw{13}.path,outer,2,[raw{13}.path '.verify']);
  b=manifest(bundle,9);
  % Bind every copied bundle payload to the original raw file, including sidecars.
  role='HISTORICAL_BUNDLE_COPY';
  for jj=1:numel(b)-1
   [~,bnm,bext]=fileparts(b{jj}.path); nm=[bnm bext]; original=identity('bundle_raw_copy',fullfile(dirPath,nm),2^20);
   check('bundle_copy_exact',compact(original),compact(b{jj}),same(original,b{jj}));
  end
  check([tag '_manifest_rows'],13,(numel(sf)-1)+(numel(of)-1)+(numel(b)-1),(numel(sf)-1)+(numel(of)-1)+(numel(b)-1)==13);
  if isGen
   flatZip(path,b,9,'GENERATED_TRANSPORT');
  else
   combinedZip(path,dirPath,b);
  end
  % Rehash sibling after bounded verification; do not modify any history.
  role=hostRole; link([tag '_sibling_readback'],a,path,true);
  provenance='HOST_VERIFIED_COMBINED_MEMBER'; if isGen, provenance='HOST_VERIFIED_RECEIPT_PIN'; end
  out=struct('status','RETIRED_UNCONSUMED','pid',pid,'token',qr.token,'head',head,'pins',{raw},'old_marker',oldMarker,'generated_transport',gen,'generated_byte_verified',isGen,'generated_receipt_pinned',true,'combined_upload',comb,'host_role',hostRole,'host_identity',a,'accepted_fixtures',0,'launcher_session_return_provenance',provenance);
 end
 function out=manifest(folder,count)
  artifact=fullfile(folder,'archive_manifest.json'); role='HISTORICAL_MANIFEST';
  a=identity('manifest_identity',artifact,2^18); rows=asRows(read(a));
  check('manifest_count',count-1,numel(rows),numel(rows)==count-1);
  out=cell(count,1); names=cell(count,1);
  for j=1:count-1
   x=rows{j}; [~,nm,ext]=fileparts(x.path); names{j}=[nm ext];
   artifact=x.path; check('manifest_member_parent',folder,fileparts(x.path),strcmpi(fileparts(x.path),folder));
   out{j}=link('manifest_member',x,fullfile(folder,names{j}),false);
  end
  names{count}='archive_manifest.json'; out{count}=a;
  dd=dir(fullfile(folder,'*')); dd=dd(~ismember({dd.name},{'.','..'}));
  check('manifest_exact_inventory',sort(names),sort({dd.name}'),~any([dd.isdir])&&numel(unique(lower(string(names))))==count&&isequal(sort(names),sort({dd.name}')));
 end
 function out=flatArchive(zipPath,folder,count,verify)
  out=manifest(folder,count); role='NESTED_GENERATED_ARCHIVE';
  flatZip(zipPath,out,count,role);
  role='NESTED_GENERATED_ARCHIVE'; side=identity('nested_sidecar',[zipPath '.sha256'],1024); arc=identity('nested_archive',zipPath,2^20);
  check('nested_sidecar_value',arc.sha256,strtrim(fileread(side.path)),strcmp(strtrim(fileread(side.path)),arc.sha256));
  names=cell(count,1);
  for j=1:count
   [~,nm,ext]=fileparts(out{j}.path); names{j}=[nm ext]; a=identity('nested_verify',fullfile(verify,names{j}),2^20);
   check('nested_verify_identity',compact(out{j}),compact(a),same(a,out{j}));
  end
  dd=dir(fullfile(verify,'*')); dd=dd(~ismember({dd.name},{'.','..'})); artifact=verify;
  check('nested_verify_inventory',sort(names),sort({dd.name}'),~any([dd.isdir])&&isequal(sort(names),sort({dd.name}')));
 end
 function flatZip(path,expected,count,artifactRole)
  role=artifactRole; artifact=path; active='zip_open'; z=java.util.zip.ZipFile(path); own=onCleanup(@()z.close());
  names=cell(count,1); for j=1:count, [~,nm,ext]=fileparts(expected{j}.path); names{j}=[nm ext]; end
  check('zip_inventory_count',count,double(z.size()),double(z.size())==count);
  seen={}; en=z.entries(); total=0;
  while en.hasMoreElements()
   entry=en.nextElement(); nm=char(entry.getName()); idx=find(strcmp(nm,names));
   check('zip_member_name','unique expected regular basename',nm,isscalar(idx)&&~entry.isDirectory()&&~any(strcmpi(nm,seen)));
   seen{end+1}=nm; total=total+expected{idx}.bytes;
   check('zip_total_bound',8*2^20,total,total<=8*2^20);
   member(z,entry,expected{idx});
  end
  check('zip_exact_names',sort(names),sort(seen(:)),isequal(sort(names),sort(seen(:)))); clear own
 end
 function combinedZip(path,dirPath,b)
  role='COMBINED_UPLOAD'; artifact=path; active='combined_open'; z=java.util.zip.ZipFile(path); own=onCleanup(@()z.close());
  check('combined_total_entries',49,double(z.size()),double(z.size())==49);
  prefix=[char(java.io.File(dirPath).getName()) '/']; bn=cell(numel(b),1);
  for j=1:numel(b), [~,nm,ext]=fileparts(b{j}.path); bn{j}=[nm ext]; end
  seen={}; top={}; raw={}; dirs={}; total=0; en=z.entries();
  while en.hasMoreElements()
   e=en.nextElement(); nm=char(e.getName()); artifact=[path '::' nm];
   check('combined_safe_member','unique safe relative path',nm,numel(nm)<=512&&~isempty(regexp(nm,'^[A-Za-z0-9_. /-]+$','once'))&&~startsWith(nm,'/')&&~any(ismember(strsplit(nm,'/'),{'.','..'}))&&~contains(nm,'//')&&~any(strcmpi(nm,seen)));
   seen{end+1}=nm;
   if e.isDirectory()
    allowed={prefix,[prefix 'stage/'],[prefix 'outer/'],[prefix 'bundle/'],[prefix 'stage.zip.verify/'],[prefix 'outer.zip.verify/']};
    check('combined_directory',allowed,nm,any(strcmp(nm,allowed))&&double(e.getSize())==0); dirs{end+1}=nm; continue
   end
   j=find(strcmp(nm,bn));
   if isscalar(j), a=b{j}; top{end+1}=nm;
   else
    check('combined_raw_prefix',prefix,nm,startsWith(nm,prefix));
    rel=nm(numel(prefix)+1:end); f=fullfile(dirPath,strrep(rel,'/','\'));
    a=identity('combined_host_raw',f,2^20); raw{end+1}=rel;
   end
   total=total+a.bytes; check('combined_total_bound',8*2^20,total,total<=8*2^20);
   artifact=[path '::' nm]; member(z,e,a);
  end
  check('combined_counts',[43 6 9 34],[numel(top)+numel(raw) numel(dirs) numel(top) numel(raw)],numel(top)==9&&numel(raw)==34&&numel(dirs)==6);
  check('combined_top_names',sort(bn),sort(top(:)),isequal(sort(bn),sort(top(:))));
  expectedRaw={'launcher_entry_intent.json','launcher_preflight.json','LAUNCHER_RETURN.json','launcher_session_initial.json','launcher_session_return.json','outer.zip','outer.zip.sha256','Q0_RESULT.json','Q0_RETURN.json','stage.zip','stage.zip.sha256','outer/archive_manifest.json','outer/terminal.json','outer.zip.verify/archive_manifest.json','outer.zip.verify/terminal.json','stage/archive_manifest.json','stage/runtime_error.json','stage/session_initial.json','stage/session_restored.json','stage/terminal.json','stage.zip.verify/archive_manifest.json','stage.zip.verify/runtime_error.json','stage.zip.verify/session_initial.json','stage.zip.verify/session_restored.json','stage.zip.verify/terminal.json'};
  expectedRaw=[expectedRaw(:);strcat('bundle/',bn)];
  check('combined_raw_names',sort(expectedRaw),sort(raw(:)),isequal(sort(expectedRaw),sort(raw(:))));
  clear own
 end
 function member(z,e,a)
  key='zip_member_identity'; active=key; artifact=[char(z.getName()) '::' char(e.getName())];
  check('zip_member_metadata',compact(a),struct('bytes',double(e.getSize()),'crc32',double(e.getCrc())),a.bytes<=2^20&&double(e.getSize())==a.bytes&&double(e.getCrc())==a.crc32);
  md=java.security.MessageDigest.getInstance('SHA-256'); crc=java.util.zip.CRC32();
  ch=java.nio.channels.Channels.newChannel(z.getInputStream(e)); own=onCleanup(@()ch.close());
  buf=java.nio.ByteBuffer.allocate(65536); pos=0;
  while true
   n=ch.read(buf); if n<0, break; end
   active='zip_stream_bound'; if ~(n>0&&pos+n<=a.bytes), check('zip_stream_bound',a.bytes,pos+n,false); end
   x=buf.array(); md.update(x,0,n); crc.update(x,0,n); pos=pos+n; buf.clear();
  end
  clear own
  h=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[])); observed=struct('bytes',pos,'sha256',h,'crc32',double(crc.getValue()));
  check(key,compact(a),observed,pos==a.bytes&&strcmp(h,a.sha256)&&observed.crc32==a.crc32);
 end
 function v=asRows(v)
  if isstruct(v), v=num2cell(v); end
  check('json_rows_shape','cell or struct rows',class(v),iscell(v)); v=v(:);
 end
 function x=bounded(x)
  % Bound diagnostic values individually; never put unbounded input JSON in a trace.
  b=uint8(unicode2native(jsonencode(x),'UTF-8'));
  if numel(b)>8192
   md=java.security.MessageDigest.getInstance('SHA-256'); md.update(typecast(b(:),'int8'));
   x=struct('truncated',true,'encoded_bytes',numel(b),'sha256',lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[])));
  end
 end
 function id=finish(pass,E)
  assert(~closed); closed=true; first=''; message=''; failed='';
  if ~pass
   first=E.identifier; message=E.message; message=message(1:min(end,1024)); failed=active;
  end
  x=struct('schema','R3_C2_HISTORY_TRACE_V1','pass',pass,'first_error_id',first,'first_error_message',message,'failed_predicate',failed,'active_role',role,'active_path',artifact,'checks',{events});
  cap=2^20; assert(numel(unicode2native([jsonencode(x,'PrettyPrint',true) newline],'UTF-8'))<=cap,'R3:HistoryTraceBound','History trace byte bound');
  id=writer(traceName,x,cap);
  assert(isequaln(pub('hash',id.path),id)&&isequaln(pub('readjson',id.path),jsondecode(jsonencode(x))),'R3:HistoryTraceReadback','Trace readback differs');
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

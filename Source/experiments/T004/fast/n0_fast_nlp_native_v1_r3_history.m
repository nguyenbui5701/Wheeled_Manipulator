function v=n0_fast_nlp_native_v1_r3_history(pub,root)
% R2 negative disposition: read only, no inference of actual decoder PASS.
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
ids=cell(size(p,1),1);
for k=1:size(p,1)
 a=pub('hash',fullfile(d,strrep(p{k,1},'/','\'))); assert(a.bytes==p{k,2}&&strcmp(a.sha256,p{k,3})); ids{k}=a;
end
t=pub('readjson',ids{2}.path); launch=pub('readjson',ids{1}.path);
assert(strcmp(t.head,'27bcc301306c739b820d8e043ab08e3ad59980da')&&strcmp(t.main,'e155a3da9c6a5a48c56388fd062b71ba607d8001')&&strcmp(t.manifest_sha256,'869a89924f69791b035ed70990827cf58f9b7d7fe919e86e5603a92f4ffe743f')&&strcmp(t.token,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R2_GO')&&t.pid==9740&&t.consumed&&t.cleanup_pass&&t.post_identity_pass&&strcmp(t.status,'NATIVE_STOP_PARTIAL')&&t.retry_count==0);
assert(strcmp(launch.status,t.status)&&launch.entry_called&&launch.entry_returned&&launch.retry_count==0);
assert(all(cell2mat(struct2cell(t.counts))==0)&&t.actual_trajectories==0&&t.truth_access==0&&t.candidate_application==0&&numel(t.parser_receipts)==31);
assert(~isfile(fullfile(d,'stage','fixture_decoder_regression.json')));
err=pub('readjson',ids{3}.path); assert(strcmp(err.id,'FASTPUB:Plain')&&contains(err.message,'Unsupported numeric'));
sg=pub('readjson',ids{9}.path); ig=pub('readjson',ids{10}.path); pc=pub('readjson',ids{11}.path);
assert(sg.pass&&sg.independent_of_identity&&~sg.unload_verified&&ig.pass&&ig.independent_of_session&&ig.proof_pairs==11&&pc.postpublication_checks_completed&&pc.cleanup_pass&&pc.post_identity_pass&&strcmp(pc.status,t.status));
marker=t.marker; assert(strcmpi(marker.path,fullfile(root,'FAST_A','CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R2_27bcc301306c739b820d8e043ab08e3ad59980da.marker'))&&isequaln(marker,pub('readjson',ids{6}.path)));
pre=t.proof_pre; post=t.proof_post; if isstruct(pre), pre=num2cell(pre); end; if isstruct(post), post=num2cell(post); end
assert(iscell(pre)&&iscell(post)&&numel(pre)==11&&numel(post)==11);
names={'inputs','source','dependency','fa1','markers','v1','v2','v21','v22','native_v1','native_r1'};
for k=1:11
 assert(strcmpi(pre{k}.path,fullfile(d,'stage',[names{k} '_pre.json']))&&strcmpi(post{k}.path,fullfile(d,'stage',[names{k} '_post.json'])));
 assert(isequaln(pub('hash',pre{k}.path),pre{k})&&isequaln(pub('hash',post{k}.path),post{k}));
 assert(pre{k}.bytes==post{k}.bytes&&strcmp(pre{k}.sha256,post{k}.sha256));
end
assert(isequaln(pre{2},ids{7})&&isequaln(post{5},ids{8}));
marks=pub('readjson',ids{8}.path); if isstruct(marks), marks=num2cell(marks); end; marks=marks(:); assert(numel(marks)==13);
marks{14}=marker; folder=fullfile(root,'FAST_A'); nn=cell(14,1);
for k=1:14
 a=marks{k}; assert(strcmpi(fileparts(a.path),folder)&&isequaln(pub('hash',a.path),a)&&a.bytes==0&&a.crc32==0&&strcmp(a.sha256,'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'));
 [~,name,ext]=fileparts(a.path); nn{k}=[name ext];
end
assert(numel(unique(nn))==14);
transport=struct('bytes',1620334,'sha256','3a3b7ab955dd735471bba3b4b53983ecf5f732046d99b21966b8494778a104ad','regular_members',167,'aggregate','57c77a8b41c2f091bef8f696f4ae4b86297faf546a49fc1a1a9cd9291ef113dd','host_present',isfile([d '.zip']),'host_identity',[]);
if transport.host_present
 a=pub('hash',[d '.zip']); assert(a.bytes==transport.bytes&&strcmp(a.sha256,transport.sha256)); transport.host_identity=a;
end

% Section68: the stopped Q0 was never consumed, and is not a fixture PASS.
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
qids=cell(13,1);
for k=1:13
 a=pub('hash',fullfile(qdir,strrep(qp{k,1},'/','\'))); assert(a.bytes==qp{k,2}&&strcmp(a.sha256,qp{k,3}),'R3:RetiredQ0Pin','Retired Q0 pin %d mismatch',k); qids{k}=a;
end
qr=pub('readjson',qids{2}.path); ql=pub('readjson',qids{1}.path); qt=pub('readjson',qids{3}.path);
assert(strcmp(qr.status,'STOP_NOT_INVOKED')&&~qr.consumed&&qr.retry_count==0&&qr.pid==16112&&qr.cleanup_pass&&~qr.identity_pass&&qr.postpublication_checks_completed&&strcmp(qr.head,'b690407436a6d24928c5b69154df4a78d57620d1')&&strcmp(qr.token,'SA_T004_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_GO')&&strcmp(qr.manifest_sha256,'781c7a5ae0af3a858a12ec297b914e4eb238561503d45d3d15c3a8f75f1727f2'));
assert(ql.entry_called&&ql.entry_returned&&strcmp(ql.status,qr.status)&&qt.pid==16112&&~qt.consumed&&qt.actual_casadi_calls==0&&qt.actual_graph_calls==0&&qt.actual_optimizer_calls==0);
oldMarker=fullfile(root,'FAST_A','CONSUMED_FAST_Q5B_NLP_NATIVE_V1_R3_Q0_b690407436a6d24928c5b69154df4a78d57620d1.marker'); assert(~isfile(oldMarker)&&~isfolder(oldMarker));
qtransport=struct('bytes',48132,'sha256','a8a4fa2737a4166e0d086d719dae5cffe6a32a344a7f153551e99342b194509f','host_present',isfile([qdir '.zip']),'host_identity',[]);
if qtransport.host_present
 a=pub('hash',[qdir '.zip']); assert(a.bytes==qtransport.bytes&&strcmp(a.sha256,qtransport.sha256)); qtransport.host_identity=a;
end
retired=struct('status','RETIRED_UNCONSUMED','pid',16112,'token',qr.token,'head',qr.head,'pins',{qids},'old_marker',oldMarker,'generated_transport',qtransport,'combined_upload_bytes',267043,'combined_upload_sha256','a51f04132e0cf3e2110ac75370c591c2c27d006cb5daff60a4e06e7a56934358','accepted_fixtures',0);

v=struct('retired_q0',retired,'head',t.head,'pins',{ids},'proof_pre',{pre},'proof_post',{post},'source_pre',pre{2},'marker',marker,'markers',{marks},'marker_names',{nn},'status',t.status,'transport',transport);
end

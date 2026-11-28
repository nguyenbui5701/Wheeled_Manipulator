function inv=t002_inventory(folder,pdf)
names={'controller.m','sys.m','plot_result.m','chap4_2sim.slx'};
paths=cellfun(@(n)fullfile(folder,n),names,'UniformOutput',false);
paths{5}=pdf; names{5}='owner_pdf';
sizes=[18674 11539 13203 23614 8220321];
hashes={'d83440cfd37faf46e1e31d9caa0563bb5feb4ecaa627a0757ff192854cc87cc3',...
 '11fdd906bf3e82015ab77492b13110c243fc19be6ef6ce6df0e82862315a43dd',...
 'a0ce80402b6bc7c1cde5f9c3a99dc52725fa684aaecb16e8f7896389675f52e7',...
 '2068b8e1bf07627d419adcdb654d7e1369cded23d84becd5381bc36b890fb211',...
 'f0b7ce4237f5b2a0b3d4cd48c9485e14ac138fafb35a3f961c32f03398f1f8f9'};
inv=repmat(struct('name','','bytes',0,'sha256','','match',false),1,5);
for k=1:5
 d=dir(paths{k}); assert(numel(d)==1&&~d.isdir,'T002:Missing','Missing %s',names{k});
 h=t002_sha256(paths{k}); inv(k)=struct('name',names{k},'bytes',d.bytes,'sha256',h,'match',d.bytes==sizes(k)&&strcmp(h,hashes{k}));
end
assert(all([inv.match]),'T002:Integrity','Frozen owner bytes mismatch.');
end

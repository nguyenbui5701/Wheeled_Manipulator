function inv = t001_inventory(folder)
% Independently authored checksum gate. No modification of input files.
names = {'controller.m','sys.m','plot_result.m','chap4_2sim.slx'};
sizes = [18674 11539 13203 23614];
expected = {'d83440cfd37faf46e1e31d9caa0563bb5feb4ecaa627a0757ff192854cc87cc3',...
 '11fdd906bf3e82015ab77492b13110c243fc19be6ef6ce6df0e82862315a43dd',...
 'a0ce80402b6bc7c1cde5f9c3a99dc52725fa684aaecb16e8f7896389675f52e7',...
 '2068b8e1bf07627d419adcdb654d7e1369cded23d84becd5381bc36b890fb211'};
inv = repmat(struct('name','','bytes',0,'sha256','', ...
    'expected_sha256','','match',false),1,numel(names));
for k=1:numel(names)
    p=fullfile(folder,names{k});
    d=dir(p);
    assert(numel(d)==1 && ~d.isdir,'T001:MissingInput','Missing %s',p);
    digest=t001_sha256(p);
    inv(k)=struct('name',names{k},'bytes',d.bytes,'sha256',digest,...
        'expected_sha256',expected{k},'match',d.bytes==sizes(k)&&strcmp(digest,expected{k}));
end
assert(all([inv.match]),'T001:HashMismatch','Owner original checksum or byte count mismatch.');
end

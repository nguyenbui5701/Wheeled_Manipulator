function a=t003_fv_inputs_r2(src,owner,pdf)
% Bounded small inputs only; five long raw hashes owned by R2A-F per-case.
p=t003_fv_manifest_r2(); a.original=t003_c2_originals_r2(owner,pdf);
a.ledger=t003_reader_file_identity_r2(fullfile(src,'long_ledger.json'),p.ledger_sha256);
ledger=jsondecode(fileread(fullfile(src,'long_ledger.json'))); assert(numel(ledger)==24);
if isstruct(ledger), ledger=num2cell(ledger); end
a.smoke=cell(1,8); a.historical=cell(1,10); a.inventory=cell(1,18);
for k=1:8
 a.smoke{k}=t003_reader_file_identity_r2(fullfile(src,[p.smoke_labels{k} '_raw.mat']),p.smoke_hashes{k}); assert(a.smoke{k}.bytes<=2000000);
end
for k=1:5
 assert(strcmp(ledger{k}.status,'PASS'));
 for j=1:2
  suffix={'_metrics.mat','_receipt.json'}; n=2*(k-1)+j;
  a.historical{n}=t003_reader_file_identity_r2(fullfile(src,[ledger{k}.label suffix{j}]),p.historical_hashes{n});
 end
end
for k=7:24
 d=dir(fullfile(src,[ledger{k}.label '*'])); a.inventory{k-6}={d.name};
end
a.ledger_rows=ledger;
end

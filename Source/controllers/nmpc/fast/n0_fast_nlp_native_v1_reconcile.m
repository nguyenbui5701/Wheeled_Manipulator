function [ok,receipt]=n0_fast_nlp_native_v1_reconcile(ledger,stats)
names={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
v=ledger.snapshot(); n=zeros(1,5); wall=n; cpu=n; known=true; present=false(5,3);
for k=1:5
 fields={['n_call_' names{k}],['t_wall_' names{k}],['t_proc_' names{k}]};
 for j=1:3
  if ~isfield(stats,fields{j}), known=false; continue; end
  x=stats.(fields{j});
  if ~isnumeric(x)||~isreal(x)||~isscalar(x)||~isfinite(x)||x<0, known=false; continue; end
  present(k,j)=true;
  if j==1, n(k)=x; if x~=fix(x), known=false; end
  elseif j==2, wall(k)=x; else, cpu(k)=x; end
 end
end
% Extra numeric native paths are never accepted. Missing stats not zero-filled
% for acceptance: known=false, arrays only partial recorded values.
extra={}; fields=fieldnames(stats);
for j=1:numel(fields)
 f=fields{j};
 if startsWith(f,'n_call_nlp_')&&~any(strcmp(f,strcat('n_call_',names))), extra{end+1}=f; end %#ok<AGROW>
end
ok=known&&isempty(extra)&&v.eligible&&isequal(n,v.T);
receipt=struct('ledger',v,'stats_known',known,'fields_present',present,'native_calls',n,'native_wall_s',wall,'native_cpu_s',cpu,'unexpected_paths',{extra},'counts_match',known&&isequal(n,v.T),'eligible',ok);
if ~ok&&~ledger.fatal, ledger.latch('ACCOUNTING_OR_NATIVE_STATUS_HOLD',0); receipt.ledger=ledger.snapshot(); end
end

function [names,receipt]=n0_fast_nlp_native_v1_r2_inventory(actual,expected)
% SWIG MATLAB char rows: exactly one ASCII identifier plus either all NUL
% or all ASCII-space suffix (or no suffix). Never strip interior data.
receipt=struct('supported',false,'names',{{}},'missing',{expected(:)},'extra',{{}},'duplicates',{{}},'row_valid',[],'suffix_codes',[],'suffix_lengths',[],'valid',false);
names={};
if ~ischar(actual)||~ismatrix(actual)||size(actual,1)>16||size(actual,2)>64||isempty(actual), return; end
receipt.supported=true;
n=size(actual,1); names=cell(n,1); good=false(n,1); pad=-ones(n,1); lens=zeros(n,1);
for k=1:n
 code=uint16(actual(k,:)); first=find(code==0|code==32,1,'first');
 if isempty(first), first=numel(code)+1; end
 core=code(1:first-1); suffix=code(first:end);
 lens(k)=numel(suffix);
 if ~isempty(suffix), pad(k)=double(suffix(1)); end
 names{k}=char(core);
 if isempty(core)||(~isempty(suffix)&&~all(suffix==suffix(1))), continue; end
 letters=(core>=65&core<=90)|(core>=97&core<=122);
 allowed=letters|(core>=48&core<=57)|core==95;
 good(k)=letters(1)&&all(allowed);
end
receipt.names=names; receipt.row_valid=good; receipt.suffix_codes=pad; receipt.suffix_lengths=lens;
receipt.missing=setdiff(expected(:),names); receipt.extra=setdiff(names,expected(:));
u=unique(names); dup={};
for k=1:numel(u), if sum(strcmp(names,u{k}))>1, dup{end+1,1}=u{k}; end; end
receipt.duplicates=dup;
receipt.valid=all(good)&&n==numel(expected)&&isempty(receipt.missing)&&isempty(receipt.extra)&&isempty(dup)&&isequal(sort(names),sort(expected(:)));
end

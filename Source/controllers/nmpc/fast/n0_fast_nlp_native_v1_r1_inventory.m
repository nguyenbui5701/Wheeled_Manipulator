function [names,receipt]=n0_fast_nlp_native_v1_r1_inventory(actual,expected)
% Pinned SWIGMATLAB vector<string> => one padded char row per name.
% No flattening, splitting, case folding, generic string conversion or
% silently dropping unknown, blank or duplicate rows.
receipt=struct('supported',false,'names',{{}},'missing',{expected(:)},'extra',{{}},'duplicates',{{}},'valid',false);
names={};
if ~ischar(actual)||~ismatrix(actual)||size(actual,1)>16||size(actual,2)>64||isempty(actual), return; end
receipt.supported=true;
names=cell(size(actual,1),1); lexical=true;
for k=1:size(actual,1)
 row=actual(k,:); j=find(row~=' ',1,'last');
 if isempty(j), row=''; else, row=row(1:j); end
 names{k}=row;
 if isempty(regexp(row,'^[A-Za-z][A-Za-z0-9_]*$','once')), lexical=false; end
end
receipt.names=names;
receipt.missing=setdiff(expected(:),names);
receipt.extra=setdiff(names,expected(:));
u=unique(names); dup={};
for k=1:numel(u), if sum(strcmp(names,u{k}))>1, dup{end+1,1}=u{k}; end; end %#ok<AGROW>
receipt.duplicates=dup;
receipt.valid=lexical&&numel(names)==numel(expected)&&isempty(receipt.missing)&&isempty(receipt.extra)&&isempty(dup)&&isequal(sort(names),sort(expected(:)));
end

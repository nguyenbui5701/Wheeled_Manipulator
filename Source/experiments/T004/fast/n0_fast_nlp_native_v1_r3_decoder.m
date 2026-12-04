function out=n0_fast_nlp_native_v1_r3_decoder(action,varargin)
% Same exact R2 recipes, decoder and shared Q0/native evidence contract.
[expected,M,cases,ids,want]=recipes();
switch action
 case 'matrix', out=M;
 case 'run'
  emit=varargin{1}; source=varargin{2}; rows=cell(24,1);
  for k=1:24
   x=cases{k}; [~,v]=n0_fast_nlp_native_v1_r2_inventory(x,expected);
   row=struct('id',ids{k},'expected',want(k),'actual',v.valid,'input',n0_fast_nlp_native_v1_r3_typed('pack',x),'result',v);
   rows{k}=emit(sprintf('decoder_%02d.json',k),row);
  end
  % No PASS claim until exact input/result/receipt readback validated.
  id=emit('fixture_decoder_regression.json',struct('source',source,'matrix',double(M),'ids',{ids},'results',{rows},'count',24,'schema','R3_DECODER_V1'));
  out=id;
 case 'verify'
  pub=varargin{1}; id=varargin{2}; source=varargin{3};
  assert(isequaln(pub('hash',id.path),id)); d=pub('readjson',id.path);
  assert(strcmp(d.schema,'R3_DECODER_V1')&&d.count==24&&isequal(d.matrix,double(M))&&isequaln(d.source,source)&&isequal(cellstr(string(d.ids(:))),ids(:)));
  rows=d.results; if isstruct(rows), rows=num2cell(rows); end
  assert(iscell(rows)&&numel(rows)==24); actual=false(1,24);
  for k=1:24
   link=rows{k}; assert(strcmpi(link.path,fullfile(fileparts(id.path),sprintf('decoder_%02d.json',k)))&&isequaln(pub('hash',link.path),link));
   row=pub('readjson',link.path); x=n0_fast_nlp_native_v1_r3_typed('unpack',row.input);
   assert(strcmp(row.id,ids{k})&&isequaln(x,cases{k})&&islogical(row.actual)&&isscalar(row.actual)&&islogical(row.expected)&&row.expected==want(k)&&row.actual==want(k)&&row.result.valid==row.actual,'R3:DecoderReceipt','Decoder input/result mismatch');
   if row.actual
    assert(all(row.result.row_valid)&&isempty(row.result.missing)&&isempty(row.result.extra)&&isempty(row.result.duplicates)&&isequal(sort(cellstr(string(row.result.names(:)))),sort(expected(:))));
   end
   actual(k)=row.actual;
  end
  assert(sum(actual)==4&&sum(~actual)==20); out=true;
 otherwise, error('R3:DecoderAction','Unknown action');
end
end
function [expected,M,cases,ids,want]=recipes()
expected={'nlp_f','nlp_g','nlp_grad_f','nlp_jac_g','nlp_hess_l'};
M=uint16([110 108 112 95 102 0 0 0 0 0;110 108 112 95 103 0 0 0 0 0;110 108 112 95 103 114 97 100 95 102;110 108 112 95 104 101 115 115 95 108;110 108 112 95 106 97 99 95 103 0]);
assert(sum(M(:)==0)==11);
A=char(M); S=M; S(S==0)=32;
cases={A,char(S),A([5 4 3 2 1],:)};
v=M; v(1,6:10)=32; cases{end+1}=char(v);
v=M; v(3,5)=0; cases{end+1}=char(v);
v=M; v(1,8)=65; cases{end+1}=char(v);
v=M; v(3,5)=32; cases{end+1}=char(v);
v=M; v(1,10)=32; cases{end+1}=char(v);
v=M; v(1,:)=0; cases{end+1}=char(v);
v=M; v(1,:)=32; cases{end+1}=char(v);
v=M; v(1,1)=0; cases{end+1}=char(v);
v=M; v(1,1)=32; cases{end+1}=char(v);
v=M; v(1,5)=113; cases{end+1}=char(v);
cases{end+1}=A([1 1 3 4 5],:);
cases{end+1}=A(1:4,:);
cases{end+1}=[A;A(1,:)];
cases{end+1}=reshape(A,1,[]);
cases{end+1}=M; cases{end+1}=string(expected); cases{end+1}=expected;
cases{end+1}=repmat(A,4,1); cases{end+1}=cat(3,A,A); cases{end+1}='';
v=M; v(3,10)=10; cases{end+1}=char(v);
ids={'D01_ACTUAL_NUL','D02_ASCII_SUFFIX','D03_REORDER','D04_PER_ROW_STYLE','D05_EMBED_NUL_VALID_TAIL','D06_NUL_NONPAD_TAIL','D07_EMBED_SPACE','D08_MIXED_SUFFIX','D09_BLANK_NUL','D10_BLANK_SPACE','D11_LEADING_NUL','D12_LEADING_SPACE','D13_UNKNOWN','D14_DUPLICATE','D15_MISSING','D16_EXTRA','D17_FLATTEN','D18_NUMERIC','D19_STRING','D20_CELL','D21_OVERSIZE','D22_3D','D23_EMPTY','D24_NEWLINE'};
want=[true true true true false(1,20)];
assert(numel(cases)==24&&numel(ids)==24);
end

function o=t002_source_oracle(file,x,p)
% Evaluate ONLY frozen arithmetic assignments from exact verified Owner sys.m.
assert(strcmp(t002_sha256(file),'11fdd906bf3e82015ab77492b13110c243fc19be6ef6ce6df0e82862315a43dd'),'T002:SourceHash','Unexpected source.');
s=fileread(file);
mp=p.m0; m1=p.m1; m2=p.m2; mw=p.mw; l1=p.l1; l2=p.l2; l11=p.l11; l22=p.l22; b=p.h; r=p.r; d=p.d;
Iphai=p.I0; I1=p.I1; I2=p.I2; Iw=p.Iw;
phai=x(3); q1=x(4); q2=x(5); qrdot=x(6); qldot=x(7); q1dot=x(8); q2dot=x(9);
phai_dot=r*(qrdot-qldot)/(2*b);
groups={'M','C','J','dJ'}; dims=[7,7,4,4]; o=struct;
for k=1:4
 g=groups{k}; N=dims(k); z=zeros(N);
 for i=1:N
  for j=1:N
   pat=['(?m)^' g num2str(i) num2str(j) '\s*=\s*([^;]+);'];
   t=regexp(s,pat,'tokens'); assert(numel(t)==1,'T002:Parse','Unexpected scalar assignment.');
   z(i,j)=eval(t{1}{1}); % exact hash-gated arithmetic only
  end
 end
 o.(g)=z;
end
o.dS=zeros(7,4);
t=regexp(s,'(?m)^dS_q\((\d),(\d)\)\s*=\s*([^;]+);','tokens');
assert(numel(t)==4,'T002:Parse','Unexpected dS assignment count.');
for k=1:4, o.dS(str2double(t{k}{1}),str2double(t{k}{2}))=eval(t{k}{3}); end
end

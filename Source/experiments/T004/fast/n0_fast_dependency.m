function q=n0_fast_dependency(zipPath,casRoot,dep)
% Manually obtained official archive and manually extracted tree; no installation.
zipID=t004_io('hash',zipPath);
assert(zipID.bytes==dep.bytes&&strcmp(zipID.sha256,dep.sha256),'FAST:DependencyHash','Official archive identity mismatch');
assert(isfolder(casRoot)&&strcmpi(char(java.io.File(casRoot).getCanonicalPath()),casRoot)&&isfile(fullfile(casRoot,'+casadi','SX.m')));
j=java.util.zip.ZipFile(zipPath); cleanup=onCleanup(@()j.close()); en=j.entries(); names={}; entries={}; prefix='';
while en.hasMoreElements()
 e=en.nextElement(); n=char(e.getName());
 assert(~isempty(n)&&~startsWith(n,'/')&&~contains(n,'\')&&~contains(n,':')&&~any(strcmp(strsplit(n,'/'),'..')),'FAST:DependencyPath','Unsafe ZIP entry');
 if ~e.isDirectory()
  assert(~any(strcmpi(n,names))); names{end+1}=n; entries{end+1}=e;
  if endsWith(n,'+casadi/SX.m'), prefix=n(1:end-length('+casadi/SX.m')); end
 end
end
assert(any(strcmp(names,[prefix '+casadi/SX.m'])));
proof=cell(numel(names),1); relative=cell(numel(names),1);
for k=1:numel(names)
 n=names{k}; assert(startsWith(n,prefix)); rel=n(length(prefix)+1:end); relative{k}=rel;
 f=fullfile(casRoot,strrep(rel,'/','\')); assert(isfile(f)&&strcmpi(char(java.io.File(f).getCanonicalPath()),f));
 id=t004_io('hash',f); e=entries{k}; assert(id.bytes==double(e.getSize())&&id.crc32==double(e.getCrc()));
 % Hash actual decompressed member using a Java NIO channel, not only its CRC.
 ch=java.nio.channels.Channels.newChannel(j.getInputStream(e)); own=onCleanup(@()ch.close());
 md=java.security.MessageDigest.getInstance('SHA-256'); buf=java.nio.ByteBuffer.allocate(65536); total=0;
 while true
  nread=ch.read(buf); if nread<0, break; end
  assert(nread>0); total=total+nread; buf.flip(); md.update(buf); buf.clear();
 end
 clear own
 sha=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2)',1,[]));
 assert(total==id.bytes&&strcmp(sha,id.sha256),'FAST:DependencyBytes','Extracted member differs');
 proof{k}=id;
end
clear cleanup
d=dir(fullfile(casRoot,'**','*')); d=d(~[d.isdir]); actual=cell(numel(d),1);
for k=1:numel(d)
 f=fullfile(d(k).folder,d(k).name); assert(startsWith(lower(f),[lower(casRoot) '\'])); actual{k}=strrep(f(length(casRoot)+2:end),'\','/');
end
assert(isequal(sort(lower(string(actual))),sort(lower(string(relative)))),'FAST:DependencyInventory','Extracted package contains extra or missing files');
assert(isequaln(t004_io('hash',zipPath),zipID));
addpath(casRoot,'-begin'); rehash;
% All class and MEX paths must resolve to manually verified tree.
apiNames={'casadi.SX','casadi.MX','casadi.DM','casadi.Function','casadi.CasadiMeta','casadiMEX'};
paths=cell(size(apiNames));
for k=1:numel(apiNames)
 w=which(apiNames{k}); assert(~isempty(w)&&startsWith(lower(char(java.io.File(w).getCanonicalPath())),[lower(casRoot) '\']),'FAST:DependencyShadow','Unexpected CasADi API path'); paths{k}=w;
end
assert(strcmp(char(casadi.CasadiMeta.version()),dep.version),'FAST:DependencyVersion','Version mismatch');
import casadi.*
x=SX.sym('x',2,1); f=x(1)^2+3*x(2)^2; c=[x(1)+2*x(2);x(1)*x(2)];
F=Function('fast_api_probe',{x},{f,gradient(f,x),jacobian(c,x)});
[v,g,jac]=F([2;3]); assert(full(v)==31&&isequal(full(g),[4;18])&&isequal(full(jac)',[1 3;2 2]));
q=struct('archive',zipID,'version',dep.version,'root',casRoot,'files',{proof},'member_count',numel(proof),'api_names',{apiNames},'api_paths',{paths},'polynomial_value',full(v),'polynomial_gradient',full(g),'GC',full(jac)','matlab',version,'architecture',computer('arch'),'license',dep.license);
end

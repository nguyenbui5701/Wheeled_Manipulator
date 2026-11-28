function p=wmm_config(name)
% B full-track, h half-track. Source-only COM assumptions retained.
if nargin==0, name='PAPER_FULLTRACK'; end
p=struct('name',name,'B',.182,'h',.091,'d',.1,'r',.0508,...
 'm0',17.25,'m1',2.56,'m2',1.07,'mw',.159,'l1',.514,'l2',.362,...
 'l11',.252,'l22',.243,'I0',.297,'I1',.148,'I2',.0228,'Iw',.0002);
switch name
 case 'PAPER_FULLTRACK'
 case 'SOURCE_HALFTRACK', p.B=.364; p.h=.182;
 case 'LEGACY_GEOMETRY', p.B=.364; p.h=.182; p.d=.116;
 otherwise, error('WMM:Config','Unknown configuration.');
end
p.x0=[0;0;0;pi/3;-pi/3;zeros(4,1)];
wmm_validate(p);
end

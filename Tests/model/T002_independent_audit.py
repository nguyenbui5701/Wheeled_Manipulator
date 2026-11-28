import numpy as np, sympy as sp, re, pathlib, hashlib, json, sys
p=pathlib.Path(sys.argv[1]); expected={'sys.m':'11fdd906bf3e82015ab77492b13110c243fc19be6ef6ce6df0e82862315a43dd','controller.m':'d83440cfd37faf46e1e31d9caa0563bb5feb4ecaa627a0757ff192854cc87cc3','plot_result.m':'a0ce80402b6bc7c1cde5f9c3a99dc52725fa684aaecb16e8f7896389675f52e7','chap4_2sim.slx':'2068b8e1bf07627d419adcdb654d7e1369cded23d84becd5381bc36b890fb211'}; assert all(hashlib.sha256((p/n).read_bytes()).hexdigest()==h for n,h in expected.items()); assert hashlib.sha256(pathlib.Path(sys.argv[2]).read_bytes()).hexdigest()=='f0b7ce4237f5b2a0b3d4cd48c9485e14ac138fafb35a3f961c32f03398f1f8f9'; src=(p/'sys.m').read_text(errors='replace'); code={k:compile(v.replace('^','**'),'<owner arithmetic>','eval') for k,v in re.findall(r'^((?:M|C|J|dJ)\d\d)\s*=\s*([^;]+);',src,re.M)}
assert len(code)==130
s_code={ (int(i)-1,int(j)-1):compile(v.replace('^','**'),'<owner arithmetic>','eval') for i,j,v in re.findall(r'^dS_q\((\d),(\d)\)\s*=\s*([^;]+);',src,re.M)}
B,r,d,L1,L2=sp.symbols('B r d L1 L2',positive=True); a,b,c=sp.symbols('a b c',real=True); co,si=sp.cos(a),sp.sin(a)
A=sp.Matrix([[-si,co,-d,0,0,0,0],[-co,-si,-B/2,0,0,r,0],[-co,-si,B/2,0,0,0,r]])
S=lambda D:sp.Matrix([[r*co/2-d*r*si/D,r*co/2+d*r*si/D,0,0],[r*si/2+d*r*co/D,r*si/2-d*r*co/D,0,0],[r/D,-r/D,0,0],[0,0,1,0],[0,0,0,1],[1,0,0,0],[0,1,0,0]])
E=lambda H:sp.Matrix([[co/r,co/r,0,0],[si/r,si/r,0,0],[H/r,-H/r,0,0],[0,0,1,0],[0,0,0,1],[0,0,0,0],[0,0,0,0]])
Ed=sp.eye(7)[:,[5,6,3,4]]; simp=lambda x:x.applyfunc(sp.trigsimp)
for name,v in [('printed_AS',A*S(2*B)),('correct_AS',A*S(B)),('printed_SE',S(2*B).T*E(B)),('correct_SE',S(B).T*E(B/2)),('S_only',S(B).T*E(B)),('direct_SE',S(B).T*Ed)]: print(name,simp(v))
H=sp.Matrix([[1,0,-L1*sp.sin(a+b)-L2*sp.sin(a+b+c),-L1*sp.sin(a+b)-L2*sp.sin(a+b+c),-L2*sp.sin(a+b+c),0,0],[0,1,L1*sp.cos(a+b)+L2*sp.cos(a+b+c),L1*sp.cos(a+b)+L2*sp.cos(a+b+c),L2*sp.cos(a+b+c),0,0],[1,0,0,0,0,0,0],[0,1,0,0,0,0,0]])
# determinant via row subtraction and block triangular determinant
print('detJ',sp.trigsimp((H*S(B))[:2,2:].det())*sp.trigsimp((H*S(B))[2:,:2].det()))
P=dict(mp=17.25,m1=2.56,m2=1.07,mw=.159,l1=.514,l11=.252,l2=.362,l22=.243,b=.182,r=.0508,d=.1,Iphai=.297,I1=.148,I2=.0228,Iw=.0002)
def geo(q,v,p):
 a,b,c=q; w,j,k=v; r=p['r']; h=p['b']; d=p['d']; B=2*h
 e=lambda a:np.array([np.cos(a),np.sin(a)]); n=lambda a:np.array([-np.sin(a),np.cos(a)])
 S=np.zeros((7,4)); S[:2,:2]=r/2*e(a)[:,None]+d*r/B*n(a)[:,None]*[1,-1]; S[2,:2]=r/B*np.array([1,-1]); S[3,2]=S[4,3]=S[5,0]=S[6,1]=1
 Sd=np.zeros_like(S); Sd[:2,:2]=w*(r/2*n(a)[:,None]-d*r/B*e(a)[:,None]*[1,-1])
 g=np.eye(7); F=np.zeros((2,7)); F[:,:2]=np.eye(2); M=np.zeros((7,7)); C=np.zeros_like(M)
 def jac(terms):
  H=F.copy(); Hd=np.zeros_like(H)
  for l,ang,rate,G in terms:
   H+=l*np.outer(n(ang),G); Hd-=l*rate*np.outer(e(ang),G)
  return H,Hd
 terms0=[(-d,a,w,g[2])]; terms1=[(p['l11'],a+b,w+j,g[2]+g[3])]; terms2=[(p['l1'],a+b,w+j,g[2]+g[3]),(p['l22'],a+b+c,w+j+k,g[2]+g[3]+g[4])]
 for mass,terms in [(p['mp'],terms0),(p['mw'],terms0+[(h,a+np.pi/2,w,g[2])]),(p['mw'],terms0+[(-h,a+np.pi/2,w,g[2])]),(p['m1'],terms1),(p['m2'],terms2)]:
  G,Gd=jac(terms); M+=mass*G.T@G; C+=mass*G.T@Gd
 for I,G in [(p['Iphai'],g[2]),(p['I1'],g[2]+g[3]),(p['I2'],g[2]+g[3]+g[4]),(p['Iw'],g[5]),(p['Iw'],g[6])]:M+=I*np.outer(G,G)
 G,Gd=jac([(p['l1'],a+b,w+j,g[2]+g[3]),(p['l2'],a+b+c,w+j+k,g[2]+g[3]+g[4])]); H=np.vstack([G,F]); Hd=np.vstack([Gd,np.zeros_like(F)]); return M,C,H@S,Hd@S+H@Sd,S,Sd
maxres={k:0. for k in ['M','C_velocity','C_skew','J','dJ','dS']}
for seed,h in [(22001,.182),(22002,.091),(22003,.182)]:
 p=P|{'b':h}; rng=np.random.default_rng(seed)
 for i in range(100):
  q=rng.uniform(-2,2,3); nu=rng.uniform(-2,2,4); w=p['r']*(nu[0]-nu[1])/(2*h); v=[w,*nu[2:]]; M,C,J,Jd,S,Sd=geo(q,v,p); env=p|dict(phai=q[0],q1=q[1],q2=q[2],phai_dot=w,q1dot=nu[2],q2dot=nu[3],qrdot=nu[0],qldot=nu[1],sin=np.sin,cos=np.cos)
  mat=lambda k,n:np.array([[eval(code[f'{k}{i+1}{j+1}'],{'__builtins__':{}},env) for j in range(n)] for i in range(n)])
  ds=np.zeros((7,4));
  for ij,val in s_code.items():ds[ij]=eval(val,{'__builtins__':{}},env)
  ms,cs=mat('M',7),mat('C',7); qdot=S@nu
  vals=[M-ms,(C-cs)@qdot,(C+C.T)-(cs+cs.T),J-mat('J',4),Jd-mat('dJ',4),Sd-ds]
  for k,z in zip(maxres,vals):maxres[k]=max(maxres[k],float(np.max(np.abs(z))))
print('numeric 300 fixtures',json.dumps(maxres)); assert max(maxres.values())<1e-10
p=P|{'b':.091}; M,C,J,Jd,S,Sd=geo([0,np.pi/3,-np.pi/3],[0,0,0],p); Mn=S.T@M@S; mix=np.linalg.solve(J.T,Mn.T).T; print('counterexample',mix[0,1],mix[1,0],np.max(abs(mix-mix.T)),np.linalg.eigvalsh(Mn),np.linalg.cond(J))
# Independent numerical probe, not MATLAB execution.
for h,d in [(.091,.1),(.182,.1),(.182,.116)]:
 p=P|{'b':h,'d':d}
 def matrices(x):
  n=x[5:]; return geo(x[2:5],[p['r']*(n[0]-n[1])/(2*h),*n[2:]],p)
 def rhs(x,u):
  M,C,J,Jd,S,Sd=matrices(x); Mn=S.T@M@S; Cn=S.T@(M@Sd+C@S); n=x[5:]; v=p['r']*sum(n[:2])/2; w=p['r']*(n[0]-n[1])/(2*h)
  return np.r_[v*np.cos(x[2]),v*np.sin(x[2]),w,n[2:],np.linalg.solve(Mn,u-Cn@n)]
 def energy(x):
  M,C,J,Jd,S,Sd=matrices(x); return .5*x[5:]@(S.T@M@S)@x[5:]
 x0=np.array([0,0,0,np.pi/3,-np.pi/3,.4,-.2,.3,-.2]); x=x0.copy(); x[4]=1e-5
 M,C,J,Jd,S,Sd=matrices(x); T=np.linalg.solve(J.T,S.T).T; Td=np.linalg.solve(J.T,(Sd-T@Jd).T).T; K=M@Td+C@T; nu=x[5:]; y=J@rhs(x,np.ones(4))[5:]+Jd@nu; ym=np.linalg.solve(S.T@M@T,np.ones(4)-S.T@K@J@nu); yc=np.linalg.solve(T.T@M@T,np.linalg.solve(J.T,np.ones(4))-T.T@K@J@nu); print('near-singular',h,d,np.linalg.cond(J),np.linalg.norm(y-ym)/max(1,np.linalg.norm(y)),np.linalg.norm(y-yc)/max(1,np.linalg.norm(y)))
 ends=[]; drift=[]
 for dt in [.01,.005,.0025]:
  for mode in [1,2]:
   x=x0.copy(); ed=0.; nh=round(.01/dt)
   for i in range(round(1/dt)):
    t=(i//nh)*.01; u=np.array([.12*np.cos(t),.10*np.sin(t),.07*np.cos(2*t),.04*np.sin(2*t)]) if mode==1 else np.zeros(4)
    k1=rhs(x,u); k2=rhs(x+dt*k1/2,u); k3=rhs(x+dt*k2/2,u); k4=rhs(x+dt*k3,u); x=x+dt/6*(k1+2*k2+2*k3+k4)
    if mode==2:ed=max(ed,abs(energy(x)-energy(x0)))
   if mode==1:ends.append(x)
   else:drift.append(ed)
 errors=[np.linalg.norm(ends[0]-ends[1]),np.linalg.norm(ends[1]-ends[2])]; print('open-loop',h,d,errors,errors[0]/errors[1],drift)
# Exact near-singular MATLAB fixture (zero velocity, all +1 Nm input).
failed=0
for h,d in [(.091,.1),(.182,.1),(.182,.116)]:
 p=P|{'b':h,'d':d}; M,C,J,Jd,S,Sd=geo([0,np.pi/3,1e-5],[0,0,0],p); T=np.linalg.solve(J.T,S.T).T; Mn=S.T@M@S; Mx=T.T@M@T; y=J@np.linalg.solve(Mn,np.ones(4)); ym=np.linalg.solve(S.T@M@T,np.ones(4)); yc=np.linalg.solve(Mx,np.linalg.solve(J.T,np.ones(4)))
 em=np.linalg.norm(y-ym)/max(1,np.linalg.norm(y)); ec=np.linalg.norm(y-yc)/max(1,np.linalg.norm(y)); failed+=int(ec>1e-7 or em>1e-7)
 print('exact near-singular fixture',h,d,'condJ',np.linalg.cond(J),'condMx',np.linalg.cond(Mx),'mixed residual',em,'congruent residual',ec)
print('near-singular failures',failed,'of 3; OWNER_RUNTIME_PENDING, G2 HOLD')
if failed: sys.exit(1)

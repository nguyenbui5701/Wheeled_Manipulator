"""Offline Cartesian diagnostic, no MATLAB or production plant changes."""
import argparse, csv, hashlib, json, pathlib, platform, sys
import numpy as np
import mpmath as mp

TOL = 1e-7
CONFIGS = [('PAPER_FULLTRACK','0.091','0.1'), ('SOURCE_HALFTRACK','0.182','0.1'), ('LEGACY_GEOMETRY','0.182','0.116')]
PARAMS = dict(r='.0508', m0='17.25', m1='2.56', m2='1.07', mw='.159', l1='.514', l2='.362', l11='.252', l22='.243', I0='.297', I1='.148', I2='.0228', Iw='.0002')
HASHES = {'sys.m':'11fdd906bf3e82015ab77492b13110c243fc19be6ef6ce6df0e82862315a43dd','controller.m':'d83440cfd37faf46e1e31d9caa0563bb5feb4ecaa627a0757ff192854cc87cc3','plot_result.m':'a0ce80402b6bc7c1cde5f9c3a99dc52725fa684aaecb16e8f7896389675f52e7','chap4_2sim.slx':'2068b8e1bf07627d419adcdb654d7e1369cded23d84becd5381bc36b890fb211','pdf':'f0b7ce4237f5b2a0b3d4cd48c9485e14ac138fafb35a3f961c32f03398f1f8f9'}

def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
def inventory(owner,pdf):
    a={k:sha(pdf if k=='pdf' else owner/k) for k in HASHES}; assert a==HASHES; return a

def geometry(x,h,d,high):
    # Re-evaluate angles, lengths and all geometry at the selected precision.
    # HP inputs are original fixture floats (exact binary values), parameters decimal strings.
    if high:
        n=mp.mpf; mat=mp.matrix; zeros=mp.zeros; eye=mp.eye; sin,cos,pi=mp.sin,mp.cos,mp.pi
        mul=lambda a,b:a*b
    else:
        n=float; mat=lambda a:np.array(a,dtype=float); zeros=lambda a,b:np.zeros((a,b)); eye=np.eye; sin,cos,pi=np.sin,np.cos,np.pi
        mul=lambda a,b:a@b
    p={k:n(v) for k,v in PARAMS.items()}; h,d=n(h),n(d); r=p['r']; B=2*h
    a,b,c=map(n,x[2:5]); nu=mat([[n(v)] for v in x[5:9]]); om=r*(nu[0,0]-nu[1,0])/B; j,k=nu[2,0],nu[3,0]
    e=lambda z:mat([[cos(z)],[sin(z)]]); perp=lambda z:mat([[-sin(z)],[cos(z)]])
    g=eye(7); g0=g[2:3,:]; g1=g0+g[3:4,:]; g2=g1+g[4:5,:]; F=zeros(2,7); F[0,0]=F[1,1]=1
    S=zeros(7,4); Sd=zeros(7,4); E=zeros(7,4); Ed=zeros(7,4)
    for i,sign in enumerate([1,-1]):
        v=r/2*e(a)+sign*d*r/B*perp(a); dv=om*(r/2*perp(a)-sign*d*r/B*e(a))
        for z in range(2): S[z,i]=v[z,0]; Sd[z,i]=dv[z,0]; E[z,i]=e(a)[z,0]/r
        S[2,i]=sign*r/B; E[2,i]=sign*h/r
    S[3,2]=S[4,3]=S[5,0]=S[6,1]=1; E[3,2]=E[4,3]=1; Ed[5,0]=Ed[6,1]=Ed[3,2]=Ed[4,3]=1
    def jac(terms):
        H=F.copy(); Hd=zeros(2,7)
        for l,z,rate,G in terms: H=H+l*mul(perp(z),G); Hd=Hd-l*rate*mul(e(z),G)
        return H,Hd
    base=[(-d,a,om,g0)]; one=[(p['l11'],a+b,om+j,g1)]; two=[(p['l1'],a+b,om+j,g1),(p['l22'],a+b+c,om+j+k,g2)]
    M=zeros(7,7); C=zeros(7,7)
    for mass,terms in [(p['m0'],base),(p['mw'],base+[(h,a+pi/2,om,g0)]),(p['mw'],base+[(-h,a+pi/2,om,g0)]),(p['m1'],one),(p['m2'],two)]:
        H,Hd=jac(terms); M=M+mass*mul(H.T,H); C=C+mass*mul(H.T,Hd)
    for I,G in [(p['I0'],g0),(p['I1'],g1),(p['I2'],g2),(p['Iw'],g[5:6,:]),(p['Iw'],g[6:7,:])]: M=M+I*mul(G.T,G)
    H,Hd=jac([(p['l1'],a+b,om+j,g1),(p['l2'],a+b+c,om+j+k,g2)])
    HX=zeros(4,7); DX=zeros(4,7); HX[:2,:]=H; HX[2:,:]=F; DX[:2,:]=Hd
    return M,C,S,Sd,mul(HX,S),mul(DX,S)+mul(HX,Sd),E,Ed,nu

def oracle(x,u,D,h,d):
    with mp.workdps(90):
        M,C,S,Sd,J,Jd,E,Ed,n=geometry(x,h,d,True)
        u=mp.matrix([mp.mpf(v) for v in u]); D=mp.matrix([mp.mpf(v) for v in D]); T=S*(J**-1); Td=(Sd-T*Jd)*(J**-1)
        A=T.T*M*T; b=T.T*(E*u-Ed*D)-(T.T*(M*Td+C*T))*(J*n)
        y=mp.lu_solve(A,b); red=J*mp.lu_solve(S.T*M*S,S.T*(E*u-Ed*D-(M*Sd+C*S)*n))+Jd*n
        err=mp.norm(y-red)/max(1,mp.norm(y)); return np.array([float(v) for v in y]), float(err), [mp.nstr(v,90) for v in y]

def fixtures():
    for i,(name,h,d) in enumerate(CONFIGS):
        # Same ordered draws as frozen MATLAB twister protocol; actual MATLAB parity pending.
        rng=np.random.RandomState(22001+i)
        for k in range(1,101):
            q2=(.25+1.75*rng.rand())*(-1)**k
            x=np.r_[2*rng.rand(4)-1,q2,4*rng.rand(4)-2]; u=4*rng.rand(4)-2
            yield name,h,d,f'regular_{k:03}',x,u,.2*np.arange(1,5)
        for moving in [False,True]:
            for disturbed in [False,True]:
                x=np.r_[0,0,0,np.pi/3,1e-5,[.4,-.2,.3,-.2] if moving else np.zeros(4)]
                yield name,h,d,('moving' if moving else 'static')+('_D' if disturbed else '_zeroD'),x,np.ones(4),.2*np.arange(1,5) if disturbed else np.zeros(4)

def calculate(name,h,d,id,x,u,D):
    M,C,S,Sd,J,Jd,E,Ed,n=geometry(x,h,d,False); u=u[:,None]; D=D[:,None]
    rcond=1/np.linalg.cond(J,1); assert rcond>1e-10
    T=np.linalg.solve(J.T,S.T).T; Td=np.linalg.solve(J.T,(Sd-T@Jd).T).T
    K=M@Td+C@T; A=T.T@M@T; b=T.T@(E@u-Ed@D)-T.T@K@(J@n)
    L=np.linalg.cholesky(M); F=L.T@T; Q,R=np.linalg.qr(F,mode='reduced')
    f=E@u-Ed@D-M@Sd@n-C@S@n
    hp,hp_red,hp_digits=oracle(x,u.ravel(),D.ravel(),h,d); hp=hp[:,None]
    red=J@np.linalg.solve(S.T@M@S,S.T@f)+Jd@n
    ys=dict(direct=np.linalg.solve(A,b),unshifted_normal_rhs=np.linalg.solve(R,np.linalg.solve(R.T,b)),unshifted=np.linalg.solve(R,Q.T@np.linalg.solve(L,E@u-Ed@D-K@(J@n))),shifted=np.linalg.solve(R,Q.T@np.linalg.solve(L,f))+Jd@n,mixed=np.linalg.solve(S.T@M@T,S.T@(E@u-Ed@D)-S.T@K@(J@n)),reduced=red)
    rel=lambda a,b:float(np.linalg.norm(a-b)/max(1,np.linalg.norm(b)))
    row=dict(config=name,id=id,x=x.tolist(),u=u.ravel().tolist(),D=D.ravel().tolist(),condJ=float(np.linalg.cond(J)),rcondJ1=float(rcond),condMx=float(np.linalg.cond(A)),condR=float(np.linalg.cond(R)),qr_reconstruction=rel(Q@R,F),qr_orthogonality=rel(Q.T@Q,np.eye(4)),hp_reduced=hp_red,hp=hp_digits)
    for key,y in ys.items():
        den=np.linalg.norm(A,2)*np.linalg.norm(y)+np.linalg.norm(b); num=np.linalg.norm(A@y-b)
        backward=float(num/den if den else (0 if num==0 else np.inf))
        row[key]=dict(y=y.ravel().tolist(),hp=rel(y,hp),reduced=rel(y,red),backward=backward,finite=bool(np.all(np.isfinite(y))),passed=bool(np.all(np.isfinite(y)) and rel(y,hp)<=TOL and rel(y,red)<=TOL))
    return row

def main():
    parser=argparse.ArgumentParser(); parser.add_argument('owner',type=pathlib.Path); parser.add_argument('pdf',type=pathlib.Path); parser.add_argument('out',type=pathlib.Path); a=parser.parse_args(); a.out.mkdir(parents=True,exist_ok=True)
    pre=inventory(a.owner,a.pdf); rows=[]; singular=[]
    for item in fixtures(): rows.append(calculate(*item))
    for name,h,d in CONFIGS:
        for q2 in [0,np.pi]:
            x=np.r_[0,0,0,np.pi/3,q2,np.zeros(4)]; M,C,S,Sd,J,Jd,E,Ed,n=geometry(x,h,d,False); Mn=S.T@M@S
            rcond=0 if np.linalg.matrix_rank(J)<4 else 1/np.linalg.cond(J,1)
            np.linalg.cholesky(Mn); z=np.linalg.solve(Mn,np.ones(4)); singular.append(dict(config=name,q2=q2,rcond=rcond,reject=rcond<=1e-10,reduced_finite=bool(np.isfinite(z).all())))
    post=inventory(a.owner,a.pdf); assert pre==post
    raw=a.out/'r1_rows.jsonl'; raw.write_text(''.join(json.dumps(r,allow_nan=False)+'\n' for r in rows))
    (a.out/'r1_singular.json').write_text(json.dumps(singular,indent=2)+'\n')
    summary=dict(python=platform.python_version(),numpy=np.__version__,mpmath=mp.__version__,precision=90,tolerance=TOL,rows=len(rows),regular=sum(r['id'].startswith('regular') for r in rows),input_pre=pre,input_post=post,raw_sha256=sha(raw),singular_sha256=sha(a.out/'r1_singular.json'),script_sha256=sha(__file__),singular=singular,groups={})
    for group,rr in [('regular',[r for r in rows if r['id'].startswith('regular')]),('near',[r for r in rows if not r['id'].startswith('regular')])]:
        summary['groups'][group]={'count':len(rr),'hp_reduced_max':max(r['hp_reduced'] for r in rr),'qr_reconstruction_max':max(r['qr_reconstruction'] for r in rr),'qr_orthogonality_max':max(r['qr_orthogonality'] for r in rr),'methods':{k:dict(failures=sum(not r[k]['passed'] for r in rr),hp_max=max(r[k]['hp'] for r in rr),reduced_max=max(r[k]['reduced'] for r in rr),backward_max=max(r[k]['backward'] for r in rr)) for k in ['direct','unshifted_normal_rhs','unshifted','shifted','mixed','reduced']}}
    ok=all(r['shifted']['passed'] and r['unshifted']['passed'] and r['mixed']['passed'] and r['hp_reduced']<=TOL and r['qr_reconstruction']<=1e-10 and r['qr_orthogonality']<=1e-10 for r in rows) and all(r['reject'] and r['reduced_finite'] for r in singular)
    summary['status']='OFFLINE_PASS_OWNER_HELD' if ok else 'OFFLINE_HOLD'; summary['rc']=0 if ok else 1
    (a.out/'r1_summary.json').write_text(json.dumps(summary,indent=2)+'\n'); print(json.dumps(summary,indent=2)); return summary['rc']
if __name__=='__main__': sys.exit(main())

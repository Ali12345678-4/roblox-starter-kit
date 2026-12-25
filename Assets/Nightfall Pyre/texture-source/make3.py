"""Final texture set. Writes one byte of heat per pixel for each sheet."""
import sys, numpy as np, cv2
from multiprocessing import Pool
from scipy.spatial import cKDTree
from sim2 import *; from make import sheet, preview
def crop(f,k): n=len(f); m=int(n*(1-k)/2); return f[m:n-m,m:n-m]
def burst2(seed,frames=16,steps=5,n=384):
    """Fuller fireball: many small blasts that merge into one body."""
    s=Fluid(n,n,seed); c=n/2; dx,dy=(s.X-c)/n,(s.Y-c)/n; r=np.hypot(dx,dy); th=np.arctan2(dy,dx); nz=pnoise(n,n,6,6,s.rng)
    lob=sum(np.cos(k*th+s.rng.uniform(0,6.3))*a for k,a in ((4,.012),(7,.02),(11,.02),(17,.016)))
    s.t=sm(.03,-.02,r-.17-lob)*(.78+.16*nz); push=13*np.exp(-(r/.2)**2)*sm(0,.05,r)*(1+9*lob+.55*nz); seeds=np.zeros((n,n))
    for i in range(15):
        a=i/15*6.283+s.rng.uniform(-.25,.25); R=s.rng.uniform(.05,.17); seeds+=np.exp(-((dx-R*np.cos(a))**2+(dy-R*np.sin(a))**2)/s.rng.uniform(.018,.034)**2)
    s.u=push*np.cos(th)+2*pnoise(n,n,9,9,s.rng); s.v=push*np.sin(th)+2*pnoise(n,n,9,9,s.rng); er=pnoise(n,n,13,13,s.rng,4); out=[]
    for f in range(frames):
        t=f/(frames-1)
        if f:
            for i in range(steps): s.step(.015,.27,.0020+.0050*t,(.05+.11*seeds)*np.exp(-t*7)*sm(.1,.5,s.t),.968)
        h=np.maximum(s.t*(1.06-.1*t),gaussian_filter(s.t,7)*.62*(1-t))-np.clip(er*.5+.45,0,2)*.36*sm(.32,1,t)
        out.append(crop(np.clip(h,0,1)*np.outer(fade(n,.16,.16),fade(n,.16,.16)),.80))
    return out
def smoke(seed,frames=16,steps=4,n=288):
    s=Fluid(n,n,seed); c=n/2; dx,dy=(s.X-c)/n,(s.Y-c)/n; r=np.hypot(dx,dy); th=np.arctan2(dy,dx); nz=pnoise(n,n,5,5,s.rng)
    s.t=sm(.04,-.03,r-.16-.025*nz)*(.8+.15*nz); push=6*np.exp(-(r/.2)**2)*sm(0,.05,r)*(1+.5*nz); s.u=push*np.cos(th)+pnoise(n,n,6,6,s.rng); s.v=push*np.sin(th)+pnoise(n,n,6,6,s.rng); out=[]
    for f in range(frames):
        t=f/(frames-1)
        if f:
            for i in range(steps): s.step(.03,.13,.0022,.03*np.exp(-t*4)*sm(.1,.5,s.t),.97)
        h=gaussian_filter(s.t,1.2)*(1-.8*t**1.6); out.append(crop(np.clip(h,0,1)*np.outer(fade(n,.12,.12),fade(n,.12,.12)),.86))
    return out
def flick(seed,frames=8,n=320):
    """One flame scrap that lets go of the ground, bends into an S and burns away."""
    rng=np.random.default_rng(seed); Y,X=np.mgrid[0:n,0:n].astype(float); y=1-Y/n; x=X/n-.5; N=pnoise(n,n,4,5,rng,3); out=[]
    for f in range(frames):
        t=f/(frames-1); lo=.05+.42*t**1.1; hi=.62+.34*t**.6; q=(y-lo)/(hi-lo); a=wrap(N,(Y+.55*t*n)%n,X,1)
        body=np.where((q>0)&(q<1),np.clip(q,0,1)**.55*np.clip(1-q,0,1)**.95*2.0,0); w=(.125-.055*t)*body+1e-4
        bend=(.05+.09*t)*np.sin(2*np.pi*(q*.85-t*.55)+.6)*np.clip(q+.25,0,1.3)+.018*a
        h=np.clip(1-np.abs(x-bend)/w,0,1)**.7*(1.05-.42*q-.28*t)
        off=np.clip(1-np.abs(x-bend-.09-.05*t)/(.05*np.clip(np.sin(np.pi*np.clip((q-.45)/.4,0,1)),0,1)+1e-4),0,1)**.7*(.7-.3*t); h=np.maximum(h,off)
        h-=np.clip(a*.5+.35,0,2)*.36*sm(.35,1.05,t); out.append(np.clip(h,0,1)*np.outer(fade(n,.03,.03),fade(n,.03,.03)))
    return out
def tongue2(seed,n=352,frames=8,steps=5,warm=80):
    """A camp fire that loops: a simulated row of flames, cut to a pointed body with a torn edge."""
    s=Fluid(n,n,seed); raw=[]; tot=frames+frames//2; k=s.rng.uniform(0,6.3,6); x=(s.X-n/2)/n; y=1-s.Y/n
    er=pnoise(n,n,9,11,s.rng,3)
    for q in range(warm+tot*steps):
        m=.62+.32*np.sin(2*np.pi*3*x+q*.09+k[0])+.28*np.sin(2*np.pi*5*x-q*.13+k[1])+.2*np.sin(2*np.pi*8*x+q*.2+k[2])
        s.t=np.maximum(s.t,np.exp(-((y-.06)/.035)**2)*np.clip(m,.1,1.2)); s.v-=.55*np.exp(-((y-.09)/.06)**2)*np.clip(m,0,1.2)
        s.u-=.055*np.sin(2*np.pi*x)*s.t*sm(0,.4,y); s.t*=sm(0,.10,s.Y/n); s.step(.20,.27,.0082,None,.978)
        if q>=warm and (q-warm)%steps==0: raw.append(s.t.copy())
    o=frames//2; out=[]
    for f in range(frames):
        a=max(0,(f-(frames-o)+1)/(o+1)); H=raw[f+o]*(1-a)+(raw[f+o-frames]*a if a>0 else 0); t=f/frames
        c=.05*np.sin(2*np.pi*(y*1.1-t))*y; w=.235*np.clip(1-((y-.12)/.88),0,1)**.62*sm(-.05,.13,y)+.012
        H=H*.98+.18*sm(.5,.1,y)*sm(1,.3,np.abs(x-c)/w)-1.5*np.clip(np.abs(x-c)/w-.62-.10*er,0,3)-.7*sm(.07,.015,y+.03*er)
        out.append(np.clip(H,0,1)*np.outer(fade(n,.05,.02),fade(n,.05,.05)))
    return out
def star(seed,n=512,count=34,dark=.45,core=.10):
    rng=np.random.default_rng(seed); Y,X=np.mgrid[0:n,0:n]/n-.5; r=np.hypot(X,Y); H=np.zeros((n,n)); D=np.zeros((n,n))
    for i in range(count):
        a=i/count*2*np.pi+rng.uniform(-.1,.1); L=rng.uniform(.22,.49)*(1 if i%3 else 1.0); w=rng.uniform(.010,.026); u=X*np.cos(a)+Y*np.sin(a); p=np.abs(-X*np.sin(a)+Y*np.cos(a)); st=rng.uniform(0,.10); q=np.clip((u-st)/(L-st),0,1)
        prof=w*np.where((u>st)&(u<L),np.minimum(q*5,1)**.7*(1-q)**.85,0)+1e-5; d=np.clip(1-p/prof,0,1)
        if rng.random()<dark: D=np.maximum(D,np.clip(d*2,0,1)*.16)
        else: H=np.maximum(H,d**.55*(1.05-.45*q))
    H=np.maximum(H,sm(core,core*.4,r)*1.0); return np.maximum(np.where(H>.09,H,0),D*(H<=.09))
def glint(n=512):
    Y,X=np.abs(np.mgrid[0:n,0:n]/n-.5)*2; f=lambda a,b:np.clip(1-(a**.55+b**.55),0,1); return np.clip(f(X,Y)*2.2,0,1)
def crescent(n=512):
    Y,X=np.mgrid[0:n,0:n]/n-.5; r1=np.hypot(X,Y); r2=np.hypot(X+.115,Y); d=np.minimum((.46-r1)/.10,(r2-.415)/.10); rng=np.random.default_rng(3); a=np.arctan2(Y,X); N=pnoise(n,n,12,12,rng,3)
    return np.clip(np.clip(d,0,1)**.7*(1.1-.35*np.abs(a))+.10*np.sin(r1*150)*(d>0)-.12*np.clip(N,0,2)*(d<.5),0,1)*(d>0)
def cracks(seed=5,n=1024):
    """Broken ground: jagged main cracks that run outwards, side branches, and a shattered middle."""
    rng=np.random.default_rng(seed); W=np.zeros((n,n),np.float32)
    def line(x,y,a,L,w,depth):
        step=.012; k=int(L/step)
        for i in range(k):
            a+=rng.normal(0,.24); a=a+(.30*np.sin(np.arctan2(y,x)-a) if depth==0 else 0); nx,ny=x+step*np.cos(a),y+step*np.sin(a); ww=w*(1-i/k)**.8
            m=np.zeros_like(W); th=max(1,int(ww*n)); p=lambda q:(int((q[0]+.5)*n*16),int((q[1]+.5)*n*16)); r=np.hypot(nx,ny)
            cv2.line(tmp,p((x,y)),p((nx,ny)),1.0,th,cv2.LINE_AA,4); x,y=nx,ny
            if depth<2 and rng.random()<.16: line(x,y,a+rng.choice([-1,1])*rng.uniform(.5,1.1),L*(1-i/k)*rng.uniform(.3,.6),ww*.62,depth+1)
            if r>.485: break
    tmp=np.zeros((n,n),np.float32)
    for i in range(11):
        b=i/11*2*np.pi+rng.uniform(-.16,.16); line(.03*np.cos(b),.03*np.sin(b),b,rng.uniform(.30,.50),rng.uniform(.012,.020),0)
    for R,k in ((.07,7),(.15,9),(.24,8)):
        for i in range(k):
            a=(i+rng.uniform(-.3,.3))/k*2*np.pi; line(R*np.cos(a),R*np.sin(a),a+rng.choice([-1,1])*1.4,rng.uniform(.06,.13),.006,2)
    from scipy.ndimage import distance_transform_edt as edt
    Y,X=np.mgrid[0:n,0:n]/n-.5; r=np.hypot(X,Y); ins=edt(tmp>.5); outd=edt(tmp<=.5)
    h=np.where(tmp>.5,.42+np.clip(ins/7,0,1)*.45,0)*(1.12-.9*r)+np.where(tmp<=.5,np.clip(1-outd/4.5,0,1)*.17,0)
    return np.clip(np.maximum(h,sm(.045,.0,r)*.95),0,1)
def glow(n=512):
    Y,X=np.mgrid[0:n,0:n]/n-.5; return np.clip(1-np.hypot(X,Y)*2,0,1)**2.2
def scorch(seed=9,n=512):
    rng=np.random.default_rng(seed); Y,X=np.mgrid[0:n,0:n]/n-.5; r=np.hypot(X,Y); th=np.arctan2(Y,X); ray=np.interp(th,np.linspace(-np.pi,np.pi,181),gaussian_filter(rng.standard_normal(181),1.2,mode='wrap')*1.6)
    N=pnoise(n,n,9,9,rng,4); return np.clip(sm(.49,.24,r+.045*N-.05*ray*sm(.1,.4,r)),0,1)*sm(.5,.47,r)
def rays(seed=2,n=512):
    rng=np.random.default_rng(seed); Y,X=np.mgrid[0:n,0:n]/n-.5; th=np.arctan2(Y,X); r=np.hypot(X,Y); out=np.zeros((n,n))
    for i in range(80):
        a=rng.uniform(-np.pi,np.pi); w=rng.uniform(.006,.03); st=rng.uniform(.20,.38); d=np.abs((th-a+np.pi)%(2*np.pi)-np.pi); out=np.maximum(out,np.clip((w*sm(st,.62,r)-d)*r*n*.8,0,1))
    return out
def job(n):
    R=lambda f,k:cv2.resize(f.astype(float),(k,k),interpolation=cv2.INTER_AREA)
    S={"burst":lambda:sheet(burst2(3)),"burstb":lambda:sheet(burst2(21)),"tongue":lambda:sheet(tongue2(2)+flick(6)),"front":lambda:np.vstack([cv2.resize(f,(1024,128),interpolation=cv2.INTER_AREA) for f in front(8)]),"flow":lambda:flow(2),"smoke":lambda:sheet(smoke(4),4,128),
     "shapes":lambda:np.vstack([np.hstack([R(cracks(),512),np.vstack([np.hstack([R(star(1),256),R(star(8,count=26,dark=.6),256)]),np.hstack([R(glow(),256),R(glint(),256)])])]),np.hstack([scorch(),rays()])])}[n]()
    np.save(n+".npy",S.astype(np.float32)); preview(S,n+".png",512/S.shape[0])
if __name__=="__main__":
    A=["burst","burstb","tongue","shapes","smoke","front","flow"]
    with Pool(6) as p: p.map(job,sys.argv[1:] or A,chunksize=1)
    I=lambda f:cv2.imread(f+".png"); cv2.imwrite("all.jpg",np.vstack([np.hstack([I("burst"),I("burstb"),I("tongue")]),np.hstack([I("shapes"),I("smoke"),I("front")])]))

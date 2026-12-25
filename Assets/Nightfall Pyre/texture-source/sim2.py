"""Second generation: rectangular grid that wraps sideways, tall tongues, fuller bursts, and a tileable flame front."""
import numpy as np
from scipy.ndimage import map_coordinates, gaussian_filter
def sm(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def pnoise(h,w,cy,cx,rng,oct=3,pers=.5):
    """Periodic noise. cy and cx are the number of waves across the picture."""
    fy=np.fft.fftfreq(h)*h; fx=np.fft.fftfreq(w)*w; FX,FY=np.meshgrid(fx,fy); out=np.zeros((h,w))
    for o in range(oct):
        r=np.hypot(FY/(cy*2**o),FX/(cx*2**o)); out+=pers**o*(lambda z:z/z.std())(np.real(np.fft.ifft2(np.fft.fft2(rng.standard_normal((h,w)))*np.exp(-r**2*2)*(r>0))))
    return out/out.std()
def wrap(F,y,x,order): return map_coordinates(F,[y,x],order=order,mode='grid-wrap')
class Fluid:
    def __init__(s,h,w,seed):
        s.h,s.w=h,w; s.rng=np.random.default_rng(seed); s.u=np.zeros((h,w)); s.v=np.zeros((h,w)); s.t=np.zeros((h,w))
        s.Y,s.X=np.mgrid[0:h,0:w].astype(float)
        s.kx,s.ky=np.meshgrid(np.fft.fftfreq(w)*2*np.pi,np.fft.fftfreq(h)*2*np.pi); s.k2=s.kx**2+s.ky**2; s.k2[0,0]=1
    def step(s,buoy,conf,cool,div=None,drag=.985):
        s.v-=buoy*s.t
        w=(np.roll(s.v,-1,1)-np.roll(s.v,1,1))/2-(np.roll(s.u,-1,0)-np.roll(s.u,1,0))/2
        a=gaussian_filter(np.abs(w),1,mode='wrap'); gy,gx=np.gradient(a); m=np.hypot(gx,gy)+1e-5
        s.u+=conf*gy/m*w; s.v-=conf*gx/m*w
        U,V=np.fft.fft2(s.u),np.fft.fft2(s.v); D=1j*(s.kx*U+s.ky*V)
        if div is not None: D=D-np.fft.fft2(div)
        P=-D/s.k2; P[0,0]=0
        s.u=np.real(np.fft.ifft2(U-1j*s.kx*P))*drag; s.v=np.real(np.fft.ifft2(V-1j*s.ky*P))*drag
        my,mx=s.Y-.5*s.v,s.X-.5*s.u
        uy,ux=wrap(s.v,my,mx,1),wrap(s.u,my,mx,1); y,x=s.Y-uy,s.X-ux
        s.t=np.clip(wrap(s.t,y,x,3)-cool,0,1.6)
        s.u,s.v=wrap(s.u,y,x,1),wrap(s.v,y,x,1)
def fade(n,a,b): e=np.linspace(0,1,n); return sm(0,a,e)*sm(0,b,1-e) if b else sm(0,a,e)
def burst(seed,n=352,frames=16,steps=5):
    s=Fluid(n,n,seed); c=n/2; dx,dy=(s.X-c)/n,(s.Y-c)/n; r=np.hypot(dx,dy); th=np.arctan2(dy,dx)
    nz=pnoise(n,n,5,5,s.rng); lob=sum(np.cos(k*th+s.rng.uniform(0,6.3))*a for k,a in ((3,.02),(5,.03),(9,.03),(14,.022)))
    s.t=sm(.03,-.02,r-.13-lob)*(.80+.13*nz); push=15*np.exp(-(r/.17)**2)*sm(0,.06,r)*(1+10*lob+.45*nz)
    s.u=push*np.cos(th)+1.5*pnoise(n,n,8,8,s.rng); s.v=push*np.sin(th)+1.5*pnoise(n,n,8,8,s.rng)
    er=pnoise(n,n,14,14,s.rng,4); out=[]
    for f in range(frames):
        t=f/(frames-1)
        if f:
            for i in range(steps): s.step(.02,.30,.0035+.0045*t,.09*np.exp(-t*6)*sm(.15,.6,s.t),.972)
        fill=gaussian_filter(s.t,5)*.55*(1-t)            # keeps the body closed at first
        h=np.maximum(s.t,fill)-np.clip(er*.5+.45,0,2)*.34*sm(.3,1,t)
        out.append(np.clip(h,0,1)*np.outer(fade(n,.07,.07),fade(n,.07,.07)))
    return out
def tongue(seed,frames=8,n=352):
    """A loop of one tall flame with S-shaped, pointed tips. Drawn by formula, so it closes exactly."""
    rng=np.random.default_rng(seed); Y,X=np.mgrid[0:n,0:n].astype(float); y=1-Y/n; x=X/n-.5
    N=pnoise(n,n,3,4,rng,3); N2=pnoise(n,n,7,8,rng,2); out=[]; ph=rng.uniform(0,6.3,8)
    for f in range(frames):
        t=f/frames; h=np.zeros((n,n))
        ys=(Y+t*n)%n
        a=wrap(N,ys,s_x:=X,1); b=wrap(N2,(Y+2*t*n)%n,X,1)
        for k,(cx,w0,top,amp,lag) in enumerate(((0,.150,.93,.055,0),(-.115,.095,.62,.05,.35),(.12,.09,.68,.05,.6),(-.05,.10,.78,.06,.8),(.055,.095,.82,.05,.2))):
            puls=1+.09*np.sin(2*np.pi*(t+lag)); T=top*puls; q=np.clip(y/T,0,1.2)
            bend=amp*q**1.3*np.sin(2*np.pi*(q*1.05-t-lag)+ph[k])+.03*q*a
            w=w0*(1-q)**.72*np.where(q<1,1,0)*(sm(-.03,.16,y)*.55+.45)+1e-4 if False else w0*np.clip(1-q,0,1)**.72*(.55+.45*sm(0,.14,y))+1e-4
            d=1-np.abs(x-cx*(1-.35*q)-bend)/w
            h=np.maximum(h,np.clip(d,0,1)**.75*(1.05-.62*q)+0)
        h=h-np.clip(b*.5+.2,0,2)*.32*sm(.25,1,y)-.05*a*(h>0)
        out.append(np.clip(h,0,1)*np.outer(fade(n,.04,.09),fade(n,.05,.05)))
    return out
def lick(seed,n=352,frames=8,steps=9):
    s=Fluid(n,n,seed); out=[]; er=pnoise(n,n,12,12,s.rng,4); ph=s.rng.uniform(0,6.3)
    for f in range(frames):
        for i in range(steps):
            t=(f+i/steps)/frames; on=sm(.5,.2,t); x=(s.X-n/2)/n-.035*np.sin(t*10+ph); y=(s.Y-n*.93)/n
            s.t=np.maximum(s.t,np.exp(-(x/(.065*on+.02))**2-(y/.06)**2)*on*1.1); s.v-=2.0*np.exp(-(x/.08)**2-(y/.1)**2)*on*.35
            s.u+=.10*np.sin(s.Y/n*9+t*9+ph)*s.t; s.step(.17,.24,.0045+.006*t,None,.985)
        t=f/(frames-1); h=s.t-np.clip(er*.5+.4,0,2)*.28*sm(.4,1,t); out.append(np.clip(h,0,1)*np.outer(fade(n,.05,.10),fade(n,.05,.05)))
    return out
def front(seed,h=176,w=1024,frames=8,steps=4,warm=60):
    """A row of tongues that repeats sideways, for rings, walls and coronas. Bottom of the picture is the root."""
    s=Fluid(h,w,seed); raw=[]; root=pnoise(1,w,1,26,s.rng,2)[0] if False else np.interp(np.arange(w),np.arange(w),gaussian_filter(s.rng.standard_normal(w),9,mode='wrap')); root/=root.std()
    k=[(11,.13),(17,-.09),(29,.17)]; tot=frames+frames//2
    for q in range(warm+tot*steps):
        m=.62+.24*root+.2*sum(np.sin(2*np.pi*a*s.X/w+q*b) for a,b in k)/1.5
        s.t=np.maximum(s.t,np.exp(-((s.Y-h*.95)/(h*.085))**2)*np.clip(m,.15,1.3)); s.v-=.35*np.exp(-((s.Y-h*.9)/(h*.1))**2)*np.clip(m,0,1.3)
        s.t*=sm(0,.12,s.Y/h); s.step(.20,.26,.0155,None,.975)
        if q>=warm and (q-warm)%steps==0: raw.append(s.t.copy())
    o=frames//2; out=[]
    for f in range(frames):
        a=max(0,(f-(frames-o)+1)/(o+1)); H=raw[f+o]*(1-a)+(raw[f+o-frames]*a if a>0 else 0)
        H=np.maximum(H,.62*sm(.80,.97,s.Y/h)); out.append(np.clip(H,0,1)*fade(h,.05,0)[:,None])
    return out
def flow(seed,n=512):
    """Swirling fire body, seen from close by. Repeats in both directions."""
    rng=np.random.default_rng(seed); Y,X=np.mgrid[0:n,0:n].astype(float)
    wy=pnoise(n,n,3,2,rng,2)*24; wx=pnoise(n,n,2,2,rng,2)*44
    a=wrap(pnoise(n,n,9,1.6,rng,3,.55),Y+wy,X+wx,1); b=wrap(pnoise(n,n,16,2.5,rng,2),Y+wy*1.3,X+wx,1)
    ridge=1-np.abs(a)*.9; h=.50+.30*a+.22*np.clip(ridge,0,1)**3-.12*b
    return np.clip(h,0,1)

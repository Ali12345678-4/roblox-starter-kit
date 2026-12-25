"""Simulates small 2D fires and stores each frame as one heat field (0 to 1)."""
import numpy as np
from scipy.ndimage import map_coordinates, gaussian_filter, zoom

def noise(n, scale, rng, octaves=3):
    out = np.zeros((n, n)); amp = 1
    for o in range(octaves):
        k = max(2, int(n / scale * 2**o)) + 3
        out += amp * zoom(rng.standard_normal((k, k)), n / (k - 3) * 1.0, order=3)[:n, :n]
        amp *= .5
    return out / out.std()

class Fluid:
    def __init__(s, n, seed):
        s.n = n; s.rng = np.random.default_rng(seed)
        s.u = np.zeros((n, n)); s.v = np.zeros((n, n))  # v is positive downwards
        s.f = {}
        s.Y, s.X = np.mgrid[0:n, 0:n].astype(float)
        k = np.fft.fftfreq(n) * 2 * np.pi
        s.kx, s.ky = np.meshgrid(k, k); s.k2 = s.kx**2 + s.ky**2; s.k2[0, 0] = 1
    def project(s, div=None):
        U, V = np.fft.fft2(s.u), np.fft.fft2(s.v)
        D = 1j * (s.kx * U + s.ky * V)
        if div is not None: D = D - np.fft.fft2(div)
        P = -D / s.k2; P[0, 0] = 0
        s.u = np.real(np.fft.ifft2(U - 1j * s.kx * P)); s.v = np.real(np.fft.ifft2(V - 1j * s.ky * P))
    def confine(s, eps):
        w = np.gradient(s.v, axis=1) - np.gradient(s.u, axis=0)
        a = np.abs(w); gy, gx = np.gradient(gaussian_filter(a, 1)); m = np.hypot(gx, gy) + 1e-5
        s.u += eps * (gy / m) * w; s.v -= eps * (gx / m) * w
    def advect(s, dt):
        c = [s.Y - dt * s.v, s.X - dt * s.u]
        c2 = [s.Y - .5 * dt * map_coordinates(s.v, [s.Y - .5*dt*s.v, s.X - .5*dt*s.u], order=1, mode='nearest') - .5*dt*s.v,
              s.X - .5 * dt * map_coordinates(s.u, [s.Y - .5*dt*s.v, s.X - .5*dt*s.u], order=1, mode='nearest') - .5*dt*s.u]
        for k in s.f: s.f[k] = np.clip(map_coordinates(s.f[k], c2, order=3, mode='constant'), 0, 1.6)
        u = map_coordinates(s.u, c, order=1, mode='nearest'); s.v = map_coordinates(s.v, c, order=1, mode='nearest'); s.u = u

def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def edge_mask(n, w=.08):
    y = np.linspace(0, 1, n); m = smooth(0, w, y) * smooth(0, w, 1 - y); return np.outer(m, m)

def burst(seed, n=384, frames=16, steps=6, up=.0):
    """A fireball that opens, curls, tears and breaks into scraps."""
    s = Fluid(n, seed); c = n / 2
    r = np.hypot(s.X - c, s.Y - c) / n; th = np.arctan2(s.Y - c, s.X - c)
    nz = noise(n, n / 5, s.rng)
    lobes = sum(np.cos(k * th + s.rng.uniform(0, 6.28)) * a for k, a in ((3, .02), (5, .022), (8, .018), (13, .012)))
    s.f['h'] = smooth(.02, -.02, r - .085 - lobes * .7 - nz * .012) * 1.25
    push = 9.0 * np.exp(-(r / .13) ** 2) * (1 + .6 * nz) * (1 + 14 * lobes)
    s.u += push * np.cos(th); s.v += push * np.sin(th)
    s.u += 1.6 * noise(n, n / 7, s.rng); s.v += 1.6 * noise(n, n / 7, s.rng)
    er = noise(n, n / 12, s.rng, 4); out = []
    for f in range(frames):
        for i in range(steps):
            t = (f + i / steps) / frames
            div = .115 * np.exp(-t * 7) * smooth(.2, .7, s.f['h'])
            s.v -= up * s.f['h']
            s.confine(.22); s.project(div); s.u *= .985; s.v *= .985; s.advect(1.0)
            s.f['h'] -= .0035 + .009 * t
            s.f['h'] = np.clip(s.f['h'], 0, 2)
        t = f / (frames - 1)
        h = s.f['h'] * (1.05 - .15 * t) - np.clip(er * .5 + .4, 0, 2) * .42 * smooth(.25, 1, t) 
        out.append(np.clip(h, 0, 1) * edge_mask(n))
    return out

def lick(seed, n=384, frames=16, steps=6):
    """One flame tongue: rises from the ground, curls over and breaks off."""
    s = Fluid(n, seed); s.f['h'] = np.zeros((n, n)); c = n / 2; out = []
    er = noise(n, n / 10, s.rng, 4); ph = s.rng.uniform(0, 6.28)
    for f in range(frames):
        for i in range(steps):
            t = (f + i / steps) / frames
            on = smooth(.62, .3, t)
            w = .15 * on + .03
            x = (s.X - c) / n - .03 * np.sin(t * 9 + ph); y = (s.Y - n * .93) / n
            src = np.exp(-(x / w) ** 4 - (y / .05) ** 2) * on
            s.f['h'] = np.maximum(s.f['h'], src * (1.15 + .25 * np.sin(x * 60 + t * 20 + ph)))
            s.v -= .30 * s.f['h']; s.u += .05 * np.sin(s.Y / n * 11 + t * 8 + ph) * s.f['h']
            s.confine(.26); s.project(); s.u *= .985; s.v *= .985; s.advect(1.0)
            s.f['h'] = np.clip(s.f['h'] - .0055 - .008 * t, 0, 2)
        t = f / (frames - 1)
        h = s.f['h'] * 1.05 - np.clip(er * .5 + .4, 0, 2) * .3 * smooth(.45, 1, t)
        out.append(np.clip(h, 0, 1) * edge_mask(n, .05) if False else np.clip(h, 0, 1) * np.outer(smooth(0, .06, np.linspace(0, 1, n)), smooth(0, .08, np.linspace(0, 1, n)) * smooth(0, .08, 1 - np.linspace(0, 1, n))))
    return out

def fire(seed, n=384, frames=16, steps=5, width=.27, warm=60):
    """A steady fire that loops: the end is mixed into the start before the edge is cut."""
    s = Fluid(n, seed); s.f['h'] = np.zeros((n, n)); c = n / 2; raw = []; tot = frames + frames // 2
    k = s.rng.uniform(0, 6.28, 6)
    for f in range(warm // steps + tot):
        for i in range(steps):
            q = (f * steps + i)
            x = (s.X - c) / n; y = (s.Y - n * .92) / n
            src = np.exp(-(x / width) ** 6 - (y / .045) ** 2) * (.75 + .5 * np.sin(x * 26 + q * .11 + k[0]) * np.sin(x * 41 - q * .16 + k[1]))
            s.f['h'] = np.maximum(s.f['h'], src * 1.25)
            s.v -= .24 * s.f['h']; s.u -= .028 * x * 6 * s.f['h']
            s.confine(.28); s.project(); s.u *= .98; s.v *= .98; s.advect(1.0)
            s.f['h'] = np.clip(s.f['h'] - .0115, 0, 2)
        if f >= warm // steps: raw.append(s.f['h'].copy())
    o = frames // 2; out = []
    for f in range(frames):
        h = raw[f + o]
        if f >= frames - o:
            a = (f - (frames - o) + 1) / (o + 1); h = h * (1 - a) + raw[f - (frames - o)] * a
        e = np.linspace(0, 1, n)
        out.append(np.clip(h * 1.05, 0, 1) * np.outer(smooth(0, .06, e), smooth(0, .08, e) * smooth(0, .08, 1 - e)))
    return out

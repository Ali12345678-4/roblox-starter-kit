import numpy as np
# Heat to colour. The dark rim comes first, so every flame carries its own outline.
STOPS = [(0,(10,3,22),0),(.045,(10,3,22),0),(.10,(12,4,26),235),(.17,(26,7,58),255),(.21,(58,12,122),255),(.36,(92,20,190),255),(.42,(138,34,240),255),(.56,(172,48,255),255),(.62,(222,84,255),255),(.76,(240,140,255),255),(.82,(252,214,255),255),(1,(255,246,255),255)]
def lut():
    x = np.linspace(0,1,256); return np.stack([np.interp(x,[s[0] for s in STOPS],[(*s[1],s[2])[c] for s in STOPS]) for c in range(4)],1).astype(np.uint8)
def colour(h): return lut()[np.clip(h*255,0,255).astype(int)]

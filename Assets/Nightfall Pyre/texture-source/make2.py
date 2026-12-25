import sys, numpy as np, cv2
from multiprocessing import Pool
from sim2 import *; from make import sheet, preview
def job(n):
    if n=="burst": S=sheet(burst(3))
    if n=="burst2": S=sheet(burst(12))
    if n=="tongue": S=sheet(tongue(4)+lick(5))
    if n=="front": S=np.vstack([cv2.resize(f,(1024,128),interpolation=cv2.INTER_AREA) for f in front(8)])
    if n=="flow": S=flow(2)
    np.save(n+".npy",S.astype(np.float32)); preview(S,n+".png",.5 if n!="flow" else 1)
if __name__=="__main__":
    with Pool(5) as p: p.map(job,sys.argv[1:] or ["burst","burst2","tongue","front","flow"],chunksize=1)
    import cv2; cv2.imwrite("all.jpg",np.vstack([np.hstack([cv2.imread(f+".png") for f in r]) for r in (("burst","burst2","tongue"),)])); cv2.imwrite("all2.jpg",np.hstack([cv2.imread(f+".png") for f in ("front","flow")]))

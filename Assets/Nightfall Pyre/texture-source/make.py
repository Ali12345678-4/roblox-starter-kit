import sys, numpy as np, cv2
from sim import *; from palette import colour
def sheet(frames, cols=4, size=256):
    rows=-(-len(frames)//cols); S=np.zeros((rows*size,cols*size))
    for i,f in enumerate(frames): S[i//cols*size:(i//cols+1)*size, i%cols*size:(i%cols+1)*size]=cv2.resize(f,(size,size),interpolation=cv2.INTER_AREA)
    return S
def preview(S, name, scale=.5):
    c=colour(S).astype(float); a=c[...,3:]/255
    bg=np.array([70,74,90.]); img=c[...,:3]*a+bg*(1-a)
    cv2.imwrite(name, cv2.resize(img[...,::-1],None,fx=scale,fy=scale,interpolation=cv2.INTER_AREA))
if __name__=="__main__":
    for name,fn,seed in (("burst",burst,3),("lick",lick,5),("fire",fire,7)):
        if len(sys.argv)>1 and name not in sys.argv[1:]: continue
        S=sheet(fn(seed)); np.save(f"{name}.npy",S.astype(np.float32)); preview(S,f"{name}.png")

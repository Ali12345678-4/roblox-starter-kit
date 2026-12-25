
from make3 import *
def g(k): S=sheet(tongue2(k)); preview(S,f"t{k}.png",.5); return k
if __name__=="__main__":
    with Pool(4) as p: p.map(g,[11,2,3,4])
    cv2.imwrite("all.jpg",np.vstack([cv2.imread(f"t{k}.png") for k in (11,2,3,4)]))

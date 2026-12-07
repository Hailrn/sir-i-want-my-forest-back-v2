from PIL import Image
import numpy as np
for p in ["assets/Ibu/Portrait.png","assets/Rasman/Portrait.png","assets/Disa/Dialog-Portrait.png"]:
    a=np.array(Image.open(p).convert("RGBA"))[:,:,3]
    print("====",p,a.shape)
    for axis,name in [(0,"rows"),(1,"cols")]:
        occ=(a>16).sum(axis=axis)
        start=None; runs=[]
        for i,v in enumerate(occ):
            if v==0:
                if start is None: start=i
            else:
                if start is not None:
                    if i-start>=5: runs.append((start,i-1))
                    start=None
        if start is not None and len(occ)-start>=5: runs.append((start,len(occ)-1))
        print(" ",name,"empty runs>=5:",runs)

from PIL import Image
import numpy as np
for p in ["assets/Ibu/Portrait.png","assets/Rasman/Portrait.png","assets/Disa/Dialog-Portrait.png"]:
    im=Image.open(p).convert("RGBA")
    a=np.array(im)
    alpha=a[:,:,3]
    ys,xs=np.nonzero(alpha>16)
    print(p, im.size, "nonempty bbox", (xs.min(),ys.min(),xs.max(),ys.max()))
    # column/row occupancy to spot sheet splits
    col=(alpha>16).sum(axis=0)
    row=(alpha>16).sum(axis=1)
    empty_cols=[i for i,v in enumerate(col) if v==0]
    # summarize contiguous empty column runs wider than 8
    runs=[]; start=None
    for i in range(len(col)):
        if col[i]==0:
            if start is None: start=i
        else:
            if start is not None:
                if i-start>=8: runs.append((start,i-1))
                start=None
    if start is not None and len(col)-start>=8: runs.append((start,len(col)-1))
    print("  wide empty column runs:", runs[:12])
    print("  alpha coverage %.1f%%"%(100*(alpha>16).mean()))

from PIL import Image
import numpy as np
from PIL.PngImagePlugin import PngImageFile
specs = {
 "Ibu": ("assets/Ibu/Portrait.png",(41,22,583,1222),(653,22,1203,1222)),
 "Rasman": ("assets/Rasman/Portrait.png",(249,14,683,1024),(860,14,1291,1024)),
 "Disa": ("assets/Disa/Dialog-Portrait.png",(30,0,747,1556),(902,0,1620,1556)),
}
for name,(p,l,r) in specs.items():
    im=Image.open(p)
    print("====",name)
    print("  info keys", list(im.info.keys()))
    for k,v in im.info.items():
        if isinstance(v,(str,bytes)) and k not in ("icc_profile",):
            print("   ",k,":",str(v)[:300])
    a=np.array(im.convert("RGBA").crop(l).resize((400,400))).astype(int)
    b=np.array(im.convert("RGBA").crop(r).resize((400,400))).astype(int)
    d=np.abs(a-b).sum(axis=2)
    ys,xs=np.nonzero(d>120)
    print("  diff>120 bbox", (xs.min(),ys.min(),xs.max(),ys.max()) if len(xs) else None, "pixels",len(xs))
    # grid 10x10 diff energy
    g=d.reshape(10,40,10,40).mean(axis=(1,3))
    print("  grid diff (rows top->bottom):")
    for row in g:
        print("   ", " ".join(f"{int(v):4d}" for v in row))

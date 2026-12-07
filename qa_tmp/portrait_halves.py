from PIL import Image, ImageChops
import numpy as np
specs = {
 "Ibu": ("assets/Ibu/Portrait.png",(41,22,583,1222),(653,22,1203,1222)),
 "Rasman": ("assets/Rasman/Portrait.png",(249,14,683,1024),(860,14,1291,1024)),
 "Disa": ("assets/Disa/Dialog-Portrait.png",(30,0,747,1556),(902,0,1620,1556)),
}
for name,(p,l,r) in specs.items():
    im=Image.open(p).convert("RGBA")
    a=im.crop(l); b=im.crop(r)
    print(name, "left", a.size, "right", b.size)
    # resize to common and diff
    w=min(a.width,b.width); h=min(a.height,b.height)
    a2=a.resize((w,h)); b2=b.resize((w,h))
    aa=np.array(a2).astype(int); bb=np.array(b2).astype(int)
    diff=np.abs(aa-bb).mean()
    print("  mean abs diff (raw):", round(float(diff),2))
    # foreground color mean each half
    for side,img in [("left",a),("right",b)]:
        arr=np.array(img)
        m=arr[:,:,3]>128
        if m.sum():
            print("  %s fg mean rgb"%side, tuple(int(v) for v in arr[m][:,:3].mean(axis=0)), "coverage %.1f%%"%(100*m.mean()))

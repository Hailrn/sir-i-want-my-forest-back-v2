from PIL import Image
import numpy as np
sheet=Image.open("assets/Disa/Dialog-Portrait.png").convert("RGBA")
cells={
 "TL":(0,30,712,747),"TR":(831,30,1539,747),
 "BL":(0,902,712,1620),"BR":(831,902,1539,1620),
}
def fg_crop(im):
    a=np.array(im)[:,:,3]
    ys,xs=np.nonzero(a>16)
    return im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
def norm(im,size=(200,240)):
    return fg_crop(im).convert("RGBA").resize(size,Image.LANCZOS)
known={n:norm(Image.open(f"assets/Disa/portrait_{n}.png").convert("RGBA")) for n in ["flat","happy","angy","confuse"]}
print("known sizes:", {k:Image.open(f"assets/Disa/portrait_{k}.png").size for k in ["flat","happy","angy","confuse"]})
for cn,box in cells.items():
    c=norm(sheet.crop(box))
    print("==== cell",cn,"bbox raw", fg_crop(sheet.crop(box)).size)
    scores=[]
    ca=np.array(c).astype(int)
    for kn,kimg in known.items():
        ka=np.array(kimg).astype(int)
        d=np.abs(ca-ka).mean()
        scores.append((d,kn))
    for d,kn in sorted(scores):
        print("   %-8s %.2f"%(kn,d))

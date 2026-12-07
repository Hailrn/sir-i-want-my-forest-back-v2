from PIL import Image
import numpy as np
chars=" .:-=+*#%@"
def ascii_img(im, w=64):
    h=max(1,int(w*im.height/im.width*0.5))
    small=im.convert("RGBA").resize((w,h))
    a=np.array(small).astype(float)
    lum=(0.299*a[:,:,0]+0.587*a[:,:,1]+0.114*a[:,:,2])
    alpha=a[:,:,3]/255.0
    lum=lum*alpha + 255*(1-alpha)
    out=[]
    for row in lum:
        out.append("".join(chars[min(len(chars)-1,int((255-v)/256*len(chars)))] for v in row))
    return "\n".join(out)
specs = {
 "Ibu": ("assets/Ibu/Portrait.png",(41,22,583,1222),(653,22,1203,1222)),
 "Rasman": ("assets/Rasman/Portrait.png",(249,14,683,1024),(860,14,1291,1024)),
}
for name,(p,l,r) in specs.items():
    im=Image.open(p).convert("RGBA")
    for side,box in [("LEFT",l),("RIGHT",r)]:
        print("="*30,name,side,"="*30)
        print(ascii_img(im.crop(box),72))

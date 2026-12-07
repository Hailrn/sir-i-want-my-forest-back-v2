from PIL import Image
im=Image.open("docs/logs/53_level1_night_spawn.png").convert("RGB")
c=im.crop((520,240,760,500))
c.save("docs/logs/53_center_crop.png")
px=c.load(); w,h=c.size
# find brightest clusters
pts=[]
for y in range(h):
    for x in range(w):
        r,g,b=px[x,y]
        lum=0.299*r+0.587*g+0.114*b
        if lum>55:
            pts.append((x+520,y+240,r,g,b,round(lum)))
print("bright pts in center:",len(pts))
from collections import Counter
col=Counter((p[2]//16,p[3]//16,p[4]//16) for p in pts)
print("color buckets:",col.most_common(8))
if pts:
    xs=[p[0] for p in pts]; ys=[p[1] for p in pts]
    print("bbox",min(xs),min(ys),max(xs),max(ys))
    # rows
    rows=Counter(p[1] for p in pts)
    print("top rows:",rows.most_common(8))
# also compare with 54 center
im2=Image.open("docs/logs/54_level1_night_enemy.png").convert("RGB")
c2=im2.crop((520,240,760,500)); c2.save("docs/logs/54_center_crop.png")
px2=c2.load()
pts2=[]
for y in range(260):
    for x in range(240):
        r,g,b=px2[x,y]
        if 0.299*r+0.587*g+0.114*b>55: pts2.append((x+520,y+240))
if pts2:
    xs=[p[0] for p in pts2]; ys=[p[1] for p in pts2]
    print("shot54 bright bbox",min(xs),min(ys),max(xs),max(ys),"count",len(pts2))

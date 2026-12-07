from PIL import Image
im=Image.open("docs/logs/56_level1_player_isolated.png").convert("RGB")
print("bg", im.getpixel((10,10)))
# expected sprite rect
x0,x1=640-15,640+15
y0,y1=343-20,343+20
px=[]
for y in range(y0,y1+1):
    for x in range(x0,x1+1):
        px.append(im.getpixel((x,y)))
n=len(px)
print("crop31x41 mean", tuple(round(sum(p[i] for p in px)/n,1) for i in range(3)))
# row means
for y in range(y0,y1+1,4):
    row=[im.getpixel((x,y)) for x in range(x0,x1+1)]
    print(y, tuple(round(sum(p[i] for p in row)/len(row),1) for i in range(3)))
# Find bounding box of pixels differing from bg (10,10)
bg=im.getpixel((10,10))
pts=[]
for y in range(200,520):
    for x in range(520,760):
        p=im.getpixel((x,y))
        if sum(abs(p[i]-bg[i]) for i in range(3))>30:
            pts.append((x,y))
print("diff bg count",len(pts))
if pts:
    xs=[p[0] for p in pts]; ys=[p[1] for p in pts]
    print("bbox",min(xs),min(ys),max(xs),max(ys))

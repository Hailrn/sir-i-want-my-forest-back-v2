from PIL import Image
im=Image.open("docs/logs/53_level1_night_spawn.png").convert("RGB")
def stat(x0,y0,x1,y1,label):
    px=[im.getpixel((x,y)) for y in range(y0,y1) for x in range(x0,x1)]
    n=len(px)
    m=tuple(round(sum(p[i] for p in px)/n,1) for i in range(3))
    mx=max(px,key=lambda p:sum(p))
    print(label,m,"max",mx)
stat(626,323,655,362,"sprite rect")
stat(600,323,629,362,"left of sprite")
stat(655,323,684,362,"right of sprite")
stat(626,280,655,319,"above sprite")
stat(626,365,655,404,"below sprite")
# print a coarse ascii luminance of 60x70 around center
for y in range(310,400,3):
    line=""
    for x in range(600,685,2):
        p=im.getpixel((x,y))
        l=0.299*p[0]+0.587*p[1]+0.114*p[2]
        line += " " if l<20 else ("." if l<40 else ("-" if l<70 else ("+" if l<100 else ("*" if l<140 else "#"))))
    print(f"{y}: {line}")

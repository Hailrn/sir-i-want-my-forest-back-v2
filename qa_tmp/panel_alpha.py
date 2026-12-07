from PIL import Image
im=Image.open("assets/HUD/Box dialog2.png").convert("RGBA")
w,h=im.size
a=im.getchannel("A")
# coarse alpha map 60x16
cols,rows=80,20
for r in range(rows):
    line=""
    for c in range(cols):
        x0=int(c*w/cols); x1=int((c+1)*w/cols); y0=int(r*h/rows); y1=int((r+1)*h/rows)
        box=a.crop((x0,y0,x1,y1))
        mn=min(box.getdata()); mx=max(box.getdata())
        line += "#" if mn>200 else ("+" if mx>50 else ("." if mx==0 else "o"))
    print(line)

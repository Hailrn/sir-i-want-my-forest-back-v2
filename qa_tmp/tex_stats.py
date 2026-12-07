from PIL import Image
for p in ["assets/Disa/Idle-fixed.png","assets/Disa/Movements-fixed.png","assets/Disa/Working.png"]:
    im=Image.open(p).convert("RGBA")
    px=[q for q in im.getdata() if q[3]>128]
    n=len(px)
    if not n:
        print(p,"empty"); continue
    r=sum(q[0] for q in px)/n; g=sum(q[1] for q in px)/n; b=sum(q[2] for q in px)/n
    print(f"{p} size={im.size} opaque={n} mean=({r:.0f},{g:.0f},{b:.0f})")

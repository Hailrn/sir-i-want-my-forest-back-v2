from PIL import Image
for name in ["docs/logs/53_level1_night_spawn.png","docs/logs/60_level1_night_flashlight_on.png"]:
    im=Image.open(name).convert("RGB")
    n=im.width*im.height
    px=im.getdata()
    lum=sum(0.299*r+0.587*g+0.114*b for r,g,b in px)/n
    center=[im.getpixel((x,y)) for y in range(323,362) for x in range(626,655)]
    cm=tuple(round(sum(p[i] for p in center)/len(center),1) for i in range(3))
    print(name, "mean_lum=%.1f"%lum, "center_mean=",cm, "max_center=",max(max(p) for p in center))

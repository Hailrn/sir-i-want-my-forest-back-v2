from PIL import Image
import colorsys, collections
for name in ["docs/logs/52_level1_env.png","docs/logs/53_level1_night_spawn.png","docs/logs/54_level1_night_enemy.png","docs/logs/55_level1_night_bush.png"]:
    im=Image.open(name).convert("RGB")
    w,h=im.size
    px=list(im.getdata())
    n=len(px)
    mr=sum(p[0] for p in px)/n; mg=sum(p[1] for p in px)/n; mb=sum(p[2] for p in px)/n
    # brightness percentiles
    lum=sorted((0.299*p[0]+0.587*p[1]+0.114*p[2]) for p in px)
    print(f"{name} size={w}x{h} mean=({mr:.1f},{mg:.1f},{mb:.1f}) lum p10={lum[n//10]:.0f} p50={lum[n//2]:.0f} p90={lum[n*9//10]:.0f}")
    # center 200x260 region colors (player likely around center bottom)
    crop=im.crop((w//2-100,h//2-100,w//2+100,h//2+160))
    cc=collections.Counter(crop.getdata())
    print("  center top colors:", cc.most_common(5))
    # warm bright pixels (flashlight/lamps): r>200,g>180,b<170
    warm=sum(1 for p in px if p[0]>200 and p[1]>170 and p[2]<170)
    print("  warm pixels:", warm)

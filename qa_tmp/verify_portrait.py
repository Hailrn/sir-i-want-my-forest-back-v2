from PIL import Image, ImageChops
keys=["flat","happy","angry","confused"]
for k in keys:
    on=Image.open(f"qa_tmp/shot_{k}_on.png").convert("RGBA")
    off=Image.open(f"qa_tmp/shot_{k}_off.png").convert("RGBA")
    diff=ImageChops.difference(on,off).convert("L")
    # threshold to ignore anti-aliasing noise
    mask=diff.point(lambda v: 255 if v>8 else 0)
    bbox=mask.getbbox()
    # count opaque-ish portrait pixels: compare on alpha? instead use diff bbox
    print(k, "size", on.size, "diff bbox", bbox)
# frame coords from probe
print("frame: x 68..261, y 478..641; panel x 24..1256 y 448..704")
# alpha map of panel texture inner wood for margins
im=Image.open("assets/HUD/Box dialog2.png").convert("RGBA")
a=im.getchannel("A"); print("panel tex size", im.size, "alpha bbox", a.getbbox())

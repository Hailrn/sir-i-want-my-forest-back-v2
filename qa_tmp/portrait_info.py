from PIL import Image
for p in ["assets/Ibu/Portrait.png","assets/Rasman/Portrait.png","assets/Disa/Dialog-Portrait.png"]:
    im=Image.open(p)
    print(p, im.size, im.mode)
    if im.mode=="RGBA":
        a=im.getchannel("A")
        bbox=a.getbbox()
        print("  alpha bbox",bbox)

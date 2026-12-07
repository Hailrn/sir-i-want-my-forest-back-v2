from PIL import Image
for p in ["assets/Disa/portrait_flat.png","assets/Disa/portrait_happy.png","assets/Disa/portrait_angy.png","assets/Disa/portrait_confuse.png","assets/HUD/Box dialog2.png","assets/Rasman/Portrait.png","assets/Disa/Dialog-Portrait.png"]:
    im=Image.open(p)
    print(p, im.size, im.mode, "alpha_bbox=", im.getchannel("A").getbbox() if "A" in im.getbands() else None)

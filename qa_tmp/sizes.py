from PIL import Image
for p in ["assets/Plants/Pohon kering.png","assets/Plants/Tunas Sawit.png","assets/Plants/Pohon.png","assets/buildings/Bush.png","assets/buildings/TiangListrik.png","assets/buildings/ParkLamp.png","assets/buildings/Bangku1.png","assets/buildings/Bangku2.png","assets/buildings/Campfire1.png","assets/buildings/Campfire2.png","assets/buildings/Campfire3.png"]:
    im=Image.open(p); print(p, im.size)

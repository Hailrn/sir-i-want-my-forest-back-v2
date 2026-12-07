from PIL import Image
import numpy as np, cv2
specs = {
 "Ibu": ("assets/Ibu/Portrait.png",(41,22,583,1222),(653,22,1203,1222)),
 "Rasman": ("assets/Rasman/Portrait.png",(249,14,683,1024),(860,14,1291,1024)),
}
cascade=cv2.CascadeClassifier(cv2.data.haarcascades+"haarcascade_frontalface_default.xml")
for name,(p,l,r) in specs.items():
    im=Image.open(p).convert("RGBA")
    for side,box in [("L",l),("R",r)]:
        crop=im.crop(box)
        bg=Image.new("RGBA",crop.size,(255,255,255,255)); bg.alpha_composite(crop)
        arr=np.array(bg.convert("RGB"))[:,:,::-1]
        gray=cv2.cvtColor(arr,cv2.COLOR_BGR2GRAY)
        faces=cascade.detectMultiScale(gray,1.1,5,minSize=(60,60))
        print(name,side,crop.size,"faces",[tuple(int(v) for v in f) for f in faces])
        # save face crop
        if len(faces):
            x,y,w,h=max(faces,key=lambda f:f[2]*f[3])
            face=crop.crop((max(0,x-20),max(0,y-40),min(crop.width,x+w+20),min(crop.height,y+h+40)))
            face.save(f"qa_tmp/face_{name}_{side}.png")

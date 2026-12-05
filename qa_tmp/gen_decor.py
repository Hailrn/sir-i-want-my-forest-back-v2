import re, base64, struct, math, sys
txt = open('scenes/maps/village_map.tscn').read()
s = re.search(r'tile_map_data = PackedByteArray\("([^"]+)"\)', txt).group(1)
b = base64.b64decode(s + "=" * (-len(s) % 4))
cells={}; i=2
while i+12<=len(b):
    x,y,src,ax,ay,alt=struct.unpack_from('<hhHHHH', b, i)
    cells[(x,y)]=(src,ax,ay); i+=12
def cls(c):
    if c is None: return '.'
    if c[0]==9: return '#' if (c[1],c[2])==(1,0) else 'G'
    return 'P' if (c[1],c[2])==(1,2) else 'T'
def world(x,y): return ((x-y)*32, (x+y)*16)
def margin_ok(t):
    return cls(cells.get(t))==chr(35)
def _unused(t):
    x,y=t
    return all(cls(cells.get((x+dx,y+dy)))=='#' for dx in (-1,0,1) for dy in (-1,0,1))
grass=[t for t in cells if cls(cells[t])=='#']
houses={'House':(-64,-43),'House7':(161,73),'House9':(386,-39),'House10':(550,44),'House8':(325,154),'House5':(-290,40),'House6':(-418,104),'House2':(-255,-138),'House3':(-36,-250),'House4':(161,-154)}
def near_house(wx,wy,rad):
    for (hx,hy) in houses.values():
        if (wx-hx)**2+(wy-hy)**2 < rad*rad: return True
    return False
occupied=[]
def place(wx,wy,house_clear=0,sep=70,label=""):
    best=None;bd=1e18
    for t in grass:
        if not margin_ok(t): continue
        w=world(*t)
        if house_clear and near_house(w[0],w[1],house_clear): continue
        if any((w[0]-ox)**2+(w[1]-oy)**2 < sep*sep for ox,oy in occupied): continue
        d=(w[0]-wx)**2+(w[1]-wy)**2
        if d<bd: bd=d;best=w
    if best is None:
        print("  !! cannot place", label, (wx,wy), file=sys.stderr); return None
    if int(bd)>1: print("  ~ moved %s %s -> %s"%(label,(wx,wy),(int(best[0]),int(best[1]))), file=sys.stderr)
    occupied.append((int(best[0]),int(best[1])))
    return (int(best[0]),int(best[1]))

# priority: props, lamps, bushes, then trees
props_def=[('Hay','Hay1',288,208),('Barrel','Barrel1',320,192),('Crate','Crate1',384,192),
           ('Hay','Hay2',-384,256),('Barrel','Barrel2',-256,160),('Crate','Crate2',-256,192),
           ('Mailbox','MailA',-256,-32),('Mailbox','MailB',384,64),
           ('Scarecrow','Scare1',-480,288),('Campfire','Fire',-64,96),
           ('Chair','Chair1',-96,80),('Chair','Chair2',-32,96)]
props=[]
for t,n,wx,wy in props_def:
    p=place(wx,wy, 95, 66, n)
    if p: props.append((t,n,p[0],p[1]))
lamps_def=[(-96,-144),(224,-112),(512,-64),(128,-96),(416,-48),(-64,128),(-256,224),(-416,272),(288,240)]
lamps=[]
for (wx,wy) in lamps_def:
    p=place(wx,wy, 90, 80, "lamp%s"%((wx,wy),))
    if p: lamps.append(p)
bush_def=[(256,-256,1),(-192,-96,0),(480,-160,1),(608,-208,0),(160,208,1),(-160,240,0),(32,80,1),(-128,-192,0)]
bushes=[]
for wx,wy,v in bush_def:
    p=place(wx,wy, 100, 80, "bush%s"%((wx,wy),))
    if p: bushes.append((p[0],p[1],v))
# trees along border
border=[(x,y) for (x,y) in grass if any((x+dx,y+dy) not in cells for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)))]
cx,cy=16,-40
border.sort(key=lambda p: math.atan2(world(*p)[1]-cy, world(*p)[0]-cx))
tvars=[1,1,2,1,4,1,3,1]
trees=[];vi=0
for (x,y) in [border[k] for k in range(0,len(border),4)]:
    wx,wy=world(x,y)
    if -790<=wx<=-290 and -180<=wy<=110: continue
    if near_house(wx,wy,140): continue
    trees.append((int(wx),int(wy),tvars[vi%len(tvars)]));vi+=1
    occupied.append((int(wx),int(wy)))

def emit(name,parent,res,extra=''):
    print('[node name="%s" parent="%s" instance=ExtResource("%s")]'%(name,parent,res))
    if extra: print(extra.rstrip('\n'))
    print()
print('[node name="Decor" type="Node" parent="."]')
print()
print('[node name="Trees" type="Node" parent="Decor"]')
print()
for i,(wx,wy,v) in enumerate(trees,1):
    emit('Tree%d'%i,'Decor/Trees','11_tree','position = Vector2(%d, %d)\nvariant = %d'%(wx,wy,v))
print('[node name="Bushes" type="Node" parent="Decor"]')
print()
for i,(wx,wy,v) in enumerate(bushes,1):
    emit('Bush%d'%i,'Decor/Bushes','6_y2rfq','position = Vector2(%d, %d)\nvariant = %d'%(wx,wy,v))
print('[node name="Lamps" type="Node" parent="Decor"]')
print()
for i,(wx,wy) in enumerate(lamps,1):
    emit('Lamp%d'%i,'Decor/Lamps','12_lamp','position = Vector2(%d, %d)'%(wx,wy))
print('[node name="Props" type="Node" parent="Decor"]')
print()
resmap={'Hay':'13_hay','Barrel':'14_barrel','Crate':'15_crate','Mailbox':'16_mailbox','Scarecrow':'17_scarecrow','Campfire':'18_campfire','Chair':'19_chair'}
for (t,n,wx,wy) in props:
    emit(n,'Decor/Props',resmap[t],'position = Vector2(%d, %d)'%(wx,wy))
print("=== STATS trees=%d bushes=%d lamps=%d props=%d"%(len(trees),len(bushes),len(lamps),len(props)), file=sys.stderr)
print("props",props, file=sys.stderr)
print("lamps",lamps, file=sys.stderr)
print("bushes",bushes, file=sys.stderr)

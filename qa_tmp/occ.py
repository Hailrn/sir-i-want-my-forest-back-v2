import re
from pathlib import Path
text = Path("scenes/maps/LEVEL_1.tscn").read_text(encoding="utf-8")
blocks = re.split(r"(?m)(?=^\[)", text)
inst = {}
for b in blocks:
    h = b.split("\n",1)[0]
    m = re.search(r'instance=ExtResource\("([^"]+)"\)', h)
    if m: inst[re.search(r'name="([^"]+)"',h).group(1)] = m.group(1)
ext = {}
for m in re.finditer(r'\[ext_resource type="([^"]+)"[^\]]*path="([^"]+)"[^\]]*id="([^"]+)"', text):
    ext[m.group(3)] = m.group(2)
# widths/height and feet offset per instance type
spec = {
 '90_dry_tree': (150,250),
 '91_bush_forest': (250,250),
 '92_palm_oil': (150,250),
 '93_power_pole': (150,250),
 '94_park_lamp': (150,250),
 '95_bench_1': (250,250),
 '96_bench_2': (250,250),
 '97_campfire_anim': (250,250),
 '2_v4pgp': (138,213),
}
boxes=[]
for b in blocks:
    h=b.split("\n",1)[0]
    if not h.startswith("[node ") or 'parent="."' not in h: continue
    name=re.search(r'name="([^"]+)"',h).group(1)
    typ=None
    if 'instance=ExtResource' in h:
        typ=inst.get(name)
    elif 'type="Sprite2D"' in h or 'type="AnimatedSprite2D"' in h:
        typ='rawsprite'
    if typ not in spec and typ!='rawsprite': continue
    posm=re.search(r'(?m)^position = Vector2\(([^,]+), ([^)]+)\)',b)
    pos=(float(posm.group(1)),float(posm.group(2))) if posm else (0,0)
    sm=re.search(r'(?m)^scale = Vector2\(([^,]+), ([^)]+)\)',b)
    sc=(float(sm.group(1)),float(sm.group(2))) if sm else (1,1)
    if typ=='rawsprite':
        w,h2=150,250
        # textured raw sprites remaining mostly empty; skip
        continue
    w,h2=spec[typ]
    # visual centered x, bottom at pos.y (approx); pole/lamp sprites shifted +13
    x0=pos[0]-w*sc[0]/2; x1=pos[0]+w*sc[0]/2
    y0=pos[1]-h2*sc[1]; y1=pos[1]
    boxes.append((x0,y0,x1,y1,name))
# grid
gx0,gy0,gx1,gy1=-660,-320,690,390
cols,rows=70,45
grid=[[' ']*cols for _ in range(rows)]
for x0,y0,x1,y1,name in boxes:
    c0=max(0,int((x0-gx0)/(gx1-gx0)*cols)); c1=min(cols-1,int((x1-gx0)/(gx1-gx0)*cols))
    r0=max(0,int((y0-gy0)/(gy1-gy0)*rows)); r1=min(rows-1,int((y1-gy0)/(gy1-gy0)*rows))
    for r in range(r0,r1+1):
        for c in range(c0,c1+1):
            grid[r][c]='#'
# ground diamond? use only occupied
print("visual occupancy (x -660..690, y -320..390), each cell ~19.3x15.8")
for r,row in enumerate(grid):
    print("".join(row))
# find largest empty boxes by scanning 5x3 windows (approx 96x47 px)
best=[]
for r in range(rows-2):
    for c in range(cols-4):
        ok=True
        for rr in range(r,r+3):
            for cc in range(c,c+5):
                if grid[rr][cc]!=' ': ok=False; break
            if not ok: break
        if ok:
            cx=gx0+(c+2.5)/cols*(gx1-gx0); cy=gy0+(r+1.5)/rows*(gy1-gy0)
            best.append((cx,cy,c,r))
print("empty 5x3 window candidates:")
for b in best[:80]: print("  world=(%.0f,%.0f)"%b[:2])

import re
from pathlib import Path
text=Path("scenes/maps/LEVEL_1.tscn").read_text(encoding="utf-8")
blocks=re.split(r"(?m)(?=^\[)",text)
want={"92_palm_oil","91_bush_forest","94_park_lamp","97_campfire_anim","95_bench_1","96_bench_2","93_power_pole","90_dry_tree"}
rows=[]
for b in blocks:
    h=b.split("\n",1)[0]
    m=re.search(r'instance=ExtResource\("([^"]+)"\)',h)
    if not m or m.group(1) not in want: continue
    name=re.search(r'name="([^"]+)"',h).group(1)
    if 'parent="."' not in h: name=h.split('parent="')[1].split('"')[0]+"/"+name
    pm=re.search(r'(?m)^position = Vector2\(([^,]+), ([^)]+)\)',b)
    pos="(0,0)" if not pm else f"({float(pm.group(1)):.0f},{float(pm.group(2)):.0f})"
    sm=re.search(r'(?m)^scale = Vector2\(([^,]+), ([^)]+)\)',b)
    sc="" if not sm else f" scale=({float(sm.group(1)):.2f},{float(sm.group(2)):.2f})"
    rows.append((m.group(1),name,pos,sc))
for r in sorted(rows): print("%-14s %-18s %-12s%s"%r)

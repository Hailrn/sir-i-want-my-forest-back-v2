import re
from pathlib import Path
t=Path("scenes/maps/LEVEL_1.tscn").read_text(encoding="utf-8")
blocks=re.split(r"(?m)(?=^\[)",t)
for b in blocks:
    if b.startswith("[node name=") and "instance=" in b.split("\n")[0]:
        name=re.search(r'name="([^"]+)"',b).group(1)
        if name.startswith(("Bush","sawit","campfire","lamp","Bench","ParkLamp","Pohon","Tree")):
            pos=re.search(r"position = Vector2\(([^)]+)\)",b)
            zi=re.search(r"z_index = (-?\d+)",b)
            print(f"{name:16} pos={pos.group(1) if pos else '?':20} z={zi.group(1) if zi else '0'}")

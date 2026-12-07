import re
from pathlib import Path
text = Path("scenes/maps/LEVEL_1.tscn").read_text(encoding="utf-8")
blocks = re.split(r"(?m)(?=^\[)", text)
for b in blocks:
    h = b.split("\n", 1)[0]
    if not h.startswith("[node "):
        continue
    if 'parent="."' not in h:
        continue
    m = re.search(r'name="([^"]+)"', h)
    t = re.search(r'type="([^"]+)"', h)
    inst = re.search(r'instance=ExtResource\("([^"]+)"\)', h)
    pos = re.search(r'(?m)^position = Vector2\(([^)]+)\)', b)
    print(f"{m.group(1):20s} {t.group(1) if t else (inst.group(1) if inst else '?'):20s} {pos.group(1) if pos else ''}")

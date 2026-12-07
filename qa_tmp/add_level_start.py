import re
from pathlib import Path

p = Path("scenes/maps/LEVEL_1.tscn")
t = p.read_text(encoding="utf-8")
assert "level_1_setup.gd" not in t

# Add the script ext_resource after the last ext_resource line.
lines = t.splitlines(keepends=True)
last = -1
for i, l in enumerate(lines):
    if l.startswith("[ext_resource"):
        last = i
assert last >= 0
lines.insert(last + 1, '[ext_resource type="Script" path="res://scripts/level_1_setup.gd" id="104_level_start"]\n')
t = "".join(lines)

# Insert the bootstrap node before the first child node (TileMapLayer).
marker = '\n[node name="TileMapLayer"'
assert marker in t
node = '''
[node name="LevelStartSetup" type="Node" parent="."]
script = ExtResource("104_level_start")
'''
t = t.replace(marker, node + marker, 1)
p.write_text(t, encoding="utf-8")
print("inserted level start setup, bytes", len(t))

import re
from pathlib import Path
t=Path("scenes/maps/LEVEL_1.tscn").read_text(encoding="utf-8")
blocks=re.split(r"(?m)(?=^\[)",t)
for b in blocks:
    if b.startswith('[node name="sawit"'):
        print(b[:1200]); break
print("--- sawit7 ---")
for b in blocks:
    if b.startswith('[node name="sawit7"'):
        print(b[:1200]); break

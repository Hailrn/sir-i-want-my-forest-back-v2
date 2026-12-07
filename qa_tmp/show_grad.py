import re
from pathlib import Path
t=Path("scenes/characters/player.tscn").read_text(encoding="utf-8")
m=re.search(r'\[sub_resource type="GradientTexture2D" id="GradientTexture2D_flashlight"\].*?(?=\n\[)',t,re.S)
print(m.group(0))
m=re.search(r'\[sub_resource type="Gradient" id="Gradient_flashlight"\].*?(?=\n\[)',t,re.S)
print(m.group(0))

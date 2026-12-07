import re
from pathlib import Path

p = Path("scenes/maps/LEVEL_1.tscn")
t = p.read_text(encoding="utf-8")
assert '[node name="Player"' not in t, "already wired"

ext_new = '''[ext_resource type="PackedScene" path="res://scenes/characters/player.tscn" id="80_player"]
[ext_resource type="PackedScene" path="res://scenes/items/env_camera_spot.tscn" id="81_camera"]
[ext_resource type="PackedScene" path="res://scenes/items/env_evidence.tscn" id="82_evidence"]
[ext_resource type="PackedScene" path="res://scenes/enemies/enemy_patrol.tscn" id="83_enemy"]
[ext_resource type="PackedScene" path="res://scenes/hud/ui_hud.tscn" id="84_hud"]
[ext_resource type="PackedScene" path="res://scenes/hud/ui_forest_health_bar.tscn" id="85_forest"]
[ext_resource type="PackedScene" path="res://scenes/ui/ui_inventory.tscn" id="86_inventory"]
[ext_resource type="PackedScene" path="res://scenes/hud/ui_objectives.tscn" id="87_objectives"]
[ext_resource type="PackedScene" path="res://scenes/hud/ui_phase_overlay.tscn" id="88_phase"]
[ext_resource type="Script" path="res://scripts/level_objectives.gd" id="89_level_objectives"]
[ext_resource type="Script" path="res://scripts/interactable.gd" id="98_interactable"]
[ext_resource type="PackedScene" path="res://scenes/hud/ui_tutorial_hint.tscn" id="99_tutorial"]
[ext_resource type="PackedScene" path="res://scenes/system/audio_cues.tscn" id="100_audio"]
[ext_resource type="PackedScene" path="res://scenes/system/env_darkness.tscn" id="101_darkness"]
[ext_resource type="Script" path="res://scripts/nav_region_builder.gd" id="102_nav"]
[ext_resource type="Script" path="res://scripts/objective_hint.gd" id="103_objective_hint"]
'''
lines = t.splitlines(keepends=True)
last = -1
for i, l in enumerate(lines):
    if l.startswith("[ext_resource"):
        last = i
assert last >= 0
lines.insert(last + 1, ext_new)
t = "".join(lines)


def tag(m):
    return m.group(0)[:-1] + ' groups=["l1_palm"]]'


t = re.sub(
    r'(?m)^\[node name="sawit(?:[0-9]+)?" parent="\." unique_id=[0-9]+ instance=ExtResource\("92_palm_oil"\)\]$',
    tag, t)
print("tagged sawit:", t.count('groups=["l1_palm"]'))

sub = '''
[sub_resource type="RectangleShape2D" id="RectangleShape2D_exit"]
size = Vector2(44, 40)
'''
t = t.replace('\n[node name="Level1"', sub + '\n[node name="Level1"', 1)

gameplay = '''
[node name="Player" parent="." instance=ExtResource("80_player")]
z_index = 1
position = Vector2(-160, 190)

[node name="default" type="Marker2D" parent="." groups=["spawn_points"]]
position = Vector2(-160, 190)

[node name="NavRegion" type="NavigationRegion2D" parent="."]
script = ExtResource("102_nav")
bounds_node_path = NodePath("../TileMapLayer")

[node name="Camera1" parent="." instance=ExtResource("81_camera") groups=["l1_camera"]]
position = Vector2(100, -20)

[node name="Camera2" parent="." instance=ExtResource("81_camera") groups=["l1_camera"]]
position = Vector2(340, 60)

[node name="Evidence1" parent="." instance=ExtResource("82_evidence") groups=["l1_evidence"]]
position = Vector2(260, -100)

[node name="Evidence2" parent="." instance=ExtResource("82_evidence") groups=["l1_evidence"]]
position = Vector2(-340, 60)

[node name="EnemyPatrol1" parent="." instance=ExtResource("83_enemy")]
z_index = 1
position = Vector2(20, -20)
waypoints = Array[Vector2]([Vector2(-160, 0), Vector2(80, 0)])

[node name="ExitDoor" type="Area2D" parent="."]
position = Vector2(-100, 240)
script = ExtResource("98_interactable")
prompt_text = "[PLACEHOLDER — Game Research] Pulang ke desa (pagi)"
enabled = false

[node name="Body" type="ColorRect" parent="ExitDoor"]
offset_left = -22.0
offset_top = -48.0
offset_right = 22.0
offset_bottom = 0.0
color = Color(0.239216, 0.352941, 0.54902, 1)

[node name="Label" type="Label" parent="ExitDoor"]
offset_left = -70.0
offset_top = -68.0
offset_right = 70.0
offset_bottom = -48.0
text = "PINTU PULANG"
horizontal_alignment = 1

[node name="CollisionShape2D" type="CollisionShape2D" parent="ExitDoor"]
position = Vector2(0, -20)
shape = SubResource("RectangleShape2D_exit")

[node name="LevelObjectives" type="Node2D" parent="."]
script = ExtResource("89_level_objectives")

[node name="UIObjectives" parent="LevelObjectives" instance=ExtResource("87_objectives")]

[node name="ObjectiveHint" type="Node2D" parent="LevelObjectives"]
script = ExtResource("103_objective_hint")

[node name="HUD" parent="." instance=ExtResource("84_hud")]

[node name="ForestHealthBar" parent="." instance=ExtResource("85_forest")]

[node name="InventoryUI" parent="." instance=ExtResource("86_inventory")]

[node name="EnvDarkness" parent="." instance=ExtResource("101_darkness")]

[node name="PhaseOverlay" parent="." instance=ExtResource("88_phase")]

[node name="TutorialHint" parent="." instance=ExtResource("99_tutorial")]

[node name="AudioCues" parent="." instance=ExtResource("100_audio")]
'''
if not t.endswith("\n"):
    t += "\n"
t += gameplay
p.write_text(t, encoding="utf-8")
print("done, bytes", len(t))

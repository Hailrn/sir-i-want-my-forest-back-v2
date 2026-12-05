@tool
extends StaticBody2D
## env_tree — pohon desa statis (tanpa animasi).
##
## Menggantikan pohon beranimasi lama. Satu scene memuat lembar 5 varian pohon
## (`assets/Plants/Pohon.png`, sel 138×213) yang dipilih lewat `variant` (0–4);
## tiap sel dipotong dengan `AtlasTexture` memakai `variant_regions` sehingga
## dasar batang tiap pohon pas di origin node. Origin = titik kaki (batang).
##
## Bentuk `CollisionShape2D` hanya perkiraan (untuk disesuaikan user).

## Tekstur pohon tunggal (dipakai bila `variant_sheet` kosong/tak cukup).
@export var texture: Texture2D
## Lembar 5 varian pohon (`Pohon.png`).
@export var variant_sheet: Texture2D
## Daerah tiap varian pada lembar (urut 0–4). Diisi di scene.
@export var variant_regions: Array[Rect2] = []
## Indeks varian 0–4. Setter memperbarui `Sprite` langsung di editor (`@tool`).
@export_range(0, 4, 1) var variant: int = 0:
	set(value):
		variant = value
		_apply_texture()

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	_apply_texture()


## Menyalin tekstur varian terpilih ke `Sprite` dan menaruh dasarnya di origin.
func _apply_texture() -> void:
	if _sprite == null:
		return
	if variant_sheet != null and variant < variant_regions.size():
		var region: Rect2 = variant_regions[variant]
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = variant_sheet
		atlas.region = region
		_sprite.texture = atlas
		_sprite.offset = Vector2(0.0, -region.size.y * 0.5)
	elif texture != null:
		_sprite.texture = texture
		_sprite.offset = Vector2(0.0, -float(texture.get_height()) * 0.5)

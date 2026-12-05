@tool
extends StaticBody2D
## env_house — rumah desa (untuk dirangkai jadi `lvl_village`).
##
## Objek statis (penghalang) dengan slot tekstur. `variant` 0–8 memilih satu sel
## dari lembar `variant_sheet` (`Variant_Rumah.png`, 3×3); bila `variant` < 0,
## dipakai `texture` tunggal (default `Rumah_1.png`). Daerah irisan tiap varian
## ada di `variant_regions` (diisi di scene) agar tiap rumah pas di origin.
##
## Origin node = titik dasar (kaki) rumah supaya mudah di-Y-sort di desa. Pintu
## ditandai node `Door` (`Marker2D`) sebagai calon titik interaksi pindah map
## (AGENTS §2: mekanisme interaksi) — logika interaksi menyusul.
##
## Bentuk/ukuran `CollisionShape2D` hanya perkiraan; penempatan akhir saat
## merangkai desa.

## Tekstur rumah tunggal (dipakai bila `variant` < 0). Default `Rumah_1.png`.
@export var texture: Texture2D
## Lembar 9 varian rumah (`Variant_Rumah.png`).
@export var variant_sheet: Texture2D
## Indeks varian 0–8 dari `variant_sheet`; -1 = pakai `texture` tunggal.
## Setter membuat `Sprite` diperbarui langsung di editor (`@tool`) saat nilai diubah.
@export_range(-1, 8, 1) var variant: int = 0:
	set(value):
		variant = value
		_apply_texture()
## Daerah tiap varian pada lembar (urut 0–8, kiri→kanan lalu atas→bawah).
@export var variant_regions: Array[Rect2] = []
## Balik rumah secara horizontal (cermin) — variasi arah tanpa aset tambahan.
## Mencerminkan SELURUH rumah: sprite, `CollisionShape2D`, dan `Door` (levat skala
## -1 pada node ini), jadi collision ikut terbalik. Setter memperbarui di editor.
@export var flip_h: bool = false:
	set(value):
		flip_h = value
		_apply_flip()

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	_apply_texture()
	_apply_flip()


## Menyalin tekstur varian/tunggal ke `Sprite` dan menaruh dasarnya di origin.
func _apply_texture() -> void:
	if _sprite == null:
		return
	if variant >= 0 and variant_sheet != null and variant < variant_regions.size():
		var region: Rect2 = variant_regions[variant]
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = variant_sheet
		atlas.region = region
		_sprite.texture = atlas
		_sprite.offset = Vector2(0.0, -region.size.y * 0.5)
	elif texture != null:
		_sprite.texture = texture
		_sprite.offset = Vector2(0.0, -float(texture.get_height()) * 0.5)


## Mencerminkan seluruh rumah secara horizontal dengan skala -1 pada node ini,
## sehingga collision (dan `Door`) mengikuti sprite. Idempoten: hanya mengubah
## tanda skala-x, bukan mengakumulasi, jadi aman dibolak-balik.
func _apply_flip() -> void:
	scale.x = -absf(scale.x) if flip_h else absf(scale.x)

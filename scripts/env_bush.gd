@tool
extends Area2D
## env_bush — semak tempat bersembunyi (Sprint 2, Prompt 09; GDD §4.2).
##
## Bukan `Interactable`: pemain cukup berdiri di dalam area. Saat pemain masuk,
## `is_hidden` milik player diset `true` sehingga kerucut pandang musuh
## (`enemy_patrol`) mengabaikannya; saat keluar, diset `false` lagi.
##
## Dua varian aset (`assets/Environments/bush1.png` = berbuah, `bush2.png` =
## polos) dipilih lewat `variant`; setter membuat pratinjau di editor (`@tool`).

## Bila false, semak tidak menyembunyikan (mis. saat scene dimuat ulang).
@export var hide_enabled: bool = true
## Tekstur varian 0: semak polos (`bush2.png`).
@export var texture: Texture2D
## Tekstur varian 1: semak berbuah (`bush1.png`).
@export var variant_texture: Texture2D
## Pilihan varian semak: 0 = polos (`texture`), 1 = berbuah (`variant_texture`).
@export_range(0, 1, 1) var variant: int = 0:
	set(value):
		variant = value
		_apply_texture()

@onready var _sprite: Sprite2D = get_node_or_null("Sprite") as Sprite2D


func _ready() -> void:
	_apply_texture()
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


## Menyalin tekstur varian terpilih ke `Sprite` dan menaruh dasarnya di origin.
func _apply_texture() -> void:
	if _sprite == null:
		return
	var tex: Texture2D = variant_texture if variant == 1 else texture
	if tex != null:
		_sprite.texture = tex
		_sprite.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)


func _on_body_entered(body: Node2D) -> void:
	if not hide_enabled or String(body.name) != "Player":
		return
	body.set("is_hidden", true)
	print("[Bush] pemain bersembunyi di %s" % global_position)


func _on_body_exited(body: Node2D) -> void:
	if String(body.name) != "Player":
		return
	body.set("is_hidden", false)
	print("[Bush] pemain keluar dari semak di %s" % global_position)

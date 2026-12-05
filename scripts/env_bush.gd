extends Area2D
## env_bush — semak tempat bersembunyi (Sprint 2, Prompt 09; GDD §4.2).
##
## Bukan `Interactable`: pemain cukup berdiri di dalam area. Saat pemain masuk,
## `is_hidden` milik player diset `true` sehingga kerucut pandang musuh
## (`enemy_patrol`) mengabaikannya; saat keluar, diset `false` lagi.

## Bila false, semak tidak menyembunyikan (mis. saat scene dimuat ulang).
@export var hide_enabled: bool = true
## Slot tekstur semak (AGENTS §2). Kosong = pakai tekstur default scene
## (semak polos); isi untuk varian lain (mis. semak berbunga).
@export var texture: Texture2D

@onready var _sprite: Sprite2D = get_node_or_null("Sprite") as Sprite2D


func _ready() -> void:
	if _sprite != null and texture != null:
		_sprite.texture = texture
		_sprite.offset = Vector2(0.0, -float(texture.get_height()) * 0.5)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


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
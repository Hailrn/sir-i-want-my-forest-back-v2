extends Area2D
## env_bush — semak tempat bersembunyi (Sprint 2, Prompt 09; GDD §4.2).
##
## Bukan `Interactable`: pemain cukup berdiri di dalam area. Saat pemain masuk,
## `is_hidden` milik player diset `true` sehingga kerucut pandang musuh
## (`enemy_patrol`) mengabaikannya; saat keluar, diset `false` lagi.

## Bila false, semak tidak menyembunyikan (mis. saat scene dimuat ulang).
@export var hide_enabled: bool = true


func _ready() -> void:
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
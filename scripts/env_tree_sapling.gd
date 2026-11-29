extends Area2D
## env_tree_sapling — bibit/pohon muda hasil tanam (Sprint 2, Prompt 06).
##
## Bukan `Interactable` (tidak bisa diinteraksi), jadi sistem interaksi pemain
## mengabaikannya. Area2D ini hanya mendeteksi badan pemain yang menginjaknya
## lalu memancarkan `SignalBus.sapling_trampled(position)`. Konsumen sinyal
## (penjaga hutan yang marah) menyusul di Prompt 11 — di sini hanya sinyal.

## Bila false, tidak ada sinyal terinjak (mis. saat scene dimuat ulang).
@export var trample_enabled: bool = true


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not trample_enabled:
		return
	# Hanya pemain (pola SceneManager: node bernama "Player").
	if String(body.name) != "Player":
		return
	print("[TreeSapling] terinjak di %s" % global_position)
	SignalBus.sapling_trampled.emit(global_position)

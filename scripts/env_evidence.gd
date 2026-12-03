extends Interactable
## env_evidence — bukti yang diperiksa pemain (Prompt 18 asal; Prompt 24:
## pencatatan state untuk save/load).
##
## Tetap memakai sistem interaksi `Interactable` (tekan sekali). Tambahannya:
## mencatat bahwa bukti ini sudah diambil di `GameState.world_state`, sehingga
## saat save dimuat bukti yang sudah dikumpulkan tidak bisa diambil ulang
## (mencegah progres objektif dihitung dua kali). Objek tidak dihapus, hanya
## dinonaktifkan — sama seperti perilaku lama setelah diambil.

func _ready() -> void:
	_apply_persisted.call_deferred()


func interact(player: Node) -> void:
	if not enabled:
		return
	enabled = false
	GameState.set_world_state(GameState.current_scene_path(), GameState.persist_id(self), {
		"type": "evidence",
		"collected": true,
	})
	interacted.emit(player)


## Menerapkan state tersimpan (save/load): bukti yang sudah diambil tetap mati.
func _apply_persisted() -> void:
	if not is_inside_tree():
		return
	var state: Dictionary = GameState.get_world_state(
		GameState.current_scene_path(), GameState.persist_id(self)
	)
	if bool(state.get("collected", false)):
		enabled = false
extends Interactable
## env_phase_trigger — memindahkan fase hari lewat pilihan pemain
## (Sprint 1, Prompt 05; GDD §4.1).
##
## Saat diinteraksi, menampilkan balon konfirmasi ya/tidak dari
## `data/dialog/phase_choice.dialogue`. Bila pemain memilih "Ya", fase hari
## diganti ke `target_phase` lewat `GameState.set_phase()`. Bila "Tidak",
## tidak terjadi apa-apa (perpindahan dibatalkan).
##
## Pilihan dibaca dari Dialogue Manager: sebuah `Dictionary` dikirim sebagai
## `extra_game_state`, dan baris `set confirmed = true` di dalam .dialogue
## mengubah nilainya.

## Fase tujuan. Nilai mengikuti urutan `GameState.Phase`
## (0 = SIANG, 1 = MALAM, 2 = PAGI).
@export_enum("SIANG", "MALAM", "PAGI") var target_phase: int = 1
## Resource dialog konfirmasi (.dialogue). Bila kosong, interaksi diabaikan.
@export var dialogue_resource: DialogueResource
## Cue awal di dalam resource dialog.
@export var dialogue_cue: String = "start"
## Scene balon dialog yang dipakai (scenes/ui/ui_dialogue_balloon.tscn).
@export var balloon_scene: PackedScene

## Status pilihan pemain untuk dialog yang sedang berjalan. Dikirim sebagai
## game state tambahan ke Dialogue Manager; `set confirmed = true` mengubahnya.
var _choice: Dictionary = {}


func interact(player: Node) -> void:
	if not enabled:
		return
	if dialogue_resource == null:
		push_warning("[PhaseTrigger] dialogue_resource belum diisi pada %s" % name)
		return
	# Nonaktifkan sementara agar tidak bisa diinteraksi ulang selama dialog.
	enabled = false
	_choice = {"confirmed": false}
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	interacted.emit(player)
	DialogueManager.show_dialogue_balloon_scene(balloon_scene, dialogue_resource, dialogue_cue, [_choice])


func _on_dialogue_ended(resource: DialogueResource) -> void:
	if DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended):
		DialogueManager.dialogue_ended.disconnect(_on_dialogue_ended)
	enabled = true
	if resource != dialogue_resource:
		return
	if bool(_choice.get("confirmed", false)):
		GameState.set_phase(target_phase)

extends Interactable
## npc_dialog — Interactable yang memulai dialog pakai Dialogue Manager
## (Sprint 1, Prompt 03). Mewarisi prompt "[E] ..." dari `Interactable`.

## Resource dialog (.dialogue). Bila kosong, interaksi diabaikan.
@export var dialogue_resource: DialogueResource
## Cue awal di dalam resource dialog.
@export var dialogue_cue: String = "start"
## Scene balon dialog yang dipakai (scenes/ui_dialogue_balloon.tscn).
@export var balloon_scene: PackedScene


func _ready() -> void:
	interacted.connect(_start_dialogue)
	SignalBus.dialog_ended.connect(_on_dialog_ended)


func _start_dialogue(_player: Node) -> void:
	if dialogue_resource == null:
		push_warning("[NpcDialog] dialogue_resource belum diisi pada %s" % name)
		return
	# Nonaktifkan sementara agar tidak bisa diinteraksi ulang selama dialog.
	enabled = false
	DialogueManager.show_dialogue_balloon_scene(balloon_scene, dialogue_resource, dialogue_cue)


func _on_dialog_ended() -> void:
	enabled = true

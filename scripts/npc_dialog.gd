extends Interactable
## npc_dialog — Interactable yang memulai dialog pakai Dialogue Manager
## (Sprint 1, Prompt 03). Mewarisi prompt "[E] ..." dari `Interactable`.
##
## Prompt 16c (Bagian A): `state_aware` memilih resource dialog berdasarkan
## state `GameState` untuk NPC Ibu (sebelum L1 / setelah gagal / setelah L1).
## NPC lain tetap memakai `dialogue_resource` seperti biasa. `start_dialog()`
## bersifat publik agar alur gagal dapat memicu dialog tanpa interaksi pemain.

## Resource dialog (.dialogue). Bila kosong, interaksi diabaikan.
@export var dialogue_resource: DialogueResource
## Cue awal di dalam resource dialog.
@export var dialogue_cue: String = "start"
## Scene balon dialog yang dipakai (scenes/ui/ui_dialogue_balloon.tscn).
@export var balloon_scene: PackedScene
## Khusus NPC Ibu: pilih resource berdasarkan state (last_fail_pending >
## l1_completed > belum pernah gagal). Default false agar NPC lain aman.
@export var state_aware: bool = false

const IBU_FIRST_PATH: String = "res://data/dialog/village_ibu_first.dialogue"
const IBU_AFTER_FAIL_PATH: String = "res://data/dialog/village_ibu_after_fail.dialogue"
const IBU_AFTER_L1_PATH: String = "res://data/dialog/village_ibu_after_l1.dialogue"


func _ready() -> void:
	interacted.connect(_start_dialogue)
	SignalBus.dialog_ended.connect(_on_dialog_ended)


func _start_dialogue(_player: Node) -> void:
	start_dialog()


## Memulai dialog (dipakai interaksi maupun auto-trigger fail_handler, 16c).
func start_dialog() -> void:
	var resource: DialogueResource = _resolve_dialogue()
	if resource == null:
		push_warning("[NpcDialog] dialogue_resource belum diisi pada %s" % name)
		return
	# Nonaktifkan sementara agar tidak bisa diinteraksi ulang selama dialog.
	enabled = false
	DialogueManager.show_dialogue_balloon_scene(balloon_scene, resource, dialogue_cue)


## Resource sesuai state untuk Ibu; NPC biasa memakai `dialogue_resource`.
## `last_fail_pending` didahulukan agar pasca-gagal di level mana pun (termasuk
## Level 2/3 setelah `l1_completed`) Ibu tetap menawarkan pilihan lanjut /
## istirahat. `last_fail_pending` dibersihkan oleh fail_handler saat pemain
## masuk kembali ke level, bukan di sini.
func _resolve_dialogue() -> DialogueResource:
	if not state_aware:
		return dialogue_resource
	var path: String
	if GameState.get_meta("last_fail_pending", false):
		path = IBU_AFTER_FAIL_PATH
	elif GameState.get_meta("l1_completed", false):
		path = IBU_AFTER_L1_PATH
	else:
		path = IBU_FIRST_PATH
	return load(path) as DialogueResource


func _on_dialog_ended() -> void:
	enabled = true

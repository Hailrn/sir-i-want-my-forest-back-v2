extends Node2D
## ui_prolog — scene prolog minimal (Sprint 3, Prompt 14 bag. A).
##
## Memutar `data/dialog/prolog.dialogue` lewat balon dialog yang sama dengan
## NPC (`ui_dialogue_balloon.tscn`), lalu berpindah ke desa (`lvl_village`)
## setelah dialog selesai. Visual masih placeholder (AGENTS.md §2, D-008).

const PROLOG_DIALOGUE_PATH: String = "res://data/dialog/prolog.dialogue"
const BALLOON_SCENE_PATH: String = "res://scenes/ui/ui_dialogue_balloon.tscn"
const VILLAGE_PATH: String = "res://scenes/levels/lvl_village.tscn"

## True setelah berpindah scene agar tidak memicu transisi dua kali.
var _finished: bool = false


func _ready() -> void:
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	_start_prolog.call_deferred()


func _start_prolog() -> void:
	var resource: DialogueResource = load(PROLOG_DIALOGUE_PATH) as DialogueResource
	if resource == null:
		push_warning("[Prolog] dialogue tidak ditemukan: %s" % PROLOG_DIALOGUE_PATH)
		_go_village()
		return
	var balloon: PackedScene = load(BALLOON_SCENE_PATH) as PackedScene
	print("[Prolog] memutar prolog.dialogue")
	DialogueManager.show_dialogue_balloon_scene(balloon, resource, "start")


func _on_dialogue_ended(resource: DialogueResource) -> void:
	if _finished:
		return
	if resource == null or resource.resource_path != PROLOG_DIALOGUE_PATH:
		return
	_go_village()


func _go_village() -> void:
	if _finished:
		return
	_finished = true
	print("[Prolog] selesai -> desa")
	SceneManager.change_scene(VILLAGE_PATH)

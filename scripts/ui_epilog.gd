extends Control
## ui_epilog — epilog & kartu fakta (Sprint 3, Prompt 14 bag. B; GDD §2.5,
## §3 poin 6, §5, §12).
##
## Alur: putar `data/dialog/epilog.dialogue` (balon dialog + ilustrasi
## placeholder) -> tampilkan kartu fakta berurutan dari
## `data/facts/karhutla.json` (scene `ui_fact_card`) -> layar akhir
## (`ui_end_screen`).
##
## Teks fakta masih placeholder `[PLACEHOLDER — Game Research, wajib verifikasi
## sumber KLHK/BNPB]`; agent tidak menulis data karhutla (AGENTS.md §4.7).

const EPILOG_DIALOGUE_PATH: String = "res://data/dialog/epilog.dialogue"
const BALLOON_SCENE_PATH: String = "res://scenes/ui_dialogue_balloon.tscn"
const FACT_DATA_PATH: String = "res://data/facts/karhutla.json"
const FACT_CARD_SCENE_PATH: String = "res://scenes/ui_fact_card.tscn"
const END_SCREEN_PATH: String = "res://scenes/ui_end_screen.tscn"

## Daftar kartu fakta (Dictionary) dari JSON.
var _cards: Array = []
var _card_index: int = 0
## Instance `ui_fact_card` aktif.
var _card: Node = null
## True setelah epilog dialogue selesai (cegah transisi ganda).
var _dialogue_done: bool = false
## True setelah berpindah ke layar akhir.
var _finished: bool = false


func _ready() -> void:
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	_start_epilog.call_deferred()


func _start_epilog() -> void:
	var resource: DialogueResource = load(EPILOG_DIALOGUE_PATH) as DialogueResource
	if resource == null:
		push_warning("[Epilog] dialogue tidak ditemukan: %s" % EPILOG_DIALOGUE_PATH)
		_show_facts()
		return
	var balloon: PackedScene = load(BALLOON_SCENE_PATH) as PackedScene
	print("[Epilog] memutar epilog.dialogue")
	DialogueManager.show_dialogue_balloon_scene(balloon, resource, "start")


func _on_dialogue_ended(resource: DialogueResource) -> void:
	if _dialogue_done or _finished:
		return
	if resource == null or resource.resource_path != EPILOG_DIALOGUE_PATH:
		return
	_dialogue_done = true
	_show_facts()


## Menampilkan kartu fakta pertama; bila data kosong langsung ke layar akhir.
func _show_facts() -> void:
	if _finished:
		return
	_cards = _load_facts()
	if _cards.is_empty():
		push_warning("[Epilog] tidak ada kartu fakta; langsung layar akhir")
		_finish()
		return
	var scene: PackedScene = load(FACT_CARD_SCENE_PATH) as PackedScene
	if scene == null:
		push_warning("[Epilog] scene kartu fakta tidak ditemukan")
		_finish()
		return
	_card = scene.instantiate()
	add_child(_card)
	_card.connect(&"advanced", _on_card_advanced)
	_show_card()


func _load_facts() -> Array:
	if not FileAccess.file_exists(FACT_DATA_PATH):
		push_warning("[Epilog] %s tidak ditemukan" % FACT_DATA_PATH)
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FACT_DATA_PATH))
	if not (parsed is Dictionary):
		push_warning("[Epilog] gagal mengurai %s" % FACT_DATA_PATH)
		return []
	var cards: Variant = parsed.get("cards", [])
	return cards if cards is Array else []


func _show_card() -> void:
	if _card == null or _card_index >= _cards.size():
		return
	var fact: Dictionary = _cards[_card_index] if _cards[_card_index] is Dictionary else {}
	_card.call("show_fact", fact)
	print("[Epilog] kartu fakta %d/%d" % [_card_index + 1, _cards.size()])


func _on_card_advanced() -> void:
	_card_index += 1
	if _card_index >= _cards.size():
		_finish()
		return
	_show_card()


func _finish() -> void:
	if _finished:
		return
	_finished = true
	print("[Epilog] selesai -> layar akhir")
	SceneManager.change_scene(END_SCREEN_PATH)
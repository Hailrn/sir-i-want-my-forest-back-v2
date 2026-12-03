extends Control
## ui_epilog — epilog & kartu fakta (Sprint 3, Prompt 14 bag. B; GDD §2.5,
## §3 poin 6, §5, §12; Prompt 21: 3 varian epilog + kartu fakta 3 di epilog).
##
## Alur: pilih varian epilog berdasarkan `saplings_planted` (ambang di
## `data/balance.json` bagian `ending`) -> putar `.dialogue` -> tampilkan kartu
## fakta ke-3 dari `data/facts/karhutla.json` -> ringkasan run
## (`ui_end_summary`) -> layar akhir (`ui_end_screen`).
##
## Kartu fakta 1 & 2 ditampilkan `level_objectives` setelah L1/L2 selesai
## (Prompt 21). Teks masih placeholder; agent tidak menulis data karhutla.

const BALLOON_SCENE_PATH: String = "res://scenes/ui/ui_dialogue_balloon.tscn"
const FACT_DATA_PATH: String = "res://data/facts/karhutla.json"
const FACT_CARD_SCENE_PATH: String = "res://scenes/ui/ui_fact_card.tscn"
const END_SUMMARY_PATH: String = "res://scenes/ui/ui_end_summary.tscn"
const BALANCE_PATH: String = "res://data/balance.json"
const EPILOG_A_PATH: String = "res://data/dialog/epilog_a.dialogue"
const EPILOG_B_PATH: String = "res://data/dialog/epilog_b.dialogue"
const EPILOG_C_PATH: String = "res://data/dialog/epilog_c.dialogue"
## Indeks kartu fakta yang ditampilkan di epilog (kartu ke-3, 0-based).
const EPILOG_FACT_INDEX: int = 2
## Ambang cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_EPILOG_B_THRESHOLD: int = 6
const DEFAULT_EPILOG_C_THRESHOLD: int = 10

## Daftar kartu fakta (Dictionary) yang akan ditampilkan.
var _cards: Array = []
var _card_index: int = 0
## Instance `ui_fact_card` aktif.
var _card: Node = null
## Path dialog varian yang dipilih.
var _dialogue_path: String = ""
## Ambang ending dari balance.
var epilog_b_threshold: int = DEFAULT_EPILOG_B_THRESHOLD
var epilog_c_threshold: int = DEFAULT_EPILOG_C_THRESHOLD
## True setelah epilog dialogue selesai (cegah transisi ganda).
var _dialogue_done: bool = false
## True setelah berpindah ke ringkasan.
var _finished: bool = false


func _ready() -> void:
	_load_balance()
	_dialogue_path = pick_epilog_path(int(GameState.run_stats.get("saplings_planted", 0)))
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	_start_epilog.call_deferred()


## Memilih varian epilog dari jumlah bibit yang ditanam (Prompt 21).
func pick_epilog_path(planted: int) -> String:
	if planted >= epilog_c_threshold:
		return EPILOG_C_PATH
	if planted >= epilog_b_threshold:
		return EPILOG_B_PATH
	return EPILOG_A_PATH


## Indeks kartu fakta milik epilog (kartu ke-3).
func get_epilog_fact_index() -> int:
	return EPILOG_FACT_INDEX


func _start_epilog() -> void:
	var resource: DialogueResource = load(_dialogue_path) as DialogueResource
	if resource == null:
		push_warning("[Epilog] dialogue tidak ditemukan: %s" % _dialogue_path)
		_show_facts()
		return
	var balloon: PackedScene = load(BALLOON_SCENE_PATH) as PackedScene
	print("[Epilog] memutar %s" % _dialogue_path)
	DialogueManager.show_dialogue_balloon_scene(balloon, resource, "start")


func _on_dialogue_ended(resource: DialogueResource) -> void:
	if _dialogue_done or _finished:
		return
	if resource == null or resource.resource_path != _dialogue_path:
		return
	_dialogue_done = true
	_show_facts()


## Menampilkan kartu fakta epilog (kartu ke-3); bila data kosong langsung
## ke ringkasan.
func _show_facts() -> void:
	if _finished:
		return
	_cards = _load_facts()
	if _cards.is_empty():
		push_warning("[Epilog] tidak ada kartu fakta; langsung ringkasan")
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


## Hanya kartu ke-3 yang ditampilkan di epilog (Prompt 21).
func _load_facts() -> Array:
	if not FileAccess.file_exists(FACT_DATA_PATH):
		push_warning("[Epilog] %s tidak ditemukan" % FACT_DATA_PATH)
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FACT_DATA_PATH))
	if not (parsed is Dictionary):
		push_warning("[Epilog] gagal mengurai %s" % FACT_DATA_PATH)
		return []
	var cards: Variant = parsed.get("cards", [])
	if not (cards is Array) or (cards as Array).is_empty():
		return []
	if EPILOG_FACT_INDEX < (cards as Array).size():
		return [(cards as Array)[EPILOG_FACT_INDEX]]
	return [(cards as Array).back()]


func _show_card() -> void:
	if _card == null or _card_index >= _cards.size():
		return
	var fact: Dictionary = _cards[_card_index] if _cards[_card_index] is Dictionary else {}
	_card.call("show_fact", fact)
	print("[Epilog] kartu fakta epilog (%d/%d)" % [_card_index + 1, _cards.size()])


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
	print("[Epilog] selesai -> ringkasan run")
	SceneManager.change_scene(END_SUMMARY_PATH)


func _load_balance() -> void:
	epilog_b_threshold = DEFAULT_EPILOG_B_THRESHOLD
	epilog_c_threshold = DEFAULT_EPILOG_C_THRESHOLD
	if not FileAccess.file_exists(BALANCE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary):
		return
	var section: Variant = parsed.get("ending")
	if not (section is Dictionary):
		return
	if section.has("epilog_b_threshold"):
		epilog_b_threshold = maxi(0, int(section["epilog_b_threshold"]))
	if section.has("epilog_c_threshold"):
		epilog_c_threshold = maxi(epilog_b_threshold, int(section["epilog_c_threshold"]))
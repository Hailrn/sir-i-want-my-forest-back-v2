extends CanvasLayer
## ui_tutorial_hint — petunjuk kontekstual sekali-tampil per run (Prompt 19).
##
## Petunjuk dibaca dari `data/tutorial.json` (teks & durasi) dan ditampilkan
## bergiliran lewat panel kecil di bawah layar. Setiap petunjuk hanya muncul
## **sekali per run**; penanda disimpan di meta `tutorial_seen` pada `GameState`
## (autoload, bertahan lintas scene). Flag `show_hints` (meta sementara) akan
## dipakai layar Settings di Prompt 20; default true.
##
## Pemicu memakai sinyal, bukan polling berat:
##   - `SignalBus.tutorial_event(id)` dari objek/dunia (mis. sawit, patroli),
##   - `SignalBus.stats_changed` (ambang mental/HP rendah),
##   - `GameState.inventory_changed` (petunjuk Tab),
##   - timer sekali jalan untuk petunjuk "bergerak" di awal level.
##
## D-017: saat dialog aktif panel disembunyikan dan antrean/timer berhenti.

const TUTORIAL_PATH: String = "res://data/tutorial.json"
const BALANCE_PATH: String = "res://data/balance.json"
const META_SEEN: StringName = &"tutorial_seen"
const META_SHOW_HINTS: StringName = &"show_hints"

## Nilai cadangan bila data tidak lengkap.
const DEFAULT_DURATION: float = 6.0
const DEFAULT_MOVE_DELAY: float = 4.0
const DEFAULT_LOW_SANITY: int = 40
const DEFAULT_LOW_HP: int = 40

@onready var panel: Panel = $Panel
@onready var label: Label = $Panel/Label

var _hints: Dictionary = {}
var _seen: Dictionary = {}
var _show_hints: bool = true
var _queue: Array[String] = []
var _dialog_active: bool = false
var _showing: bool = false
var _display_timer: float = 0.0
var _display_duration: float = DEFAULT_DURATION
var _move_timer: float = -1.0
var _low_sanity: int = DEFAULT_LOW_SANITY
var _low_hp: int = DEFAULT_LOW_HP


func _ready() -> void:
	_load_data()
	_show_hints = bool(GameState.get_meta(META_SHOW_HINTS, true))
	if not GameState.has_meta(META_SHOW_HINTS):
		GameState.set_meta(META_SHOW_HINTS, true)
	var stored: Variant = GameState.get_meta(META_SEEN, {})
	_seen = stored if stored is Dictionary else {}
	panel.visible = false
	SignalBus.tutorial_event.connect(_on_tutorial_event)
	SignalBus.stats_changed.connect(_on_stats_changed)
	SignalBus.dialog_started.connect(_on_dialog_changed.bind(true))
	SignalBus.dialog_ended.connect(_on_dialog_changed.bind(false))
	GameState.inventory_changed.connect(_on_inventory_changed)
	if _show_hints:
		var move_cfg: Dictionary = _hints.get("move", {})
		_move_timer = float(move_cfg.get("delay_seconds", DEFAULT_MOVE_DELAY))


func _process(delta: float) -> void:
	if _dialog_active or not _show_hints:
		return
	if _move_timer >= 0.0:
		_move_timer -= delta
		if _move_timer <= 0.0:
			_move_timer = -1.0
			_request("move")
	if _showing:
		_display_timer -= delta
		if _display_timer <= 0.0:
			_hide_current()
	elif not _queue.is_empty():
		_show_next()


## Menyalakan/mematikan petunjuk (dipakai layar Settings Prompt 20).
func set_hints_enabled(enabled: bool) -> void:
	_show_hints = enabled
	GameState.set_meta(META_SHOW_HINTS, enabled)
	if not enabled:
		_queue.clear()
		_hide_current()


## Meminta satu petunjuk berdasarkan id. Diabaikan bila sudah pernah tampil.
func _request(hint_id: String) -> void:
	if not _show_hints or _dialog_active:
		return
	if not _hints.has(hint_id) or bool(_seen.get(hint_id, false)):
		return
	_seen[hint_id] = true
	GameState.set_meta(META_SEEN, _seen)
	_queue.append(hint_id)


func _show_next() -> void:
	if _queue.is_empty():
		return
	var hint_id: String = _queue.pop_front()
	var cfg: Dictionary = _hints.get(hint_id, {})
	label.text = String(cfg.get("text", ""))
	_display_duration = float(cfg.get("duration_seconds", DEFAULT_DURATION))
	_display_timer = _display_duration
	_showing = true
	panel.modulate.a = 0.0
	panel.visible = true
	create_tween().tween_property(panel, "modulate:a", 1.0, 0.25)


func _hide_current() -> void:
	if not panel.visible:
		_showing = false
		return
	_showing = false
	var tween: Tween = create_tween()
	tween.tween_property(panel, "modulate:a", 0.0, 0.25)
	tween.tween_callback(func() -> void: panel.visible = false)


func _on_tutorial_event(hint_id: String) -> void:
	_request(hint_id)


func _on_stats_changed(sanity: int, hp: int) -> void:
	if sanity <= _low_sanity or hp <= _low_hp:
		_request("low_stats")
		_request("hp_vs_sanity")


func _on_inventory_changed() -> void:
	_request("inventory_tab")


## D-017: dialog aktif membekukan petunjuk (disembunyikan, timer berhenti).
func _on_dialog_changed(active: bool) -> void:
	_dialog_active = active
	if active:
		panel.visible = false
		_showing = false


func _load_data() -> void:
	var parsed: Variant = _read_json(TUTORIAL_PATH)
	if parsed is Dictionary:
		var hints: Variant = parsed.get("hints", {})
		_hints = hints if hints is Dictionary else {}
	var balance: Dictionary = _read_json(BALANCE_PATH)
	var tutorial: Variant = balance.get("tutorial", {})
	if tutorial is Dictionary:
		if tutorial.has("low_sanity_threshold"):
			_low_sanity = int(tutorial["low_sanity_threshold"])
		if tutorial.has("low_hp_threshold"):
			_low_hp = int(tutorial["low_hp_threshold"])


func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_warning("[TutorialHint] tidak ada %s" % path)
		return {}
	return JSON.parse_string(FileAccess.get_file_as_string(path))
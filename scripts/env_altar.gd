extends Interactable
## env_altar — altar sesajen untuk memanggil penjaga hutan (Sprint 3,
## Prompt 13 bagian B; GDD §3 poin 5, §4.3).
##
## Mewarisi sistem interaksi `Interactable`; `hold_duration` diisi durasi ritual
## dari `data/balance.json` bagian `boss` (`ritual_duration`).
##
## Ritual dijalankan oleh loop tahan di `_process` (bukan lewat
## `Interactable.interact`) supaya:
##   - item `sesajen` dicek dan **dikonsumsi saat ritual dimulai**,
##   - progres **direset** bila pemain menjauh lebih dari
##     `ritual_interrupt_distance` atau melepas tahanan (pilihan "reset" sesuai
##     prompt; dicatat di DECISIONS.md),
##   - progres ditampilkan di `RitualProgress`.
## `interact()` di-override menjadi no-op agar `InteractionArea` (yang tetap
## menghitung tahanan `hold_duration`) tidak memicu ritual dua kali.
##
## Selesai -> `SignalBus.ritual_completed`; `scripts/boss_ghost_effects.gd`
## memunculkan hantu yang mengganggu makelar.

const BALANCE_PATH: String = "res://data/balance.json"
const ITEM_SESAJEN: String = "sesajen"

## Nilai cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_RITUAL_DURATION: float = 6.0
const DEFAULT_INTERRUPT_DISTANCE: float = 110.0

## Lama pesan singkat (butuh sesajen / ritual terputus) ditampilkan.
@export var message_duration: float = 2.5

## Durasi ritual & jarak pemutusan dari `data/balance.json` bagian `boss`.
var ritual_duration: float = DEFAULT_RITUAL_DURATION
var interrupt_distance: float = DEFAULT_INTERRUPT_DISTANCE

var _ritual_active: bool = false
var _completed: bool = false
var _progress: float = 0.0
var _was_active: bool = false
var _dialog_active: bool = false
var _message_timer: float = 0.0
var _interaction_area: Area2D = null

@onready var progress_bar: ProgressBar = $RitualProgress
@onready var message_label: Label = $MessageLabel


func _ready() -> void:
	_load_balance()
	# Jaring pengaman Prompt 18: jangan pernah biarkan arena buntu tanpa sesajen.
	# Saat memuat save yang ritualnya sudah selesai, tidak perlu memberi sesajen.
	var persisted_completed: bool = _is_persisted_completed()
	if not persisted_completed:
		if GameState.ensure_ritual_supply():
			_show_message("[PLACEHOLDER — Game Research] Sesajen cadangan diberikan agar ritual bisa dilakukan")
	hold_duration = ritual_duration
	progress_bar.max_value = ritual_duration
	progress_bar.value = 0.0
	progress_bar.visible = false
	message_label.visible = false
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)
	if persisted_completed:
		_apply_completed_visual()
	print("[Altar] siap (ritual %.1f dtk, jeda putus %.0f px)" % [ritual_duration, interrupt_distance])


func _process(delta: float) -> void:
	_tick_message(delta)
	if _dialog_active or _completed:
		return
	var target: bool = _is_current_target()
	var holding: bool = Input.is_action_pressed("interact")
	if target and holding and not _was_active:
		_try_start_ritual()
	if _ritual_active:
		# Ritual berlanjut selama tahanan masih ditekan dan pemain tidak menjauh.
		_update_ritual(delta, holding)
	_was_active = target and holding


## Override: ritual ditangani loop `_process` agar konsumsi sesajen terjadi saat
## mulai dan progres bisa direset saat pemain menjauh (lihat docstring).
func interact(_player: Node) -> void:
	pass


# ---------------------------------------------------------------------------
# Ritual
# ---------------------------------------------------------------------------

## Mencoba memulai ritual. Menolak bila tidak ada `sesajen` di inventory.
func _try_start_ritual() -> bool:
	if _completed or _ritual_active:
		return false
	if GameState.get_item_count(ITEM_SESAJEN) <= 0:
		_show_message("[PLACEHOLDER — Game Research] Butuh sesajen untuk ritual")
		print("[Altar] ritual ditolak: tidak ada sesajen")
		return false
	if not GameState.remove_item(ITEM_SESAJEN, 1):
		_show_message("[PLACEHOLDER — Game Research] Butuh sesajen untuk ritual")
		print("[Altar] ritual ditolak: sesajen gagal dikonsumsi")
		return false
	_ritual_active = true
	_progress = 0.0
	progress_bar.value = 0.0
	progress_bar.visible = true
	print("[Altar] ritual dimulai: sesajen dikonsumsi, durasi %.1f dtk" % ritual_duration)
	return true


## Menambah progres ritual; reset bila tahanan dilepas atau pemain menjauh.
func _update_ritual(delta: float, holding: bool) -> void:
	if not holding:
		_interrupt_ritual("tahanan dilepas")
		return
	if _player_distance() > interrupt_distance:
		_interrupt_ritual("pemain menjauh")
		return
	_progress = minf(_progress + delta, ritual_duration)
	progress_bar.value = _progress
	if _progress >= ritual_duration:
		_complete_ritual()


func _interrupt_ritual(reason: String) -> void:
	if not _ritual_active:
		return
	_ritual_active = false
	_progress = 0.0
	progress_bar.value = 0.0
	progress_bar.visible = false
	print("[Altar] ritual terputus (%s); progres reset" % reason)
	_show_message("[PLACEHOLDER — Game Research] Ritual terputus")


func _complete_ritual() -> void:
	if _completed:
		return
	_ritual_active = false
	_completed = true
	enabled = false
	_progress = ritual_duration
	progress_bar.value = ritual_duration
	progress_bar.visible = false
	GameState.set_world_state(GameState.current_scene_path(), GameState.persist_id(self), {
		"type": "altar",
		"completed": true,
	})
	print("[Altar] ritual selesai -> ritual_completed")
	_show_message("[PLACEHOLDER — Game Research] Penjaga hutan dipanggil")
	SignalBus.ritual_completed.emit()


## True bila state tersimpan menyatakan ritual sudah selesai (save/load).
func _is_persisted_completed() -> bool:
	var state: Dictionary = GameState.get_world_state(
		GameState.current_scene_path(), GameState.persist_id(self)
	)
	return bool(state.get("completed", false))


## Menampilkan altar sebagai "sudah selesai" tanpa memancarkan sinyal lagi.
func _apply_completed_visual() -> void:
	_completed = true
	_ritual_active = false
	enabled = false
	_progress = ritual_duration
	progress_bar.value = ritual_duration
	progress_bar.visible = false


# ---------------------------------------------------------------------------
# Bantuan
# ---------------------------------------------------------------------------

## True bila `InteractionArea` pemain memilih altar ini sebagai target terdekat.
func _is_current_target() -> bool:
	if _interaction_area == null or not is_instance_valid(_interaction_area):
		_interaction_area = _find_interaction_area()
	return _interaction_area != null and _interaction_area.get("current_target") == self


func _find_interaction_area() -> Area2D:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	var player: Node = scene.find_child("Player", true, false)
	if player == null:
		return null
	return player.get_node_or_null("InteractionArea") as Area2D


## Jarak ke pemain; `INF` bila pemain tidak ditemukan (ritual diputus).
func _player_distance() -> float:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return INF
	var player: Node2D = scene.find_child("Player", true, false) as Node2D
	if player == null:
		return INF
	return player.global_position.distance_to(global_position)


func _show_message(text: String) -> void:
	message_label.text = text
	message_label.visible = true
	_message_timer = message_duration


func _tick_message(delta: float) -> void:
	if _message_timer <= 0.0:
		return
	_message_timer = maxf(_message_timer - delta, 0.0)
	if _message_timer <= 0.0:
		message_label.visible = false


func _on_dialog_started() -> void:
	_dialog_active = true


func _on_dialog_ended() -> void:
	_dialog_active = false


func _load_balance() -> void:
	ritual_duration = DEFAULT_RITUAL_DURATION
	interrupt_distance = DEFAULT_INTERRUPT_DISTANCE
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[Altar] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("boss"):
		push_warning("[Altar] bagian 'boss' tidak ada di %s" % BALANCE_PATH)
		return
	var data: Dictionary = parsed["boss"]
	if data.has("ritual_duration"):
		ritual_duration = clampf(float(data["ritual_duration"]), 0.1, 10.0)
	if data.has("ritual_interrupt_distance"):
		interrupt_distance = maxf(1.0, float(data["ritual_interrupt_distance"]))
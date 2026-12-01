extends CanvasLayer
## ui_hud — bar Mental & HP, obat, serta umpan balik layar (Sprint 2 Prompt 08;
## Prompt 19: flash damage, vignette sanity, toast objektif).
##
## Menampilkan `GameState.sanity`/`GameState.hp` sebagai progress bar; nilai
## maksimum dibaca dari `GameState` (yang memuatnya dari `data/balance.json`
## bagian `stats`, D-011) sehingga tidak ada angka yang di-hardcode di sini.
## Bar disegarkan saat `SignalBus.stats_changed` terpancar dan disinkronkan
## sekali saat `_ready()`.
##
## Umpan balik (Prompt 19, angka dari `data/balance.json` §`feedback`):
##   - flash merah singkat saat sanity/HP turun,
##   - vignette radial yang menguat pada ambang sanity 50/25,
##   - teks bisikan placeholder pada ambang 25,
##   - toast saat satu objektif selesai (`SignalBus.objective_completed`).
## D-017: dialog aktif membekukan/menyembunyikan seluruh efek ini.
##
## Tombol `use_medicine` memakai satu item `obat` untuk memulihkan sanity.
## Tombol debug `debug_sanity` (F9) hanya aktif di debug build.

const BALANCE_PATH: String = "res://data/balance.json"
const TUTORIAL_PATH: String = "res://data/tutorial.json"

const DEFAULT_SANITY_WARN: int = 50
const DEFAULT_SANITY_CRITICAL: int = 25
const DEFAULT_VIGNETTE_WARN_ALPHA: float = 0.3
const DEFAULT_VIGNETTE_CRITICAL_ALPHA: float = 0.55
const DEFAULT_FLASH_ALPHA: float = 0.35
const DEFAULT_FLASH_DURATION: float = 0.3
const DEFAULT_TOAST_DURATION: float = 2.5

@onready var sanity_bar: ProgressBar = $Panel/SanityBar
@onready var sanity_value: Label = $Panel/SanityValue
@onready var hp_bar: ProgressBar = $Panel/HpBar
@onready var hp_value: Label = $Panel/HpValue
@onready var hint: Label = $Panel/Hint
@onready var damage_flash: ColorRect = $DamageFlash
@onready var vignette: TextureRect = $Vignette
@onready var whisper: Label = $Whisper
@onready var toast: Panel = $Toast
@onready var toast_label: Label = $Toast/Label

var _sanity_warn: int = DEFAULT_SANITY_WARN
var _sanity_critical: int = DEFAULT_SANITY_CRITICAL
var _vignette_warn_alpha: float = DEFAULT_VIGNETTE_WARN_ALPHA
var _vignette_critical_alpha: float = DEFAULT_VIGNETTE_CRITICAL_ALPHA
var _flash_alpha: float = DEFAULT_FLASH_ALPHA
var _flash_duration: float = DEFAULT_FLASH_DURATION
var _toast_duration: float = DEFAULT_TOAST_DURATION

var _last_sanity: int = 0
var _last_hp: int = 0
var _dialog_active: bool = false
var _flash_tween: Tween = null
var _toast_tween: Tween = null


func _ready() -> void:
	_load_feedback()
	sanity_bar.max_value = GameState.sanity_max
	hp_bar.max_value = GameState.hp_max
	hint.text = "[PLACEHOLDER — Game Research] Q: pakai obat · R: pakai perbekalan"
	damage_flash.color.a = 0.0
	vignette.modulate.a = 0.0
	whisper.visible = false
	toast.visible = false
	_last_sanity = GameState.sanity
	_last_hp = GameState.hp
	SignalBus.stats_changed.connect(_refresh)
	SignalBus.objective_completed.connect(_on_objective_completed)
	SignalBus.dialog_started.connect(_on_dialog_changed.bind(true))
	SignalBus.dialog_ended.connect(_on_dialog_changed.bind(false))
	_refresh(GameState.sanity, GameState.hp)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use_medicine"):
		get_viewport().set_input_as_handled()
		_use_medicine()
	elif event.is_action_pressed("use_supplies"):
		get_viewport().set_input_as_handled()
		_use_supplies()
	elif OS.is_debug_build() and event.is_action_pressed("debug_sanity"):
		get_viewport().set_input_as_handled()
		GameState.apply_sanity_damage(GameState.debug_sanity_damage, "debug F9")


func _use_supplies() -> void:
	if GameState.use_supplies():
		print("[UIHud] perbekalan dipakai -> sanity %d/%d" % [GameState.sanity, GameState.sanity_max])
	else:
		print("[UIHud] tidak ada perbekalan untuk dipakai")


func _use_medicine() -> void:
	if GameState.use_medicine():
		print("[UIHud] obat dipakai -> sanity %d/%d" % [GameState.sanity, GameState.sanity_max])
	else:
		print("[UIHud] tidak ada obat untuk dipakai")


func _refresh(sanity: int, hp: int) -> void:
	var damaged: bool = sanity < _last_sanity or hp < _last_hp
	_last_sanity = sanity
	_last_hp = hp
	sanity_bar.value = sanity
	sanity_value.text = "%d / %d" % [sanity, GameState.sanity_max]
	hp_bar.value = hp
	hp_value.text = "%d / %d" % [hp, GameState.hp_max]
	_update_vignette(sanity)
	if damaged and not _dialog_active:
		_flash_damage()


## Flash merah singkat saat sanity/HP turun.
func _flash_damage() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	damage_flash.color.a = _flash_alpha
	_flash_tween = create_tween()
	_flash_tween.tween_property(damage_flash, "color:a", 0.0, _flash_duration)


## Vignette radial menguat pada ambang 50/25 + bisikan pada ambang 25.
func _update_vignette(sanity: int) -> void:
	var target_alpha: float = 0.0
	if sanity <= _sanity_critical:
		target_alpha = _vignette_critical_alpha
	elif sanity <= _sanity_warn:
		var t: float = inverse_lerp(float(_sanity_critical), float(_sanity_warn), float(sanity))
		target_alpha = lerpf(_vignette_critical_alpha, _vignette_warn_alpha, t)
	vignette.modulate.a = target_alpha
	var show_whisper: bool = sanity <= _sanity_critical
	if show_whisper and not whisper.visible:
		whisper.modulate.a = 0.0
		whisper.visible = true
		create_tween().tween_property(whisper, "modulate:a", 1.0, 0.4)
	elif not show_whisper:
		whisper.visible = false


func _on_objective_completed(objective_label: String) -> void:
	if _dialog_active:
		return
	toast_label.text = "%s — selesai" % objective_label
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	toast.modulate.a = 0.0
	toast.visible = true
	_toast_tween = create_tween()
	_toast_tween.tween_property(toast, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(_toast_duration)
	_toast_tween.tween_property(toast, "modulate:a", 0.0, 0.3)
	_toast_tween.tween_callback(func() -> void: toast.visible = false)


## D-017: dialog aktif membekukan/menyembunyikan efek layar.
func _on_dialog_changed(active: bool) -> void:
	_dialog_active = active
	if active:
		if _flash_tween != null and _flash_tween.is_valid():
			_flash_tween.kill()
		if _toast_tween != null and _toast_tween.is_valid():
			_toast_tween.kill()
		damage_flash.color.a = 0.0
		toast.visible = false
		whisper.visible = false
	else:
		_update_vignette(GameState.sanity)


func _load_feedback() -> void:
	var balance: Variant = _read_json(BALANCE_PATH)
	if balance is Dictionary:
		var feedback: Variant = balance.get("feedback", {})
		if feedback is Dictionary:
			if feedback.has("sanity_warn_threshold"):
				_sanity_warn = int(feedback["sanity_warn_threshold"])
			if feedback.has("sanity_critical_threshold"):
				_sanity_critical = int(feedback["sanity_critical_threshold"])
			if feedback.has("vignette_alpha_warn"):
				_vignette_warn_alpha = float(feedback["vignette_alpha_warn"])
			if feedback.has("vignette_alpha_critical"):
				_vignette_critical_alpha = float(feedback["vignette_alpha_critical"])
			if feedback.has("damage_flash_alpha"):
				_flash_alpha = float(feedback["damage_flash_alpha"])
			if feedback.has("damage_flash_duration"):
				_flash_duration = maxf(0.05, float(feedback["damage_flash_duration"]))
			if feedback.has("toast_duration"):
				_toast_duration = maxf(0.1, float(feedback["toast_duration"]))
	var tutorial: Variant = _read_json(TUTORIAL_PATH)
	if tutorial is Dictionary:
		var hints: Variant = tutorial.get("hints", {})
		if hints is Dictionary:
			var whisper_cfg: Variant = hints.get("whisper", {})
			if whisper_cfg is Dictionary and whisper_cfg.has("text"):
				whisper.text = String(whisper_cfg["text"])


func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return {}
	return JSON.parse_string(FileAccess.get_file_as_string(path))
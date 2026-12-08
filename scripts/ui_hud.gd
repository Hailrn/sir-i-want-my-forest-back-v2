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
const ITEMS_PATH: String = "res://data/items/items.json"
## Skrip layar pemantau kamera (dibuka saat memakai item tablet dari hotbar).
const CAMERA_MONITOR_SCRIPT := preload("res://scripts/ui_camera_monitor.gd")
## Item yang bisa dipakai langsung dari hotbar.
const ITEM_MEDICINE: String = "obat"
const ITEM_SUPPLIES: String = "perbekalan"
const ITEM_BATTERY: String = "baterai"
const HOTBAR_SIZE: int = 6
const HOTBAR_ACTIONS: Array[StringName] = [
	&"hotbar_1", &"hotbar_2", &"hotbar_3",
	&"hotbar_4", &"hotbar_5", &"hotbar_6",
]

const DEFAULT_SANITY_WARN: int = 50
const DEFAULT_SANITY_CRITICAL: int = 25
const DEFAULT_VIGNETTE_WARN_ALPHA: float = 0.3
const DEFAULT_VIGNETTE_CRITICAL_ALPHA: float = 0.55
const DEFAULT_FLASH_ALPHA: float = 0.35
const DEFAULT_FLASH_DURATION: float = 0.3
const DEFAULT_TOAST_DURATION: float = 2.5

@onready var sanity_bar: TextureProgressBar = $Panel/SanityBar
@onready var panel: Panel = $Panel
@onready var sanity_value: Label = $Panel/SanityValue
@onready var hp_bar: TextureProgressBar = $Panel/HpBar
@onready var hp_value: Label = $Panel/HpValue
@onready var hint: Label = $Panel/Hint
@onready var damage_flash: ColorRect = $DamageFlash
@onready var vignette: TextureRect = $Vignette
@onready var whisper: Label = $Whisper
@onready var toast: Panel = $Toast
@onready var toast_label: Label = $Toast/Label
@onready var jumpscare: TextureRect = $JumpscareLayer/Jumpscare

## Tekstur bar kelaparan & stamina (di-swap ilustrator lewat Inspector, ASSETS.md).
@export var hunger_bar_empty: Texture2D
@export var hunger_bar_progress: Texture2D
@export var stamina_bar_empty: Texture2D
@export var stamina_bar_progress: Texture2D
## Bingkai kotak slot hotbar (normal & terpilih), di-swap ilustrator (ASSETS.md).
@export var hotbar_box_texture: Texture2D
@export var hotbar_box_selected_texture: Texture2D
## Foto efek kaget (jumpscare) layar penuh. Placeholder awal
## `assets/placeholders/jumpscare_ghost.png`; kini memakai wajah Kuntilanak
## (`assets/NPC/kunti/Portrait.png`, ekspresi marah). Bisa di-swap ilustrator.
@export var jumpscare_texture: Texture2D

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
## Tween foto kaget (jumpscare) layar penuh.
var _jumpscare_tween: Tween = null
## Hotbar 6 slot (dibangun runtime) & slot terpilih (0..5).
var _hotbar: HBoxContainer = null
var _hotbar_slots: Array[Panel] = []
var _hotbar_labels: Array[Label] = []
var _selected_slot: int = 0
var _item_names: Dictionary = {}
## Progress isi ulang baterai (tahan `use_item`) + bar di atas karakter.
var _recharge_bar: ProgressBar = null
var _recharge_progress: float = 0.0
var _recharge_active: bool = false
## Indikator daya senter di panel kiri.
var _flashlight_title: Label = null
var _flashlight_bar: ProgressBar = null
## Indikator kelaparan & stamina (tampil hanya saat mekanik survival aktif).
var _hunger_title: Label = null
var _hunger_bar: TextureProgressBar = null
var _stamina_title: Label = null
var _stamina_bar: TextureProgressBar = null
## Indikator halusinasi (tampil saat sanity turun di level hutan).
var _hallucination_title: Label = null
## Gaya bingkai kotak hotbar (dibangun dari tekstur export bila tersedia).
var _hotbar_box_style: StyleBoxTexture = null
var _hotbar_box_selected_style: StyleBoxTexture = null


func _ready() -> void:
	_load_feedback()
	_load_item_names()
	sanity_bar.max_value = GameState.sanity_max
	hp_bar.max_value = GameState.hp_max
	hint.text = "1-6 slot · R pakai · F senter · Q obat"
	damage_flash.color.a = 0.0
	vignette.modulate.a = 0.0
	whisper.visible = false
	toast.visible = false
	if jumpscare != null:
		jumpscare.texture = jumpscare_texture
		jumpscare.modulate.a = 0.0
		jumpscare.visible = false
	_last_sanity = GameState.sanity
	_last_hp = GameState.hp
	SignalBus.stats_changed.connect(_refresh)
	SignalBus.objective_completed.connect(_on_objective_completed)
	SignalBus.guardian_jumpscare.connect(_on_jumpscare)
	SignalBus.item_feedback.connect(_on_item_feedback)
	SignalBus.dialog_started.connect(_on_dialog_changed.bind(true))
	SignalBus.dialog_ended.connect(_on_dialog_changed.bind(false))
	GameState.inventory_changed.connect(_refresh_hotbar)
	GameState.flashlight_changed.connect(_refresh_flashlight)
	_build_hotbar()
	_build_flashlight_indicator()
	_build_recharge_bar()
	_build_survival_indicator()
	_build_hallucination_indicator()
	_refresh_hotbar()
	_refresh_flashlight(GameState.flashlight_on, GameState.flashlight_charge, GameState.flashlight_charge_max)
	_refresh(GameState.sanity, GameState.hp)


## Isi ulang baterai berjalan selama `use_item` ditahan pada slot baterai.
func _process(delta: float) -> void:
	_update_recharge(delta)
	_update_recharge_bar_position()
	_update_survival()
	_update_hallucination()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use_medicine"):
		get_viewport().set_input_as_handled()
		_use_medicine()
		return
	if _dialog_active:
		return
	if event.is_action_pressed("use_item"):
		get_viewport().set_input_as_handled()
		# Baterai ditangani sebagai tahan (progress bar) di `_process`.
		if _selected_prototype() != ITEM_BATTERY:
			_use_selected_item()
		return
	for i: int in HOTBAR_SIZE:
		if event.is_action_pressed(HOTBAR_ACTIONS[i]):
			get_viewport().set_input_as_handled()
			_selected_slot = i
			_refresh_hotbar()
			return
	if OS.is_debug_build() and event.is_action_pressed("debug_sanity"):
		get_viewport().set_input_as_handled()
		GameState.apply_sanity_damage(GameState.debug_sanity_damage, "debug F9")


## Memakai item pada slot hotbar terpilih (R). Baterai ditangani tahan di `_process`.
## Aksi pakai terpusat di `GameState.use_item` (semua item berfungsi).
func _use_selected_item() -> void:
	var proto: String = _selected_prototype()
	if proto == "":
		return
	var result: Dictionary = GameState.use_item(proto)
	if String(result.get("action", "")) == "tablet":
		_open_tablet_monitor()
	var message: String = String(result.get("message", ""))
	if message != "":
		show_toast(message)


## Membuka layar monitor kamera tablet bila item tablet dipakai dari hotbar.
func _open_tablet_monitor() -> void:
	if CAMERA_MONITOR_SCRIPT.open(get_tree().current_scene) == null:
		show_toast("Monitor kamera sudah terbuka.")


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
	show_toast("%s — selesai" % objective_label)


## Umpan balik singkat saat item dipakai dari inventory/hotbar.
func _on_item_feedback(message: String) -> void:
	if _dialog_active or message.is_empty():
		return
	show_toast(message)


## Menampilkan toast singkat di HUD (dipakai objektif & umpan balik item).
func show_toast(message: String) -> void:
	toast_label.text = message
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
		if _jumpscare_tween != null and _jumpscare_tween.is_valid():
			_jumpscare_tween.kill()
		damage_flash.color.a = 0.0
		toast.visible = false
		whisper.visible = false
		if jumpscare != null:
			jumpscare.visible = false
			jumpscare.modulate.a = 0.0
		_recharge_active = false
		_recharge_progress = 0.0
		_update_recharge_bar()
	else:
		_update_vignette(GameState.sanity)


## Efek kaget layar penuh saat `SignalBus.guardian_jumpscare` terpancar:
## foto singkat (~0.1 dtk masuk, ~0.5 dtk tahan, ~0.35 dtk keluar).
func _on_jumpscare() -> void:
	if jumpscare == null or _dialog_active or get_tree().paused:
		return
	if jumpscare_texture != null:
		jumpscare.texture = jumpscare_texture
	if _jumpscare_tween != null and _jumpscare_tween.is_valid():
		_jumpscare_tween.kill()
	jumpscare.modulate.a = 0.0
	jumpscare.visible = true
	_jumpscare_tween = create_tween()
	_jumpscare_tween.tween_property(jumpscare, "modulate:a", 1.0, 0.1)
	_jumpscare_tween.tween_interval(0.5)
	_jumpscare_tween.tween_property(jumpscare, "modulate:a", 0.0, 0.35)
	_jumpscare_tween.tween_callback(func() -> void: jumpscare.visible = false)


# ---------------------------------------------------------------------------
# Hotbar 6 slot & isi ulang baterai
# ---------------------------------------------------------------------------

## Id prototipe pada slot hotbar terpilih ("" bila slot kosong).
func _selected_prototype() -> String:
	var slots: Array[String] = GameState.get_hotbar_slots()
	if _selected_slot < 0 or _selected_slot >= slots.size():
		return ""
	return slots[_selected_slot]


## Membangun bilah 6 slot di bawah-tengah layar (tombol 1-6).
func _build_hotbar() -> void:
	if _hotbar != null:
		return
	_hotbar = HBoxContainer.new()
	_hotbar.name = "Hotbar"
	_hotbar.add_theme_constant_override("separation", 8)
	_hotbar.anchor_left = 0.5
	_hotbar.anchor_right = 0.5
	_hotbar.anchor_top = 1.0
	_hotbar.anchor_bottom = 1.0
	_hotbar.offset_left = -332.0
	_hotbar.offset_right = 332.0
	_hotbar.offset_top = -120.0
	_hotbar.offset_bottom = -16.0
	_hotbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hotbar)
	_hotbar_box_style = _make_box_style(hotbar_box_texture)
	_hotbar_box_selected_style = _make_box_style(hotbar_box_selected_texture)
	for i: int in HOTBAR_SIZE:
		var slot: Panel = Panel.new()
		slot.custom_minimum_size = Vector2(104, 104)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _hotbar_box_style != null:
			slot.add_theme_stylebox_override("panel", _hotbar_box_style)
		var label: Label = Label.new()
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(label)
		_hotbar.add_child(slot)
		_hotbar_slots.append(slot)
		_hotbar_labels.append(label)


## Menyegarkan isi & penanda slot terpilih.
func _refresh_hotbar() -> void:
	if _hotbar_labels.is_empty():
		return
	var slots: Array[String] = GameState.get_hotbar_slots()
	for i: int in _hotbar_labels.size():
		var proto: String = slots[i] if i < slots.size() else ""
		var count: int = GameState.get_item_count(proto) if proto != "" else 0
		var item_text: String = "-" if proto == "" else "%s\nx%d" % [_short_name(proto), count]
		_hotbar_labels[i].text = "%d\n%s" % [i + 1, item_text]
		var selected: bool = i == _selected_slot
		if _hotbar_box_style != null:
			var style: StyleBoxTexture = _hotbar_box_style
			if selected and _hotbar_box_selected_style != null:
				style = _hotbar_box_selected_style
			_hotbar_slots[i].add_theme_stylebox_override("panel", style)
			_hotbar_slots[i].modulate = Color.WHITE
		else:
			_hotbar_slots[i].modulate = Color(1.0, 1.0, 0.45) if selected else Color.WHITE


## Membangun StyleBoxTexture (nine-patch) dari tekstur kotak slot; null bila kosong.
func _make_box_style(texture: Texture2D) -> StyleBoxTexture:
	if texture == null:
		return null
	var style: StyleBoxTexture = StyleBoxTexture.new()
	style.texture = texture
	style.texture_margin_left = 18.0
	style.texture_margin_top = 18.0
	style.texture_margin_right = 18.0
	style.texture_margin_bottom = 18.0
	return style


func _short_name(prototype_id: String) -> String:
	return String(_item_names.get(prototype_id, prototype_id))


## Tahan `use_item` pada slot baterai -> progress terisi; tuntas = 1 baterai dipakai.
func _update_recharge(delta: float) -> void:
	var selected: String = _selected_prototype()
	var can_recharge: bool = selected == ITEM_BATTERY and GameState.can_recharge_battery()
	if not can_recharge or _dialog_active or not Input.is_action_pressed("use_item"):
		if _recharge_active:
			_recharge_active = false
			_recharge_progress = 0.0
			_update_recharge_bar()
		return
	_recharge_active = true
	_recharge_progress += delta / maxf(GameState.flashlight_recharge_duration, 0.01)
	if _recharge_progress >= 1.0:
		_recharge_progress = 0.0
		_recharge_active = false
		if GameState.use_battery():
			print("[UIHud] baterai dipakai -> daya %.0f/%.0f" % [
				GameState.flashlight_charge, GameState.flashlight_charge_max
			])
	_update_recharge_bar()


func _build_recharge_bar() -> void:
	if _recharge_bar != null:
		return
	_recharge_bar = ProgressBar.new()
	_recharge_bar.name = "RechargeBar"
	_recharge_bar.min_value = 0.0
	_recharge_bar.max_value = 1.0
	_recharge_bar.value = 0.0
	_recharge_bar.size = Vector2(64, 10)
	_recharge_bar.visible = false
	_recharge_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_recharge_bar)


func _update_recharge_bar() -> void:
	if _recharge_bar == null:
		return
	_recharge_bar.visible = _recharge_active
	_recharge_bar.value = _recharge_progress


## Progress bar mengikuti posisi karakter (dunia -> layar).
func _update_recharge_bar_position() -> void:
	if _recharge_bar == null or not _recharge_bar.visible:
		return
	var player: Node2D = _get_player()
	if player == null:
		return
	var screen_pos: Vector2 = get_viewport().get_canvas_transform() * player.global_position
	_recharge_bar.position = screen_pos + Vector2(-_recharge_bar.size.x * 0.5, -72.0)


func _get_player() -> Node2D:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	return scene.find_child("Player", true, false) as Node2D


## Indikator daya senter (hanya tampil setelah punya item senter).
func _build_flashlight_indicator() -> void:
	if _flashlight_bar != null:
		return
	panel.offset_bottom = 268.0
	_flashlight_title = Label.new()
	_flashlight_title.text = "Senter"
	_flashlight_title.position = Vector2(8, 128)
	_flashlight_title.size = Vector2(232, 18)
	_flashlight_title.add_theme_font_size_override("font_size", 12)
	panel.add_child(_flashlight_title)
	_flashlight_bar = ProgressBar.new()
	_flashlight_bar.position = Vector2(8, 146)
	_flashlight_bar.size = Vector2(232, 10)
	_flashlight_bar.show_percentage = false
	_flashlight_bar.min_value = 0.0
	_flashlight_bar.max_value = GameState.flashlight_charge_max
	_flashlight_bar.value = GameState.flashlight_charge
	panel.add_child(_flashlight_bar)


func _refresh_flashlight(on: bool, charge: float, charge_max: float) -> void:
	if _flashlight_bar == null:
		return
	var has_flashlight: bool = GameState.has_flashlight()
	_flashlight_title.visible = has_flashlight
	_flashlight_bar.visible = has_flashlight
	_flashlight_bar.max_value = maxf(charge_max, 1.0)
	_flashlight_bar.value = charge
	var percent: int = int(round(charge / maxf(charge_max, 1.0) * 100.0))
	_flashlight_title.text = "Senter: %s %d%%" % ["ON" if on else "OFF", percent]


## Indikator kelaparan & stamina (tampil hanya saat mekanik survival aktif,
## yaitu di level hutan lvl_1/2/3 lewat node `SurvivalNeeds`).
func _build_survival_indicator() -> void:
	if _hunger_bar != null:
		return
	panel.offset_bottom = 268.0
	_hunger_title = Label.new()
	_hunger_title.name = "HungerTitle"
	_hunger_title.position = Vector2(8, 156)
	_hunger_title.size = Vector2(232, 18)
	_hunger_title.add_theme_font_size_override("font_size", 12)
	panel.add_child(_hunger_title)
	_hunger_bar = TextureProgressBar.new()
	_hunger_bar.name = "HungerBar"
	_hunger_bar.position = Vector2(8, 174)
	_hunger_bar.size = Vector2(232, 26)
	_hunger_bar.min_value = 0.0
	_hunger_bar.texture_under = hunger_bar_empty
	_hunger_bar.texture_progress = hunger_bar_progress
	_hunger_bar.texture_over = hunger_bar_empty
	_hunger_bar.nine_patch_stretch = true
	panel.add_child(_hunger_bar)
	_stamina_title = Label.new()
	_stamina_title.name = "StaminaTitle"
	_stamina_title.position = Vector2(8, 200)
	_stamina_title.size = Vector2(232, 18)
	_stamina_title.add_theme_font_size_override("font_size", 12)
	panel.add_child(_stamina_title)
	_stamina_bar = TextureProgressBar.new()
	_stamina_bar.name = "StaminaBar"
	_stamina_bar.position = Vector2(8, 218)
	_stamina_bar.size = Vector2(232, 26)
	_stamina_bar.min_value = 0.0
	_stamina_bar.texture_under = stamina_bar_empty
	_stamina_bar.texture_progress = stamina_bar_progress
	_stamina_bar.texture_over = stamina_bar_empty
	_stamina_bar.nine_patch_stretch = true
	panel.add_child(_stamina_bar)


## Menyegarkan bar kelaparan/stamina tiap frame; disembunyikan bila mekanik
## tidak aktif (mis. di desa/scene uji).
func _update_survival() -> void:
	if _hunger_bar == null:
		return
	var active: bool = GameState.survival_enabled
	_hunger_title.visible = active
	_hunger_bar.visible = active
	_stamina_title.visible = active
	_stamina_bar.visible = active
	if not active:
		return
	_hunger_bar.max_value = maxf(GameState.hunger_max, 1.0)
	_hunger_bar.value = GameState.hunger
	_stamina_bar.max_value = maxf(GameState.stamina_max, 1.0)
	_stamina_bar.value = GameState.stamina
	var starving: bool = GameState.is_starving()
	_hunger_bar.modulate = Color(1.0, 0.4, 0.4) if starving else Color.WHITE
	var hunger_percent: int = int(round(GameState.hunger / maxf(GameState.hunger_max, 1.0) * 100.0))
	var stamina_percent: int = int(round(GameState.stamina / maxf(GameState.stamina_max, 1.0) * 100.0))
	_hunger_title.text = "Kelaparan %d%%%s" % [
		hunger_percent, " — makan perbekalan!" if starving else ""]
	_stamina_title.text = "Stamina %d%%%s" % [
		stamina_percent, " (lelah)" if GameState.sprint_locked else ""]


## Indikator halusinasi (placeholder): tampil saat sanity turun di level hutan,
## memperlihatkan seberapa kuat difficulty (musuh cepat/peka, gelap, musuh extra).
func _build_hallucination_indicator() -> void:
	if _hallucination_title != null:
		return
	_hallucination_title = Label.new()
	_hallucination_title.name = "HallucinationTitle"
	_hallucination_title.position = Vector2(8, 246)
	_hallucination_title.size = Vector2(232, 18)
	_hallucination_title.add_theme_font_size_override("font_size", 12)
	_hallucination_title.modulate = Color(0.85, 0.55, 0.95)
	_hallucination_title.visible = false
	panel.add_child(_hallucination_title)


func _update_hallucination() -> void:
	if _hallucination_title == null:
		return
	var intensity: float = GameState.get_hallucination_intensity()
	var visible_now: bool = GameState.survival_enabled and intensity > 0.0 and not _dialog_active
	_hallucination_title.visible = visible_now
	if not visible_now:
		return
	_hallucination_title.text = "Halusinasi %d%%" % int(round(intensity * 100.0))


## Nama item untuk label hotbar (placeholder prefix dibuang agar ringkas).
func _load_item_names() -> void:
	var data: Variant = _read_json(ITEMS_PATH)
	if data is Dictionary:
		for id: String in (data as Dictionary).keys():
			var prototype: Variant = (data as Dictionary)[id]
			if prototype is Dictionary and prototype.has("name"):
				_item_names[id] = String(prototype["name"])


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
extends CanvasLayer
## ui_options — menu opsi & aksesibilitas (Prompt 20, Bagian A).
##
## Membaca/menulis setelan lewat `Settings` (`user://settings.cfg`). Semua
## kontrol dibangun runtime (pola `objective_hint`) agar scene tetap kecil dan
## daftar tombol pada tab "Kontrol" selalu diambil dari `InputMap` saat runtime
## — bukan teks yang ditulis manual.
##
## Dipasang sebagai anak `ui_main_menu.tscn` dan `ui_pause.tscn`; root memakai
## `process_mode = ALWAYS` sehingga tetap bisa dibuka saat tree di-pause.
## Teks UI berbahasa Indonesia; tidak ada teks cerita di sini.

## Tema skin menu opsi (dibangun dari aset `assets/HUD/settings_hud`).
@export var theme: Theme

const OPTIONS_LAYER: int = 95
const PANEL_SIZE: Vector2 = Vector2(780, 580)
const VOLUME_MIN: float = 0.0
const VOLUME_MAX: float = 1.0
const VOLUME_STEP: float = 0.05
const TEXT_SPEED_MIN: float = 0.5
const TEXT_SPEED_MAX: float = 2.0
const TEXT_SPEED_STEP: float = 0.25

## Nama aksi input -> label Indonesia untuk tab Kontrol (bukan teks cerita).
const ACTION_LABELS: Dictionary = {
	"move_up": "Gerak atas",
	"move_down": "Gerak bawah",
	"move_left": "Gerak kiri",
	"move_right": "Gerak kanan",
	"sprint": "Sprint",
	"interact": "Interaksi",
	"inventory": "Inventory",
	"toggle_flashlight": "Senter (nyala/mati)",
	"use_medicine": "Pakai obat cepat",
	"use_item": "Pakai item terpilih",
	"hotbar_1": "Pilih slot 1",
	"hotbar_2": "Pilih slot 2",
	"hotbar_3": "Pilih slot 3",
	"hotbar_4": "Pilih slot 4",
	"hotbar_5": "Pilih slot 5",
	"hotbar_6": "Pilih slot 6",
	"pause": "Pause",
	"fullscreen": "Layar penuh",
	"dialog_skip": "Lewati teks dialog",
}

var _controls: Dictionary = {}
var _loading: bool = false
var _tabs: TabContainer = null
## Wadah isi tab yang sedang dibangun (di dalam ScrollContainer).
var _active_box: VBoxContainer = null


func _ready() -> void:
	layer = OPTIONS_LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	visible = false
	_refresh_from_settings()


## Tampilkan menu opsi (dipanggil tombol "Opsi" di menu utama/pause).
func open_options() -> void:
	_refresh_from_settings()
	visible = true
	if _tabs != null:
		_tabs.current_tab = 0
	print("[UIOptions] buka")


## Sembunyikan menu opsi.
func close_options() -> void:
	if not visible:
		return
	visible = false
	print("[UIOptions] tutup")


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close_options()


# ---------------------------------------------------------------------------
# Pembangunan UI
# ---------------------------------------------------------------------------

func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = PANEL_SIZE
	if theme != null:
		panel.theme = theme
	center.add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title_panel: PanelContainer = PanelContainer.new()
	title_panel.theme_type_variation = &"TitlePlaque"
	title_panel.custom_minimum_size = Vector2(320, 72)
	title_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if theme == null:
		title_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var title: Label = Label.new()
	title.text = "OPSI"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title_panel.add_child(title)
	vbox.add_child(title_panel)

	var divider: HSeparator = HSeparator.new()
	vbox.add_child(divider)

	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_tabs)
	_tabs.add_child(_build_audio_tab())
	_tabs.add_child(_build_display_tab())
	_tabs.add_child(_build_accessibility_tab())
	_tabs.add_child(_build_dialog_tab())
	_tabs.add_child(_build_controls_tab())

	var close_button: Button = Button.new()
	close_button.text = "Kembali"
	close_button.custom_minimum_size = Vector2(0, 40)
	close_button.pressed.connect(close_options)
	vbox.add_child(close_button)


func _build_audio_tab() -> Control:
	var root: VBoxContainer = _make_tab("Audio")
	var box: VBoxContainer = _active_box
	_add_slider(box, "Volume Master", "master_volume", VOLUME_MIN, VOLUME_MAX, VOLUME_STEP)
	_add_slider(box, "Volume Musik", "music_volume", VOLUME_MIN, VOLUME_MAX, VOLUME_STEP)
	_add_slider(box, "Volume SFX", "sfx_volume", VOLUME_MIN, VOLUME_MAX, VOLUME_STEP)
	_add_slider(box, "Volume Ambient", "ambient_volume", VOLUME_MIN, VOLUME_MAX, VOLUME_STEP)
	return root


func _build_display_tab() -> Control:
	var root: VBoxContainer = _make_tab("Tampilan")
	var box: VBoxContainer = _active_box
	_add_toggle(box, "Layar penuh (F11)", "fullscreen")

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var label: Label = Label.new()
	label.text = "Skala UI"
	label.custom_minimum_size = Vector2(200, 0)
	row.add_child(label)
	var option: OptionButton = OptionButton.new()
	for scale_value: int in Settings.UI_SCALE_OPTIONS:
		option.add_item("%d%%" % scale_value)
	option.item_selected.connect(_on_ui_scale_selected)
	row.add_child(option)
	if theme != null:
		option.get_popup().theme = theme
	box.add_child(row)
	_controls["ui_scale"] = option
	return root


func _build_accessibility_tab() -> Control:
	var root: VBoxContainer = _make_tab("Aksesibilitas")
	var box: VBoxContainer = _active_box
	_add_toggle(box, "Kurangi getar kamera", "reduce_shake")
	_add_toggle(box, "Tampilkan petunjuk kontekstual", "show_hints")
	_add_toggle(box, "Keterangan suara (isyarat visual)", "show_sound_captions")
	return root


func _build_dialog_tab() -> Control:
	var root: VBoxContainer = _make_tab("Dialog")
	var box: VBoxContainer = _active_box
	_add_slider(box, "Kecepatan teks dialog", "dialog_text_speed",
		TEXT_SPEED_MIN, TEXT_SPEED_MAX, TEXT_SPEED_STEP)
	var note: Label = Label.new()
	note.text = "Lewati teks: X · Lewati semua: tombol di balon dialog"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(note)
	return root


## Tab Kontrol: daftar aksi & tombol dibaca dari `InputMap` saat runtime.
func _build_controls_tab() -> Control:
	var root: VBoxContainer = _make_tab("Kontrol")
	var box: VBoxContainer = _active_box
	for action: String in InputMap.get_actions():
		if String(action).begins_with("ui_") or String(action).begins_with("debug_"):
			continue
		var row: Label = Label.new()
		row.text = "%s : %s" % [_action_label(action), _action_events(action)]
		box.add_child(row)
	return root


func _make_tab(tab_name: String) -> VBoxContainer:
	var root: VBoxContainer = VBoxContainer.new()
	root.name = tab_name
	root.add_theme_constant_override("separation", 10)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var box: VBoxContainer = VBoxContainer.new()
	box.name = "Isi"
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	scroll.add_child(box)
	_active_box = box
	return root


func _add_slider(parent: Control, label_text: String, key: String,
		min_value: float, max_value: float, step: float) -> HSlider:
	var row: VBoxContainer = VBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	var header: HBoxContainer = HBoxContainer.new()
	var label: Label = Label.new()
	label.text = label_text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(label)
	var value_label: Label = Label.new()
	value_label.text = ""
	header.add_child(value_label)
	row.add_child(header)

	var slider: HSlider = HSlider.new()
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = step
	slider.custom_minimum_size = Vector2(320, 24)
	slider.value_changed.connect(_on_slider_changed.bind(key, value_label))
	row.add_child(slider)

	parent.add_child(row)
	_controls[key] = slider
	_controls["%s_label" % key] = value_label
	return slider


func _add_toggle(parent: Control, label_text: String, key: String) -> CheckButton:
	var check: CheckButton = CheckButton.new()
	check.text = label_text
	check.toggled.connect(_on_toggle_changed.bind(key))
	parent.add_child(check)
	_controls[key] = check
	return check


# ---------------------------------------------------------------------------
# Sinkronisasi nilai
# ---------------------------------------------------------------------------

func _refresh_from_settings() -> void:
	_loading = true
	var values: Dictionary = Settings.all()
	if _controls.has("master_volume"):
		for key: String in ["master_volume", "music_volume", "sfx_volume", "ambient_volume"]:
			var slider: HSlider = _controls.get(key)
			if slider != null:
				slider.value = float(values.get(key, 1.0))
				_update_value_label(key, slider.value)
	if _controls.has("dialog_text_speed"):
		var speed_slider: HSlider = _controls["dialog_text_speed"]
		speed_slider.value = float(values.get("dialog_text_speed", 1.0))
		_update_value_label("dialog_text_speed", speed_slider.value)
	for key: String in ["fullscreen", "reduce_shake", "show_hints", "show_sound_captions"]:
		var check: CheckButton = _controls.get(key)
		if check != null:
			check.set_pressed_no_signal(bool(values.get(key, false)))
	var option: OptionButton = _controls.get("ui_scale")
	if option != null:
		var scale_value: int = int(values.get("ui_scale", 100))
		var index: int = Settings.UI_SCALE_OPTIONS.find(scale_value)
		option.select(maxi(index, 0))
	_loading = false


func _on_slider_changed(value: float, key: String, value_label: Label) -> void:
	_update_value_label(key, value, value_label)
	if _loading:
		return
	Settings.set_value(key, value)


func _on_toggle_changed(pressed: bool, key: String) -> void:
	if _loading:
		return
	Settings.set_value(key, pressed)


func _on_ui_scale_selected(index: int) -> void:
	if _loading:
		return
	if index < 0 or index >= Settings.UI_SCALE_OPTIONS.size():
		return
	Settings.set_value("ui_scale", Settings.UI_SCALE_OPTIONS[index])


func _update_value_label(key: String, value: float, label: Label = null) -> void:
	var target: Label = label if label != null else (_controls.get("%s_label" % key) as Label)
	if target == null:
		return
	if key == "dialog_text_speed":
		target.text = "%.2fx" % value
	else:
		target.text = "%d%%" % int(round(value * 100.0))


# ---------------------------------------------------------------------------
# Tab Kontrol
# ---------------------------------------------------------------------------

func _action_label(action: String) -> String:
	if ACTION_LABELS.has(action):
		return String(ACTION_LABELS[action])
	return action.capitalize()


func _action_events(action: String) -> String:
	var parts: PackedStringArray = []
	for event: InputEvent in InputMap.action_get_events(action):
		var text: String = _event_text(event)
		if not text.is_empty() and not parts.has(text):
			parts.append(text)
	return ", ".join(parts) if parts.size() > 0 else "(belum dipetakan)"


func _event_text(event: InputEvent) -> String:
	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		var code: int = key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode
		return OS.get_keycode_string(code)
	if event is InputEventMouseButton:
		return "Mouse %d" % (event as InputEventMouseButton).button_index
	if event is InputEventJoypadButton:
		return "Gamepad %d" % (event as InputEventJoypadButton).button_index
	if event is InputEventJoypadMotion:
		return "Stik"
	return ""
extends CanvasLayer
## ui_dialogue_balloon — balon dialog (Sprint 1, Prompt 03).
##
## Memakai komponen bawaan Dialogue Manager (`DialogueLabel`,
## `DialogueResponsesMenu`) alih-alih sistem dialog sendiri. Menampilkan potret
## pembicara (placeholder bila `portrait` kosong), nama pembicara, teks, tombol
## lanjut, dan daftar pilihan.
##
## Sinyal global: memancarkan `SignalBus.dialog_started` saat dialog mulai dan
## `SignalBus.dialog_ended` saat balon ditutup.

## Slot potret manual (fallback). Bila `portrait_library` punya potret untuk
## karakter + ekspresi baris aktif, itu yang dipakai. Placeholder dipakai bila
## keduanya kosong (AGENTS.md §2).
@export var portrait: Texture2D:
	set(value):
		portrait = value
		_resolved_portrait = value
		_update_portrait()

## Peta potret per karakter/ekspresi. Bila kosong, dimuat dari
## `DEFAULT_PORTRAIT_LIBRARY_PATH`.
@export var portrait_library: DialogPortraitLibrary

## Kunci karakter untuk baris milik pemain. Dialog memakai nama panggilan
## pemain (`GameState.player_name`, bisa diganti), sedangkan potret pemain
## selalu tersimpan di bawah kunci kanonik ini. Jadi potret pemain tidak ikut
## berubah walau pemain mengganti nama.
@export var player_character_key: String = "Disa"

## Aksi untuk melanjutkan dialog.
@export var next_action: StringName = &"ui_accept"
## Aksi untuk melewati animasi ketik teks.
@export var skip_action: StringName = &"ui_cancel"

## Aksi "lewati teks baris aktif" (Prompt 20B). X dipilih karena tidak
## bertabrakan dengan aksi gameplay mana pun (lihat DECISIONS).
const SKIP_ACTION: StringName = &"dialog_skip"

@export_group("Typing SFX")
## SFX "tick" per huruf saat teks dialog diketik. Berkas `Pixel game text
## dialogue sound effect` berisi deretan tick panjang, jadi yang dipakai adalah
## satu tick pendek hasil potongan (`assets/sfx/dialogue_type_tick.wav`).
@export var type_sfx: AudioStream
## Bus audio untuk `type_sfx`.
@export var type_sfx_bus: StringName = &"SFX"
## Volume (dB) `type_sfx`.
@export var type_sfx_volume_db: float = -3.0

## Kecepatan ketik dasar (detik/huruf) bila `data/balance.json` tidak lengkap.
const DEFAULT_SECONDS_PER_STEP: float = 0.02
const BALANCE_PATH: String = "res://data/balance.json"
## Peta potret bawaan (dipakai bila `portrait_library` tidak diisi di scene).
const DEFAULT_PORTRAIT_LIBRARY_PATH: String = "res://data/portraits.tres"

@onready var balloon: Control = %Balloon
@onready var portrait_rect: TextureRect = %Portrait
@onready var portrait_placeholder: ColorRect = %PortraitPlaceholder
@onready var character_label: Label = %CharacterLabel
@onready var dialogue_label: DialogueLabel = %DialogueLabel
@onready var responses_menu: DialogueResponsesMenu = %ResponsesMenu
@onready var continue_button: Button = %ContinueButton
@onready var skip_all_button: Button = %SkipAllButton

var dialogue_resource: DialogueResource
var start_from_cue: String = ""
var temporary_game_states: Array = []
var is_waiting_for_input: bool = false

var _closed: bool = false
## True selama "Lewati semua" menelusuri baris; input diabaikan sementara.
var _skipping_all: bool = false
var _seconds_per_step_base: float = DEFAULT_SECONDS_PER_STEP
## Tekstur potret yang sedang tampil (hasil resolusi library atau `portrait`).
var _resolved_portrait: Texture2D
## Pemutar SFX ketik (dibuat runtime; mengikuti pola Player/audio lain).
var _type_player: AudioStreamPlayer = null

var dialogue_line: DialogueLine:
	set(value):
		if value:
			dialogue_line = value
			apply_dialogue_line()
		else:
			_close_balloon()
	get:
		return dialogue_line


func _ready() -> void:
	balloon.hide()
	_update_portrait()
	_load_text_speed()
	_setup_type_sfx()
	if responses_menu.next_action.is_empty():
		responses_menu.next_action = next_action
	continue_button.pressed.connect(_on_continue_pressed)
	skip_all_button.pressed.connect(skip_all)
	responses_menu.response_selected.connect(_on_response_selected)


## Siapkan pemutar SFX ketik (runtime) dan sambungkan ke sinyal `spoke`
## DialogueLabel: satu tick per huruf yang muncul.
func _setup_type_sfx() -> void:
	if type_sfx == null:
		return
	_type_player = AudioStreamPlayer.new()
	_type_player.name = "TypeSfx"
	_type_player.bus = type_sfx_bus
	_type_player.stream = type_sfx
	_type_player.volume_db = type_sfx_volume_db
	add_child(_type_player)
	dialogue_label.spoke.connect(_on_spoke)


## Bunyikan tick per huruf; spasi/putus baris dilewati agar tidak berisik.
func _on_spoke(letter: String, _letter_index: int, _speed: float) -> void:
	if _type_player == null or letter.strip_edges().is_empty():
		return
	_type_player.play()


## Mulai dialog dari `with_dialogue_resource` (opsional) atau resource scene ini.
func start(with_dialogue_resource: DialogueResource = null, cue: String = "", extra_game_states: Array = []) -> void:
	temporary_game_states = [self] + extra_game_states
	if is_instance_valid(with_dialogue_resource):
		dialogue_resource = with_dialogue_resource
	if not cue.is_empty():
		start_from_cue = cue
	_apply_text_speed()
	show()
	SignalBus.dialog_started.emit()
	dialogue_line = await dialogue_resource.get_next_dialogue_line(start_from_cue, temporary_game_states)


## Terapkan [DialogueLine] ke tampilan balon.
func apply_dialogue_line() -> void:
	is_waiting_for_input = false
	balloon.show()
	character_label.visible = not dialogue_line.character.is_empty()
	character_label.text = dialogue_line.character
	_update_portrait_for_line(dialogue_line)
	dialogue_label.hide()
	dialogue_label.dialogue_line = dialogue_line
	responses_menu.hide()
	responses_menu.responses = dialogue_line.responses
	continue_button.hide()
	skip_all_button.visible = dialogue_line.responses.is_empty()

	dialogue_label.show()
	if not dialogue_line.text.is_empty():
		dialogue_label.type_out()
		await dialogue_label.finished_typing

	if dialogue_line.responses.size() > 0:
		responses_menu.show()
		responses_menu.focus_first_item()
	else:
		is_waiting_for_input = true
		continue_button.show()


## Lanjut ke baris berikutnya.
func next(next_id: String) -> void:
	if _skipping_all:
		return
	dialogue_line = await dialogue_resource.get_next_dialogue_line(next_id, temporary_game_states)


## Lewati semua baris sampai dialog selesai ATAU berhenti di pilihan respons.
##
## Setiap `do` dieksekusi tepat sekali: Dialogue Manager menjalankan mutasi saat
## baris diambil (`get_next_dialogue_line`), dan loop ini menelusuri tiap baris
## satu kali tanpa mengulang baris yang sudah lewat. Karena itu efek seperti
## `GameState.grant_wage()` tidak dobel dan tidak terlewat (probe Prompt 20B).
func skip_all() -> void:
	if _skipping_all or not balloon.visible or dialogue_line == null:
		return
	_skipping_all = true
	var line: DialogueLine = dialogue_line
	var guard: int = 0
	while line != null and line.responses.is_empty():
		var next_id: String = line.next_id
		if next_id.is_empty():
			line = null
			break
		line = await dialogue_resource.get_next_dialogue_line(next_id, temporary_game_states)
		guard += 1
		if guard > 500:
			push_warning("[Dialog] skip_all berhenti pada batas 500 baris")
			break
	_skipping_all = false
	if not is_inside_tree():
		return
	if line == null:
		dialogue_line = null
		return
	# Baris terakhir (atau baris pilihan): tampilkan, lalu langsung selesaikan
	# animasi ketik supaya pemain tidak menunggu.
	dialogue_line = line
	if dialogue_label.is_typing:
		dialogue_label.skip_typing()


func _close_balloon() -> void:
	if _closed:
		return
	_closed = true
	SignalBus.dialog_ended.emit()
	if owner == null:
		queue_free()
	else:
		hide()


func _update_portrait() -> void:
	if not is_node_ready():
		return
	portrait_rect.texture = _resolved_portrait
	portrait_rect.visible = _resolved_portrait != null
	portrait_placeholder.visible = _resolved_portrait == null
	_fit_portrait_to_bottom()


## Muat potret **utuh** di dalam bingkai potret, rata bawah & tengah.
##
## Potret diskalakan dengan satu faktor yang sama (rasio asli terjaga) agar
## muat pada lebar **dan** tinggi `PortraitFrame`, lalu diletakkan di tengah
## horizontal dan menempel garis bawah bingkai. Dengan begini semua ekspresi
## (yang tingginya berbeda) tetap rapi di dalam bingkai, tidak menembus garis
## kayu atas maupun bawah balon. `scale` sisa dari scene/override selalu
## direset ke 1 karena ukuran kini diatur lewat offset.
func _fit_portrait_to_bottom() -> void:
	if _resolved_portrait == null or portrait_rect == null:
		return
	var frame: Control = portrait_rect.get_parent() as Control
	if frame == null:
		return
	var tex_size: Vector2 = _resolved_portrait.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		return
	var frame_size: Vector2 = frame.size
	if frame_size.x <= 0.0 or frame_size.y <= 0.0:
		# Tata letak belum siap: coba lagi setelah satu frame.
		_fit_portrait_to_bottom.call_deferred()
		return
	var fit_scale: float = minf(frame_size.x / tex_size.x, frame_size.y / tex_size.y)
	var drawn_size: Vector2 = tex_size * fit_scale
	var left: float = (frame_size.x - drawn_size.x) * 0.5
	portrait_rect.scale = Vector2.ONE
	portrait_rect.pivot_offset = Vector2.ZERO
	portrait_rect.anchor_left = 0.0
	portrait_rect.anchor_right = 0.0
	portrait_rect.anchor_top = 1.0
	portrait_rect.anchor_bottom = 1.0
	portrait_rect.offset_left = left
	portrait_rect.offset_right = left + drawn_size.x
	portrait_rect.offset_bottom = 0.0
	portrait_rect.offset_top = -drawn_size.y


## Pilih potret untuk baris aktif dari library (karakter + tag ekspresi).
##
## Ekspresi diambil dari tag dialog `[#portrait=<ekspresi>]`. Bila library
## tidak punya potretnya, dipakai `portrait` (slot manual) sebagai fallback.
func _update_portrait_for_line(line: DialogueLine) -> void:
	var texture: Texture2D = null
	var library: DialogPortraitLibrary = _get_portrait_library()
	if library != null:
		texture = library.get_portrait(
			_portrait_character_key(line.character), line.get_tag_value("portrait"))
	if texture == null:
		texture = portrait
	_resolved_portrait = texture
	_update_portrait()


## Nama pembicara yang dipakai untuk mencari potret. Baris milik pemain
## dipetakan ke `player_character_key` supaya tetap dapat potret walau namanya
## diganti saat bermain.
func _portrait_character_key(character: String) -> String:
	if not character.is_empty() and character == GameState.player_name:
		return player_character_key
	return character


func _get_portrait_library() -> DialogPortraitLibrary:
	if portrait_library != null:
		return portrait_library
	if ResourceLoader.exists(DEFAULT_PORTRAIT_LIBRARY_PATH):
		portrait_library = load(DEFAULT_PORTRAIT_LIBRARY_PATH) as DialogPortraitLibrary
	return portrait_library


func _unhandled_input(event: InputEvent) -> void:
	if not balloon.visible or _skipping_all:
		return
	var clicked: bool = event is InputEventMouseButton \
		and (event as InputEventMouseButton).pressed \
		and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	# Lewati teks baris aktif (Prompt 20B, aksi `dialog_skip` = X).
	if event.is_action_pressed(SKIP_ACTION):
		get_viewport().set_input_as_handled()
		if dialogue_label.is_typing:
			dialogue_label.skip_typing()
		return
	if dialogue_label.is_typing:
		if event.is_action_pressed(skip_action) or clicked:
			get_viewport().set_input_as_handled()
			dialogue_label.skip_typing()
		return
	# Klik di mana saja (atau `ui_accept`) melanjutkan baris saat menunggu input.
	if is_waiting_for_input and (event.is_action_pressed(next_action) or clicked):
		get_viewport().set_input_as_handled()
		next(dialogue_line.next_id)


func _on_continue_pressed() -> void:
	if is_waiting_for_input:
		next(dialogue_line.next_id)


func _on_response_selected(response: DialogueResponse) -> void:
	next(response.next_id)


## Kecepatan teks dari setelan (`Settings`), dasar dari `data/balance.json`.
func _load_text_speed() -> void:
	if not FileAccess.file_exists(BALANCE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary):
		return
	var dialog: Variant = (parsed as Dictionary).get("dialog", {})
	if dialog is Dictionary:
		_seconds_per_step_base = maxf(0.0, float(dialog.get(
			"base_seconds_per_step", DEFAULT_SECONDS_PER_STEP)))


func _apply_text_speed() -> void:
	var speed: float = maxf(0.25, float(Settings.get_value("dialog_text_speed")))
	dialogue_label.seconds_per_step = _seconds_per_step_base / speed

extends Node
## audio_cue — peta sinyal `SignalBus` -> `AudioStream` + isyarat visual suara
## (Prompt 20, Bagian C).
##
## Satu instance per scene (`scenes/system/audio_cues.tscn`): menu utama, desa,
## lvl_1–lvl_3, dan epilog. Slot stream berupa `@export` (kebijakan placeholder
## D-008): biarkan kosong bila audio final belum ada — cue menjadi no-op dan
## hanya dicatat **sekali** per cue di console (tidak error).
##
## Slot per scene:
##   - `music_stream`      : musik latar scene (menu utama, stage lvl_1–lvl_3,
##     koridor hutan pra-Level-1),
##   - `boss_music_stream` : musik boss (lvl_3). Dibiarkan kosong di scene lain;
##     bila diisi, `music_stream` diganti track ini saat seluruh objektif level
##     selesai (di Level 3 itu momen makelar muncul),
##   - `ambient_stream`    : ambient per level (hutan malam, desa, dll.).
##
## `SignalBus.guardian_sign(position, variant_id)` memicu SFX tanda **dan**
## isyarat visual: denyut tepi layar + teks keterangan arah relatif terhadap
## pemain. Isyarat visual mengikuti setelan `show_sound_captions` (default aktif).
##
## Langkah kaki tidak di sini: dipasang di `player.gd` (timer saat bergerak,
## jongkok lebih pelan) sesuai Prompt 20C.

const BALANCE_PATH: String = "res://data/balance.json"
const CAPTION_LAYER_INDEX: int = 15
const DEFAULT_CAPTION_DURATION: float = 2.5
const DEFAULT_PULSE_ALPHA: float = 0.55
const DEFAULT_PULSE_DURATION: float = 0.5
const EDGE_THICKNESS: float = 8.0
## Potongan cue SFX: `cue_id` -> `[mulai, selesai]` (detik). Berkas SFX user
## berupa **paket** berisi deretan variasi (mis. `digging-dirt` 132 dtk,
## `Item Pickup ... 10 Variations` 40 dtk), jadi tiap cue dipotong ke satu
## variasi pertama agar tidak "kebablasan". `mulai` melewati keheningan awal.
## Cue yang tidak ada di sini diputar utuh.
const DEFAULT_SFX_BOUNDS: Dictionary = {
	"plant": [0.0, 1.2],
	"sapling_trampled": [0.15, 0.5],
	"damage": [1.0, 2.8],
	"forest_health": [2.45, 3.0],
	"phase_change": [1.0, 5.4],
	"objectives_complete": [0.15, 1.8],
	"ritual_completed": [0.15, 3.75],
	"boss_defeated": [0.1, 6.25],
	"guardian_sign": [0.0, 3.4],
	"guardian_attack": [0.6, 2.6],
	"flashlight": [0.1, 0.5],
}
## Nama arah 8 penjuru (indeks hasil pembulatan sudut, layar Y ke bawah).
const DIRECTION_NAMES: Array[String] = [
	"kanan", "kanan bawah", "bawah", "kiri bawah",
	"kiri", "kiri atas", "atas", "kanan atas",
]

@export_group("Music & Ambient")
## Musik latar scene ini (menu utama / stage level / koridor). Kosong = no-op.
@export var music_stream: AudioStream
## Musik boss scene ini (Level 3). Kosong = no-op; bila diisi, `music_stream`
## diganti track ini saat seluruh objektif level selesai (makelar muncul).
@export var boss_music_stream: AudioStream
## Ambient loop scene ini (per level). Kosong = no-op.
@export var ambient_stream: AudioStream

@export_group("SFX")
@export var plant_stream: AudioStream
@export var sapling_trampled_stream: AudioStream
@export var damage_stream: AudioStream
@export var forest_health_stream: AudioStream
@export var phase_change_stream: AudioStream
@export var objectives_complete_stream: AudioStream
@export var ritual_completed_stream: AudioStream
@export var boss_defeated_stream: AudioStream
@export var guardian_sign_stream: AudioStream
## SFX saat hantu masuk fase serang.
@export var guardian_attack_stream: AudioStream
## SFX saat senter dinyalakan/dimatikan.
@export var flashlight_stream: AudioStream

var _caption_duration: float = DEFAULT_CAPTION_DURATION
var _pulse_alpha: float = DEFAULT_PULSE_ALPHA
var _pulse_duration: float = DEFAULT_PULSE_DURATION
var _logged: Dictionary = {}
## Token per pemutar (`AudioStreamPlayer`) untuk membatalkan penjadwalan stop
## cue lama bila pemutar yang sama dipakai cue baru (mis. `plant` lalu `damage`).
var _play_id: Dictionary = {}

var _last_sanity: int = 0
var _last_hp: int = 0
var _last_forest_health: int = 0
var _last_flashlight_on: bool = false
var _caption_layer: CanvasLayer = null
var _caption_label: Label = null
var _edge_top: ColorRect = null
var _edge_bottom: ColorRect = null
var _edge_left: ColorRect = null
var _edge_right: ColorRect = null
var _caption_token: int = 0

@onready var music_player: AudioStreamPlayer = $Music
@onready var ambient_player: AudioStreamPlayer = $Ambient
@onready var sfx_player: AudioStreamPlayer = $Sfx
@onready var sfx_player_2: AudioStreamPlayer = $Sfx2


func _ready() -> void:
	_load_config()
	_last_sanity = GameState.sanity
	_last_hp = GameState.hp
	_last_forest_health = GameState.forest_health
	SignalBus.sapling_trampled.connect(_on_sapling_trampled)
	SignalBus.forest_health_changed.connect(_on_forest_health_changed)
	SignalBus.stats_changed.connect(_on_stats_changed)
	SignalBus.phase_changed.connect(_on_phase_changed)
	SignalBus.level_objectives_complete.connect(_on_objectives_complete)
	SignalBus.ritual_completed.connect(_on_ritual_completed)
	SignalBus.boss_defeated.connect(_on_boss_defeated)
	SignalBus.guardian_sign.connect(_on_guardian_sign)
	SignalBus.guardian_attack_phase.connect(_on_guardian_attack_phase)
	GameState.flashlight_changed.connect(_on_flashlight_changed)
	_last_flashlight_on = GameState.flashlight_on
	_start_music()
	_start_ambient()


# ---------------------------------------------------------------------------
# Cue sinyal
# ---------------------------------------------------------------------------

func _on_sapling_trampled(_position: Vector2) -> void:
	_play(sfx_player_2, sapling_trampled_stream, "sapling_trampled")


## Tanam menaikkan Forest Health; hanya nilai naik yang berbunyi.
func _on_forest_health_changed(value: int) -> void:
	var increased: bool = value > _last_forest_health
	_last_forest_health = value
	if not increased:
		return
	_play(sfx_player, plant_stream, "plant")
	_play(sfx_player_2, forest_health_stream, "forest_health")


## Damage (sanity/HP turun) -> SFX luka.
func _on_stats_changed(sanity: int, hp: int) -> void:
	var damaged: bool = sanity < _last_sanity or hp < _last_hp
	_last_sanity = sanity
	_last_hp = hp
	if not damaged:
		return
	_play(sfx_player, damage_stream, "damage")


func _on_phase_changed(_phase: int) -> void:
	_play(sfx_player, phase_change_stream, "phase_change")


func _on_objectives_complete() -> void:
	_play(sfx_player_2, objectives_complete_stream, "objectives_complete")
	# Level 3: objektif selesai = makelar muncul -> ganti ke musik boss.
	_switch_music(boss_music_stream)


func _on_ritual_completed() -> void:
	_play(sfx_player_2, ritual_completed_stream, "ritual_completed")


func _on_boss_defeated() -> void:
	_play(sfx_player_2, boss_defeated_stream, "boss_defeated")


## Fase tanda penjaga hutan: SFX + keterangan visual arah sumber suara.
func _on_guardian_sign(position: Vector2, variant_id: String) -> void:
	_play(sfx_player_2, guardian_sign_stream, "guardian_sign")
	if not bool(Settings.get_value("show_sound_captions")):
		return
	_show_caption(position, variant_id)


## Fase serang hantu: SFX menjerit.
func _on_guardian_attack_phase() -> void:
	_play(sfx_player_2, guardian_attack_stream, "guardian_attack")


## Senter hidup/mati: mainkan SFX saat status berubah (bukan tiap tick
## pengurasan daya, karena `flashlight_changed` juga dipancarkan terus).
func _on_flashlight_changed(on: bool, _charge: float, _max: float) -> void:
	if on == _last_flashlight_on:
		return
	_last_flashlight_on = on
	_play(sfx_player, flashlight_stream, "flashlight")


# ---------------------------------------------------------------------------
# Musik & ambient
# ---------------------------------------------------------------------------

func _start_music() -> void:
	if music_stream == null:
		_log_once("music", "[AudioCue] musik scene kosong (placeholder) -> dilewati")
		return
	music_player.stream = music_stream
	music_player.play()


## Ganti musik yang sedang diputar (mis. `music_stream` -> `boss_music_stream`
## saat boss muncul). Kosong = no-op; pemutar dihentikan sebelum track baru.
func _switch_music(stream: AudioStream) -> void:
	if stream == null or music_player == null:
		return
	if music_player.stream == stream and music_player.playing:
		return
	music_player.stop()
	music_player.stream = stream
	music_player.play()


func _start_ambient() -> void:
	if ambient_stream == null:
		_log_once("ambient", "[AudioCue] ambient scene kosong (placeholder) -> dilewati")
		return
	ambient_player.stream = ambient_stream
	ambient_player.play()


# ---------------------------------------------------------------------------
# Isyarat visual suara (keterangan + denyut tepi layar)
# ---------------------------------------------------------------------------

func _show_caption(source_position: Vector2, variant_id: String) -> void:
	_ensure_caption_ui()
	if _caption_label == null:
		return
	var direction: String = _direction_text(source_position)
	_caption_label.text = "Suara hantu (%s) dari arah %s" % [
		variant_id, direction
	]
	_caption_layer.visible = true
	_pulse_edge(source_position)
	_caption_token += 1
	var token: int = _caption_token
	await get_tree().create_timer(_caption_duration).timeout
	if token == _caption_token and is_instance_valid(_caption_label):
		_caption_layer.visible = false


## Arah sumber relatif terhadap pemain (8 penjuru, teks Indonesia).
func _direction_text(source_position: Vector2) -> String:
	var player: Node2D = _get_player()
	var origin: Vector2 = player.global_position if player != null else Vector2.ZERO
	var to_source: Vector2 = source_position - origin
	if to_source.length() < 4.0:
		return "dekat"
	var index: int = int(round(to_source.angle() / (PI / 4.0)))
	index = ((index % 8) + 8) % 8
	return DIRECTION_NAMES[index]


## Denyut tepi layar pada sisi sumber suara.
func _pulse_edge(source_position: Vector2) -> void:
	var player: Node2D = _get_player()
	var origin: Vector2 = player.global_position if player != null else Vector2.ZERO
	var offset: Vector2 = source_position - origin
	var edge: ColorRect = null
	if absf(offset.x) >= absf(offset.y):
		edge = _edge_right if offset.x >= 0.0 else _edge_left
	else:
		edge = _edge_bottom if offset.y >= 0.0 else _edge_top
	if edge == null:
		return
	edge.color.a = _pulse_alpha
	var tween: Tween = create_tween()
	tween.tween_property(edge, "color:a", 0.0, _pulse_duration)


func _ensure_caption_ui() -> void:
	if _caption_layer != null:
		return
	_caption_layer = CanvasLayer.new()
	_caption_layer.name = "SoundCaptions"
	_caption_layer.layer = CAPTION_LAYER_INDEX
	add_child(_caption_layer)

	_edge_top = _make_edge("top")
	_edge_bottom = _make_edge("bottom")
	_edge_left = _make_edge("left")
	_edge_right = _make_edge("right")

	_caption_label = Label.new()
	_caption_label.name = "CaptionLabel"
	_caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_label.add_theme_font_size_override("font_size", 18)
	_caption_label.add_theme_color_override("font_color", Color(0.9, 0.92, 1.0, 0.95))
	_caption_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_caption_label.add_theme_constant_override("outline_size", 6)
	_caption_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_caption_label.offset_top = -96.0
	_caption_label.offset_bottom = -64.0
	_caption_layer.add_child(_caption_label)
	_caption_layer.visible = false


func _make_edge(side: String) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.name = "Edge%s" % side.capitalize()
	rect.color = Color(0.88, 0.9, 1.0, 0.0)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	match side:
		"top":
			rect.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
			rect.offset_bottom = EDGE_THICKNESS
		"bottom":
			rect.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
			rect.offset_top = -EDGE_THICKNESS
		"left":
			rect.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
			rect.offset_right = EDGE_THICKNESS
		_:
			rect.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
			rect.offset_left = -EDGE_THICKNESS
	_caption_layer.add_child(rect)
	return rect


# ---------------------------------------------------------------------------
# Bantuan
# ---------------------------------------------------------------------------

func _play(player: AudioStreamPlayer, stream: AudioStream, cue_id: String) -> void:
	if stream == null:
		_log_once(cue_id, "[AudioCue] stream '%s' kosong (placeholder) -> dilewati" % cue_id)
		return
	if player == null:
		return
	player.stream = stream
	var bounds: Array = DEFAULT_SFX_BOUNDS.get(cue_id, [])
	# Token baru: penjadwalan stop cue sebelumnya pada pemutar ini dibatalkan.
	var play_id: int = int(_play_id.get(player, 0)) + 1
	_play_id[player] = play_id
	if bounds.size() == 2:
		var from: float = maxf(0.0, float(bounds[0]))
		var to: float = maxf(from + 0.02, float(bounds[1]))
		player.play(from)
		_schedule_stop(player, play_id, to - from)
	else:
		player.play()


## Hentikan pemutar setelah `seconds` detik, hanya bila belum dipakai cue lain
## (token `play_id`) — supaya cue berikutnya pada pemutar yang sama tidak ikut
## terpotong. Berkas SFX berupa paket variasi, jadi ini memotong ke satu variasi.
func _schedule_stop(player: AudioStreamPlayer, play_id: int, seconds: float) -> void:
	var timer: SceneTreeTimer = get_tree().create_timer(maxf(seconds, 0.05))
	timer.timeout.connect(func() -> void:
		if not is_instance_valid(player):
			return
		if int(_play_id.get(player, 0)) != play_id:
			return
		player.stop())


func _log_once(cue_id: String, message: String) -> void:
	if _logged.has(cue_id):
		return
	_logged[cue_id] = true
	print(message)


func _get_player() -> Node2D:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	return scene.find_child("Player", true, false) as Node2D


func _load_config() -> void:
	if not FileAccess.file_exists(BALANCE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary):
		return
	var audio: Variant = (parsed as Dictionary).get("audio", {})
	if audio is Dictionary:
		_caption_duration = maxf(0.5, float(audio.get("caption_duration", DEFAULT_CAPTION_DURATION)))
		_pulse_alpha = clampf(float(audio.get("edge_pulse_alpha", DEFAULT_PULSE_ALPHA)), 0.0, 1.0)
		_pulse_duration = maxf(0.05, float(audio.get("edge_pulse_duration", DEFAULT_PULSE_DURATION)))
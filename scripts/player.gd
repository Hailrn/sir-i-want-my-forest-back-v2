extends CharacterBody2D
## Player Disa — gerak isometrik 8 arah (Sprint 1, Prompt 01).
##
## Visual placeholder: `Sprite2D` dipakai bila `texture` diisi, jika tidak
## `ColorRect` + `Label` yang tampil (AGENTS.md §2 placeholder policy).
## Semua angka (kecepatan, jongkok, kamera) lewat `@export`, tidak di-hardcode.

## Tekstur final karakter (opsional). Bila diisi, Sprite2D ditampilkan dan
## placeholder disembunyikan.
@export var texture: Texture2D:
	set(value):
		texture = value
		_update_visual()

@export_group("Movement")
## Kecepatan gerak pada sumbu X (piksel/detik). Sumbu Y dikali `iso_y_scale`.
@export var walk_speed: float = 120.0
## Pengali kecepatan saat jongkok (tahan aksi `crouch`).
@export var crouch_speed_multiplier: float = 0.5
## Skala sumbu Y gerak agar tampak isometrik 2:1 (DECISIONS.md D-013).
@export_range(0.1, 1.0, 0.05) var iso_y_scale: float = 0.5
## Akselerasi menuju kecepatan target (px/detik^2). 0 = gerak instan.
@export var acceleration: float = 1400.0
## Perlambatan saat input dilepas (px/detik^2).
@export var friction: float = 1600.0

## Feedback kamera (Prompt 19): getar kecil saat menerima damage. Angka dibaca
## dari `data/balance.json` §`feedback`; meta `reduce_shake` mematikannya.
const BALANCE_PATH: String = "res://data/balance.json"
const DEFAULT_SHAKE_STRENGTH: float = 4.0
const DEFAULT_SHAKE_DURATION: float = 0.25

@export_group("Stealth")
## Radius suara saat berjalan (dipakai sistem stealth pada Prompt 09).
@export var noise_radius_walk: float = 64.0
## Radius suara saat jongkok.
@export var noise_radius_crouch: float = 16.0

@export_group("Audio")
## SFX langkah kaki (Prompt 20C). Kosong = tanpa suara (tanpa error).
@export var footstep_sfx: AudioStream
## Bus audio langkah kaki.
@export var footstep_bus: StringName = &"SFX"

## Interval langkah cadangan (detik); nilai asli dari `data/balance.json` §audio.
const DEFAULT_FOOTSTEP_WALK: float = 0.45
const DEFAULT_FOOTSTEP_CROUCH: float = 0.75

@export_group("Camera")
@export var camera_position_smoothing_enabled: bool = true
@export_range(0.1, 20.0, 0.1) var camera_position_smoothing_speed: float = 6.0
@export var camera_limit_left: int = -10000000
@export var camera_limit_top: int = -10000000
@export var camera_limit_right: int = 10000000
@export var camera_limit_bottom: int = 10000000

## True saat tombol jongkok ditahan.
var is_crouching: bool = false
## Radius suara aktif; mengikuti mode jalan/jongkok.
var noise_radius: float = 0.0
## True saat dialog terbuka; input gerak dibekukan (Prompt 03).
var _dialog_active: bool = false
## True saat pemain berada di dalam semak tempat bersembunyi (stealth, Prompt 09).
var is_hidden: bool = false

var _shake_strength: float = DEFAULT_SHAKE_STRENGTH
var _shake_duration: float = DEFAULT_SHAKE_DURATION
var _shake_time: float = 0.0
var _last_sanity: int = 0
var _last_hp: int = 0

## Langkah kaki (Prompt 20C): pemutar dibuat runtime agar `player.tscn` tidak
## perlu diubah (di luar daftar berkas prompt).
var _footstep_player: AudioStreamPlayer = null
var _footstep_timer: float = 0.0
var _footstep_walk_interval: float = DEFAULT_FOOTSTEP_WALK
var _footstep_crouch_interval: float = DEFAULT_FOOTSTEP_CROUCH

@onready var sprite: Sprite2D = $Sprite
@onready var placeholder: Node2D = $Placeholder
@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	_update_visual()
	_apply_camera_settings()
	_load_feedback()
	_setup_footsteps()
	_last_sanity = GameState.sanity
	_last_hp = GameState.hp
	noise_radius = noise_radius_walk
	SignalBus.dialog_started.connect(_on_dialog_active_changed.bind(true))
	SignalBus.dialog_ended.connect(_on_dialog_active_changed.bind(false))
	SignalBus.stats_changed.connect(_on_stats_changed)


## Getar kamera kecil saat menerima damage (Prompt 19).
func _process(delta: float) -> void:
	if _shake_time <= 0.0:
		return
	_shake_time = maxf(_shake_time - delta, 0.0)
	var falloff: float = _shake_time / maxf(_shake_duration, 0.001)
	var strength: float = _shake_strength * falloff
	if _shake_time <= 0.0:
		camera.offset = Vector2.ZERO
	else:
		camera.offset = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))


func _physics_process(delta: float) -> void:
	# Input 8 arah: get_vector sudah menormalisasi diagonal (panjang <= 1).
	# Saat dialog terbuka, input gerak dikosongkan agar Disa berhenti (Prompt 03).
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down") if not _dialog_active else Vector2.ZERO
	is_crouching = Input.is_action_pressed("crouch")
	noise_radius = noise_radius_crouch if is_crouching else noise_radius_walk

	var speed: float = walk_speed * (crouch_speed_multiplier if is_crouching else 1.0)
	# Sumbu Y diskalakan agar gerak tampak isometrik 2:1 (D-013).
	var target_velocity: Vector2 = Vector2(input_dir.x, input_dir.y * iso_y_scale) * speed

	if acceleration > 0.0:
		if input_dir == Vector2.ZERO:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		else:
			velocity = velocity.move_toward(target_velocity, acceleration * delta)
	else:
		velocity = target_velocity

	move_and_slide()
	_tick_footsteps(delta)


func _update_visual() -> void:
	if not is_node_ready():
		return
	sprite.texture = texture
	sprite.visible = texture != null
	placeholder.visible = texture == null


func _apply_camera_settings() -> void:
	camera.position_smoothing_enabled = camera_position_smoothing_enabled
	camera.position_smoothing_speed = camera_position_smoothing_speed
	camera.limit_left = camera_limit_left
	camera.limit_top = camera_limit_top
	camera.limit_right = camera_limit_right
	camera.limit_bottom = camera_limit_bottom


## Membekukan/melanjutkan input gerak saat dialog dibuka/ditutup (Prompt 03).
func _on_dialog_active_changed(active: bool) -> void:
	_dialog_active = active
	if active:
		velocity = Vector2.ZERO
		_shake_time = 0.0
		camera.offset = Vector2.ZERO


## Damage (sanity/HP turun) memicu getar kamera kecil; dimatikan oleh flag
## `reduce_shake` dan selama dialog aktif (Prompt 19).
func _on_stats_changed(sanity: int, hp: int) -> void:
	var damaged: bool = sanity < _last_sanity or hp < _last_hp
	_last_sanity = sanity
	_last_hp = hp
	if not damaged or _dialog_active:
		return
	if bool(GameState.get_meta(&"reduce_shake", false)):
		return
	_shake_time = _shake_duration


## Langkah kaki: timer berjalan hanya saat bergerak; jongkok = interval lebih
## panjang (lebih pelan). SFX kosong = no-op tanpa error.
func _tick_footsteps(delta: float) -> void:
	if _footstep_player == null or footstep_sfx == null or _dialog_active:
		return
	if velocity.length() < 8.0:
		_footstep_timer = 0.0
		return
	_footstep_timer -= delta
	if _footstep_timer > 0.0:
		return
	_footstep_timer = _footstep_crouch_interval if is_crouching else _footstep_walk_interval
	_footstep_player.stream = footstep_sfx
	_footstep_player.play()


func _setup_footsteps() -> void:
	_footstep_player = AudioStreamPlayer.new()
	_footstep_player.name = "FootstepPlayer"
	_footstep_player.bus = footstep_bus
	_footstep_player.stream = footstep_sfx
	add_child(_footstep_player)
	if not FileAccess.file_exists(BALANCE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary):
		return
	var audio: Variant = (parsed as Dictionary).get("audio", {})
	if audio is Dictionary:
		_footstep_walk_interval = maxf(0.1, float(audio.get(
			"footstep_interval_walk", DEFAULT_FOOTSTEP_WALK)))
		_footstep_crouch_interval = maxf(0.1, float(audio.get(
			"footstep_interval_crouch", DEFAULT_FOOTSTEP_CROUCH)))


func _load_feedback() -> void:
	if not FileAccess.file_exists(BALANCE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary):
		return
	var feedback: Variant = parsed.get("feedback", {})
	if feedback is Dictionary:
		if feedback.has("camera_shake_strength"):
			_shake_strength = float(feedback["camera_shake_strength"])
		if feedback.has("camera_shake_duration"):
			_shake_duration = maxf(0.01, float(feedback["camera_shake_duration"]))

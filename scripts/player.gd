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

@export_group("Stealth")
## Radius suara saat berjalan (dipakai sistem stealth pada Prompt 09).
@export var noise_radius_walk: float = 64.0
## Radius suara saat jongkok.
@export var noise_radius_crouch: float = 16.0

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

@onready var sprite: Sprite2D = $Sprite
@onready var placeholder: Node2D = $Placeholder
@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	_update_visual()
	_apply_camera_settings()
	noise_radius = noise_radius_walk
	SignalBus.dialog_started.connect(_on_dialog_active_changed.bind(true))
	SignalBus.dialog_ended.connect(_on_dialog_active_changed.bind(false))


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

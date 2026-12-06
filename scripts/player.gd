extends CharacterBody2D
## Player Disa — gerak isometrik 8 arah (Sprint 1, Prompt 01; penyesuaian animasi/
## sprint/senter setelah handover).
##
## Visual: `AnimatedSprite2D` memutar set `idle_*`/`walk_*` (8 arah) atau
## `flashlight_*` saat senter menyala. `Sprite2D`/`Placeholder` tetap dipakai bila
## `texture` diisi (AGENTS.md §2 placeholder policy).
## Semua angka (kecepatan, sprint, jangkauan interaksi, kamera) lewat `@export`.

## Tekstur final karakter (opsional). Bila diisi, Sprite2D ditampilkan dan
## placeholder disembunyikan.
@export var texture: Texture2D:
	set(value):
		texture = value
		_update_visual()

@export_group("Movement")
## Kecepatan gerak pada sumbu X (piksel/detik). Sumbu Y dikali `iso_y_scale`.
@export var walk_speed: float = 120.0
## Pengali kecepatan saat sprint (tahan aksi `sprint`): lebih cepat tetapi lebih
## berisik dan lebih mudah terdeteksi (pengganti mekanik jongkok lama).
@export var sprint_speed_multiplier: float = 1.6
## Skala sumbu Y gerak agar tampak isometrik 2:1 (DECISIONS.md D-013).
@export_range(0.1, 1.0, 0.05) var iso_y_scale: float = 0.5
## Akselerasi menuju kecepatan target (px/detik^2). 0 = gerak instan.
@export var acceleration: float = 1400.0
## Perlambatan saat input dilepas (px/detik^2).
@export var friction: float = 1600.0
## Jeda (detik) arah diagonal dipertahankan saat satu tombol dilepas lebih dulu
## sebelum pemain benar-benar berhenti. Mencegah idle berubah ke arah kartinal
## hanya karena dua tombol diagonal dilepas beda beberapa frame. 0 = nonaktif.
@export_range(0.0, 1.0, 0.05) var diagonal_facing_grace: float = 0.3

@export_group("Interaction")
## Jarak geser `InteractionArea` ke arah hadap (px) agar jangkauan **depan**
## karakter lebih besar daripada sisi belakang.
@export var interaction_forward_offset: float = 20.0

@export_group("Flashlight")
## Jarak titik awal sinar dari kaki karakter (px), mengikuti arah hadap.
@export var flashlight_forward_offset: float = 6.0
## Koreksi rotasi tekstur sinar (derajat) bila orientasi aset tidak searah hadap.
@export_range(-180.0, 180.0, 1.0) var flashlight_rotation_offset_deg: float = 0.0
## Warna cahaya senter (node `FlashlightLight/Light`, PointLight2D).
@export var flashlight_light_color: Color = Color(1.0, 0.949, 0.78)
## Kecerahan cahaya saat daya penuh; meredup saat baterai menipis.
@export_range(0.0, 4.0, 0.05) var flashlight_light_energy: float = 1.2
## Skala jari-jari cahaya (node `FlashlightLight/Light`, PointLight2D).
@export var flashlight_light_scale: float = 1.6
## Slot sprite sinar opsional (node `FlashlightLight/Beam`); tampil bila teksturnya diisi.
@export var flashlight_beam_scale: float = 1.0

## Feedback kamera (Prompt 19): getar kecil saat menerima damage. Angka dibaca
## dari `data/balance.json` §`feedback`; meta `reduce_shake` mematikannya.
const BALANCE_PATH: String = "res://data/balance.json"
const DEFAULT_SHAKE_STRENGTH: float = 4.0
const DEFAULT_SHAKE_DURATION: float = 0.25

@export_group("Stealth")
## Radius suara saat berjalan (dibaca ulang dari `data/balance.json` §`stealth`).
@export var noise_radius_walk: float = 120.0
## Radius suara saat sprint (lebih berisik -> lebih mudah terdengar musuh).
@export var noise_radius_sprint: float = 240.0

@export_group("Audio")
## SFX langkah kaki (Prompt 20C). Kosong = tanpa suara (tanpa error).
@export var footstep_sfx: AudioStream
## Bus audio langkah kaki.
@export var footstep_bus: StringName = &"SFX"

## Interval langkah cadangan (detik); nilai asli dari `data/balance.json` §audio.
const DEFAULT_FOOTSTEP_WALK: float = 0.45
const DEFAULT_FOOTSTEP_SPRINT: float = 0.3

@export_group("Camera")
@export var camera_position_smoothing_enabled: bool = true
@export_range(0.1, 20.0, 0.1) var camera_position_smoothing_speed: float = 6.0
@export var camera_limit_left: int = -10000000
@export var camera_limit_top: int = -10000000
@export var camera_limit_right: int = 10000000
@export var camera_limit_bottom: int = 10000000

## True saat pemain sprint (tahan aksi `sprint` sambil bergerak).
var is_sprinting: bool = false
## Pengali kecepatan dari mekanik survival (kelaparan). 1.0 = normal; diatur
## node `SurvivalNeeds` saat pemain kelaparan sehingga gerak melambat.
var speed_multiplier: float = 1.0
## Radius suara aktif; mengikuti mode jalan/sprint.
var noise_radius: float = 0.0
## Arah hadap 8 arah (untuk animasi & geser area interaksi depan).
var facing: StringName = &"down"
## True saat pemain melakukan interaksi berdurasi (progress bar) seperti mencabut
## sawit atau ritual; memutar animasi "working" (penyesuaian pasca-handover).
var is_working: bool = false
## True saat dialog terbuka; input gerak dibekukan (Prompt 03).
var _dialog_active: bool = false
## True saat pemain sedang melakukan interaksi (menahan aksi `interact` di depan
## target). Selama true, input gerak dibekukan agar Disa diam di tempat sampai
## interaksi selesai/dilepas (permintaan user 2026-12-07). Diatur
## `InteractionArea` tiap frame.
var is_interacting: bool = false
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
var _footstep_sprint_interval: float = DEFAULT_FOOTSTEP_SPRINT

## Arah input terakhir dipakai memilih animasi (diperbarui tiap physics frame).
var _is_moving: bool = false
## Sisa waktu grace untuk menahan arah diagonal (lihat `diagonal_facing_grace`).
var _facing_grace_timer: float = 0.0
## Arah kartinal yang sedang menunggu grace selesai sebelum dipakai.
var _pending_facing: StringName = &""

@onready var sprite: Sprite2D = $Sprite
@onready var placeholder: Node2D = $Placeholder
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D
@onready var interaction_area: Area2D = $InteractionArea
@onready var flashlight_light: Node2D = $FlashlightLight
@onready var flashlight_beam_light: PointLight2D = $FlashlightLight/Light
@onready var flashlight_beam: Sprite2D = $FlashlightLight/Beam


func _ready() -> void:
	_update_visual()
	_apply_camera_settings()
	_load_feedback()
	_setup_footsteps()
	_load_noise_radii()
	GameState.flashlight_changed.connect(_on_flashlight_changed)
	_update_animation()
	_update_interaction_area()
	_update_flashlight_light()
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
	# Saat dialog terbuka atau interaksi berlangsung, input gerak dikosongkan
	# agar Disa berhenti dan diam di tempat (Prompt 03; permintaan user 2026-12-07).
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down") if not _movement_locked() else Vector2.ZERO
	_is_moving = input_dir != Vector2.ZERO
	is_sprinting = _is_moving and Input.is_action_pressed("sprint") and GameState.can_sprint()
	noise_radius = noise_radius_sprint if is_sprinting else noise_radius_walk
	if _is_moving:
		_update_facing(input_dir, delta)
	else:
		_facing_grace_timer = 0.0
		_pending_facing = &""

	var speed: float = walk_speed * (sprint_speed_multiplier if is_sprinting else 1.0) * speed_multiplier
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
	if not _dialog_active and Input.is_action_just_pressed("toggle_flashlight"):
		GameState.toggle_flashlight()
	_update_animation()
	_update_interaction_area()
	_update_flashlight_light()
	_tick_footsteps(delta)


## Urutan oktan (45°) untuk pemetaan arah input -> nama animasi 8 arah.
const FACING_OCTANTS: Array[StringName] = [
	&"right", &"down_right", &"down", &"down_left",
	&"left", &"up_left", &"up", &"up_right",
]


## Menetapkan `facing` (8 arah) dari arah input (ruang layar, y ke bawah).
## Bila satu tombol diagonal dilepas lebih dulu (arah jadi kartinal yang
## merupakan salah satu sumbu diagonal lama), arah diagonal dipertahankan
## hingga `diagonal_facing_grace` detik agar idle tetap menghadap diagonal.
func _update_facing(input_dir: Vector2, delta: float) -> void:
	if input_dir == Vector2.ZERO:
		_facing_grace_timer = 0.0
		_pending_facing = &""
		return
	var desired: StringName = _facing_from_input(input_dir)
	if desired == facing:
		_facing_grace_timer = 0.0
		_pending_facing = &""
		return
	if _should_hold_diagonal(desired):
		if _pending_facing != desired:
			_pending_facing = desired
			_facing_grace_timer = diagonal_facing_grace
		else:
			_facing_grace_timer = maxf(_facing_grace_timer - delta, 0.0)
		if _facing_grace_timer > 0.0:
			return
	facing = desired
	_facing_grace_timer = 0.0
	_pending_facing = &""


## Memetakan vektor input ke salah satu dari 8 oktan arah (indeks genap =
## kartinal, ganjil = diagonal).
func _facing_from_input(input_dir: Vector2) -> StringName:
	var degrees: float = fposmod(rad_to_deg(input_dir.angle()), 360.0)
	var octant: int = int(round(degrees / 45.0)) % FACING_OCTANTS.size()
	return FACING_OCTANTS[octant]


## True bila arah lama diagonal dan arah baru kartinal yang merupakan salah satu
## sumbu diagonal itu — tanda satu tombol dilepas lebih dulu; tahan sementara.
func _should_hold_diagonal(desired: StringName) -> bool:
	if diagonal_facing_grace <= 0.0 or not _is_diagonal_facing(facing):
		return false
	if _is_diagonal_facing(desired):
		return false
	return _is_axis_of_diagonal(facing, desired)


## True bila `value` adalah salah satu arah diagonal (oktan ganjil).
func _is_diagonal_facing(value: StringName) -> bool:
	var index: int = FACING_OCTANTS.find(value)
	return index >= 0 and index % 2 == 1


## True bila `cardinal` adalah salah satu sumbu dari `diagonal`.
func _is_axis_of_diagonal(diagonal: StringName, cardinal: StringName) -> bool:
	match diagonal:
		&"down_right":
			return cardinal == &"right" or cardinal == &"down"
		&"down_left":
			return cardinal == &"down" or cardinal == &"left"
		&"up_left":
			return cardinal == &"left" or cardinal == &"up"
		&"up_right":
			return cardinal == &"up" or cardinal == &"right"
	return false


## Menyalakan/mematikan animasi "working" selama interaksi berdurasi berlangsung
## (progress bar). Dipanggil `InteractionArea` tiap frame.
func set_working(value: bool) -> void:
	if is_working == value:
		return
	is_working = value
	_update_animation()


## Membekukan/melanjutkan input gerak selama interaksi berlangsung. Dipanggil
## `InteractionArea` tiap frame: begitu pemain menahan aksi `interact` di depan
## objek, Disa langsung berhenti dan tidak bisa jalan sampai interaksi
## selesai/aksi dilepas (permintaan user 2026-12-07).
func set_interacting(value: bool) -> void:
	if is_interacting == value:
		return
	is_interacting = value
	if value:
		velocity = Vector2.ZERO


## True bila input gerak harus diabaikan: dialog terbuka atau interaksi aktif.
func _movement_locked() -> bool:
	return _dialog_active or is_interacting


## Memutar animasi idle/walk sesuai arah hadap; set `flashlight_*` bila menyala.
## Saat `is_working`, animasi "working" (satu set, tanpa arah) diprioritaskan.
func _update_animation() -> void:
	if animated_sprite == null or animated_sprite.sprite_frames == null:
		return
	if is_working and animated_sprite.sprite_frames.has_animation("working"):
		if animated_sprite.animation != "working":
			animated_sprite.play("working")
		return
	var prefix: String = "flashlight_" if GameState.flashlight_on else ""
	var mode: String = "walk_" if _is_moving else "idle_"
	var anim: StringName = StringName("%s%s%s" % [prefix, mode, facing])
	if animated_sprite.sprite_frames.has_animation(anim) and animated_sprite.animation != anim:
		animated_sprite.play(anim)


## Vektor arah hadap (ternormalisasi) untuk menggeser area interaksi ke depan.
func _facing_vector() -> Vector2:
	match facing:
		&"right": return Vector2(1, 0)
		&"down_right": return Vector2(1, 1).normalized()
		&"down": return Vector2(0, 1)
		&"down_left": return Vector2(-1, 1).normalized()
		&"left": return Vector2(-1, 0)
		&"up_left": return Vector2(-1, -1).normalized()
		&"up": return Vector2(0, -1)
		&"up_right": return Vector2(1, -1).normalized()
	return Vector2(0, 1)


## Menggeser area interaksi ke arah hadap: jangkauan depan > belakang.
func _update_interaction_area() -> void:
	if interaction_area == null:
		return
	interaction_area.position = _facing_vector() * interaction_forward_offset


## Menampilkan cahaya senter (`FlashlightLight/Light`, PointLight2D) saat
## `GameState.flashlight_on`, lalu mengarahkannya searah hadap. Kecerahan ikut
## daya baterai. Slot sprite `Beam` opsional (tampil bila teksturnya diisi).
## Dipanggil tiap frame + saat status senter berubah.
func _update_flashlight_light() -> void:
	if flashlight_light == null:
		return
	flashlight_light.visible = GameState.flashlight_on
	if not GameState.flashlight_on:
		return
	var dir: Vector2 = _facing_vector()
	flashlight_light.position = dir * flashlight_forward_offset
	flashlight_light.rotation = dir.angle() + deg_to_rad(flashlight_rotation_offset_deg)
	if flashlight_beam_light != null:
		var ratio: float = 1.0
		if GameState.flashlight_charge_max > 0.0:
			ratio = clampf(GameState.flashlight_charge / GameState.flashlight_charge_max, 0.0, 1.0)
		flashlight_beam_light.energy = flashlight_light_energy * lerpf(0.45, 1.0, ratio)
		flashlight_beam_light.color = flashlight_light_color
		flashlight_beam_light.texture_scale = flashlight_light_scale
	if flashlight_beam != null:
		flashlight_beam.visible = flashlight_beam.texture != null
		flashlight_beam.scale = Vector2.ONE * flashlight_beam_scale


## Senter dinyalakan/dimatikan -> ganti set animasi + tampilkan/sembunyikan sinar.
func _on_flashlight_changed(_on: bool, _charge: float, _charge_max: float) -> void:
	_update_animation()
	_update_flashlight_light()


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


## Langkah kaki: timer berjalan hanya saat bergerak; sprint = interval lebih
## pendek (lebih cepat). SFX kosong = no-op tanpa error. Setiap langkah
## memancarkan `SignalBus.noise_emitted` dengan radius suara aktif, sehingga
## musuh bisa mendengar (sprint = radius lebih besar, lebih mudah terdengar).
func _tick_footsteps(delta: float) -> void:
	if _dialog_active or velocity.length() < 8.0:
		# Berhenti melangkah (atau sedang dialog): matikan SFX langkah yang masih
		# berbunyi. Berkas `Footsteps Sand` berisi **deretan** langkah, jadi tanpa
		# ini suara tetap terdengar beberapa detik setelah pemain berhenti.
		_footstep_timer = 0.0
		_stop_footsteps()
		return
	_footstep_timer -= delta
	if _footstep_timer > 0.0:
		return
	_footstep_timer = _footstep_sprint_interval if is_sprinting else _footstep_walk_interval
	SignalBus.noise_emitted.emit(global_position, noise_radius)
	if _footstep_player != null and footstep_sfx != null:
		_footstep_player.stream = footstep_sfx
		_footstep_player.play()


## Hentikan SFX langkah kaki yang sedang diputar (dipanggil saat pemain berhenti).
func _stop_footsteps() -> void:
	if _footstep_player != null and _footstep_player.playing:
		_footstep_player.stop()


## Membaca radius suara langkah dari `data/balance.json` §`stealth`
## (`noise_radius_walk`/`noise_radius_sprint`); nilai `@export` jadi cadangan.
func _load_noise_radii() -> void:
	if FileAccess.file_exists(BALANCE_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
		if parsed is Dictionary:
			var stealth: Variant = (parsed as Dictionary).get("stealth", {})
			if stealth is Dictionary:
				if stealth.has("noise_radius_walk"):
					noise_radius_walk = maxf(0.0, float(stealth["noise_radius_walk"]))
				if stealth.has("noise_radius_sprint"):
					noise_radius_sprint = maxf(0.0, float(stealth["noise_radius_sprint"]))
	noise_radius = noise_radius_walk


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
		_footstep_sprint_interval = maxf(0.1, float(audio.get(
			"footstep_interval_sprint", DEFAULT_FOOTSTEP_SPRINT)))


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

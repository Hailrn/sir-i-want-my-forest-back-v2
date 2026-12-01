extends CharacterBody2D
## enemy_patrol — musuh patroli dengan kerucut pandang (Sprint 2, Prompt 09; GDD §4.2, §4.4).
##
## Perilaku:
##   - PATROL: berpindah antar `waypoints` (offset lokal terhadap posisi **awal**
##     node) dengan jeda singkat di tiap titik.
##   - Melihat pemain: bila pemain berada di dalam kerucut pandang (`VisionArea` +
##     `CollisionPolygon2D`), garis pandang tidak terhalang (`RayCast2D`), dan
##     pemain tidak bersembunyi (`is_hidden`), meter `detection` (0–1) naik. Meter
##     naik lebih lambat bila pemain jongkok.
##   - Meter penuh -> `SignalBus.player_spotted`, `GameState.apply_sanity_damage`,
##     lalu kembali patroli setelah cooldown (belum ada kejaran).
##   - Mendengar `SignalBus.noise_emitted` dalam radius -> menoleh ke arah suara
##     (tanpa mengejar).
##
## Semua angka keseimbangan dibaca dari `data/balance.json` bagian `stealth`.
## Visual placeholder: `@export var texture` -> `Sprite2D`; bila kosong dipakai
## `ColorRect` + `Label` (AGENTS.md §2 placeholder policy).

const BALANCE_PATH: String = "res://data/balance.json"

## Nilai cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_VISION_ANGLE_DEG: float = 70.0
const DEFAULT_VISION_DISTANCE: float = 220.0
const DEFAULT_DETECTION_RATE: float = 0.6
const DEFAULT_DETECTION_CROUCH_MULTIPLIER: float = 0.4
const DEFAULT_DETECTION_DECAY: float = 0.5
const DEFAULT_SPOT_SANITY_DAMAGE: int = 15
const DEFAULT_SPOT_COOLDOWN: float = 4.0
const DEFAULT_NOISE_LOOK_DURATION: float = 1.5
## Ambang meter deteksi untuk ikon "?" (Prompt 19).
const DEFAULT_DETECTION_WARN_THRESHOLD: float = 0.35
## Lama ikon "!" tampil setelah pemain terlihat (Prompt 19).
const DEFAULT_DETECTION_ALERT_DISPLAY: float = 1.5
## Pendengaran & investigasi suara (Prompt 21).
const DEFAULT_HEAR_RADIUS: float = 260.0
const DEFAULT_HEAR_RADIUS_CROUCH_MULTIPLIER: float = 0.5
const DEFAULT_INVESTIGATE_SPEED: float = 55.0
const DEFAULT_INVESTIGATE_TIME: float = 2.0

## Jumlah segmen busur pembentuk kerucut (polygon & visual).
const CONE_SEGMENTS: int = 16
## Jarak (px) ke titik waypoint yang dianggap sudah sampai.
const WAYPOINT_REACH_DISTANCE: float = 6.0
## Warna visual kerucut: diam (kuning transparan) -> waspada (merah transparan).
const CONE_COLOR_IDLE: Color = Color(1.0, 0.85, 0.25, 0.18)
const CONE_COLOR_ALERT: Color = Color(1.0, 0.2, 0.15, 0.35)

## Tekstur final musuh (opsional). Bila diisi, Sprite2D tampil dan placeholder
## disembunyikan.
@export var texture: Texture2D:
	set(value):
		texture = value
		_update_visual()

@export_group("Patrol")
## Titik-titik patroli, sebagai offset lokal terhadap posisi **awal** node
## (`_home_position`). Loop bersifat siklik (kembali ke indeks 0).
@export var waypoints: Array[Vector2] = [Vector2(120, 0), Vector2(0, 0)]
## Kecepatan berjalan saat patroli (px/detik).
@export var patrol_speed: float = 60.0
## Jeda (detik) di tiap titik sebelum lanjut ke titik berikutnya.
@export var waypoint_pause: float = 1.2

enum State { PATROL, PAUSE, LOOK, COOLDOWN, INVESTIGATE }

## Parameter stealth (dibaca dari `data/balance.json` bagian `stealth`).
var vision_angle_deg: float = DEFAULT_VISION_ANGLE_DEG
var vision_distance: float = DEFAULT_VISION_DISTANCE
var detection_rate: float = DEFAULT_DETECTION_RATE
var detection_crouch_multiplier: float = DEFAULT_DETECTION_CROUCH_MULTIPLIER
var detection_decay: float = DEFAULT_DETECTION_DECAY
var spot_sanity_damage: int = DEFAULT_SPOT_SANITY_DAMAGE
var spot_cooldown: float = DEFAULT_SPOT_COOLDOWN
var noise_look_duration: float = DEFAULT_NOISE_LOOK_DURATION
var detection_warn_threshold: float = DEFAULT_DETECTION_WARN_THRESHOLD
var detection_alert_display: float = DEFAULT_DETECTION_ALERT_DISPLAY
## Pendengaran & investigasi suara (Prompt 21).
var hear_radius: float = DEFAULT_HEAR_RADIUS
var hear_radius_crouch_multiplier: float = DEFAULT_HEAR_RADIUS_CROUCH_MULTIPLIER
var investigate_speed: float = DEFAULT_INVESTIGATE_SPEED
var investigate_time: float = DEFAULT_INVESTIGATE_TIME

## Meter deteksi 0–1 (1 = pemain tertangkap pandangan).
var detection: float = 0.0
## Arah hadap musuh (ternormalisasi). Kerucut pandang mengikuti arah ini.
var facing: Vector2 = Vector2.RIGHT

var _state: State = State.PATROL
## Posisi awal node. Waypoints adalah offset dari titik ini (tetap), bukan dari
## posisi yang terus bergerak — mencegah musuh "bergeser" keluar map tiap loop
## (BUG-005, Prompt 16b).
var _home_position: Vector2 = Vector2.ZERO
var _waypoint_index: int = 0
var _pause_timer: float = 0.0
var _look_timer: float = 0.0
var _cooldown_timer: float = 0.0
var _was_seeing: bool = false
var _player: Node2D = null
## D-017: dialog aktif membekukan patroli, deteksi, dan membunyikan sinyal.
var _dialog_active: bool = false
## Sisa waktu tampil ikon "!" setelah pemain terlihat (Prompt 19).
var _alert_timer: float = 0.0
## Investigasi suara (Prompt 21): titik suara, fase menoleh, dan timer diam.
var _investigate_target: Vector2 = Vector2.ZERO
var _investigate_timer: float = 0.0
var _investigate_reached: bool = false
var _look_sweep_timer: float = 0.0
var _investigate_look_base: Vector2 = Vector2.RIGHT

@onready var sprite: Sprite2D = $Sprite
@onready var placeholder: Node2D = $Placeholder
@onready var vision_area: Area2D = $VisionArea
@onready var vision_polygon: CollisionPolygon2D = $VisionArea/CollisionPolygon2D
@onready var vision_visual: Polygon2D = $VisionArea/VisionCone
@onready var ray: RayCast2D = $VisionArea/RayCast2D
@onready var alert_icon: Label = $DetectionIndicator/AlertIcon
@onready var warn_icon: Label = $DetectionIndicator/WarnIcon
@onready var detection_meter: ProgressBar = $DetectionIndicator/Meter


func _ready() -> void:
	_home_position = position
	_load_balance()
	_build_vision_cone()
	ray.add_exception(self)
	ray.collide_with_bodies = true
	ray.collide_with_areas = false
	ray.collision_mask = 1
	_update_visual()
	_update_vision_visual()
	_init_detection_indicator()
	_face_first_waypoint()
	SignalBus.noise_emitted.connect(_on_noise_emitted)
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)


func _physics_process(delta: float) -> void:
	# D-017: selama dialog aktif musuh berhenti total (pola inventory lock 16c).
	if _dialog_active:
		_stand_still()
		return
	vision_area.rotation = facing.angle()

	match _state:
		State.PATROL:
			_process_patrol()
		State.PAUSE:
			_stand_still()
			_pause_timer -= delta
			if _pause_timer <= 0.0:
				_state = State.PATROL
		State.LOOK:
			_stand_still()
			_look_timer -= delta
			if _look_timer <= 0.0:
				_state = State.PATROL
		State.COOLDOWN:
			_stand_still()
			_cooldown_timer -= delta
			if _cooldown_timer <= 0.0:
				_state = State.PATROL
		State.INVESTIGATE:
			_process_investigate(delta)

	_update_detection(delta)
	_update_vision_visual()
	alert_icon.visible = _alert_timer > 0.0
	if _alert_timer > 0.0:
		_alert_timer = maxf(_alert_timer - delta, 0.0)
	_update_detection_indicator()


# ---------------------------------------------------------------------------
# Patroli
# ---------------------------------------------------------------------------

func _process_patrol() -> void:
	if waypoints.is_empty():
		_stand_still()
		return

	var target: Vector2 = _home_position + waypoints[_waypoint_index]
	var to_target: Vector2 = target - position
	if to_target.length() <= WAYPOINT_REACH_DISTANCE:
		_waypoint_index = (_waypoint_index + 1) % waypoints.size()
		_pause_timer = waypoint_pause
		_state = State.PAUSE
		_stand_still()
		return

	facing = to_target.normalized()
	velocity = facing * patrol_speed
	move_and_slide()


## Berhenti dan tetap di tempat (tanpa mengubah `facing`).
func _stand_still() -> void:
	velocity = Vector2.ZERO
	move_and_slide()


func _face_first_waypoint() -> void:
	if waypoints.is_empty():
		return
	# Waypoint = offset lokal dari posisi node, jadi arahnya = vektor waypoint itu.
	var to_first: Vector2 = waypoints[0]
	if to_first.length_squared() > 0.0001:
		facing = to_first.normalized()


# ---------------------------------------------------------------------------
# Investigasi suara (Prompt 21)
# ---------------------------------------------------------------------------

## Berjalan ke titik suara, diam `investigate_time` sambil menoleh, lalu
## kembali PATROL tanpa mengejar dan tanpa meninggalkan jalur patroli.
func _process_investigate(delta: float) -> void:
	if not _investigate_reached:
		var to_target: Vector2 = _investigate_target - global_position
		if to_target.length() <= WAYPOINT_REACH_DISTANCE:
			_investigate_reached = true
			_investigate_timer = investigate_time
			_look_sweep_timer = 0.0
			_investigate_look_base = facing
			_stand_still()
			return
		facing = to_target.normalized()
		velocity = facing * investigate_speed
		move_and_slide()
		return
	_stand_still()
	_look_sweep_timer += delta
	facing = _investigate_look_base.rotated(sin(_look_sweep_timer * TAU * 0.4) * 0.7)
	_investigate_timer -= delta
	if _investigate_timer <= 0.0:
		_investigate_reached = false
		_state = State.PATROL
		print("[EnemyPatrol] %s selesai investigasi; kembali patroli" % name)


## Radius dengar efektif; pemain yang jongkok membuat suaranya lebih kecil.
func _effective_hear_radius() -> float:
	var factor: float = 1.0
	var player: Node2D = _get_player()
	if player != null and _player_crouching(player):
		factor = hear_radius_crouch_multiplier
	return hear_radius * factor


# ---------------------------------------------------------------------------
# Deteksi (kerucut pandang + garis pandang)
# ---------------------------------------------------------------------------

## Menjalankan meter deteksi. Naik bila pemain terlihat, mereda bila tidak.
func _update_detection(delta: float) -> void:
	if _state == State.COOLDOWN:
		detection = 0.0
		_was_seeing = false
		return

	var player: Node2D = _get_player()
	var seeing: bool = false
	if player != null and not _player_hidden(player):
		seeing = _can_see(player)

	if seeing:
		var rate: float = detection_rate
		if _player_crouching(player):
			rate *= detection_crouch_multiplier
		detection = minf(detection + rate * delta, 1.0)
		if not _was_seeing:
			print("[EnemyPatrol] %s melihat pemain; meter deteksi mulai naik" % name)
			SignalBus.tutorial_event.emit("crouch_near_patrol")
		_was_seeing = true
		if detection >= 1.0:
			_on_player_spotted()
	else:
		if _was_seeing:
			print("[EnemyPatrol] %s kehilangan pemain; deteksi mereda" % name)
		_was_seeing = false
		detection = maxf(detection - detection_decay * delta, 0.0)


## True bila pemain ada di dalam kerucut DAN garis pandang tidak terhalang.
func _can_see(player: Node2D) -> bool:
	if not _player_in_cone(player):
		return false
	return _has_line_of_sight(player)


## Cek keanggotaan kerucut lewat `Area2D` + `CollisionPolygon2D`.
func _player_in_cone(player: Node2D) -> bool:
	for body: Node2D in vision_area.get_overlapping_bodies():
		if body == player:
			return true
	return false


## Cek garis pandang: ray menuju pemain; terhalang bila yang lebih dulu
## terdeteksi bukan pemain (mis. tembok).
func _has_line_of_sight(player: Node2D) -> bool:
	ray.target_position = ray.to_local(player.global_position)
	ray.force_raycast_update()
	if not ray.is_colliding():
		return true
	return ray.get_collider() == player


## Meter penuh: umumkan `player_spotted`, kurangi sanity, lalu cooldown
## (belum ada kejaran — musuh kembali patroli).
func _on_player_spotted() -> void:
	print("[EnemyPatrol] %s TERDETEKSI: player_spotted; sanity -%d" % [name, spot_sanity_damage])
	SignalBus.player_spotted.emit()
	GameState.apply_sanity_damage(spot_sanity_damage, "enemy_patrol")
	_alert_timer = detection_alert_display
	detection = 0.0
	_was_seeing = false
	_state = State.COOLDOWN
	_cooldown_timer = spot_cooldown
	_stand_still()


# ---------------------------------------------------------------------------
# Dialog freeze (D-017)
# ---------------------------------------------------------------------------

func _on_dialog_started() -> void:
	_dialog_active = true
	# Hentikan kecepatan tanpa `move_and_slide()` (sinyal datang di luar
	# `_physics_process`); `_physics_process` yang membekukan posisi selanjutnya.
	velocity = Vector2.ZERO


func _on_dialog_ended() -> void:
	_dialog_active = false


# ---------------------------------------------------------------------------
# Mendengar suara
# ---------------------------------------------------------------------------

## Menyelidiki suara dalam `stealth.hear_radius` (tanpa mengejar). Pemain
## jongkok memperkecil radius dengar (Prompt 21).
func _on_noise_emitted(sound_position: Vector2, _radius: float) -> void:
	if _dialog_active or _state == State.COOLDOWN:
		return
	var effective: float = _effective_hear_radius()
	if global_position.distance_to(sound_position) > effective:
		return
	if (sound_position - global_position).length_squared() < 0.0001:
		return
	_investigate_target = sound_position
	_investigate_reached = false
	_investigate_timer = investigate_time
	_look_sweep_timer = 0.0
	_state = State.INVESTIGATE
	velocity = Vector2.ZERO
	print("[EnemyPatrol] %s menyelidiki suara di %s (radius dengar %.0f)" % [name, sound_position, effective])


# ---------------------------------------------------------------------------
# Bantuan pemain
# ---------------------------------------------------------------------------

func _get_player() -> Node2D:
	if is_instance_valid(_player):
		return _player
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	_player = scene.find_child("Player", true, false) as Node2D
	return _player


func _player_hidden(player: Node2D) -> bool:
	return player.get("is_hidden") == true


func _player_crouching(player: Node2D) -> bool:
	return player.get("is_crouching") == true


# ---------------------------------------------------------------------------
# Visual & parameter
# ---------------------------------------------------------------------------

## Membangun polygon kerucut (deteksi + visual) dari sudut & jarak di balance.
func _build_vision_cone() -> void:
	var half_angle: float = deg_to_rad(vision_angle_deg) * 0.5
	var points: PackedVector2Array = PackedVector2Array()
	points.append(Vector2.ZERO)
	for i in range(CONE_SEGMENTS + 1):
		var t: float = float(i) / float(CONE_SEGMENTS)
		var angle: float = lerpf(-half_angle, half_angle, t)
		points.append(Vector2(cos(angle), sin(angle)) * vision_distance)
	vision_polygon.polygon = points
	vision_visual.polygon = points


func _update_vision_visual() -> void:
	vision_visual.color = CONE_COLOR_IDLE.lerp(CONE_COLOR_ALERT, clampf(detection, 0.0, 1.0))


## Indikator deteksi (Prompt 19): "?" saat meter melewati ambang, "!" saat
## pemain terlihat, plus bar kecil. Dibedakan lewat bentuk/teks, bukan warna saja.
func _init_detection_indicator() -> void:
	alert_icon.visible = false
	warn_icon.visible = false
	detection_meter.visible = false
	detection_meter.show_percentage = false


func _update_detection_indicator() -> void:
	detection_meter.value = detection * 100.0
	detection_meter.visible = detection > 0.01
	var investigating: bool = _state == State.INVESTIGATE
	warn_icon.visible = investigating or (detection >= detection_warn_threshold and _alert_timer <= 0.0)
	alert_icon.visible = _alert_timer > 0.0


func _update_visual() -> void:
	if not is_node_ready():
		return
	sprite.texture = texture
	sprite.visible = texture != null
	placeholder.visible = texture == null


func _load_balance() -> void:
	vision_angle_deg = DEFAULT_VISION_ANGLE_DEG
	vision_distance = DEFAULT_VISION_DISTANCE
	detection_rate = DEFAULT_DETECTION_RATE
	detection_crouch_multiplier = DEFAULT_DETECTION_CROUCH_MULTIPLIER
	detection_decay = DEFAULT_DETECTION_DECAY
	spot_sanity_damage = DEFAULT_SPOT_SANITY_DAMAGE
	spot_cooldown = DEFAULT_SPOT_COOLDOWN
	noise_look_duration = DEFAULT_NOISE_LOOK_DURATION
	detection_warn_threshold = DEFAULT_DETECTION_WARN_THRESHOLD
	detection_alert_display = DEFAULT_DETECTION_ALERT_DISPLAY
	hear_radius = DEFAULT_HEAR_RADIUS
	hear_radius_crouch_multiplier = DEFAULT_HEAR_RADIUS_CROUCH_MULTIPLIER
	investigate_speed = DEFAULT_INVESTIGATE_SPEED
	investigate_time = DEFAULT_INVESTIGATE_TIME
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[EnemyPatrol] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("stealth"):
		push_warning("[EnemyPatrol] bagian 'stealth' tidak ada di %s" % BALANCE_PATH)
		return
	var stealth: Dictionary = parsed["stealth"]
	if stealth.has("vision_angle_deg"):
		vision_angle_deg = float(stealth["vision_angle_deg"])
	if stealth.has("vision_distance"):
		vision_distance = float(stealth["vision_distance"])
	if stealth.has("detection_rate"):
		detection_rate = float(stealth["detection_rate"])
	if stealth.has("detection_crouch_multiplier"):
		detection_crouch_multiplier = float(stealth["detection_crouch_multiplier"])
	if stealth.has("detection_decay"):
		detection_decay = float(stealth["detection_decay"])
	if stealth.has("spot_sanity_damage"):
		spot_sanity_damage = int(stealth["spot_sanity_damage"])
	if stealth.has("spot_cooldown"):
		spot_cooldown = float(stealth["spot_cooldown"])
	if stealth.has("noise_look_duration"):
		noise_look_duration = float(stealth["noise_look_duration"])
	if stealth.has("detection_warn_threshold"):
		detection_warn_threshold = float(stealth["detection_warn_threshold"])
	if stealth.has("detection_alert_display"):
		detection_alert_display = float(stealth["detection_alert_display"])
	if stealth.has("hear_radius"):
		hear_radius = maxf(0.0, float(stealth["hear_radius"]))
	if stealth.has("hear_radius_crouch_multiplier"):
		hear_radius_crouch_multiplier = clampf(float(stealth["hear_radius_crouch_multiplier"]), 0.0, 1.0)
	if stealth.has("investigate_speed"):
		investigate_speed = maxf(0.0, float(stealth["investigate_speed"]))
	if stealth.has("investigate_time"):
		investigate_time = maxf(0.0, float(stealth["investigate_time"]))
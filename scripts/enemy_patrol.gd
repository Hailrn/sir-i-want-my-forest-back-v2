extends CharacterBody2D
## enemy_patrol — musuh patroli dengan kerucut pandang (Sprint 2, Prompt 09; GDD §4.2, §4.4).
##
## Perilaku:
##   - PATROL: berpindah ke titik patroli **acak** di dalam area `waypoints`
##     (offset lokal terhadap posisi **awal** node) memakai `NavigationAgent2D`
##     sehingga jalur memutar bila ada tembok/pilar.
##   - Melihat pemain: bila pemain berada di dalam kerucut pandang (`VisionArea` +
##     `CollisionPolygon2D`), garis pandang tidak terhalang (`RayCast2D`), dan
##     pemain tidak bersembunyi (`is_hidden`), meter `detection` (0–1) naik.
##     Meter naik lebih cepat bila pemain sprint.
##   - Meter penuh (deteksi cepat, ±1 dtk) -> `SignalBus.player_spotted`, lalu
##     **mengejar** pemain (steering + pathfinding) hingga kehilangan jejak,
##     keluar area patroli (`chase_leash_distance`), atau menangkap pemain.
##     **Tidak ada damage saat terdeteksi**; damage HP hanya saat tertangkap
##     (penjaga = musuh manusia -> mengurangi HP, bukan sanity; hanya hantu yang
##     mengurangi sanity — permintaan user 2026-12-08).
##   - Mendengar `SignalBus.noise_emitted` bila sumber suara berada dalam
##     jangkauan suaranya (`radius` yang dipancarkan; langkah berlari lebih
##     besar daripada berjalan) -> berjalan ke arah suara (pathfinding).
##
## Semua angka keseimbangan dibaca dari `data/balance.json` bagian `stealth`.
## Visual placeholder: `@export var texture` -> `Sprite2D`; bila kosong dipakai
## `ColorRect` + `Label` (AGENTS.md §2 placeholder policy).

const BALANCE_PATH: String = "res://data/balance.json"

## Nilai cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_VISION_ANGLE_DEG: float = 70.0
const DEFAULT_VISION_DISTANCE: float = 220.0
const DEFAULT_DETECTION_RATE: float = 0.6
const DEFAULT_DETECTION_SPRINT_MULTIPLIER: float = 1.5
const DEFAULT_DETECTION_DECAY: float = 0.5
const DEFAULT_CATCH_HP_DAMAGE: int = 15
const DEFAULT_SPOT_COOLDOWN: float = 4.0
const DEFAULT_NOISE_LOOK_DURATION: float = 1.5
## Ambang meter deteksi untuk ikon "?" (Prompt 19).
const DEFAULT_DETECTION_WARN_THRESHOLD: float = 0.35
## Lama ikon "!" tampil setelah pemain terlihat (Prompt 19).
const DEFAULT_DETECTION_ALERT_DISPLAY: float = 1.5
## Pendengaran & investigasi suara (Prompt 21). `hear_radius` = lantai jangkauan
## agar suara sangat dekat selalu terdengar; jangkauan sebenarnya ditentukan
## `radius` suara yang dipancarkan (langkah berlari > berjalan).
const DEFAULT_HEAR_RADIUS: float = 90.0
const DEFAULT_INVESTIGATE_SPEED: float = 55.0
const DEFAULT_INVESTIGATE_TIME: float = 2.0
## Kejaran (Sprint 5, penyempurnaan AI): steering + pathfinding.
const DEFAULT_CHASE_SPEED: float = 140.0
const DEFAULT_CHASE_ACCELERATION: float = 320.0
const DEFAULT_CHASE_REPATH_INTERVAL: float = 0.2
const DEFAULT_CHASE_DURATION: float = 6.0
const DEFAULT_CHASE_LOSE_TIME: float = 3.0
const DEFAULT_CHASE_LOSE_DISTANCE: float = 460.0
const DEFAULT_CATCH_DISTANCE: float = 22.0
## Jarak maksimum (px) musuh dari posisi awalnya saat mengejar; lewat batas ini
## ia berhenti mengejar supaya tidak ditarik keluar dari area patrolinya.
const DEFAULT_CHASE_LEASH_DISTANCE: float = 340.0
## Radius agen navigasi (px) — dipakai sebagai margin rintangan.
const NAV_AGENT_RADIUS: float = 12.0
## Ukuran minimum bounding box `waypoints` agar dianggap sebagai area (bukan
## satu titik). Di bawah ini, area patroli memakai lingkaran `patrol_radius`.
const MIN_PATROL_EXTENT: float = 8.0

## Jumlah segmen busur pembentuk kerucut (polygon & visual).
const CONE_SEGMENTS: int = 16
## Jarak (px) ke titik waypoint yang dianggap sudah sampai.
const WAYPOINT_REACH_DISTANCE: float = 6.0
## Warna visual kerucut: diam (kuning transparan) -> waspada (merah transparan).
const CONE_COLOR_IDLE: Color = Color(1.0, 0.85, 0.25, 0.18)
const CONE_COLOR_ALERT: Color = Color(1.0, 0.2, 0.15, 0.35)
## Energi senter musuh saat MALAM (0 saat siang/pagi) — memakai tekstur gradien
## yang sama dengan senter pemain (D-023).
const FLASHLIGHT_NIGHT_ENERGY: float = 0.85

## Tekstur final musuh (opsional). Bila diisi, Sprite2D tampil dan placeholder
## disembunyikan.
@export var texture: Texture2D:
	set(value):
		texture = value
		_update_visual()

@export_group("Patrol")
## Titik-titik patroli, sebagai offset lokal terhadap posisi **awal** node
## (`_home_position`). Bounding box-nya menjadi area patroli acak; bila titik
## terlalu berdekatan, dipakai lingkaran `patrol_radius`.
@export var waypoints: Array[Vector2] = [Vector2(120, 0), Vector2(0, 0)]
## Kecepatan berjalan saat patroli (px/detik).
@export var patrol_speed: float = 60.0
## Jeda (detik) di tiap titik sebelum lanjut ke titik berikutnya.
@export var waypoint_pause: float = 1.2
## Radius (px) area patroli acak bila `waypoints` kosong/terlalu rapat.
@export var patrol_radius: float = 120.0
## Pelebaran (px) area patroli di sekitar bounding box `waypoints`, supaya
## patroli tidak monoton di satu garis.
@export var patrol_spread: float = 36.0

enum State { PATROL, PAUSE, LOOK, COOLDOWN, INVESTIGATE, CHASE }

## Parameter stealth (dibaca dari `data/balance.json` bagian `stealth`).
var vision_angle_deg: float = DEFAULT_VISION_ANGLE_DEG
var vision_distance: float = DEFAULT_VISION_DISTANCE
var detection_rate: float = DEFAULT_DETECTION_RATE
var detection_sprint_multiplier: float = DEFAULT_DETECTION_SPRINT_MULTIPLIER
var detection_decay: float = DEFAULT_DETECTION_DECAY
## Damage **HP** saat pemain tertangkap (penjaga manusia; bukan sanity).
var catch_hp_damage: int = DEFAULT_CATCH_HP_DAMAGE
var spot_cooldown: float = DEFAULT_SPOT_COOLDOWN
var noise_look_duration: float = DEFAULT_NOISE_LOOK_DURATION
var detection_warn_threshold: float = DEFAULT_DETECTION_WARN_THRESHOLD
var detection_alert_display: float = DEFAULT_DETECTION_ALERT_DISPLAY
## Pendengaran & investigasi suara (Prompt 21).
var hear_radius: float = DEFAULT_HEAR_RADIUS
var investigate_speed: float = DEFAULT_INVESTIGATE_SPEED
var investigate_time: float = DEFAULT_INVESTIGATE_TIME
## Kejaran (steering + pathfinding).
var chase_speed: float = DEFAULT_CHASE_SPEED
var chase_acceleration: float = DEFAULT_CHASE_ACCELERATION
var chase_repath_interval: float = DEFAULT_CHASE_REPATH_INTERVAL
var chase_duration: float = DEFAULT_CHASE_DURATION
var chase_lose_time: float = DEFAULT_CHASE_LOSE_TIME
var chase_lose_distance: float = DEFAULT_CHASE_LOSE_DISTANCE
var catch_distance: float = DEFAULT_CATCH_DISTANCE
var chase_leash_distance: float = DEFAULT_CHASE_LEASH_DISTANCE

## Meter deteksi 0–1 (1 = pemain tertangkap pandangan).
var detection: float = 0.0
## Arah hadap musuh (ternormalisasi). Kerucut pandang mengikuti arah ini.
var facing: Vector2 = Vector2.RIGHT

var _state: State = State.PATROL
## Posisi awal node. Waypoints adalah offset dari titik ini (tetap), bukan dari
## posisi yang terus bergerak — mencegah musuh "bergeser" keluar map tiap loop
## (BUG-005, Prompt 16b).
var _home_position: Vector2 = Vector2.ZERO
var _patrol_target: Vector2 = Vector2.ZERO
var _has_patrol_target: bool = false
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
## Kejaran (steering + pathfinding).
var _chase_timer: float = 0.0
var _chase_lost_timer: float = 0.0
var _chase_repath_timer: float = 0.0
var _last_known_position: Vector2 = Vector2.ZERO

@onready var sprite: Sprite2D = $Sprite
@onready var placeholder: Node2D = $Placeholder
@onready var vision_area: Area2D = $VisionArea
@onready var vision_polygon: CollisionPolygon2D = $VisionArea/CollisionPolygon2D
@onready var vision_visual: Polygon2D = $VisionArea/VisionCone
@onready var ray: RayCast2D = $VisionArea/RayCast2D
@onready var alert_icon: Label = $DetectionIndicator/AlertIcon
@onready var warn_icon: Label = $DetectionIndicator/WarnIcon
@onready var detection_meter: ProgressBar = $DetectionIndicator/Meter
@onready var nav_agent: NavigationAgent2D = $NavAgent
@onready var flashlight: PointLight2D = get_node_or_null("VisionArea/Flashlight") as PointLight2D


func _ready() -> void:
	_home_position = position
	_load_balance()
	_build_vision_cone()
	ray.add_exception(self)
	ray.collide_with_bodies = true
	ray.collide_with_areas = false
	ray.collision_mask = 1
	_configure_nav_agent()
	_update_visual()
	_update_vision_visual()
	_init_detection_indicator()
	_face_first_waypoint()
	_choose_patrol_target()
	_apply_flashlight_phase(GameState.phase)
	SignalBus.noise_emitted.connect(_on_noise_emitted)
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)
	add_to_group(&"enemy_patrol")


## Menyiapkan `NavigationAgent2D` (pathfinding + steering saat patroli/kejar).
func _configure_nav_agent() -> void:
	nav_agent.path_desired_distance = WAYPOINT_REACH_DISTANCE
	nav_agent.target_desired_distance = maxf(WAYPOINT_REACH_DISTANCE, 10.0)
	nav_agent.path_max_distance = 40.0
	nav_agent.radius = NAV_AGENT_RADIUS
	nav_agent.avoidance_enabled = false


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
		State.CHASE:
			_process_chase(delta)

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
	if not _has_patrol_target:
		_choose_patrol_target()

	var to_target: Vector2 = _patrol_target - global_position
	if to_target.length() <= WAYPOINT_REACH_DISTANCE:
		_has_patrol_target = false
		_pause_timer = waypoint_pause
		_state = State.PAUSE
		_stand_still()
		return

	_move_along_path(_patrol_target, patrol_speed * _speed_mult())


## Memilih titik patroli acak di dalam area `waypoints` (bounding box + spread)
## atau lingkaran `patrol_radius`, lalu menaruhnya sebagai target navigasi.
func _choose_patrol_target() -> void:
	_patrol_target = _home_position + _random_patrol_offset()
	_has_patrol_target = true
	nav_agent.target_position = _patrol_target


func _random_patrol_offset() -> Vector2:
	if not waypoints.is_empty():
		var min_p: Vector2 = waypoints[0]
		var max_p: Vector2 = waypoints[0]
		for w: Vector2 in waypoints:
			min_p = min_p.min(w)
			max_p = max_p.max(w)
		var extent: Vector2 = max_p - min_p
		if extent.x >= MIN_PATROL_EXTENT or extent.y >= MIN_PATROL_EXTENT:
			var spread: Vector2 = Vector2.ONE * maxf(patrol_spread, 0.0)
			return Vector2(
				randf_range(min_p.x - spread.x, max_p.x + spread.x),
				randf_range(min_p.y - spread.y, max_p.y + spread.y))
	return _random_in_circle(patrol_radius)


func _random_in_circle(radius: float) -> Vector2:
	if radius <= 0.0:
		return Vector2.ZERO
	var angle: float = randf() * TAU
	var distance: float = sqrt(randf()) * radius
	return Vector2(cos(angle), sin(angle)) * distance


## Menggerakkan musuh mengikuti jalur nav (memutar lewat rintangan) menuju
## `target`. Bila nav mesh tidak ada, `get_next_path_position()` mengembalikan
## target sehingga musuh bergerak lurus (fallback).
func _move_along_path(target: Vector2, speed: float) -> void:
	var next: Vector2 = nav_agent.get_next_path_position()
	var to_next: Vector2 = next - global_position
	if to_next.length_squared() < 0.0001:
		to_next = target - global_position
	if to_next.length_squared() > 0.0001:
		facing = to_next.normalized()
	velocity = facing * speed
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
		_move_along_path(_investigate_target, investigate_speed * _speed_mult())
		return
	_stand_still()
	_look_sweep_timer += delta
	facing = _investigate_look_base.rotated(sin(_look_sweep_timer * TAU * 0.4) * 0.7)
	_investigate_timer -= delta
	if _investigate_timer <= 0.0:
		_investigate_reached = false
		# Pilih titik patroli baru saat kembali (jangan pakai target navigasi lama).
		_has_patrol_target = false
		_state = State.PATROL
		print("[EnemyPatrol] %s selesai investigasi; kembali patroli" % name)


## Radius dengar efektif untuk sebuah suara: jangkauan suara itu sendiri
## (`sound_radius`), dengan `hear_radius` sebagai lantai agar suara sangat dekat
## selalu terdengar. Langkah **berlari** memancarkan radius lebih besar
## (lihat `player.gd`), jadi berlari terdengar dari lebih jauh daripada berjalan.
func _effective_hear_radius(sound_radius: float) -> float:
	return maxf(hear_radius, sound_radius) * _hear_mult()


## Pengali halusinasi (naik seiring sanity turun): kecepatan & jangkauan dengar.
## 1.0 saat sanity normal; naik sampai batas di `data/balance.json`
## §`hallucination` saat sanity 0.
func _speed_mult() -> float:
	return GameState.hallucination_enemy_speed_multiplier()


func _hear_mult() -> float:
	return GameState.hallucination_enemy_hear_multiplier()


# ---------------------------------------------------------------------------
# Deteksi (kerucut pandang + garis pandang)
# ---------------------------------------------------------------------------

## Menjalankan meter deteksi. Naik bila pemain terlihat, mereda bila tidak.
func _update_detection(delta: float) -> void:
	if _state == State.COOLDOWN or _state == State.CHASE:
		detection = 0.0
		_was_seeing = false
		return

	var player: Node2D = _get_player()
	var seeing: bool = false
	if player != null and not _player_hidden(player):
		seeing = _can_see(player)

	if seeing:
		var rate: float = detection_rate
		if _player_sprinting(player):
			rate *= detection_sprint_multiplier
		detection = minf(detection + rate * delta, 1.0)
		if not _was_seeing:
			print("[EnemyPatrol] %s melihat pemain; meter deteksi mulai naik" % name)
			SignalBus.tutorial_event.emit("sprint_near_patrol")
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


## Meter penuh: umumkan `player_spotted` (untuk statistik), lalu mulai mengejar
## pemain (steering + pathfinding). Tidak ada damage saat terdeteksi; damage
## **HP** hanya saat tertangkap (`_on_caught`). Penjaga (musuh manusia) mengurangi
## HP; hanya hantu/penjaga hutan yang mengurangi sanity.
func _on_player_spotted() -> void:
	# Terdeteksi TIDAK mengurangi HP/sanity (permintaan user 2026-12-03); damage
	# HP hanya diberikan saat pemain tertangkap (`_on_caught`). Sinyal tetap
	# dipancarkan untuk statistik (`GameState.times_spotted`).
	print("[EnemyPatrol] %s TERDETEKSI: mulai mengejar (tanpa damage)" % name)
	SignalBus.player_spotted.emit()
	_alert_timer = detection_alert_display
	detection = 0.0
	_was_seeing = false
	_start_chase()


# ---------------------------------------------------------------------------
# Kejaran (steering + pathfinding)
# ---------------------------------------------------------------------------

func _start_chase() -> void:
	var player: Node2D = _get_player()
	_last_known_position = player.global_position if player != null else global_position
	_chase_timer = chase_duration
	_chase_lost_timer = 0.0
	_chase_repath_timer = 0.0
	velocity = Vector2.ZERO
	_state = State.CHASE
	nav_agent.target_position = _last_known_position
	print("[EnemyPatrol] %s mulai mengejar pemain" % name)


## Mengejar posisi terakhir pemain. Gerak mengikuti jalur nav, tetapi kecepatan
## dihaluskan (`move_toward`) agar tidak kaku. Berhenti bila kehilangan jejak,
## waktu habis, atau menangkap pemain.
func _process_chase(delta: float) -> void:
	var player: Node2D = _get_player()
	if player != null:
		if _can_see_now(player):
			_last_known_position = player.global_position
			_chase_lost_timer = 0.0
		else:
			_chase_lost_timer += delta
		if global_position.distance_to(player.global_position) <= catch_distance:
			_on_caught()
			return
	else:
		_chase_lost_timer += delta

	_chase_timer -= delta
	if _chase_lost_timer >= chase_lose_time or _chase_timer <= 0.0:
		print("[EnemyPatrol] %s kehilangan jejak; kembali ke pos patroli" % name)
		_end_chase()
		return

	if global_position.distance_to(_last_known_position) > chase_lose_distance:
		_end_chase()
		return

	# Leash: berhenti bila menjauh terlalu jauh dari area patrolinya (mencegah
	# musuh ditarik keluar area lalu bingung/bolak-balik di posisi pemain lama).
	if global_position.distance_to(_home_position) > chase_leash_distance:
		print("[EnemyPatrol] %s keluar area patroli; berhenti mengejar" % name)
		_end_chase()
		return

	_chase_repath_timer -= delta
	if _chase_repath_timer <= 0.0:
		_chase_repath_timer = chase_repath_interval
		nav_agent.target_position = _last_known_position

	var next: Vector2 = nav_agent.get_next_path_position()
	var to_next: Vector2 = next - global_position
	if to_next.length_squared() < 0.0001:
		to_next = _last_known_position - global_position
	var desired_velocity: Vector2 = Vector2.ZERO
	var speed: float = chase_speed * _speed_mult()
	if to_next.length_squared() > 0.0001:
		desired_velocity = to_next.normalized() * speed
	# Steering: percepatan terbatas -> belokan halus, tidak patah-patah.
	velocity = velocity.move_toward(desired_velocity, chase_acceleration * delta)
	if velocity.length() > speed:
		velocity = velocity.normalized() * speed
	move_and_slide()
	if velocity.length_squared() > 4.0:
		facing = velocity.normalized()


func _on_caught() -> void:
	print("[EnemyPatrol] %s menangkap pemain; HP -%d" % [name, catch_hp_damage])
	SignalBus.player_spotted.emit()
	GameState.apply_hp_damage(catch_hp_damage, "enemy_patrol_chase")
	_alert_timer = detection_alert_display
	_end_chase()


func _end_chase() -> void:
	# Buang target patroli lama agar saat kembali PATROL tidak memakai target
	# navigasi basi (penyebab BUG: musuh berjalan ke posisi pemain lama lalu
	# maju-mundur di tempat). Target baru dipilih di `_process_patrol`.
	_has_patrol_target = false
	_state = State.COOLDOWN
	_cooldown_timer = spot_cooldown
	_stand_still()


func _can_see_now(player: Node2D) -> bool:
	return not _player_hidden(player) and _can_see(player)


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

## Menyelidiki suara bila sumbernya terjangkau (lihat `_effective_hear_radius`).
## Pemain berlari memancarkan radius lebih besar sehingga lebih mudah terdengar.
func _on_noise_emitted(sound_position: Vector2, radius: float) -> void:
	if _dialog_active or _state == State.COOLDOWN or _state == State.CHASE:
		return
	var effective: float = _effective_hear_radius(radius)
	if global_position.distance_to(sound_position) > effective:
		return
	if (sound_position - global_position).length_squared() < 0.0001:
		return
	_investigate_target = sound_position
	_investigate_reached = false
	_investigate_timer = investigate_time
	_look_sweep_timer = 0.0
	_state = State.INVESTIGATE
	nav_agent.target_position = _investigate_target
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


func _player_sprinting(player: Node2D) -> bool:
	return player.get("is_sprinting") == true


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
	alert_icon.visible = _alert_timer > 0.0 or _state == State.CHASE


func _update_visual() -> void:
	if not is_node_ready():
		return
	sprite.texture = texture
	sprite.visible = texture != null
	placeholder.visible = texture == null


## Senter musuh hanya menyala saat MALAM (mengikuti `SignalBus.phase_changed`),
## sama seperti lampu jalan & senter pemain.
func _on_phase_changed(phase: int) -> void:
	_apply_flashlight_phase(phase)


func _apply_flashlight_phase(phase: int) -> void:
	if flashlight == null:
		return
	flashlight.energy = FLASHLIGHT_NIGHT_ENERGY if phase == GameState.Phase.MALAM else 0.0


func _load_balance() -> void:
	vision_angle_deg = DEFAULT_VISION_ANGLE_DEG
	vision_distance = DEFAULT_VISION_DISTANCE
	detection_rate = DEFAULT_DETECTION_RATE
	detection_sprint_multiplier = DEFAULT_DETECTION_SPRINT_MULTIPLIER
	detection_decay = DEFAULT_DETECTION_DECAY
	catch_hp_damage = DEFAULT_CATCH_HP_DAMAGE
	spot_cooldown = DEFAULT_SPOT_COOLDOWN
	noise_look_duration = DEFAULT_NOISE_LOOK_DURATION
	detection_warn_threshold = DEFAULT_DETECTION_WARN_THRESHOLD
	detection_alert_display = DEFAULT_DETECTION_ALERT_DISPLAY
	hear_radius = DEFAULT_HEAR_RADIUS
	investigate_speed = DEFAULT_INVESTIGATE_SPEED
	investigate_time = DEFAULT_INVESTIGATE_TIME
	chase_speed = DEFAULT_CHASE_SPEED
	chase_acceleration = DEFAULT_CHASE_ACCELERATION
	chase_repath_interval = DEFAULT_CHASE_REPATH_INTERVAL
	chase_duration = DEFAULT_CHASE_DURATION
	chase_lose_time = DEFAULT_CHASE_LOSE_TIME
	chase_lose_distance = DEFAULT_CHASE_LOSE_DISTANCE
	catch_distance = DEFAULT_CATCH_DISTANCE
	chase_leash_distance = DEFAULT_CHASE_LEASH_DISTANCE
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
	if stealth.has("detection_sprint_multiplier"):
		detection_sprint_multiplier = float(stealth["detection_sprint_multiplier"])
	if stealth.has("detection_decay"):
		detection_decay = float(stealth["detection_decay"])
	if stealth.has("catch_hp_damage"):
		catch_hp_damage = int(stealth["catch_hp_damage"])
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
	if stealth.has("investigate_speed"):
		investigate_speed = maxf(0.0, float(stealth["investigate_speed"]))
	if stealth.has("investigate_time"):
		investigate_time = maxf(0.0, float(stealth["investigate_time"]))
	if stealth.has("chase_speed"):
		chase_speed = maxf(0.0, float(stealth["chase_speed"]))
	if stealth.has("chase_acceleration"):
		chase_acceleration = maxf(0.0, float(stealth["chase_acceleration"]))
	if stealth.has("chase_repath_interval"):
		chase_repath_interval = maxf(0.05, float(stealth["chase_repath_interval"]))
	if stealth.has("chase_duration"):
		chase_duration = maxf(0.0, float(stealth["chase_duration"]))
	if stealth.has("chase_lose_time"):
		chase_lose_time = maxf(0.0, float(stealth["chase_lose_time"]))
	if stealth.has("chase_lose_distance"):
		chase_lose_distance = maxf(0.0, float(stealth["chase_lose_distance"]))
	if stealth.has("catch_distance"):
		catch_distance = maxf(0.0, float(stealth["catch_distance"]))
	if stealth.has("chase_leash_distance"):
		chase_leash_distance = maxf(0.0, float(stealth["chase_leash_distance"]))

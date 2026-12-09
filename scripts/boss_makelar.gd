extends CharacterBody2D
## boss_makelar — makelar ilegal, boss Level 3 (Sprint 3, Prompt 13;
## GDD §3 poin 5, §4.3, §4.4, §5, §9 poin (d)).
##
## Versi minimal sesuai GDD §9(d): **skrip kejar + serangan kontak ber-cooldown,
## tanpa fase tambahan**. Pergerakan mengejar memakai `NavigationAgent2D`
## (pathfinding) agar makelar memutar pilar/penghalang, bukan menabraknya.
## Semua angka (kecepatan kejar, damage, cooldown, durasi ritual, timer level,
## kecepatan lambat hantu, keberanian) dibaca dari `data/balance.json` bagian
## `boss` (D-011).
##
## "Keberanian" boss (`courage`, 0..`courage_max`) turun selama dikerubungi
## hantu: `scripts/boss_ghost_effects.gd` memanggil `drain_courage()`. Habis ->
## `SignalBus.boss_defeated`. Bila HP Disa habis -> `SignalBus.boss_player_defeated`
## (scene kalah khusus dibuat Prompt 14; di sini fail-handler biasa yang
## memindahkan pemain ke desa).
##
## D-017: selama dialog aktif (`SignalBus.dialog_started/ended`) gerak, timer,
## dan serangan dibekukan, mengikuti pola inventory lock Prompt 16c.
##
## Visual placeholder (AGENTS.md §2, D-008): `@export var texture` -> `Sprite2D`;
## bila kosong dipakai `ColorRect` + `Label`.

const BALANCE_PATH: String = "res://data/balance.json"

## Nilai cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_CHASE_SPEED: float = 95.0
const DEFAULT_CONTACT_DAMAGE: int = 12
const DEFAULT_CONTACT_SANITY_DAMAGE: int = 3
const DEFAULT_CONTACT_COOLDOWN: float = 1.2
const DEFAULT_CONTACT_RADIUS: float = 44.0
const DEFAULT_WINDUP: float = 0.65
const DEFAULT_LEVEL_TIME_LIMIT: float = 180.0
const DEFAULT_COURAGE_MAX: int = 100
## Interval menghitung ulang jalur ke posisi pemain (dtk).
const DEFAULT_REPATH_INTERVAL: float = 0.2
## Lama boss "tertahan" (tidak berpindah) sebelum dilepas menyamping (dtk).
const STUCK_TRIGGER_TIME: float = 0.35
## Lama dorongan menyamping saat lepas dari sudut penghalang (dtk).
const UNSTICK_DURATION: float = 0.4
## Jumlah segmen cincin telegraf serangan (bentuk, bukan hanya warna).
const TELEGRAPH_SEGMENTS: int = 24

## Tekstur final boss (opsional). Bila diisi, `Sprite2D` dipakai.
@export var texture: Texture2D:
	set(value):
		texture = value
		_apply_visual()

## Parameter dari `data/balance.json` bagian `boss`.
var chase_speed: float = DEFAULT_CHASE_SPEED
var contact_damage: int = DEFAULT_CONTACT_DAMAGE
var contact_sanity_damage: int = DEFAULT_CONTACT_SANITY_DAMAGE
var contact_cooldown: float = DEFAULT_CONTACT_COOLDOWN
var contact_radius: float = DEFAULT_CONTACT_RADIUS
## Lama boss "menahan" serangan sebelum kontak melukai (Prompt 21).
var windup: float = DEFAULT_WINDUP
var level_time_limit: float = DEFAULT_LEVEL_TIME_LIMIT
var courage_max: int = DEFAULT_COURAGE_MAX
## Interval pathfinding (dtk) saat mengejar.
var repath_interval: float = DEFAULT_REPATH_INTERVAL

## Keberanian boss; turun selama dikerubungi hantu (Prompt 13 bagian C).
var courage: int = DEFAULT_COURAGE_MAX
## Sisa waktu level/ritual (detik). Habis -> Disa kalah (aturan fail biasa).
var time_remaining: float = DEFAULT_LEVEL_TIME_LIMIT
var defeated: bool = false
var player_defeated: bool = false

## Pengali kecepatan dari hantu (1.0 = normal). Diatur `boss_ghost_effects`.
var _slow_multiplier: float = 1.0
var _stun_timer: float = 0.0
var _confuse_timer: float = 0.0
var _confuse_dir: Vector2 = Vector2.ZERO
var _contact_timer: float = 0.0
var _time_emit_accum: float = 0.0
var _dialog_active: bool = false
var _player: Node2D = null
## Timer pathfinding: hitung ulang target ke posisi pemain tiap
## `repath_interval` detik (bukan tiap frame).
var _repath_timer: float = 0.0
## Deteksi "tersangkut di sudut penghalang": akumulasi waktu tanpa perpindahan.
var _stuck_time: float = 0.0
## Sisa waktu dorongan menyamping untuk melepas dari sudut.
var _unstick_timer: float = 0.0
var _unstick_dir: Vector2 = Vector2.ZERO
## Telegraf serangan (Prompt 21): cincin yang mengembang sebelum kontak.
var _telegraph: Line2D = null
var _windup_active: bool = false
var _windup_timer: float = 0.0

@onready var sprite: Sprite2D = $Sprite
@onready var placeholder: Node2D = $Placeholder
@onready var body_rect: ColorRect = $Placeholder/Body
@onready var name_label: Label = $Placeholder/NameLabel
@onready var courage_bar: ProgressBar = get_node_or_null("BossBar/Panel/CourageBar") as ProgressBar
@onready var courage_value: Label = get_node_or_null("BossBar/Panel/CourageValue") as Label
@onready var timer_label: Label = get_node_or_null("BossBar/Panel/TimerLabel") as Label
@onready var status_label: Label = get_node_or_null("BossBar/Panel/StatusLabel") as Label
@onready var nav_agent: NavigationAgent2D = get_node_or_null("NavAgent") as NavigationAgent2D


func _ready() -> void:
	_load_balance()
	courage = courage_max
	time_remaining = level_time_limit
	add_to_group(&"boss")
	_apply_persisted()
	# Snapshot aman Level 3 (D-012): item/currency yang dibawa pemain (termasuk
	# sesajen) dipertahankan saat gagal, sehingga ritual bisa dicoba ulang.
	GameState.safe_snapshot()
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)
	_apply_visual()
	_build_telegraph()
	_configure_nav_agent()
	_refresh_bar()
	_update_timer_label()
	print("[Boss] makelar siap (speed=%.1f, damage=%d, keberanian=%d, waktu=%.0f dtk)" % [
		chase_speed, contact_damage, courage, time_remaining
	])


func _physics_process(delta: float) -> void:
	if defeated or player_defeated:
		return
	# D-017: dialog aktif membekukan gerak, timer, dan serangan.
	if _dialog_active:
		return
	_tick_timers(delta)
	_update_level_timer(delta)
	if defeated or player_defeated:
		return
	# Stun singkat dari hantu (bagian C): berhenti sejenak.
	if _stun_timer > 0.0:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	# Telegraf serangan (Prompt 21): boss berhenti dan menahan serangan.
	if _windup_active:
		_process_windup(delta)
		return

	var player: Node2D = _get_player()
	if player == null:
		return
	var to_player: Vector2 = player.global_position - global_position
	var distance: float = to_player.length()
	var direction: Vector2 = to_player.normalized()
	# Pathfinding: ikuti jalur nav (memutar pilar/penghalang) menuju posisi
	# pemain, dihitung ulang tiap `repath_interval`. Bila nav mesh belum siap,
	# `get_next_path_position()` mengembalikan target -> gerak lurus (fallback).
	if nav_agent != null:
		if _repath_timer <= 0.0:
			_repath_timer = repath_interval
			nav_agent.target_position = player.global_position
		var next: Vector2 = nav_agent.get_next_path_position()
		var to_next: Vector2 = next - global_position
		if to_next.length_squared() > 0.0001:
			direction = to_next.normalized()
		elif nav_agent.is_navigation_finished() and distance > contact_radius:
			# Jalur habis tetapi pemain masih jauh (target di tepi nav mesh):
			# mendekat langsung, andalkan `move_and_slide` + pelepasan sudut.
			direction = to_player.normalized()
	# Arah kacau berkala dari hantu (bagian C).
	if _confuse_timer > 0.0 and _confuse_dir != Vector2.ZERO:
		direction = _confuse_dir
	# Pelepasan sudut: bila jalur mentok di sudut pilar, geser menyamping
	# sebentar agar tidak tersangkut permanen di belakang penghalang.
	if _unstick_timer > 0.0:
		_unstick_timer = maxf(_unstick_timer - delta, 0.0)
		direction = _unstick_dir
	var speed: float = maxf(chase_speed * _slow_multiplier, 0.0)
	velocity = direction * speed
	var before: Vector2 = global_position
	move_and_slide()
	_update_stuck(delta, global_position.distance_to(before), direction, to_player, distance)

	if distance <= contact_radius:
		_try_contact_hit()


## Melepas boss dari sudut penghalang: bila hampir tidak berpindah padahal masih
## jauh dari pemain, dorong menyamping (tegak lurus arah jalur, ke sisi pemain)
## lalu minta jalur baru. Mencegah boss tersangkut permanen di tepi pilar.
func _update_stuck(delta: float, moved: float, direction: Vector2,
		to_player: Vector2, distance: float) -> void:
	if _unstick_timer > 0.0:
		return
	if distance <= contact_radius + 6.0 or direction == Vector2.ZERO:
		_stuck_time = 0.0
		return
	if moved < 0.25:
		_stuck_time += delta
	else:
		_stuck_time = 0.0
	if _stuck_time < STUCK_TRIGGER_TIME:
		return
	_stuck_time = 0.0
	var side: Vector2 = direction.orthogonal()
	if side.dot(to_player) < (-side).dot(to_player):
		side = -side
	_unstick_dir = side.normalized()
	_unstick_timer = UNSTICK_DURATION
	if nav_agent != null:
		_repath_timer = 0.0


## Menyiapkan `NavigationAgent2D` (radius badan makelar, tanpa avoidance).
func _configure_nav_agent() -> void:
	if nav_agent == null:
		return
	nav_agent.path_desired_distance = 10.0
	nav_agent.target_desired_distance = 16.0
	nav_agent.path_max_distance = 40.0
	nav_agent.radius = 24.0
	nav_agent.avoidance_enabled = false


# ---------------------------------------------------------------------------
# Timer & serangan kontak
# ---------------------------------------------------------------------------

func _tick_timers(delta: float) -> void:
	_stun_timer = maxf(_stun_timer - delta, 0.0)
	_confuse_timer = maxf(_confuse_timer - delta, 0.0)
	_contact_timer = maxf(_contact_timer - delta, 0.0)
	_repath_timer = maxf(_repath_timer - delta, 0.0)


## Timer level (bagian B: "waktu ritual terbatas"). Habis -> Disa kalah.
func _update_level_timer(delta: float) -> void:
	time_remaining = maxf(time_remaining - delta, 0.0)
	_time_emit_accum += delta
	if _time_emit_accum >= 0.1:
		_time_emit_accum = 0.0
		_update_timer_label()
	if time_remaining <= 0.0:
		_on_time_expired()


func _on_time_expired() -> void:
	if player_defeated or defeated:
		return
	print("[Boss] waktu ritual habis -> Disa kalah")
	# Damage maksimum agar HP pasti 0; fail-handler biasa menangani transisinya.
	GameState.apply_hp_damage(GameState.hp_max, "boss_waktu_habis")
	_emit_player_defeated()


## Mulai telegraf serangan (Prompt 21). Cooldown & damage tidak berubah; boss
## menahan `windup` detik dengan cincin terlihat sehingga pemain bisa menghindar.
func _try_contact_hit() -> void:
	if _contact_timer > 0.0 or _windup_active:
		return
	_windup_active = true
	_windup_timer = maxf(windup, 0.05)
	velocity = Vector2.ZERO
	if _telegraph != null:
		_telegraph.visible = true
		_telegraph.scale = Vector2.ONE * 0.35
		_telegraph.modulate.a = 0.4
	print("[Boss] telegraf serangan dimulai (windup %.2f dtk)" % _windup_timer)


## Fase menahan serangan: cincin mengembang; setelah habis, cek jarak pemain.
func _process_windup(delta: float) -> void:
	velocity = Vector2.ZERO
	move_and_slide()
	_windup_timer -= delta
	var progress: float = clampf(1.0 - _windup_timer / maxf(windup, 0.001), 0.0, 1.0)
	if _telegraph != null:
		_telegraph.scale = Vector2.ONE * lerpf(0.35, 1.0, progress)
		_telegraph.modulate.a = lerpf(0.4, 1.0, progress)
		_telegraph.rotation += delta * 1.5
	if _windup_timer <= 0.0:
		_resolve_windup()


func _resolve_windup() -> void:
	_windup_active = false
	_contact_timer = contact_cooldown
	if _telegraph != null:
		_telegraph.visible = false
	var player: Node2D = _get_player()
	if player == null:
		return
	if global_position.distance_to(player.global_position) > contact_radius * 1.1:
		print("[Boss] serangan meleset (pemain menghindar)")
		return
	var hp_before: int = GameState.hp
	GameState.apply_hp_damage(contact_damage, "boss_kontak")
	print("[Boss] serangan kontak kena (hp %d -> ?, cooldown %.1f dtk)" % [hp_before, contact_cooldown])
	# Fail-handler memulihkan stats secara sinkron; nilai HP setelah damage tidak
	# bisa diandalkan, jadi kematian dihitung dari HP sebelum serangan.
	if hp_before <= contact_damage:
		_emit_player_defeated()
		return
	if contact_sanity_damage > 0:
		GameState.apply_sanity_damage(contact_sanity_damage, "boss_kontak")


func _emit_player_defeated() -> void:
	if player_defeated:
		return
	player_defeated = true
	velocity = Vector2.ZERO
	clear_slow()
	if _telegraph != null:
		_telegraph.visible = false
	if status_label != null:
		status_label.text = "Disa tumbang"
	print("[Boss] Disa tumbang -> boss_player_defeated (fail biasa menyusul)")
	SignalBus.boss_player_defeated.emit()


# ---------------------------------------------------------------------------
# API untuk hantu pengganggu (bagian C)
# ---------------------------------------------------------------------------

## Memperlambat gerak boss (mis. 0.45 = 45% kecepatan normal).
func set_slow(multiplier: float) -> void:
	_slow_multiplier = clampf(multiplier, 0.1, 1.0)


func clear_slow() -> void:
	_slow_multiplier = 1.0


## Mengacaukan arah kejar selama `duration` detik (arah acak berkala).
func apply_confusion(duration: float) -> void:
	if duration <= 0.0:
		return
	_confuse_timer = maxf(_confuse_timer, duration)
	var angle: float = randf() * TAU
	_confuse_dir = Vector2(cos(angle), sin(angle) * 0.5).normalized()


## Menakut-nakuti boss: stun singkat (tidak bergerak).
func stun(duration: float) -> void:
	if duration <= 0.0:
		return
	_stun_timer = maxf(_stun_timer, duration)
	_unstick_timer = 0.0
	_stuck_time = 0.0
	velocity = Vector2.ZERO


## Menurunkan keberanian boss. Habis -> `boss_defeated`.
func drain_courage(amount: int) -> void:
	if defeated or amount <= 0:
		return
	courage = clampi(courage - amount, 0, courage_max)
	_refresh_bar()
	if courage <= 0:
		defeat()


## Boss tumbang/menyerah -> `SignalBus.boss_defeated`.
func defeat() -> void:
	if defeated:
		return
	defeated = true
	velocity = Vector2.ZERO
	clear_slow()
	if _telegraph != null:
		_telegraph.visible = false
	if status_label != null:
		status_label.text = "Makelar tumbang"
	print("[Boss] keberanian habis -> boss_defeated")
	SignalBus.boss_defeated.emit()


func is_defeated() -> bool:
	return defeated


func get_courage() -> int:
	return courage


func get_courage_max() -> int:
	return courage_max


func get_time_remaining() -> float:
	return time_remaining


# ---------------------------------------------------------------------------
# Simpan/Muat (Prompt 24)
# ---------------------------------------------------------------------------

## State boss untuk disimpan SaveManager (keberanian & sisa waktu ritual).
func save_state() -> Dictionary:
	return {
		"type": "boss",
		"courage": courage,
		"time_remaining": time_remaining,
		"defeated": defeated,
	}


## Menerapkan state boss yang tersimpan (bila memuat save di arena).
func _apply_persisted() -> void:
	var state: Dictionary = GameState.get_world_state(
		GameState.current_scene_path(), GameState.persist_id(self)
	)
	if state.is_empty():
		return
	courage = clampi(int(state.get("courage", courage)), 0, courage_max)
	time_remaining = clampf(float(state.get("time_remaining", time_remaining)), 0.0, level_time_limit)
	if bool(state.get("defeated", false)):
		defeated = true
	print("[Boss] state dipulihkan: keberanian=%d, waktu=%.0f" % [courage, time_remaining])


# ---------------------------------------------------------------------------
# D-017 dialog freeze
# ---------------------------------------------------------------------------

func _on_dialog_started() -> void:
	_dialog_active = true
	_unstick_timer = 0.0
	_stuck_time = 0.0
	velocity = Vector2.ZERO


func _on_dialog_ended() -> void:
	_dialog_active = false


# ---------------------------------------------------------------------------
# Bantuan
# ---------------------------------------------------------------------------

func _get_player() -> Node2D:
	if is_instance_valid(_player):
		return _player
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	_player = scene.find_child("Player", true, false) as Node2D
	return _player


## Membangun cincin telegraf serangan (bentuk, bukan hanya warna; Prompt 21).
func _build_telegraph() -> void:
	_telegraph = Line2D.new()
	_telegraph.name = "AttackTelegraph"
	_telegraph.width = 4.0
	_telegraph.default_color = Color(1.0, 0.55, 0.15, 1.0)
	_telegraph.z_index = 2
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in range(TELEGRAPH_SEGMENTS + 1):
		var angle: float = TAU * float(i) / float(TELEGRAPH_SEGMENTS)
		points.append(Vector2(cos(angle), sin(angle)) * maxf(contact_radius, 1.0))
	_telegraph.points = points
	_telegraph.visible = false
	add_child(_telegraph)


func _apply_visual() -> void:
	if not is_node_ready():
		return
	sprite.texture = texture
	sprite.visible = texture != null
	placeholder.visible = texture == null


func _refresh_bar() -> void:
	if courage_bar != null:
		courage_bar.max_value = courage_max
		courage_bar.value = courage
	if courage_value != null:
		courage_value.text = "%d / %d" % [courage, courage_max]


func _update_timer_label() -> void:
	if timer_label != null:
		timer_label.text = "Sisa waktu: %d" % ceili(time_remaining)


func _load_balance() -> void:
	chase_speed = DEFAULT_CHASE_SPEED
	contact_damage = DEFAULT_CONTACT_DAMAGE
	contact_sanity_damage = DEFAULT_CONTACT_SANITY_DAMAGE
	contact_cooldown = DEFAULT_CONTACT_COOLDOWN
	contact_radius = DEFAULT_CONTACT_RADIUS
	windup = DEFAULT_WINDUP
	level_time_limit = DEFAULT_LEVEL_TIME_LIMIT
	courage_max = DEFAULT_COURAGE_MAX
	repath_interval = DEFAULT_REPATH_INTERVAL
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[Boss] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("boss"):
		push_warning("[Boss] bagian 'boss' tidak ada di %s" % BALANCE_PATH)
		return
	var data: Dictionary = parsed["boss"]
	if data.has("chase_speed"):
		chase_speed = maxf(0.0, float(data["chase_speed"]))
	if data.has("contact_damage"):
		contact_damage = maxi(1, int(data["contact_damage"]))
	if data.has("contact_sanity_damage"):
		contact_sanity_damage = maxi(0, int(data["contact_sanity_damage"]))
	if data.has("contact_cooldown"):
		contact_cooldown = maxf(0.1, float(data["contact_cooldown"]))
	if data.has("contact_radius"):
		contact_radius = maxf(0.0, float(data["contact_radius"]))
	if data.has("windup"):
		windup = clampf(float(data["windup"]), 0.05, 3.0)
	if data.has("level_time_limit"):
		level_time_limit = maxf(1.0, float(data["level_time_limit"]))
	if data.has("courage_max"):
		courage_max = maxi(1, int(data["courage_max"]))
	if data.has("repath_interval"):
		repath_interval = maxf(0.05, float(data["repath_interval"]))

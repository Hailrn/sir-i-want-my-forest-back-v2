extends Node2D
## boss_ghost_effects — hantu penjaga hutan mengganggu makelar (Sprint 3,
## Prompt 13 bagian C; GDD §3 poin 5, §4.3).
##
## Dipicu `SignalBus.ritual_completed` (altar sesajen selesai). Memunculkan satu
## `enemy_guardian` sesuai `variant_id` dari `data/guardians.json` (Level 3
## memakai `kuntilanak`, permintaan user 2026-12-10), lalu
## **mengendalikan** hantu itu untuk terus mengerubungi boss:
##   - memperlambat (speed multiplier boss),
##   - mengacaukan arah (dorongan arah acak berkala),
##   - menakut-nakuti (stun singkat),
##   - menurunkan "keberanian" boss hingga `SignalBus.boss_defeated`.
##
## Skrip `enemy_guardian.gd` tidak diubah: hantunya di-`set_process(false)` agar
## state machine-nya (yang mengejar Disa) tidak berjalan; gerak/visual hantu
## diatur penuh dari sini. Pemanggilan API boss lewat `has_method()` agar aman
## bila scene dirakit tanpa skrip yang benar.

const BALANCE_PATH: String = "res://data/balance.json"
const GUARDIANS_PATH: String = "res://data/guardians.json"
const GUARDIAN_SCENE_PATH: String = "res://scenes/enemies/enemy_guardian.tscn"
const RITUAL_CIRCLE_SCENE_PATH: String = "res://scenes/system/ritual_circle.tscn"

## Nilai cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_HARASS_RADIUS: float = 280.0
const DEFAULT_SLOW_MULTIPLIER: float = 0.45
const DEFAULT_CONFUSE_INTERVAL: float = 2.0
const DEFAULT_CONFUSE_DURATION: float = 1.0
const DEFAULT_FRIGHTEN_INTERVAL: float = 4.0
const DEFAULT_FRIGHTEN_DURATION: float = 1.2
const DEFAULT_COURAGE_DRAIN_PER_SEC: float = 16.0
## Laju kuras keberanian **setelah** sesajen ultra pro max ditaruh di altar
## (permintaan user 2026-12-10: drain diperlambat supaya pertarungan ~30 detik).
const DEFAULT_COURAGE_DRAIN_AFTER_RITUAL: float = 3.0
const DEFAULT_GHOST_DRAIN_PER_SEC: float = 4.0
const DEFAULT_RITUAL_CIRCLE_RADIUS: float = 150.0

## Boss yang diganggu (NodePath ke `boss_makelar` di level).
@export var boss_path: NodePath
## Altar/situs sesajen (pusat lingkaran hantu & titik simpan). Diisi di `lvl_3.tscn`.
@export var altar_path: NodePath
## Bila true (ritual altar lama), keberanian boss hanya turun saat boss berada di
## dalam lingkaran hantu. Level 3 tanpa altar memakai `false`: hantu yang menempel
## langsung menguras keberanian hingga `boss_defeated` (permintaan user 2026-12-08).
@export var require_circle: bool = true
## Scene lingkaran hantu; bila kosong dimuat dari RITUAL_CIRCLE_SCENE_PATH.
@export var ritual_circle_scene: PackedScene
## Varian hantu di `data/guardians.json` (D-014: varian boss placeholder).
@export var variant_id: String = "boss_placeholder"
## Scene hantu; bila kosong `GUARDIAN_SCENE_PATH` dimuat otomatis.
@export var guardian_scene: PackedScene
## Radius orbit hantu di sekitar boss (visual) dan kecepatan sudutnya.
@export var orbit_radius: float = 74.0
@export var orbit_speed: float = 1.3

## Parameter dari `data/balance.json` bagian `boss`.
var harass_radius: float = DEFAULT_HARASS_RADIUS
var slow_multiplier: float = DEFAULT_SLOW_MULTIPLIER
var confuse_interval: float = DEFAULT_CONFUSE_INTERVAL
var confuse_duration: float = DEFAULT_CONFUSE_DURATION
var frighten_interval: float = DEFAULT_FRIGHTEN_INTERVAL
var frighten_duration: float = DEFAULT_FRIGHTEN_DURATION
var courage_drain_per_sec: float = DEFAULT_COURAGE_DRAIN_PER_SEC
## Laju kuras keberanian setelah sesajen ultra pro max ditaruh di altar
## (permintaan user 2026-12-10). Dipakai bila `require_circle` false.
var courage_drain_per_sec_after_ritual: float = DEFAULT_COURAGE_DRAIN_AFTER_RITUAL
## Keberanian boss hanya turun saat boss di dalam lingkaran hantu (Prompt 21).
var ghost_drain_per_sec: float = DEFAULT_GHOST_DRAIN_PER_SEC
var ritual_circle_radius: float = DEFAULT_RITUAL_CIRCLE_RADIUS

var _boss = null
var _ghost: Node2D = null
var _circle = null
var _active: bool = false
## True setelah sesajen ultra pro max ditaruh di altar (ritual selesai).
var _ritual_done: bool = false
var _orbit_angle: float = 0.0
var _confuse_timer: float = 0.0
var _frighten_timer: float = 0.0
var _drain_accum: float = 0.0
var _variant_data: Dictionary = {}


func _ready() -> void:
	_load_balance()
	_boss = get_node_or_null(boss_path)
	if _boss == null:
		push_warning("[BossGhost] boss_path belum diisi / tidak ditemukan pada %s" % name)
	SignalBus.ritual_completed.connect(_on_ritual_completed)
	SignalBus.boss_defeated.connect(_on_boss_ended)
	SignalBus.boss_player_defeated.connect(_on_boss_ended)
	_apply_persisted.call_deferred()


func _process(delta: float) -> void:
	if not _active or _ghost == null or _boss == null:
		return
	if not is_instance_valid(_ghost) or not is_instance_valid(_boss):
		return
	if _boss.has_method("is_defeated") and _boss.is_defeated():
		_stop_harassment()
		return

	var boss_position: Vector2 = (_boss as Node2D).global_position
	# Gerak orbit di sekitar boss (visual placeholder "mengerubungi").
	_orbit_angle += orbit_speed * delta
	var offset: Vector2 = Vector2(cos(_orbit_angle), sin(_orbit_angle) * 0.5) * orbit_radius
	_ghost.global_position = boss_position + offset

	if _ghost.global_position.distance_to(boss_position) > harass_radius:
		if _boss.has_method("clear_slow"):
			_boss.clear_slow()
		return

	# Memperlambat boss.
	if _boss.has_method("set_slow"):
		_boss.set_slow(slow_multiplier)

	# Mengacaukan arah berkala.
	_confuse_timer -= delta
	if _confuse_timer <= 0.0:
		if _boss.has_method("apply_confusion"):
			_boss.apply_confusion(confuse_duration)
		_confuse_timer = confuse_interval

	# Menakut-nakuti (stun singkat) berkala.
	_frighten_timer -= delta
	if _frighten_timer <= 0.0:
		if _boss.has_method("stun"):
			_boss.stun(frighten_duration)
		_frighten_timer = frighten_interval

	# Keberanian boss turun bila boss di dalam lingkaran hantu. Bila `require_circle`
	# dimatikan (Level 3 tanpa altar), hantu yang menempel pada boss langsung
	# menguras keberanian dengan laju `courage_drain_per_sec`.
	var draining: bool = not require_circle or (_circle != null and is_instance_valid(_circle) and _circle.contains_point(boss_position))
	if _boss.has_method("drain_courage") and draining:
		_drain_accum += _courage_drain_rate() * delta
		var whole: int = int(floor(_drain_accum))
		if whole > 0:
			_drain_accum -= float(whole)
			_boss.drain_courage(whole)
	else:
		_drain_accum = 0.0


## Laju kuras keberanian per detik: `ghost_drain_per_sec` di dalam lingkaran,
## `courage_drain_per_sec` bila lingkaran tidak diperlukan (Level 3 tanpa altar).
## Setelah sesajen ultra pro max ditaruh di altar, laju diperlambat jadi
## `courage_drain_per_sec_after_ritual` (permintaan user 2026-12-10).
func _courage_drain_rate() -> float:
	if not require_circle and _ritual_done:
		return courage_drain_per_sec_after_ritual
	return courage_drain_per_sec if not require_circle else ghost_drain_per_sec


# ---------------------------------------------------------------------------
# Ritual -> hantu muncul
# ---------------------------------------------------------------------------

func _on_ritual_completed() -> void:
	if _active:
		return
	if require_circle:
		_spawn_circle()
	_spawn_ghost()
	if _ghost == null:
		return
	_ritual_done = true
	_active = true
	_confuse_timer = confuse_interval
	_frighten_timer = frighten_interval
	_orbit_angle = 0.0
	_drain_accum = 0.0
	print("[BossGhost] hantu '%s' muncul dan mengganggu makelar" % variant_id)


## Menerapkan state tersimpan (save/load): bila ritual sudah selesai saat save,
## hantu langsung aktif lagi tanpa memancarkan ulang `ritual_completed`.
func _apply_persisted() -> void:
	if not is_inside_tree() or _active:
		return
	var altar: Node = get_node_or_null(altar_path)
	var altar_id: String = GameState.persist_id(altar) if altar != null else "Altar"
	var state: Dictionary = GameState.get_world_state(GameState.current_scene_path(), altar_id)
	if not bool(state.get("completed", false)):
		return
	if _boss != null and _boss.has_method("is_defeated") and _boss.is_defeated():
		return
	_on_ritual_completed()


## Membuat lingkaran hantu di sekitar altar (Prompt 21). Keberanian boss hanya
## turun selama boss berada di dalamnya.
func _spawn_circle() -> void:
	if _circle != null and is_instance_valid(_circle):
		return
	var scene: PackedScene = ritual_circle_scene
	if scene == null and ResourceLoader.exists(RITUAL_CIRCLE_SCENE_PATH):
		scene = load(RITUAL_CIRCLE_SCENE_PATH) as PackedScene
	if scene == null:
		push_warning("[BossGhost] scene ritual_circle tidak ditemukan")
		return
	_circle = scene.instantiate()
	if _circle == null:
		return
	if _circle.has_method("configure"):
		_circle.configure(ritual_circle_radius)
	var host: Node = get_parent()
	if host == null:
		host = self
	host.add_child(_circle)
	var center: Vector2 = global_position
	var altar: Node = get_node_or_null(altar_path)
	if altar is Node2D:
		center = (altar as Node2D).global_position
	elif _boss != null and is_instance_valid(_boss):
		center = (_boss as Node2D).global_position
	_circle.global_position = center
	print("[BossGhost] lingkaran hantu dibuat di %s (radius %.0f)" % [center, ritual_circle_radius])


func _spawn_ghost() -> void:
	var scene: PackedScene = guardian_scene
	if scene == null and ResourceLoader.exists(GUARDIAN_SCENE_PATH):
		scene = load(GUARDIAN_SCENE_PATH) as PackedScene
	if scene == null:
		push_error("[BossGhost] scene guardian tidak ditemukan: %s" % GUARDIAN_SCENE_PATH)
		return
	_variant_data = _load_variant(variant_id)
	var ghost: Node = scene.instantiate()
	if ghost == null:
		push_error("[BossGhost] gagal instansiasi scene guardian")
		return
	if ghost.has_method("configure"):
		# `false`: hantu tidak menyerang Disa; ia hanya mengganggu boss.
		ghost.configure(variant_id, _variant_data, false)
	# Ditempatkan sebagai saudara (bukan anak node ini) agar Y-sort mengikuti
	# posisi hantu yang bergerak.
	get_parent().add_child(ghost)
	if not (ghost is Node2D):
		push_error("[BossGhost] scene guardian bukan Node2D")
		return
	_ghost = ghost as Node2D
	# Bekukan state machine guardian agar tidak mengejar Disa; kita kendalikan.
	_ghost.set_process(false)
	_force_ghost_visible()
	if _boss != null and is_instance_valid(_boss):
		_ghost.global_position = (_boss as Node2D).global_position + Vector2(orbit_radius, 0)
	print("[BossGhost] spawn '%s' di %s" % [variant_id, _ghost.global_position])


## Menampilkan placeholder hantu (tubuh + nama) tanpa mengubah skrip guardian.
func _force_ghost_visible() -> void:
	if _ghost == null:
		return
	# Varian ber-animasi (mis. kuntilanak, permintaan user 2026-12-10) memakai
	# `AnimatedSprite2D` `Anim`; tampilkan itu dan JANGAN paksa placeholder
	# `ColorRect` (kotak warna akan menutupi sprite). Varian tanpa animasi tetap
	# memakai placeholder `Body` + `NameLabel`.
	var anim: AnimatedSprite2D = _ghost.get_node_or_null("Anim") as AnimatedSprite2D
	var animated: bool = anim != null and anim.sprite_frames != null
	var shadow: ColorRect = _ghost.get_node_or_null("Placeholder/Shadow") as ColorRect
	if shadow != null:
		shadow.visible = false
	var body: ColorRect = _ghost.get_node_or_null("Placeholder/Body") as ColorRect
	if body != null:
		body.visible = not animated
	var name_label: Label = _ghost.get_node_or_null("Placeholder/NameLabel") as Label
	if name_label != null:
		name_label.visible = true
	if animated:
		anim.visible = true
		if not anim.is_playing():
			anim.play()


func _on_boss_ended() -> void:
	_stop_harassment()


func _stop_harassment() -> void:
	if not _active and _ghost == null and _circle == null:
		return
	_active = false
	if _boss != null and is_instance_valid(_boss) and _boss.has_method("clear_slow"):
		_boss.clear_slow()
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.queue_free()
	_ghost = null
	if _circle != null and is_instance_valid(_circle):
		_circle.queue_free()
	_circle = null
	print("[BossGhost] gangguan hantu berhenti")


# ---------------------------------------------------------------------------
# Data
# ---------------------------------------------------------------------------

func _load_variant(id: String) -> Dictionary:
	if not FileAccess.file_exists(GUARDIANS_PATH):
		push_warning("[BossGhost] %s tidak ditemukan" % GUARDIANS_PATH)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(GUARDIANS_PATH))
	if not (parsed is Dictionary):
		push_warning("[BossGhost] gagal mengurai %s" % GUARDIANS_PATH)
		return {}
	var data: Dictionary = parsed
	if data.has(id) and data[id] is Dictionary:
		return data[id]
	push_warning("[BossGhost] varian '%s' tidak ada; memakai varian pertama" % id)
	for key: String in data.keys():
		if data[key] is Dictionary:
			variant_id = key
			return data[key]
	return {}


func _load_balance() -> void:
	harass_radius = DEFAULT_HARASS_RADIUS
	slow_multiplier = DEFAULT_SLOW_MULTIPLIER
	confuse_interval = DEFAULT_CONFUSE_INTERVAL
	confuse_duration = DEFAULT_CONFUSE_DURATION
	frighten_interval = DEFAULT_FRIGHTEN_INTERVAL
	frighten_duration = DEFAULT_FRIGHTEN_DURATION
	courage_drain_per_sec = DEFAULT_COURAGE_DRAIN_PER_SEC
	courage_drain_per_sec_after_ritual = DEFAULT_COURAGE_DRAIN_AFTER_RITUAL
	ghost_drain_per_sec = DEFAULT_GHOST_DRAIN_PER_SEC
	ritual_circle_radius = DEFAULT_RITUAL_CIRCLE_RADIUS
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[BossGhost] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("boss"):
		push_warning("[BossGhost] bagian 'boss' tidak ada di %s" % BALANCE_PATH)
		return
	var data: Dictionary = parsed["boss"]
	if data.has("harass_radius"):
		harass_radius = maxf(1.0, float(data["harass_radius"]))
	if data.has("slow_multiplier"):
		slow_multiplier = clampf(float(data["slow_multiplier"]), 0.1, 1.0)
	if data.has("confuse_interval"):
		confuse_interval = maxf(0.1, float(data["confuse_interval"]))
	if data.has("confuse_duration"):
		confuse_duration = maxf(0.1, float(data["confuse_duration"]))
	if data.has("frighten_interval"):
		frighten_interval = maxf(0.1, float(data["frighten_interval"]))
	if data.has("frighten_duration"):
		frighten_duration = maxf(0.1, float(data["frighten_duration"]))
	if data.has("courage_drain_per_sec"):
		courage_drain_per_sec = maxf(0.1, float(data["courage_drain_per_sec"]))
	if data.has("courage_drain_per_sec_after_ritual"):
		courage_drain_per_sec_after_ritual = maxf(0.1, float(data["courage_drain_per_sec_after_ritual"]))
	if data.has("ghost_drain_per_sec"):
		ghost_drain_per_sec = maxf(0.1, float(data["ghost_drain_per_sec"]))
	if data.has("ritual_circle_radius"):
		ritual_circle_radius = maxf(1.0, float(data["ritual_circle_radius"]))
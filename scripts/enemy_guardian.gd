extends Node2D
## enemy_guardian — penjaga hutan (Sprint 3, Prompt 11; GDD §2.2 pilar 4, §4.2, §13.2).
##
## Satu skrip untuk semua varian hantu (D-014). Data varian (nama, warna
## placeholder, kecepatan, damage) dibaca dari `data/guardians.json` oleh
## `guardian_spawner` lalu diberikan lewat `configure()`.
##
## Perilaku (dipicu `GameState.recklessness`):
##   - HIDDEN : tidak tampak.
##   - SIGN   : ambang rendah — bayangan `ColorRect` muncul dekat pemain +
##              SFX placeholder. Tidak mengurangi sanity.
##   - ATTACK : ambang tinggi dan `guardian_attack_enabled` — mendekati pemain,
##              mengurangi sanity perlahan saat dekat, dan memberi damage
##              berkala saat sangat dekat. Menghilang setelah durasi atau saat
##              recklessness turun di bawah ambang tanda.
##
## D-017: selama dialog aktif (`SignalBus.dialog_started/ended`) pergerakan,
## timer, dan damage dibekukan — pola sama dengan inventory lock Prompt 16c.
##
## Visual (AGENTS.md §2, D-008): varian boleh menyediakan `SpriteFrames` animasi
## 8 arah lewat `data/guardians.json` (`frames`, mis. kuntilanak) -> `$Anim`
## (`AnimatedSprite2D`). Bila tidak ada, dipakai `@export var texture` -> `Sprite2D`,
## atau `ColorRect` + `Label` placeholder bila texture juga kosong. SFX tanda
## opsional (`sign_sfx`).

const BALANCE_PATH: String = "res://data/balance.json"

## Nilai cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_SIGN_THRESHOLD: int = 30
const DEFAULT_ATTACK_THRESHOLD: int = 70
const DEFAULT_SIGN_DURATION: float = 3.0
const DEFAULT_SIGN_COOLDOWN: float = 8.0
const DEFAULT_SIGN_OFFSET: float = 220.0
const DEFAULT_ATTACK_DURATION: float = 8.0
const DEFAULT_ATTACK_COOLDOWN: float = 6.0
const DEFAULT_ATTACK_HIT_RADIUS: float = 70.0
const DEFAULT_ATTACK_INTERVAL: float = 1.5
const DEFAULT_NEAR_RADIUS: float = 180.0
const DEFAULT_NEAR_SANITY_DPS: float = 1.5
const DEFAULT_MOVE_SPEED: float = 70.0
const DEFAULT_ATTACK_DAMAGE: int = 8
## Interval efek kaget (jumpscare) layar penuh, dipakai bila `balance.json`
## tidak menyediakan `guardian.jumpscare_interval` (permintaan user 2026-12-08).
const DEFAULT_JUMPSCARE_INTERVAL: float = 300.0
## Nilai cadangan untuk mode berkeliaran (Level 1, permintaan user 2026-12-08).
const DEFAULT_ROAM_SPEED: float = 60.0
const DEFAULT_ROAM_MIN_DISTANCE: float = 240.0
const DEFAULT_ROAM_MAX_DISTANCE: float = 440.0
const DEFAULT_ROAM_PAUSE: float = 1.5
const DEFAULT_ROAM_REACHED_RADIUS: float = 10.0

## Tekstur final hantu (opsional). Bila diisi, `Sprite2D` dipakai saat serang.
@export var texture: Texture2D:
	set(value):
		texture = value
		_apply_state_visual()

## SFX tanda placeholder (opsional). Bila kosong, hanya log yang dicetak.
@export var sign_sfx: AudioStream

enum State { HIDDEN, SIGN, ATTACK, ROAM }

## Identitas varian (diisi `guardian_spawner` dari `data/guardians.json`).
var variant_id: String = "kuntilanak"
var variant_name: String = ""
var variant_color: Color = Color(0.73, 0.83, 0.9, 0.85)
## Pergerakan & damage khusus varian.
var move_speed: float = DEFAULT_MOVE_SPEED
var attack_damage: int = DEFAULT_ATTACK_DAMAGE
## Flag per level: Level 1 false (hanya tanda), Level 2+ true (bisa menyerang).
var attack_enabled: bool = false
## Mode berkeliaran (Level 1): hantu tampil terus dan berjalan mengelilingi
## pemain tanpa menyerang. Diaktifkan `guardian_spawner.roam_enabled`.
var roam_enabled: bool = false

## Parameter umum dari `data/balance.json` bagian `guardian`.
var sign_threshold: int = DEFAULT_SIGN_THRESHOLD
var attack_threshold: int = DEFAULT_ATTACK_THRESHOLD
var sign_duration: float = DEFAULT_SIGN_DURATION
var sign_cooldown: float = DEFAULT_SIGN_COOLDOWN
var sign_offset: float = DEFAULT_SIGN_OFFSET
var attack_duration: float = DEFAULT_ATTACK_DURATION
var attack_cooldown: float = DEFAULT_ATTACK_COOLDOWN
var attack_hit_radius: float = DEFAULT_ATTACK_HIT_RADIUS
var attack_interval: float = DEFAULT_ATTACK_INTERVAL
var near_radius: float = DEFAULT_NEAR_RADIUS
var near_sanity_dps: float = DEFAULT_NEAR_SANITY_DPS
## Interval efek kaget layar penuh (detik); lihat `guardian.jumpscare_interval`.
var jumpscare_interval: float = DEFAULT_JUMPSCARE_INTERVAL
## Parameter mode berkeliaran (dari `data/balance.json` §`guardian.roam_*`).
var roam_speed: float = DEFAULT_ROAM_SPEED
var roam_min_distance: float = DEFAULT_ROAM_MIN_DISTANCE
var roam_max_distance: float = DEFAULT_ROAM_MAX_DISTANCE
var roam_pause: float = DEFAULT_ROAM_PAUSE
var roam_reached_radius: float = DEFAULT_ROAM_REACHED_RADIUS

var _state: State = State.HIDDEN
var _timer: float = 0.0
var _cooldown: float = 0.0
var _jumpscare_timer: float = 0.0
var _hit_timer: float = 0.0
var _near_accum: float = 0.0
var _dialog_active: bool = false
var _player: Node2D = null
## Mode berkeliaran: target & jeda.
var _roam_target: Vector2 = Vector2.ZERO
var _roam_wait: float = 0.0
## Path `SpriteFrames` animasi 8 arah varian (mis. kuntilanak) dari
## `data/guardians.json`. Kosong = varian memakai placeholder `ColorRect`.
var _frames_path: String = ""
## True bila `$Anim` sudah terisi `SpriteFrames` (varian punya animasi sendiri).
var _has_anim: bool = false

@onready var anim: AnimatedSprite2D = $Anim
@onready var sprite: Sprite2D = $Sprite
@onready var placeholder: Node2D = $Placeholder
@onready var shadow: ColorRect = $Placeholder/Shadow
@onready var body_rect: ColorRect = $Placeholder/Body
@onready var name_label: Label = $Placeholder/NameLabel
@onready var sign_sfx_player: AudioStreamPlayer = $SignSfx


func _ready() -> void:
	_load_balance()
	_jumpscare_timer = jumpscare_interval
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)
	add_to_group(&"enemy_guardian")
	_update_variant_visual()
	_load_anim_frames()
	_apply_state_visual()
	# `_ready` berjalan saat spawner masih memosisikan node; masuk mode
	# berkeliaran ditunda satu idle agar posisi awal sudah benar.
	if roam_enabled:
		_enter_roam.call_deferred()
	print("[Guardian] %s siap (attack_enabled=%s, roam=%s, speed=%.1f, damage=%d)" % [
		variant_id, attack_enabled, roam_enabled, move_speed, attack_damage
	])


## Dipanggil `guardian_spawner` sebelum node masuk tree. Aman dipanggil
## sebelum `_ready` karena hanya mengisi variabel.
func configure(id: String, data: Dictionary, can_attack: bool, roam: bool = false) -> void:
	variant_id = id
	attack_enabled = can_attack
	roam_enabled = roam
	variant_name = String(data.get("name", id))
	variant_color = Color.from_string(String(data.get("color", "")), variant_color)
	move_speed = maxf(1.0, float(data.get("speed", DEFAULT_MOVE_SPEED)))
	attack_damage = maxi(1, int(data.get("damage", DEFAULT_ATTACK_DAMAGE)))
	_frames_path = String(data.get("frames", ""))
	if is_node_ready():
		_update_variant_visual()
		_load_anim_frames()
		_apply_state_visual()


func _process(delta: float) -> void:
	# D-017: dialog aktif membekukan gerak, timer, dan damage.
	if _dialog_active:
		return
	if _cooldown > 0.0:
		_cooldown = maxf(_cooldown - delta, 0.0)
	_update_jumpscare(delta)

	match _state:
		State.HIDDEN:
			_process_hidden()
		State.SIGN:
			_process_sign(delta)
		State.ATTACK:
			_process_attack(delta)
		State.ROAM:
			_process_roam(delta)


# ---------------------------------------------------------------------------
# Fase
# ---------------------------------------------------------------------------

func _process_hidden() -> void:
	if _cooldown > 0.0:
		return
	if GameState.recklessness < sign_threshold:
		# Hybrid Level 3: kembali berkeliaran (tampil terus) saat pemain tenang.
		if roam_enabled:
			_enter_roam()
		return
	if attack_enabled and GameState.recklessness >= attack_threshold:
		_enter_attack()
	else:
		_enter_sign()


func _process_sign(delta: float) -> void:
	if attack_enabled and GameState.recklessness >= attack_threshold:
		_enter_attack()
		return
	if GameState.recklessness < sign_threshold:
		_enter_hidden(sign_cooldown)
		return
	_timer -= delta
	if _timer <= 0.0:
		_enter_hidden(sign_cooldown)


func _process_attack(delta: float) -> void:
	_timer -= delta
	if not attack_enabled or GameState.recklessness < sign_threshold:
		_enter_hidden(attack_cooldown)
		return
	if _timer <= 0.0:
		_enter_hidden(attack_cooldown)
		return

	var player: Node2D = _get_player()
	if player == null:
		return
	var to_player: Vector2 = player.global_position - global_position
	var distance: float = to_player.length()
	if distance > 1.0:
		var speed: float = move_speed * GameState.hallucination_enemy_speed_multiplier()
		global_position += to_player.normalized() * speed * delta

	# Sanity turun pelan saat dekat penjaga hutan (GDD §4.2).
	if distance <= near_radius:
		_near_accum += near_sanity_dps * delta
		while _near_accum >= 1.0:
			_near_accum -= 1.0
			GameState.apply_sanity_damage(1, "guardian_dekat")

	# Damage berkala saat sangat dekat.
	_hit_timer = maxf(_hit_timer - delta, 0.0)
	if distance <= attack_hit_radius and _hit_timer <= 0.0:
		GameState.apply_sanity_damage(attack_damage, "guardian_serang")
		_hit_timer = attack_interval


# ---------------------------------------------------------------------------
# Mode berkeliaran (Level 1) — hantu tampil terus, jalan mengelilingi pemain,
# tanpa menyerang/menguras sanity (permintaan user 2026-12-08).
# ---------------------------------------------------------------------------

func _enter_roam() -> void:
	_state = State.ROAM
	_roam_wait = 0.0
	_apply_state_visual()
	_roam_pick_target()
	print("[Guardian] %s mode berkeliaran (roam)" % variant_id)


func _process_roam(delta: float) -> void:
	# Hybrid Level 3: saat pemain ceroboh, hantu berhenti berkeliaran lalu beralih
	# ke fase tanda/serang (roam + attack dalam satu varian penjaga hutan).
	if attack_enabled and _cooldown <= 0.0:
		if GameState.recklessness >= attack_threshold:
			_enter_attack()
			return
		if GameState.recklessness >= sign_threshold:
			_enter_sign()
			return
	if _roam_wait > 0.0:
		_roam_wait = maxf(_roam_wait - delta, 0.0)
		return
	var to_target: Vector2 = _roam_target - global_position
	var distance: float = to_target.length()
	if distance <= roam_reached_radius:
		_roam_wait = roam_pause
		_roam_pick_target()
		return
	var speed: float = roam_speed * GameState.hallucination_enemy_speed_multiplier()
	global_position += to_target.normalized() * speed * delta


## Memilih titik berkeliaran di sekitar pemain (dalam cincin min..maks). Bila
## pemain belum ada, memakai posisi sekarang.
func _roam_pick_target() -> void:
	var player: Node2D = _get_player()
	var origin: Vector2 = player.global_position if player != null else global_position
	var angle: float = randf() * TAU
	var radius: float = randf_range(roam_min_distance, maxf(roam_min_distance, roam_max_distance))
	_roam_target = origin + Vector2(cos(angle), sin(angle) * 0.6) * radius


func _enter_sign() -> void:
	_state = State.SIGN
	_timer = sign_duration
	_near_accum = 0.0
	_place_near_player()
	_apply_state_visual()
	_play_sign_sfx()
	print("[Guardian] %s fase TANDA (recklessness %d)" % [variant_id, GameState.recklessness])
	SignalBus.guardian_sign_phase.emit()
	SignalBus.guardian_sign.emit(global_position, variant_id)


func _enter_attack() -> void:
	_state = State.ATTACK
	_timer = attack_duration
	_hit_timer = attack_interval
	_near_accum = 0.0
	_apply_state_visual()
	print("[Guardian] %s fase SERANG (recklessness %d)" % [variant_id, GameState.recklessness])
	SignalBus.guardian_attack_phase.emit()


func _enter_hidden(cooldown: float) -> void:
	_state = State.HIDDEN
	_timer = 0.0
	_cooldown = maxf(cooldown, 0.0)
	_apply_state_visual()
	print("[Guardian] %s menghilang (cooldown %.1f dtk)" % [variant_id, _cooldown])


## Menempatkan bayangan tanda di sekitar pemain (tepi layar/dekat pemain).
func _place_near_player() -> void:
	var player: Node2D = _get_player()
	if player == null:
		return
	var angle: float = randf() * TAU
	var offset: Vector2 = Vector2(cos(angle), sin(angle) * 0.5) * sign_offset
	global_position = player.global_position + offset


func _play_sign_sfx() -> void:
	if sign_sfx != null:
		sign_sfx_player.stream = sign_sfx
		sign_sfx_player.play()
	else:
		print("[Guardian] SFX tanda placeholder (audio final menyusul)")


## Efek kaget berkala: memancarkan `guardian_jumpscare` setiap `jumpscare_interval`
## detik selama penjaga hutan ada di level; `ui_hud` menampilkan foto layar penuh.
func _update_jumpscare(delta: float) -> void:
	if jumpscare_interval <= 0.0:
		return
	_jumpscare_timer -= delta
	if _jumpscare_timer > 0.0:
		return
	_jumpscare_timer = jumpscare_interval
	SignalBus.guardian_jumpscare.emit()
	print("[Guardian] jumpscare (interval %.0f dtk)" % jumpscare_interval)


# ---------------------------------------------------------------------------
# Dialog freeze (D-017)
# ---------------------------------------------------------------------------

func _on_dialog_started() -> void:
	_dialog_active = true


func _on_dialog_ended() -> void:
	_dialog_active = false


# ---------------------------------------------------------------------------
# Bantuan pemain & visual
# ---------------------------------------------------------------------------

func _get_player() -> Node2D:
	if is_instance_valid(_player):
		return _player
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	_player = scene.find_child("Player", true, false) as Node2D
	return _player


func _update_variant_visual() -> void:
	if not is_node_ready():
		return
	body_rect.color = variant_color
	name_label.text = variant_name if variant_name != "" else variant_id


func _apply_state_visual() -> void:
	if not is_node_ready():
		return
	# Fase TANDA & mode berkeliaran menampilkan wujud hantu (bukan hanya
	# bayangan) agar pesan "hantu muncul" terbaca.
	var showing: bool = _state == State.ATTACK or _state == State.SIGN or _state == State.ROAM
	# Varian dengan animasi 8 arah (mis. kuntilanak) memakai `AnimatedSprite2D`;
	# varian lain memakai `Sprite2D` (texture manual) atau `ColorRect` placeholder.
	if _has_anim:
		anim.visible = showing
		if showing and not anim.is_playing():
			anim.play()
		sprite.visible = false
		body_rect.visible = false
		name_label.visible = showing
		shadow.visible = _state == State.SIGN
		return
	sprite.texture = texture
	sprite.visible = showing and texture != null
	body_rect.visible = showing and texture == null
	name_label.visible = showing
	shadow.visible = _state == State.SIGN


## Memuat `SpriteFrames` animasi varian (bila `data/guardians.json` menyediakan
## `frames`). Bila kosong/gagal, varian tetap memakai placeholder.
func _load_anim_frames() -> void:
	_has_anim = false
	if _frames_path == "":
		return
	if not ResourceLoader.exists(_frames_path):
		push_warning("[Guardian] frames '%s' tidak ditemukan" % _frames_path)
		return
	var frames: SpriteFrames = load(_frames_path) as SpriteFrames
	if frames == null:
		push_warning("[Guardian] gagal memuat frames '%s'" % _frames_path)
		return
	anim.sprite_frames = frames
	_has_anim = true
	if frames.has_animation(&"idle_down"):
		anim.animation = &"idle_down"
	anim.play()


func _load_balance() -> void:
	sign_threshold = DEFAULT_SIGN_THRESHOLD
	attack_threshold = DEFAULT_ATTACK_THRESHOLD
	sign_duration = DEFAULT_SIGN_DURATION
	sign_cooldown = DEFAULT_SIGN_COOLDOWN
	sign_offset = DEFAULT_SIGN_OFFSET
	attack_duration = DEFAULT_ATTACK_DURATION
	attack_cooldown = DEFAULT_ATTACK_COOLDOWN
	attack_hit_radius = DEFAULT_ATTACK_HIT_RADIUS
	attack_interval = DEFAULT_ATTACK_INTERVAL
	near_radius = DEFAULT_NEAR_RADIUS
	near_sanity_dps = DEFAULT_NEAR_SANITY_DPS
	jumpscare_interval = DEFAULT_JUMPSCARE_INTERVAL
	roam_speed = DEFAULT_ROAM_SPEED
	roam_min_distance = DEFAULT_ROAM_MIN_DISTANCE
	roam_max_distance = DEFAULT_ROAM_MAX_DISTANCE
	roam_pause = DEFAULT_ROAM_PAUSE
	roam_reached_radius = DEFAULT_ROAM_REACHED_RADIUS
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[Guardian] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("guardian"):
		push_warning("[Guardian] bagian 'guardian' tidak ada di %s" % BALANCE_PATH)
		return
	var data: Dictionary = parsed["guardian"]
	if data.has("sign_threshold"):
		sign_threshold = int(data["sign_threshold"])
	if data.has("attack_threshold"):
		attack_threshold = int(data["attack_threshold"])
	if data.has("sign_duration"):
		sign_duration = maxf(0.1, float(data["sign_duration"]))
	if data.has("sign_cooldown"):
		sign_cooldown = maxf(0.0, float(data["sign_cooldown"]))
	if data.has("sign_offset"):
		sign_offset = maxf(0.0, float(data["sign_offset"]))
	if data.has("attack_duration"):
		attack_duration = maxf(0.1, float(data["attack_duration"]))
	if data.has("attack_cooldown"):
		attack_cooldown = maxf(0.0, float(data["attack_cooldown"]))
	if data.has("attack_hit_radius"):
		attack_hit_radius = maxf(0.0, float(data["attack_hit_radius"]))
	if data.has("attack_interval"):
		attack_interval = maxf(0.1, float(data["attack_interval"]))
	if data.has("near_radius"):
		near_radius = maxf(0.0, float(data["near_radius"]))
	if data.has("near_sanity_dps"):
		near_sanity_dps = maxf(0.0, float(data["near_sanity_dps"]))
	if data.has("jumpscare_interval"):
		jumpscare_interval = maxf(10.0, float(data["jumpscare_interval"]))
	if data.has("roam_speed"):
		roam_speed = maxf(1.0, float(data["roam_speed"]))
	if data.has("roam_min_distance"):
		roam_min_distance = maxf(0.0, float(data["roam_min_distance"]))
	if data.has("roam_max_distance"):
		roam_max_distance = maxf(roam_min_distance, float(data["roam_max_distance"]))
	if data.has("roam_pause"):
		roam_pause = maxf(0.0, float(data["roam_pause"]))
	if data.has("roam_reached_radius"):
		roam_reached_radius = maxf(1.0, float(data["roam_reached_radius"]))

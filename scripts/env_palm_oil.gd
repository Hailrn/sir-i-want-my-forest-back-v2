extends Interactable
## env_palm_oil — sawit ilegal yang dicabut pemain (Sprint 2, Prompt 06; GDD §4.2).
##
## Interaksi berdurasi (warisan `Interactable.hold_duration`, diisi dari
## `data/balance.json` bagian `harvest`). Saat selesai (`interact()` dipanggil
## `InteractionArea` setelah tahanan cukup):
##   1. sawit dihapus,
##   2. `SpawnScene` tanah (env_soil_patch.tscn) dibuat di posisi yang sama,
##   3. `SignalBus.noise_emitted(position, radius)` dipancarkan.
##
## Progress bar kecil di atas objek hanya untuk umpan balik visual: diisi saat
## pemain menahan aksi `interact` sementara objek ini menjadi target interaksi
## terdekat. Logika pemicu tetap milik `InteractionArea` (tidak diubah).

const BALANCE_PATH: String = "res://data/balance.json"

## Nilai cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_HOLD_DURATION: float = 1.5
const DEFAULT_NOISE_RADIUS: float = 140.0

## Scene tanah yang muncul setelah sawit dicabut (scenes/environment/env_soil_patch.tscn).
@export var soil_patch_scene: PackedScene

## Jangkauan suara cabut (px); dibaca dari `data/balance.json`.
var noise_radius: float = DEFAULT_NOISE_RADIUS

## SFX cabut sawit. Diputar **lokal** oleh objek ini, bukan lewat `audio_cue`:
## `SignalBus.noise_emitted` juga dipancarkan saat pemain melangkah (Prompt 33),
## jadi cue global akan keliru membunyikan cabut tiap langkah (DECISIONS AS-135).
@export var pull_sfx: AudioStream
## Bus audio untuk `pull_sfx`.
@export var pull_sfx_bus: StringName = &"SFX"
## Titik mulai (detik) di dalam `pull_sfx`. Berkas `Chopping Tree` berisi
## **deretan** tebasan; 0.5 dtk melewati keheningan awal ke tebasan pertama.
@export var pull_sfx_start: float = 0.5
## Lama putar (detik) `pull_sfx` dihitung dari `pull_sfx_start`. 0 = putar utuh.
## Dipakai agar suara cabut tidak "bablas" sampai beberapa tebasan.
@export var pull_sfx_duration: float = 0.5

## Warna partikel placeholder saat sawit tercabut (Prompt 19).
const PARTICLE_COLOR: Color = Color(0.55, 0.4, 0.22, 1.0)
## Lama partikel hidup (detik) — angka visual, bukan balancing gameplay.
const PARTICLE_LIFETIME: float = 0.5

var _dialog_active: bool = false
var _hold_display: float = 0.0
var _interaction_area: Area2D = null
## Petunjuk "tahan [E]" hanya dipancarkan sekali saat sawit ini pertama menjadi
## target interaksi (Prompt 19; tanpa polling tambahan).
var _hint_sent: bool = false

@onready var progress_bar: ProgressBar = $ProgressBar


func _ready() -> void:
	_load_balance()
	progress_bar.max_value = hold_duration
	progress_bar.value = 0.0
	progress_bar.visible = false
	SignalBus.dialog_started.connect(_on_dialog_changed.bind(true))
	SignalBus.dialog_ended.connect(_on_dialog_changed.bind(false))
	_apply_persisted.call_deferred()


func _process(delta: float) -> void:
	var active: bool = enabled and _is_current_target() and Input.is_action_pressed("interact")
	if active:
		_hold_display = minf(_hold_display + delta, hold_duration)
	else:
		_hold_display = 0.0
	progress_bar.value = _hold_display
	progress_bar.visible = _hold_display > 0.0
	if not _hint_sent and enabled and _is_current_target():
		_hint_sent = true
		SignalBus.tutorial_event.emit("hold_interact")


func interact(player: Node) -> void:
	if not enabled:
		return
	enabled = false
	interacted.emit(player)
	print("[PalmOil] cabut sawit di %s; noise radius %.1f" % [global_position, noise_radius])
	GameState.set_world_state(GameState.current_scene_path(), GameState.persist_id(self), {
		"type": "palm",
		"mode": "removed",
	})
	SignalBus.noise_emitted.emit(global_position, noise_radius)
	_play_pull_sfx()
	_spawn_particles()
	_spawn_soil_patch()
	queue_free()


## Memutar SFX cabut pada node induk agar tetap berbunyi walau sawit ini
## di-`queue_free`. Hanya satu tebasan yang diputar (`pull_sfx_start` +
## `pull_sfx_duration`) agar berkas deretan tebasan tidak berbunyi sampai habis.
## No-op bila `pull_sfx` kosong (kebijakan placeholder).
func _play_pull_sfx() -> void:
	if pull_sfx == null:
		return
	var parent: Node = get_parent()
	if parent == null:
		return
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.name = "PullSfx"
	player.bus = pull_sfx_bus
	player.stream = pull_sfx
	parent.add_child(player)
	player.play(maxf(pull_sfx_start, 0.0))
	if pull_sfx_duration > 0.0:
		var timer: SceneTreeTimer = get_tree().create_timer(pull_sfx_duration)
		timer.timeout.connect(func() -> void:
			if is_instance_valid(player):
				player.stop()
				player.queue_free())
	player.finished.connect(player.queue_free)


## True bila `InteractionArea` pemain memilih objek ini sebagai target terdekat.
func _is_current_target() -> bool:
	if _interaction_area == null or not is_instance_valid(_interaction_area):
		_interaction_area = _find_interaction_area()
	return _interaction_area != null and _interaction_area.get("current_target") == self


## Mencari `InteractionArea` milik Player (mengikuti pola SceneManager:
## node bernama "Player" di scene aktif).
func _find_interaction_area() -> Area2D:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	var player: Node = scene.find_child("Player", true, false)
	if player == null:
		return null
	return player.get_node_or_null("InteractionArea") as Area2D


## Partikel placeholder saat sawit tercabut (Prompt 19; tanpa shader).
func _spawn_particles() -> void:
	if _dialog_active:
		return
	var parent: Node = get_parent()
	if parent == null:
		return
	var particles := CPUParticles2D.new()
	particles.name = "PullParticles"
	particles.one_shot = true
	particles.emitting = false
	particles.amount = 12
	particles.lifetime = PARTICLE_LIFETIME
	particles.explosiveness = 0.9
	particles.direction = Vector2(0, -1)
	particles.spread = 70.0
	particles.gravity = Vector2(0, 260)
	particles.initial_velocity_min = 40.0
	particles.initial_velocity_max = 110.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.0
	particles.color = PARTICLE_COLOR
	parent.add_child(particles)
	particles.global_position = global_position
	particles.emitting = true
	particles.finished.connect(particles.queue_free)


func _on_dialog_changed(active: bool) -> void:
	_dialog_active = active


func _spawn_soil_patch() -> void:
	if soil_patch_scene == null:
		push_warning("[PalmOil] soil_patch_scene belum diisi pada %s" % name)
		return
	var soil: Node2D = soil_patch_scene.instantiate() as Node2D
	if soil == null:
		return
	# Tanah mewarisi id sawit agar status "ditanam" tetap tercatat pada objek asal
	# (dipakai saat memuat save).
	soil.set_meta("persist_id", GameState.persist_id(self))
	get_parent().add_child(soil)
	soil.global_position = global_position


## Menerapkan state tersimpan (save/load): sawit yang sudah dicabut/ditanam
## langsung diganti tanah (tanah menuntaskan sendiri bila statusnya "planted").
func _apply_persisted() -> void:
	if not is_inside_tree():
		return
	var state: Dictionary = GameState.get_world_state(
		GameState.current_scene_path(), GameState.persist_id(self)
	)
	var mode: String = String(state.get("mode", "present"))
	if mode == "removed" or mode == "planted":
		_spawn_soil_patch()
		queue_free()


func _load_balance() -> void:
	hold_duration = DEFAULT_HOLD_DURATION
	noise_radius = DEFAULT_NOISE_RADIUS
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[PalmOil] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("harvest"):
		push_warning("[PalmOil] bagian 'harvest' tidak ada di %s" % BALANCE_PATH)
		return
	var harvest: Dictionary = parsed["harvest"]
	if harvest.has("palm_hold_duration"):
		hold_duration = float(harvest["palm_hold_duration"])
	if harvest.has("palm_noise_radius"):
		noise_radius = float(harvest["palm_noise_radius"])

extends Interactable
## env_soil_patch — petak tanah bekas sawit (Sprint 2, Prompt 06; GDD §4.2).
##
## Menanam pohon asli di sini:
##   1. memakai satu bibit dari inventory GLoot (`GameState.consume_seed()`),
##   2. menaikkan `GameState.forest_health` sebesar nilai dari
##      `data/balance.json` bagian `harvest.plant_forest_health`,
##   3. mengganti diri dengan bibit/pohon muda (env_tree_sapling.tscn).
## Bila tidak ada bibit, interaksi ditolak dan sebuah pesan ditampilkan di atas
## petak (teks placeholder; isi final menyusul dari Game Research).

const BALANCE_PATH: String = "res://data/balance.json"

## Nilai cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_FOREST_HEALTH_GAIN: int = 10
## Lama pesan penolakan tampil (detik).
const MESSAGE_DURATION: float = 1.5
## Warna partikel & teks placeholder saat menanam (Prompt 19).
const PARTICLE_COLOR: Color = Color(0.45, 0.85, 0.4, 1.0)
const FLOAT_TEXT_COLOR: Color = Color(0.6, 0.95, 0.5, 1.0)
const PARTICLE_LIFETIME: float = 0.5

## Scene bibit/pohon muda yang muncul setelah menanam (scenes/environment/env_tree_sapling.tscn).
@export var sapling_scene: PackedScene

## Tambahan Forest Health per pohon; dibaca dari `data/balance.json`.
var forest_health_gain: int = DEFAULT_FOREST_HEALTH_GAIN

var _message_label: Label = null
var _dialog_active: bool = false


func _ready() -> void:
	_load_balance()
	_message_label = get_node_or_null("MessageLabel") as Label
	if _message_label != null:
		_message_label.visible = false
	SignalBus.dialog_started.connect(_on_dialog_changed.bind(true))
	SignalBus.dialog_ended.connect(_on_dialog_changed.bind(false))
	_apply_persisted.call_deferred()


func interact(player: Node) -> void:
	if not enabled:
		return
	if not GameState.consume_seed():
		_show_message("[PLACEHOLDER — Game Research] Tidak ada bibit")
		return
	enabled = false
	interacted.emit(player)
	GameState.add_forest_health(forest_health_gain)
	print("[SoilPatch] tanam pohon di %s (+%d Forest Health)" % [global_position, forest_health_gain])
	GameState.set_world_state(GameState.current_scene_path(), GameState.persist_id(self), {
		"type": "palm",
		"mode": "planted",
	})
	_spawn_particles()
	_spawn_float_text("+%d Hutan" % forest_health_gain)
	_spawn_sapling()
	queue_free()


func _show_message(text: String) -> void:
	print("[SoilPatch] tolak tanam: %s" % text)
	if _message_label == null:
		return
	_message_label.text = text
	_message_label.visible = true
	await get_tree().create_timer(MESSAGE_DURATION).timeout
	if is_instance_valid(_message_label):
		_message_label.visible = false


## Partikel placeholder & teks melayang saat menanam (Prompt 19; tanpa shader).
func _spawn_particles() -> void:
	if _dialog_active:
		return
	var parent: Node = get_parent()
	if parent == null:
		return
	var particles := CPUParticles2D.new()
	particles.name = "PlantParticles"
	particles.one_shot = true
	particles.emitting = false
	particles.amount = 12
	particles.lifetime = PARTICLE_LIFETIME
	particles.explosiveness = 0.85
	particles.direction = Vector2(0, -1)
	particles.spread = 60.0
	particles.gravity = Vector2(0, 220)
	particles.initial_velocity_min = 30.0
	particles.initial_velocity_max = 90.0
	particles.scale_amount_min = 1.8
	particles.scale_amount_max = 3.6
	particles.color = PARTICLE_COLOR
	parent.add_child(particles)
	particles.global_position = global_position
	particles.emitting = true
	particles.finished.connect(particles.queue_free)


func _spawn_float_text(text: String) -> void:
	if _dialog_active:
		return
	var parent: Node = get_parent()
	if parent == null:
		return
	var label := Label.new()
	label.name = "ForestHealthFloat"
	label.text = text
	label.z_index = 20
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", FLOAT_TEXT_COLOR)
	parent.add_child(label)
	label.global_position = global_position + Vector2(-40, -70)
	var start: Vector2 = label.global_position
	var tween: Tween = label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "global_position", start + Vector2(0, -50), 1.2)
	tween.tween_property(label, "modulate:a", 0.0, 1.2)
	tween.chain().tween_callback(label.queue_free)


func _on_dialog_changed(active: bool) -> void:
	_dialog_active = active


func _spawn_sapling(restored: bool = false) -> void:
	if sapling_scene == null:
		push_warning("[SoilPatch] sapling_scene belum diisi pada %s" % name)
		return
	var sapling: Node2D = sapling_scene.instantiate() as Node2D
	if sapling == null:
		return
	# Pohon hasil pemulihan save ditandai agar tidak menambah progres objektif /
	# statistik lagi (sudah ikut tersimpan di progres level).
	if restored:
		sapling.set_meta("restored_from_save", true)
	get_parent().add_child(sapling)
	sapling.global_position = global_position


## Menerapkan state tersimpan (save/load): petak yang sudah ditanam langsung
## menjadi pohon muda tanpa memakai bibit / menambah Forest Health lagi.
func _apply_persisted() -> void:
	if not is_inside_tree():
		return
	var state: Dictionary = GameState.get_world_state(
		GameState.current_scene_path(), GameState.persist_id(self)
	)
	if String(state.get("mode", "present")) == "planted":
		_spawn_sapling(true)
		queue_free()


func _load_balance() -> void:
	forest_health_gain = DEFAULT_FOREST_HEALTH_GAIN
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[SoilPatch] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("harvest"):
		push_warning("[SoilPatch] bagian 'harvest' tidak ada di %s" % BALANCE_PATH)
		return
	var harvest: Dictionary = parsed["harvest"]
	if harvest.has("plant_forest_health"):
		forest_health_gain = int(harvest["plant_forest_health"])

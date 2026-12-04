extends Node
## forest_recovery — Forest Health memengaruhi dunia level aktif (Prompt 21).
##
## Mendengarkan `SignalBus.forest_health_changed`. Pada ambang tertentu
## (`forest_recovery.thresholds`, default 25/50/75) tanah/vegetasi level diberi
## tint hijau dan partikel ambient (`CPUParticles2D`) dinyalakan. Node ini
## ditambahkan langsung di `lvl_3.tscn` dan dibuat `level_objectives` untuk
## Level 1/2. Tidak mengubah aset final (placeholder kontrol bawaan).

const BALANCE_PATH: String = "res://data/balance.json"
const DEFAULT_THRESHOLDS: Array[int] = [25, 50, 75]
const DEFAULT_PARTICLE_AMOUNT: int = 16
## Nama node visual yang dianggap tanah/vegetasi (cocok untuk L1–L3).
const GROUND_NAMES: Array[String] = [
	"Background", "Ground", "ArenaFloor", "PathMain", "PathTruck",
	"Grass", "Soil", "Canopy",
]
const TINT_BROWN: Color = Color(1.0, 0.92, 0.85)
const TINT_GREEN: Color = Color(0.8, 1.0, 0.82)

var thresholds: Array = DEFAULT_THRESHOLDS.duplicate()
var particle_amount: int = DEFAULT_PARTICLE_AMOUNT
var tier: int = 0

var _targets: Array[Node] = []
var _particles: CPUParticles2D = null


func _ready() -> void:
	add_to_group(&"forest_recovery")
	_load_balance()
	SignalBus.forest_health_changed.connect(_on_health_changed)
	_setup.call_deferred()


func _setup() -> void:
	_collect_targets()
	_create_particles()
	apply_health(GameState.forest_health)


## Menerapkan ambang sesuai nilai Forest Health (0–100). Publik untuk probe.
func apply_health(value: int) -> void:
	var new_tier: int = 0
	for threshold: Variant in thresholds:
		if value >= int(threshold):
			new_tier += 1
	tier = new_tier
	if _targets.is_empty():
		_collect_targets()
	_apply_tint()
	_apply_particles()


func _on_health_changed(value: int) -> void:
	apply_health(value)


func _apply_tint() -> void:
	var steps: float = maxf(1.0, float(thresholds.size()))
	var t: float = float(tier) / steps
	var tint: Color = TINT_BROWN.lerp(TINT_GREEN, t)
	for node: Node in _targets:
		if is_instance_valid(node):
			(node as CanvasItem).self_modulate = tint


func _apply_particles() -> void:
	if _particles == null:
		return
	_particles.emitting = tier > 0
	_particles.amount = maxi(1, particle_amount * tier)


func _collect_targets() -> void:
	_targets.clear()
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	_collect_recursive(scene)


func _collect_recursive(node: Node) -> void:
	if node is TileMapLayer:
		_targets.append(node)
	elif node is CanvasItem and GROUND_NAMES.has(String(node.name)):
		_targets.append(node)
	for child: Node in node.get_children():
		_collect_recursive(child)


func _create_particles() -> void:
	if _particles != null:
		return
	_particles = CPUParticles2D.new()
	_particles.name = "RecoveryParticles"
	_particles.emitting = false
	_particles.amount = maxi(1, particle_amount)
	_particles.lifetime = 4.0
	_particles.preprocess = 1.0
	_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_particles.emission_rect_extents = Vector2(420, 320)
	_particles.direction = Vector2(0, -1)
	_particles.spread = 35.0
	_particles.gravity = Vector2(0, -8)
	_particles.initial_velocity_min = 4.0
	_particles.initial_velocity_max = 14.0
	_particles.color = Color(0.7, 1.0, 0.6, 0.7)
	_particles.scale_amount_min = 1.0
	_particles.scale_amount_max = 2.0
	add_child(_particles)


func _load_balance() -> void:
	thresholds = DEFAULT_THRESHOLDS.duplicate()
	particle_amount = DEFAULT_PARTICLE_AMOUNT
	if not FileAccess.file_exists(BALANCE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary):
		return
	var section: Variant = parsed.get("forest_recovery")
	if not (section is Dictionary):
		return
	if section.get("thresholds") is Array:
		thresholds = (section["thresholds"] as Array).duplicate()
	if section.has("particle_amount"):
		particle_amount = maxi(1, int(section["particle_amount"]))
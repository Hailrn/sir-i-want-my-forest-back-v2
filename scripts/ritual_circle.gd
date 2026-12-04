extends Area2D
## ritual_circle — lingkaran hantu di sekitar altar setelah ritual selesai
## (Sprint 3, Prompt 21 bagian B; GDD §3 poin 5, §4.3).
##
## Dibuat oleh `scripts/boss_ghost_effects.gd` saat `SignalBus.ritual_completed`.
## Keberanian boss hanya turun bila boss berada **di dalam** lingkaran ini
## (`boss.ghost_drain_per_sec`); pemain harus menggiring boss ke sini sambil
## menghindari pilar/telegraf. Visual = cincin + bidang transparan (bentuk,
## bukan hanya warna; AGENTS.md §2 placeholder).

## Radius lingkaran (px). Diisi dari `boss.ritual_circle_radius`.
@export var radius: float = 150.0
@export var ring_color: Color = Color(0.75, 0.9, 1.0, 0.9)
@export var fill_color: Color = Color(0.5, 0.75, 1.0, 0.12)
@export var pulse_speed: float = 0.35

var _ring: Line2D = null
var _fill: Polygon2D = null
var _shape: CollisionShape2D = null
var _time: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	monitoring = false
	_build()


## Mengubah radius lalu membangun ulang visual.
func configure(new_radius: float) -> void:
	radius = maxf(new_radius, 1.0)
	if is_node_ready():
		_build()


## True bila titik global berada di dalam lingkaran (dipakai boss_ghost_effects).
func contains_point(world_point: Vector2) -> bool:
	return global_position.distance_to(world_point) <= radius


func _process(delta: float) -> void:
	_time += delta
	var pulse: float = 0.75 + 0.25 * sin(_time * TAU * pulse_speed)
	if _ring != null:
		_ring.modulate.a = pulse
	if _fill != null:
		_fill.modulate.a = pulse


func _build() -> void:
	if _ring != null:
		_ring.queue_free()
	if _fill != null:
		_fill.queue_free()
	if _shape != null:
		_shape.queue_free()
	var points: PackedVector2Array = PackedVector2Array()
	var segments: int = 48
	for i: int in range(segments):
		var angle: float = TAU * float(i) / float(segments)
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	_fill = Polygon2D.new()
	_fill.name = "Fill"
	_fill.polygon = points
	_fill.color = fill_color
	_fill.z_index = -1
	add_child(_fill)
	_ring = Line2D.new()
	_ring.name = "Ring"
	_ring.width = 4.0
	_ring.default_color = ring_color
	_ring.z_index = 1
	var ring_points: PackedVector2Array = points.duplicate()
	ring_points.append(points[0])
	_ring.points = ring_points
	add_child(_ring)
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = radius
	_shape = CollisionShape2D.new()
	_shape.name = "Shape"
	_shape.shape = circle
	add_child(_shape)
extends StaticBody2D
## env_campfire — api unggun desa (nyala + cahaya berkedip halus).
##
## Dekorasi fungsional: `PointLight2D` hangat berkedip agar malam terasa hidup
## (D-024). Belum ada interaksi (mis. memulihkan sanity) — menyusul bila diminta.
## Origin node = titik dasar api (kaki batu).

## Warna cahaya api.
@export var light_color: Color = Color(1.0, 0.72, 0.36)
## Energi dasar cahaya.
@export var base_energy: float = 1.1
## Besaran kedip (0 = tanpa kedip).
@export_range(0.0, 1.0, 0.01) var flicker_amount: float = 0.18
## Kecepatan kedip.
@export_range(0.0, 20.0, 0.1) var flicker_speed: float = 8.0
## Posisi cahaya relatif origin (setinggi nyala).
@export var light_offset: Vector2 = Vector2(0, -44)

@onready var _light: PointLight2D = $Light

var _time: float = 0.0


func _ready() -> void:
	if _light != null:
		_light.color = light_color
		_light.position = light_offset


func _process(delta: float) -> void:
	if _light == null:
		return
	_time += delta
	var wobble: float = sin(_time * flicker_speed) * 0.5 + sin(_time * flicker_speed * 2.37) * 0.5
	_light.energy = maxf(0.0, base_energy * (1.0 + wobble * flicker_amount))

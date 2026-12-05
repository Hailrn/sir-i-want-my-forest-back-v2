extends StaticBody2D
## env_lamp — lampu jalan desa (menyala saat malam).
##
## `PointLight2D` di kepala lampu; menyala pada fase MALAM dan mati pada SIANG,
## mengikuti `SignalBus.phase_changed` (pola `env_darkness.gd`). Origin node =
## dasar tiang.

## Warna cahaya lampu.
@export var light_color: Color = Color(1.0, 0.86, 0.55)
## Energi saat malam.
@export var night_energy: float = 1.0
## Energi saat siang (0 = mati).
@export var day_energy: float = 0.0
## Posisi cahaya relatif origin (di kepala lampu).
@export var light_offset: Vector2 = Vector2(0, -236)

@onready var _light: PointLight2D = $Light


func _ready() -> void:
	if _light != null:
		_light.color = light_color
		_light.position = light_offset
	SignalBus.phase_changed.connect(_on_phase_changed)
	_apply_phase(GameState.phase)


func _on_phase_changed(phase: int) -> void:
	_apply_phase(phase)


func _apply_phase(phase: int) -> void:
	if _light == null:
		return
	_light.energy = night_energy if phase == GameState.Phase.MALAM else day_energy

extends CanvasLayer
## ui_forest_health_bar — HUD Forest Health (Sprint 2, Prompt 06).
##
## Menampilkan `GameState.forest_health` (0–100) sebagai progress bar. Nilai
## maksimum diambil dari konstanta `GameState.FOREST_HEALTH_MAX` agar tidak ada
## angka yang di-hardcode di sini. Bar diperbarui saat `SignalBus.forest_health_changed`
## terpancar dan disinkronkan sekali saat `_ready()`.

@onready var bar: TextureProgressBar = $Panel/Bar
@onready var value_label: Label = $Panel/Value


func _ready() -> void:
	bar.max_value = GameState.FOREST_HEALTH_MAX
	SignalBus.forest_health_changed.connect(_on_forest_health_changed)
	_refresh(GameState.forest_health)


func _on_forest_health_changed(value: int) -> void:
	_refresh(value)


func _refresh(value: int) -> void:
	bar.value = value
	value_label.text = "Forest Health: %d / %d" % [value, GameState.FOREST_HEALTH_MAX]

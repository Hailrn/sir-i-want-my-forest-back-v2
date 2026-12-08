extends Interactable
## env_camera_spot — titik pasang kamera pengintai (Prompt 18, Bagian B6).
##
## Sebelumnya `env_camera_spot.tscn` memakai `interactable.gd` langsung sehingga
## memasang kamera tidak memberi umpan balik apa pun dan bisa diulang. Skrip ini
## menambahkan:
##   - perubahan visual setelah dipakai (warna + label "Terpasang"),
##   - toast placeholder singkat,
##   - pencatatan `GameState.run_stats.cameras_placed`,
##   - penguncian objek agar tidak bisa dipakai dua kali.
##
## Fitur rekaman kamera pengintai (GDD §6 Should) tetap **dipotong** (AS-038).

## Kunci `GameState.run_stats` yang dinaikkan skrip ini.
const RUN_STATS_KEY: String = "cameras_placed"
## Lama toast ditampilkan (detik).
@export var toast_duration: float = 2.0
## Warna `Body` setelah kamera terpasang.
@export var installed_color: Color = Color(0.192157, 0.545098, 0.352941, 1)

## True setelah kamera dipasang; mencegah pemakaian ulang.
var _installed: bool = false
var _toast_timer: float = 0.0

@onready var body: ColorRect = get_node_or_null("Body") as ColorRect
@onready var sprite: Sprite2D = get_node_or_null("Sprite") as Sprite2D
@onready var name_label: Label = get_node_or_null("Label") as Label
@onready var toast_label: Label = get_node_or_null("Toast") as Label


func _ready() -> void:
	add_to_group(&"camera_spots")
	if toast_label != null:
		toast_label.visible = false
	_apply_persisted.call_deferred()


## True bila kamera di titik ini sudah dipasang (dipakai monitor tablet).
func is_installed() -> bool:
	return _installed


## Posisi pandang kamera untuk umpan monitor tablet (sedikit ke atas dari tiang).
func get_view_position() -> Vector2:
	return global_position + Vector2(0.0, -120.0)


func _process(delta: float) -> void:
	if _toast_timer <= 0.0:
		return
	_toast_timer -= delta
	if _toast_timer <= 0.0 and toast_label != null:
		toast_label.visible = false


## Memasang kamera satu kali. Umpan balik: visual berubah, toast tampil,
## `run_stats.cameras_placed` bertambah.
func interact(player: Node) -> void:
	if not enabled or _installed:
		return
	_set_installed_visual()
	if toast_label != null:
		toast_label.text = "Kamera terpasang"
		toast_label.visible = true
		_toast_timer = toast_duration
	var stats: Dictionary = GameState.run_stats
	stats[RUN_STATS_KEY] = int(stats.get(RUN_STATS_KEY, 0)) + 1
	GameState.run_stats = stats
	GameState.set_world_state(GameState.current_scene_path(), GameState.persist_id(self), {
		"type": "camera",
		"installed": true,
	})
	print("[CameraSpot] %s dipasang -> run_stats.%s=%d" % [name, RUN_STATS_KEY, int(stats[RUN_STATS_KEY])])
	interacted.emit(player)


## Mengubah visual & mengunci objek setelah terpasang (tanpa statistik/toast).
func _set_installed_visual() -> void:
	_installed = true
	enabled = false
	prompt_text = "Kamera sudah terpasang"
	if body != null:
		body.color = installed_color
	if sprite != null:
		sprite.modulate = installed_color
	if name_label != null:
		name_label.text = "Terpasang"
		name_label.visible = true


## Menerapkan state tersimpan (save/load): kamera yang sudah terpasang tetap
## terpasang, tanpa menambah statistik lagi.
func _apply_persisted() -> void:
	if not is_inside_tree():
		return
	var state: Dictionary = GameState.get_world_state(
		GameState.current_scene_path(), GameState.persist_id(self)
	)
	if bool(state.get("installed", false)):
		_set_installed_visual()
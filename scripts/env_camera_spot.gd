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
@onready var name_label: Label = get_node_or_null("Label") as Label
@onready var toast_label: Label = get_node_or_null("Toast") as Label


func _ready() -> void:
	if toast_label != null:
		toast_label.visible = false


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
	_installed = true
	# Kunci objek agar sistem interaksi mengabaikannya setelah dipasang.
	enabled = false
	prompt_text = "[PLACEHOLDER — Game Research] Kamera sudah terpasang"
	if body != null:
		body.color = installed_color
	if name_label != null:
		name_label.text = "[PLACEHOLDER — Game Research] Terpasang"
	if toast_label != null:
		toast_label.text = "[PLACEHOLDER — Game Research] Kamera terpasang"
		toast_label.visible = true
		_toast_timer = toast_duration
	var stats: Dictionary = GameState.run_stats
	stats[RUN_STATS_KEY] = int(stats.get(RUN_STATS_KEY, 0)) + 1
	GameState.run_stats = stats
	print("[CameraSpot] %s dipasang -> run_stats.%s=%d" % [name, RUN_STATS_KEY, int(stats[RUN_STATS_KEY])])
	interacted.emit(player)
extends Interactable
## env_camera_spot — titik pasang kamera pengintai (Prompt 18, Bagian B6;
## item terbatas + tiang listrik: permintaan user 2026-12-09).
##
## Titik ini menempel pada tiang listrik (`env_camera_pole.tscn`). Sejak
## permintaan 2026-12-09, memasang kamera **memakan satu item `kamera`** dari
## inventory (jumlah item = jumlah tugas level, diatur `level_objectives`).
## Pemain bebas memilih tiang mana yang dipakai; titik yang tidak dipakai
## dibiarkan kosong.
##
## Perilaku:
##   - `prompt_text` dinamis: "Pasang kamera" bila punya item, "Butuh kamera"
##     bila tidak.
##   - interaksi tanpa item -> toast singkat, tidak terpasang.
##   - interaksi dengan item -> konsumsi 1 kamera, visual berubah + label
##     "Terpasang", toast, `GameState.run_stats.cameras_placed` naik, dan
##     objek mengunci diri (sekali pakai).
##
## Fitur rekaman kamera pengintai (GDD §6 Should) tetap **dipotong** (AS-038);
## umpan langsung dipakai tablet (`ui_camera_monitor.gd`).

## Kunci `GameState.run_stats` yang dinaikkan skrip ini.
const RUN_STATS_KEY: String = "cameras_placed"
## Lama toast ditampilkan (detik).
@export var toast_duration: float = 2.0
## Warna `Body` setelah kamera terpasang.
@export var installed_color: Color = Color(0.192157, 0.545098, 0.352941, 1)

## True setelah kamera dipasang; mencegah pemakaian ulang.
var _installed: bool = false
var _toast_timer: float = 0.0
var _last_prompt: String = ""

@onready var body: ColorRect = get_node_or_null("Body") as ColorRect
@onready var sprite: Sprite2D = get_node_or_null("Sprite") as Sprite2D
@onready var name_label: Label = get_node_or_null("Label") as Label
@onready var toast_label: Label = get_node_or_null("Toast") as Label


func _ready() -> void:
	add_to_group(&"camera_spots")
	if toast_label != null:
		toast_label.visible = false
	# Aset kamera hanya tampil setelah kamera dipasang (permintaan user
	# 2026-12-09): sebelum dipasang, yang terlihat hanya tiang listrik.
	if sprite != null:
		sprite.visible = false
	_apply_persisted.call_deferred()
	_update_prompt()


## True bila kamera di titik ini sudah dipasang (dipakai monitor tablet).
func is_installed() -> bool:
	return _installed


## Posisi pandang kamera untuk umpan monitor tablet (sedikit ke atas dari tiang).
## Offset dikecilkan + umpan dizoom (`ui_camera_monitor.feed_zoom`) agar pandangan
## fokus di sekitar tiang (permintaan user 2026-12-09: umpan semula terlalu lebar).
func get_view_position() -> Vector2:
	return global_position + Vector2(0.0, -48.0)


func _process(delta: float) -> void:
	_update_prompt()
	if _toast_timer <= 0.0:
		return
	_toast_timer -= delta
	if _toast_timer <= 0.0 and toast_label != null:
		toast_label.visible = false


## Memasang kamera satu kali. Memerlukan 1 item `kamera`. Umpan balik: visual
## berubah, toast tampil, `run_stats.cameras_placed` bertambah.
func interact(player: Node) -> void:
	if not enabled or _installed:
		return
	if GameState.get_item_count(GameState.ITEM_CAMERA) <= 0:
		_show_toast("Butuh kamera. Item kamera dari tugas belum ada.")
		SignalBus.item_feedback.emit("Butuh kamera untuk dipasang di tiang ini.")
		return
	if not GameState.remove_item(GameState.ITEM_CAMERA, 1):
		_show_toast("Gagal memasang kamera.")
		return
	_set_installed_visual()
	_show_toast("Kamera terpasang")
	var stats: Dictionary = GameState.run_stats
	stats[RUN_STATS_KEY] = int(stats.get(RUN_STATS_KEY, 0)) + 1
	GameState.run_stats = stats
	GameState.set_world_state(GameState.current_scene_path(), GameState.persist_id(self), {
		"type": "camera",
		"installed": true,
	})
	print("[CameraSpot] %s dipasang (memakai 1 kamera) -> run_stats.%s=%d" % [
		name, RUN_STATS_KEY, int(stats[RUN_STATS_KEY])
	])
	interacted.emit(player)


## Mengubah visual & mengunci objek setelah terpasang (tanpa statistik/toast).
func _set_installed_visual() -> void:
	_installed = true
	enabled = false
	prompt_text = "Kamera sudah terpasang"
	if body != null:
		body.color = installed_color
	if sprite != null:
		sprite.visible = true
		sprite.modulate = installed_color
	if name_label != null:
		name_label.text = "Terpasang"
		name_label.visible = true


## Prompt dinamis: beri tahu pemain bila belum punya item kamera.
func _update_prompt() -> void:
	if _installed:
		return
	var text: String = "Pasang kamera" if GameState.get_item_count(GameState.ITEM_CAMERA) > 0 else "Butuh kamera"
	if text != _last_prompt:
		_last_prompt = text
		prompt_text = text


func _show_toast(text: String) -> void:
	if toast_label == null:
		return
	toast_label.text = text
	toast_label.visible = true
	_toast_timer = toast_duration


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

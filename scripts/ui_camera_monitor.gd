extends CanvasLayer
## ui_camera_monitor — layar tablet pemantau kamera pengintai.
##
## Sejarah: dibuat 2026-12-08 (umpan `SubViewport` per kamera terpasang).
## Dirombak 2026-12-09 atas permintaan user:
##   - **Live**: dunia TIDAK lagi di-pause saat tablet terbuka, jadi NPC, hantu,
##     dan makelar tetap bergerak. Hanya pemain yang dibekukan (tidak bisa jalan
##     / berinteraksi) selama tablet terbuka.
##   - **Satu layar penuh**: satu `SubViewport` besar (bukan grid) di dalam bingkai
##     tablet (`frame_texture`, aset `assets/items/Frame-tablet.png`).
##   - **Ganti channel**: tombol kiri/kanan berpindah antar kamera terpasang, dengan
##     animasi noise TV jadul saat berpindah.
##   - **Capture makelar**: tombol Capture menurunkan keberanian boss bila boss
##     terlihat di kamera aktif (juga menampilkan bar keberanian di tablet).
##
## Semua angka (jarak bersih, drain capture) dari `data/balance.json` bagian `boss`.

const SCENE_PATH: String = "res://scenes/ui/ui_camera_monitor.tscn"
const BALANCE_PATH: String = "res://data/balance.json"
const DEFAULT_CAPTURE_DRAIN: int = 15
const DEFAULT_CAPTURE_COOLDOWN: float = 3.0
const DEFAULT_FRAME_SIZE: Vector2 = Vector2(1354, 804)

## Tekstur bingkai tablet (aset final). Diisi lewat Inspector/scene.
@export var frame_texture: Texture2D
## Fraksi ukuran layar yang boleh dipakai bingkai (di tengah layar).
@export_range(0.3, 1.0) var frame_screen_fraction: float = 0.9
## Margin area "kaca" di dalam bingkai (fraksi lebar/tinggi bingkai).
@export_range(0.0, 0.5) var margin_left: float = 0.075
@export_range(0.0, 0.5) var margin_top: float = 0.10
@export_range(0.0, 0.5) var margin_right: float = 0.075
@export_range(0.0, 0.5) var margin_bottom: float = 0.10
## Lama animasi noise TV saat ganti channel (detik).
@export var static_duration: float = 0.35
## Pembesaran umpan kamera (semakin besar = makin zoom-in di sekitar tiang).
## Permintaan user 2026-12-09: umpan semula terlalu lebar.
@export_range(1.0, 8.0, 0.5) var feed_zoom: float = 3.0

var _spots: Array[Node] = []
var _index: int = 0
var _boss: Node = null
var _capture_drain: int = DEFAULT_CAPTURE_DRAIN
var _capture_cooldown: float = 0.0
var _capture_cooldown_max: float = DEFAULT_CAPTURE_COOLDOWN
var _player: Node = null
var _player_prev_mode: int = Node.PROCESS_MODE_INHERIT

var _frame: TextureRect = null
var _feed_container: SubViewportContainer = null
var _viewport: SubViewport = null
var _camera: Camera2D = null
var _static: ColorRect = null
var _empty_label: Label = null
var _channel_label: Label = null
var _status_label: Label = null
var _courage_bar: ProgressBar = null
var _courage_label: Label = null
var _capture_button: Button = null
var _prev_button: Button = null
var _next_button: Button = null
var _hint_label: Label = null
var _close_button: Button = null


## Membuka monitor di scene aktif. Mengembalikan node monitor, atau `null` bila
## sudah ada monitor (tidak menumpuk) atau scene tidak siap.
static func open(host: Node) -> Node:
	if host == null:
		return null
	if host.get_node_or_null("CameraMonitor") != null:
		return null
	var scene: PackedScene = load(SCENE_PATH) as PackedScene
	if scene == null:
		push_warning("[CameraMonitor] scene tidak ditemukan: %s" % SCENE_PATH)
		return null
	var node: Node = scene.instantiate()
	host.add_child(node)
	return node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Grup ini dipakai menu pause & inventory agar keduanya tidak berebut input
	# (Esc/Tab) selama tablet terbuka.
	add_to_group(&"camera_monitor")
	_load_balance()
	_boss = get_tree().get_first_node_in_group(&"boss")
	_spots = _installed_camera_spots()
	_freeze_player()
	_build_ui()
	_layout()
	_show_current(true)
	if get_viewport() != null:
		get_viewport().size_changed.connect(_layout)


func _exit_tree() -> void:
	_restore_player()


func _process(delta: float) -> void:
	if _capture_cooldown > 0.0:
		_capture_cooldown = maxf(_capture_cooldown - delta, 0.0)
	_refresh_capture_button()
	_refresh_courage()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause") \
			or event.is_action_pressed("inventory"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	queue_free()


# ---------------------------------------------------------------------------
# Pemain dibekukan (dunia TETAP berjalan — permintaan user 2026-12-09)
# ---------------------------------------------------------------------------

func _freeze_player() -> void:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	_player = scene.find_child("Player", true, false)
	if _player == null:
		return
	_player_prev_mode = _player.process_mode
	_player.process_mode = Node.PROCESS_MODE_DISABLED


func _restore_player() -> void:
	if _player != null and is_instance_valid(_player):
		_player.process_mode = _player_prev_mode


# ---------------------------------------------------------------------------
# UI
# ---------------------------------------------------------------------------

func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	# Bingkai tablet (aset final). Ukuran/posisi diatur `_layout()`.
	_frame = TextureRect.new()
	_frame.name = "Frame"
	_frame.texture = frame_texture
	_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_frame)

	# Kaca: satu SubViewport yang berbagi dunia permainan (umpan hidup).
	_feed_container = SubViewportContainer.new()
	_feed_container.name = "Feed"
	_feed_container.stretch = true
	_feed_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_feed_container)

	_viewport = SubViewport.new()
	_viewport.name = "FeedViewport"
	_viewport.transparent_bg = false
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.disable_3d = true
	_feed_container.add_child(_viewport)
	# Berbagi dunia permainan agar kamera menampilkan isi level, bukan dunia kosong.
	_viewport.world_2d = get_viewport().world_2d

	_camera = Camera2D.new()
	_camera.name = "FeedCamera"
	_camera.enabled = true
	_camera.zoom = Vector2(feed_zoom, feed_zoom)
	_viewport.add_child(_camera)

	# Noise TV jadul saat ganti channel.
	_static = ColorRect.new()
	_static.name = "Static"
	_static.color = Color(1, 1, 1, 1)
	_static.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_static.material = _make_static_material()
	_static.visible = false
	add_child(_static)

	_channel_label = _make_label("Channel", 22, HORIZONTAL_ALIGNMENT_CENTER)
	add_child(_channel_label)

	_status_label = _make_label("Status", 18, HORIZONTAL_ALIGNMENT_CENTER)
	_status_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	add_child(_status_label)

	_empty_label = _make_label("Empty", 22, HORIZONTAL_ALIGNMENT_CENTER)
	_empty_label.text = "Belum ada kamera terpasang.\nPasang kamera di tiang listrik, lalu pakai tablet lagi."
	_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty_label.visible = false
	add_child(_empty_label)

	_prev_button = _make_button("<", 44)
	_prev_button.pressed.connect(_on_prev)
	add_child(_prev_button)

	_next_button = _make_button(">", 44)
	_next_button.pressed.connect(_on_next)
	add_child(_next_button)

	_capture_button = _make_button("CAPTURE", 20)
	_capture_button.custom_minimum_size = Vector2(220, 48)
	_capture_button.pressed.connect(_on_capture)
	add_child(_capture_button)

	_courage_bar = ProgressBar.new()
	_courage_bar.name = "CourageBar"
	_courage_bar.max_value = 100.0
	_courage_bar.value = 100.0
	_courage_bar.show_percentage = false
	_courage_bar.add_theme_color_override("fill_color", Color(0.752941, 0.219608, 0.219608, 1))
	add_child(_courage_bar)

	_courage_label = _make_label("CourageValue", 16, HORIZONTAL_ALIGNMENT_CENTER)
	add_child(_courage_label)

	var hint: Label = _make_label("Hint", 15, HORIZONTAL_ALIGNMENT_CENTER)
	hint.text = "Tombol < / > ganti kamera · Esc / Tab menutup"
	hint.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	add_child(hint)

	var close_button: Button = _make_button("Tutup", 18)
	close_button.custom_minimum_size = Vector2(140, 42)
	close_button.name = "CloseButton"
	close_button.pressed.connect(close)
	add_child(close_button)
	_hint_label = hint
	_close_button = close_button


func _make_label(node_name: String, font_size: int, align: int) -> Label:
	var label: Label = Label.new()
	label.name = node_name
	label.add_theme_font_size_override("font_size", font_size)
	label.horizontal_alignment = align
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _make_button(text: String, font_size: int) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", font_size)
	button.custom_minimum_size = Vector2(56, 52)
	return button


## Shader noise TV jadul (dipakai sebagai animasi saat ganti channel).
func _make_static_material() -> ShaderMaterial:
	var shader: Shader = Shader.new()
	shader.code = "\n".join([
		"shader_type canvas_item;",
		"float hash(vec2 p){ return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }",
		"void fragment(){",
		"    vec2 grid = floor(UV * vec2(220.0, 340.0));",
		"    float n = hash(grid + vec2(floor(TIME * 48.0)));",
		"    COLOR = vec4(vec3(n), 1.0);",
		"}",
	])
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	return material


# ---------------------------------------------------------------------------
# Tata letak (bingkai di tengah, satu kaca penuh)
# ---------------------------------------------------------------------------

func _layout() -> void:
	if _frame == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var tex_size: Vector2 = frame_texture.get_size() if frame_texture != null else DEFAULT_FRAME_SIZE
	var aspect: float = tex_size.x / maxf(tex_size.y, 1.0)
	var max_size: Vector2 = vp * frame_screen_fraction
	var size: Vector2 = Vector2(max_size.x, max_size.x / aspect)
	if size.y > max_size.y:
		size.y = max_size.y
		size.x = size.y * aspect
	var pos: Vector2 = (vp - size) / 2.0
	_frame.position = pos
	_frame.size = size

	var feed_pos: Vector2 = pos + Vector2(size.x * margin_left, size.y * margin_top)
	var feed_size: Vector2 = Vector2(
		size.x * maxf(1.0 - margin_left - margin_right, 0.05),
		size.y * maxf(1.0 - margin_top - margin_bottom, 0.05)
	)
	_feed_container.position = feed_pos
	_feed_container.size = feed_size
	# Ukuran `_viewport` TIDAK diatur manual: `SubViewportContainer.stretch`
	# menyesuaikannya otomatis ke ukuran container (menghindari warning engine).

	_static.position = feed_pos
	_static.size = feed_size

	# Tombol kiri/kanan mengapit kaca.
	var side_y: float = feed_pos.y + feed_size.y * 0.5 - 26.0
	_prev_button.position = Vector2(feed_pos.x - 50.0, side_y)
	_next_button.position = Vector2(feed_pos.x + feed_size.x + 6.0, side_y)

	_channel_label.position = Vector2(feed_pos.x, feed_pos.y + 8.0)
	_channel_label.size = Vector2(feed_size.x, 30.0)
	_status_label.position = Vector2(feed_pos.x, feed_pos.y + feed_size.y - 34.0)
	_status_label.size = Vector2(feed_size.x, 26.0)

	var below_y: float = pos.y + size.y + 12.0
	_capture_button.position = Vector2(pos.x + size.x * 0.5 - 110.0, below_y)
	_courage_bar.position = Vector2(pos.x + size.x * 0.5 - 160.0, below_y + 58.0)
	_courage_bar.size = Vector2(320.0, 20.0)
	_courage_label.position = Vector2(pos.x + size.x * 0.5 - 160.0, below_y + 80.0)
	_courage_label.size = Vector2(320.0, 22.0)

	_empty_label.position = pos
	_empty_label.size = size

	var bottom_y: float = vp.y - 62.0
	_hint_label.position = Vector2(0.0, bottom_y)
	_hint_label.size = Vector2(vp.x, 22.0)
	_close_button.position = Vector2(vp.x * 0.5 - 70.0, bottom_y + 22.0)


# ---------------------------------------------------------------------------
# Kamera & channel
# ---------------------------------------------------------------------------

## Semua `env_camera_spot` yang sudah dipasang, urut nama, di scene aktif.
func _installed_camera_spots() -> Array[Node]:
	var result: Array[Node] = []
	for node: Node in get_tree().get_nodes_in_group(&"camera_spots"):
		if not is_instance_valid(node) or not node.has_method("is_installed"):
			continue
		if bool(node.call("is_installed")):
			result.append(node)
	result.sort_custom(func(a: Node, b: Node) -> bool: return String(a.name) < String(b.name))
	return result


func _show_current(with_static: bool) -> void:
	var has_feed: bool = not _spots.is_empty()
	_feed_container.visible = has_feed
	_static.visible = false
	_empty_label.visible = not has_feed
	_channel_label.visible = has_feed
	_prev_button.visible = has_feed and _spots.size() > 1
	_next_button.visible = has_feed and _spots.size() > 1
	_capture_button.visible = has_feed
	_courage_bar.visible = has_feed
	_courage_label.visible = has_feed
	_status_label.visible = has_feed
	if not has_feed:
		return
	_index = wrapi(_index, 0, _spots.size())
	var spot: Node = _spots[_index]
	if spot.has_method("get_view_position"):
		_camera.global_position = spot.call("get_view_position")
	elif spot is Node2D:
		_camera.global_position = (spot as Node2D).global_position
	_channel_label.text = "Kamera %d / %d — %s" % [_index + 1, _spots.size(), spot.name]
	if with_static:
		_play_static()
	_refresh_courage()


func _on_prev() -> void:
	if _spots.size() <= 1:
		return
	_index = wrapi(_index - 1, 0, _spots.size())
	_show_current(true)


func _on_next() -> void:
	if _spots.size() <= 1:
		return
	_index = wrapi(_index + 1, 0, _spots.size())
	_show_current(true)


## Animasi noise TV jadul saat berpindah channel.
func _play_static() -> void:
	if _static == null:
		return
	_static.visible = true
	var tween: Tween = create_tween()
	tween.tween_property(_static, "modulate:a", 0.0, static_duration).from(1.0)
	tween.tween_callback(func() -> void: _static.visible = false)


# ---------------------------------------------------------------------------
# Capture makelar
# ---------------------------------------------------------------------------

func _on_capture() -> void:
	if _spots.is_empty():
		return
	if _boss == null or not is_instance_valid(_boss):
		_flash_status("Makelar belum muncul.")
		return
	if _capture_cooldown > 0.0:
		_flash_status("Kamera sedang memuat ulang...")
		return
	if not _boss_in_feed():
		_flash_status("Makelar tidak terlihat di kamera ini.")
		return
	_capture_cooldown = _capture_cooldown_max
	if _boss.has_method("drain_courage"):
		_boss.call("drain_courage", _capture_drain)
	_flash_status("TERKAMERA! Keberanian makelar -%d" % _capture_drain)
	print("[CameraMonitor] capture berhasil: keberanian -%d" % _capture_drain)


## True bila makelar berada di dalam area pandang kamera aktif.
func _boss_in_feed() -> bool:
	if _boss == null or not is_instance_valid(_boss) or not (_boss is Node2D):
		return false
	if _camera == null:
		return false
	var half: Vector2 = Vector2(_viewport.size) * 0.5 / _camera.zoom
	var center: Vector2 = _camera.global_position
	var rect: Rect2 = Rect2(center - half, half * 2.0)
	return rect.has_point((_boss as Node2D).global_position)


func _refresh_capture_button() -> void:
	if _capture_button == null:
		return
	var ready_to_fire: bool = _capture_cooldown <= 0.0 and not _spots.is_empty()
	_capture_button.disabled = not ready_to_fire
	if _capture_cooldown > 0.0:
		_capture_button.text = "CAPTURE (%.1f)" % _capture_cooldown
	else:
		_capture_button.text = "CAPTURE"


func _refresh_courage() -> void:
	if _courage_bar == null:
		return
	if _boss != null and is_instance_valid(_boss) and _boss.has_method("get_courage"):
		var value: int = int(_boss.call("get_courage"))
		var value_max: int = int(_boss.call("get_courage_max")) if _boss.has_method("get_courage_max") else 100
		_courage_bar.max_value = maxi(value_max, 1)
		_courage_bar.value = value
		_courage_label.text = "Keberanian Makelar: %d / %d" % [value, value_max]
	else:
		_courage_bar.value = 0
		_courage_label.text = "Keberanian Makelar: —"


func _flash_status(text: String) -> void:
	if _status_label == null:
		return
	_status_label.text = text


# ---------------------------------------------------------------------------
# Data
# ---------------------------------------------------------------------------

func _load_balance() -> void:
	_capture_drain = DEFAULT_CAPTURE_DRAIN
	_capture_cooldown_max = DEFAULT_CAPTURE_COOLDOWN
	if not FileAccess.file_exists(BALANCE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not (parsed as Dictionary).has("boss"):
		return
	var data: Dictionary = (parsed as Dictionary)["boss"]
	if data.has("camera_capture_drain"):
		_capture_drain = maxi(1, int(data["camera_capture_drain"]))
	if data.has("camera_capture_cooldown"):
		_capture_cooldown_max = maxf(0.1, float(data["camera_capture_cooldown"]))

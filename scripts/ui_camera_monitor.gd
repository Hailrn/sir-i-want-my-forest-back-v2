extends CanvasLayer
## ui_camera_monitor — layar pemantau kamera pengintai lewat tablet
## (permintaan user 2026-12-08).
##
## Dipakai saat pemain memakai item `tablet`: menampilkan siaran **nyata** tiap
## titik kamera (`env_camera_spot`) yang sudah dipasang, memakai `SubViewport`
## yang berbagi `world_2d` dengan dunia permainan dan satu `Camera2D` pada posisi
## kamera. Bila belum ada kamera terpasang, tampil pesan kosong.
##
## Dijeda (`get_tree().paused = true`) selama terbuka; root memakai
## `process_mode = ALWAYS` agar tetap menerima input. Tutup dengan tombol,
## Esc/Pause, atau Tab.
##
## Placeholder (AGENTS.md §2, D-008): Panel/Label/Button + ColorRect redup;
## tanpa tekstur final. Layar tablet memakai gambar dari kamera, bukan aset statis.

const SCENE_PATH: String = "res://scenes/ui/ui_camera_monitor.tscn"
const FEED_SIZE: Vector2i = Vector2i(460, 260)
const MAX_COLUMNS: int = 2

var _paused_before: bool = false
var _grid: GridContainer = null
var _empty_label: Label = null
var _close_button: Button = null
var _feeds: int = 0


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
	_build_ui()
	_populate_feeds()
	_paused_before = get_tree().paused
	get_tree().paused = true


func _exit_tree() -> void:
	# Pastikan jeda dilepas meski ditutup lewat jalan lain (mis. ganti scene).
	get_tree().paused = _paused_before


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause") \
			or event.is_action_pressed("inventory"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	queue_free()


# ---------------------------------------------------------------------------
# UI
# ---------------------------------------------------------------------------

func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0, 0, 0, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var title: Label = Label.new()
	title.name = "Title"
	title.text = "Pemantau Kamera (Tablet)"
	title.add_theme_font_size_override("font_size", 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 24.0
	title.offset_bottom = 60.0
	add_child(title)

	_grid = GridContainer.new()
	_grid.name = "Feeds"
	_grid.columns = 1
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 12)
	_grid.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_grid.offset_top = 80.0
	add_child(_grid)

	_empty_label = Label.new()
	_empty_label.name = "Empty"
	_empty_label.text = "Belum ada kamera terpasang.\nPasang kamera di titik yang tersedia, lalu pakai tablet lagi."
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.add_theme_font_size_override("font_size", 20)
	_empty_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty_label.visible = false
	_empty_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_empty_label)

	var hint: Label = Label.new()
	hint.name = "Hint"
	hint.text = "Esc / Tab untuk menutup"
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -70.0
	hint.offset_bottom = -40.0
	add_child(hint)

	_close_button = Button.new()
	_close_button.name = "CloseButton"
	_close_button.text = "Tutup"
	_close_button.custom_minimum_size = Vector2(140, 40)
	_close_button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_close_button.offset_left = -70.0
	_close_button.offset_right = 70.0
	_close_button.offset_top = -44.0
	_close_button.offset_bottom = -4.0
	_close_button.pressed.connect(close)
	add_child(_close_button)


func _populate_feeds() -> void:
	var spots: Array[Node] = _installed_camera_spots()
	_feeds = spots.size()
	if _feeds == 0:
		if _empty_label != null:
			_empty_label.visible = true
		return
	_grid.columns = mini(_feeds, MAX_COLUMNS)
	for i: int in _feeds:
		_grid.add_child(_build_feed(spots[i], i))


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


## Satu panel siaran: judul + `SubViewport` berisi `Camera2D` pada posisi kamera.
func _build_feed(spot: Node, index: int) -> Control:
	var wrap: VBoxContainer = VBoxContainer.new()
	wrap.add_theme_constant_override("separation", 4)

	var label: Label = Label.new()
	label.text = "Kamera %d — %s" % [index + 1, spot.name]
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wrap.add_child(label)

	var frame: PanelContainer = PanelContainer.new()
	frame.custom_minimum_size = Vector2(FEED_SIZE.x + 8, FEED_SIZE.y + 8)
	wrap.add_child(frame)

	var container: SubViewportContainer = SubViewportContainer.new()
	container.stretch = true
	container.custom_minimum_size = Vector2(FEED_SIZE)
	frame.add_child(container)

	var viewport: SubViewport = SubViewport.new()
	viewport.size = FEED_SIZE
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.disable_3d = true
	container.add_child(viewport)
	# Berbagi dunia permainan agar kamera menampilkan isi level, bukan dunia kosong.
	# Diset setelah masuk tree agar tidak ditimpa World2D bawaan SubViewport.
	viewport.world_2d = get_viewport().world_2d

	var camera: Camera2D = Camera2D.new()
	camera.enabled = true
	if spot.has_method("get_view_position"):
		camera.global_position = spot.call("get_view_position")
	elif spot is Node2D:
		camera.global_position = (spot as Node2D).global_position
	viewport.add_child(camera)
	return wrap

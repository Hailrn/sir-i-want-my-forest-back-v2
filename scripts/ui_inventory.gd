extends CanvasLayer
## ui_inventory — UI inventory berbentuk grid kotak (Sprint 2, Prompt 07; GDD §4.2).
##
## Menampilkan isi `GameState.inventory` (GLoot) sebagai grid kotak: kotak
## bingkai (`box_texture`), ikon di dalamnya, dan jumlah di bawah kotak. Nama
## item hanya muncul sebagai label mengambang di atas kursor saat kotak di-hover.
## Kotak kosong ditampilkan sampai `GameState.inventory_capacity` agar grid tetap
## stabil. Di-toggle dengan aksi input `inventory` (Tab).
##
## Menyegarkan tampilan saat `GameState.inventory_changed`/`currency_changed`
## **dan** saat properti item berubah (`Inventory.item_property_changed`, mis.
## `stack_size` berkurang ketika bibit dipakai) — lihat BUG-006.
##
## Aksi (dipertahankan dari layout lama): klik kotak untuk memilih item, lalu
## tombol "Pakai" (bila usable) / "▲" / "▼" (atur urutan hotbar).
##
## Placeholder (AGENTS.md §2, D-008): ikon memakai `item_icon_placeholder`
## (@export Texture2D) atau ColorRect kecil bila kosong. Item final diisi tim
## Game Research; tanpa berkas gambar di sini.

## Ikon placeholder untuk semua item (di-swap ilustrator, ASSETS.md).
@export var item_icon_placeholder: Texture2D

## Bingkai kotak slot (normal & terpilih), di-swap ilustrator (ASSETS.md).
@export var box_texture: Texture2D
@export var box_selected_texture: Texture2D

## Ukuran tampil satu kotak item (px) & tinggi label jumlah di bawahnya.
const BOX_SIZE: float = 104.0
const QTY_HEIGHT: float = 18.0

## Skrip layar pemantau kamera (dibuka saat memakai item tablet).
const CAMERA_MONITOR_SCRIPT := preload("res://scripts/ui_camera_monitor.gd")

## Item yang bisa dipakai langsung dari layar inventory sebelumnya dipatok manual;
## sekarang bentuk pemakaian dibaca dari `use` di `data/items/items.json` lewat
## `GameState.is_item_usable()` sehingga SEMUA item berfungsi
## (permintaan user 2026-12-08).

## Menu pause global (Prompt 14 bag. A). `ui_inventory` adalah satu-satunya UI
## yang hadir di SEMUA scene gameplay (desa + level), sehingga di sinilah menu
## `ui_pause` di-instansiasi sekali per scene tanpa menyentuh scene level/desa
## (di luar daftar berkas Prompt 14).
const PAUSE_SCENE_PATH: String = "res://scenes/ui/ui_pause.tscn"
const PAUSE_GROUP: StringName = &"pause_menu"

## True saat dialog aktif; Tab tidak boleh membuka inventory (Prompt 16c, D).
var _dialog_active: bool = false

## Id prototipe item yang sedang dipilih (aksi Pakai/▲/▼ berlaku untuknya).
var _selected_proto: String = ""

@onready var title_label: Label = $Panel/Title
@onready var summary_label: Label = $Panel/Summary
@onready var grid: GridContainer = $Panel/Grid
@onready var empty_label: Label = $Panel/EmptyLabel
@onready var actions: HBoxContainer = $Panel/Actions
@onready var use_button: Button = $Panel/Actions/UseButton
@onready var up_button: Button = $Panel/Actions/UpButton
@onready var down_button: Button = $Panel/Actions/DownButton
@onready var hint_label: Label = $Panel/Hint
@onready var close_button: Button = $Panel/CloseButton
@onready var item_name: PanelContainer = $ItemName
@onready var item_name_label: Label = $ItemName/Label


func _ready() -> void:
	visible = false
	title_label.text = "Inventory"
	hint_label.text = "Klik kotak untuk memilih item · ▲/▼ atur urutan hotbar · Tab: tutup"
	use_button.pressed.connect(_on_use_pressed)
	up_button.pressed.connect(_on_move_pressed.bind(-1))
	down_button.pressed.connect(_on_move_pressed.bind(1))
	close_button.pressed.connect(_on_close_pressed)
	GameState.inventory_changed.connect(refresh)
	GameState.currency_changed.connect(_on_currency_changed)
	GameState.hotbar_changed.connect(refresh)
	# Perubahan stack (mis. bibit 5 -> 4) tidak memancarkan item_added/removed,
	# hanya `item_property_changed`. Dengarkan sinyal GLoot itu agar jumlah ikut
	# berubah setiap pemakaian (BUG-006, Prompt 16b).
	if GameState.inventory != null:
		GameState.inventory.item_property_changed.connect(_on_item_property_changed)
	# Dialog aktif memblokir Tab inventory (Prompt 16c, BUG-008).
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)
	_setup_pause_menu()
	item_name.visible = false
	set_process(false)
	refresh()


func _process(_delta: float) -> void:
	if item_name.visible:
		item_name.position = _tooltip_position()


func _unhandled_input(event: InputEvent) -> void:
	if _dialog_active or get_tree().paused:
		return
	# Tablet kamera terbuka: biarkan tablet yang menangani Tab/Esc.
	if get_tree().get_first_node_in_group(&"camera_monitor") != null:
		return
	if event.is_action_pressed("inventory"):
		visible = not visible
		if not visible:
			item_name.visible = false
		get_viewport().set_input_as_handled()


## Menyisipkan menu pause global sekali per scene (lihat PAUSE_SCENE_PATH).
## Menu pause memakai `process_mode = ALWAYS` sehingga tetap menerima input ESC
## saat tree di-pause.
func _setup_pause_menu() -> void:
	if get_tree().get_first_node_in_group(PAUSE_GROUP) != null:
		return
	var scene: PackedScene = load(PAUSE_SCENE_PATH) as PackedScene
	if scene == null:
		push_warning("[UIInventory] menu pause tidak ditemukan: %s" % PAUSE_SCENE_PATH)
		return
	var host: Node = get_tree().current_scene
	if host == null:
		host = get_parent()
	if host == null:
		return
	# `_ready` berjalan saat induk masih menyiapkan anak; tunda penambahan.
	host.add_child.call_deferred(scene.instantiate())


## Saat dialog mulai: tutup inventory bila terbuka dan blokir toggle Tab.
func _on_dialog_started() -> void:
	_dialog_active = true
	visible = false
	item_name.visible = false


func _on_dialog_ended() -> void:
	_dialog_active = false


func refresh() -> void:
	if grid == null:
		return
	# Bersihkan kotak lama.
	for child: Node in grid.get_children():
		child.queue_free()

	var items: Array[InventoryItem] = []
	if GameState.inventory != null:
		items = GameState.inventory.get_items()

	# Buang stack kosong (BUG-007) sebelum menghitung slot terisi.
	var visible_items: Array[InventoryItem] = []
	for item: InventoryItem in items:
		if item.get_stack_size() > 0:
			visible_items.append(item)

	# Seleksi tidak valid lagi -> reset.
	if not _has_item(visible_items, _selected_proto):
		_selected_proto = ""

	if summary_label != null:
		summary_label.text = "Slot: %d / %d · Uang: %d" % [
			visible_items.size(), GameState.inventory_capacity, GameState.currency
		]
	if empty_label != null:
		empty_label.visible = visible_items.is_empty()

	for item: InventoryItem in visible_items:
		grid.add_child(_build_tile(item))
	# Isi sisa kapasitas dengan kotak kosong agar grid tetap stabil.
	var empty_slots: int = maxi(0, GameState.inventory_capacity - visible_items.size())
	for _i: int in empty_slots:
		grid.add_child(_build_tile(null))

	_update_actions()


func _has_item(items: Array[InventoryItem], proto_id: String) -> bool:
	if proto_id == "":
		return false
	for item: InventoryItem in items:
		var prototype: Prototype = item.get_prototype()
		if prototype != null and prototype.get_prototype_id() == proto_id:
			return true
	return false


## Satu kotak grid: bingkai + ikon + jumlah di bawah. `item` null = slot kosong.
func _build_tile(item: InventoryItem) -> Control:
	var tile: Control = Control.new()
	tile.custom_minimum_size = Vector2(BOX_SIZE, BOX_SIZE + QTY_HEIGHT)
	tile.mouse_filter = Control.MOUSE_FILTER_STOP

	var box: TextureRect = TextureRect.new()
	box.name = "Box"
	box.texture = _box_texture_for(item)
	box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	box.stretch_mode = TextureRect.STRETCH_SCALE
	box.position = Vector2.ZERO
	box.size = Vector2(BOX_SIZE, BOX_SIZE)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(box)

	if item == null:
		return tile

	var proto_id: String = _prototype_id(item)
	var title: String = item.get_title()

	var icon: Texture2D = item.get_texture()
	if icon == null:
		icon = item_icon_placeholder
	if icon != null:
		var icon_rect: TextureRect = TextureRect.new()
		icon_rect.name = "Icon"
		icon_rect.texture = icon
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.position = Vector2(BOX_SIZE * 0.16, BOX_SIZE * 0.16)
		icon_rect.size = Vector2(BOX_SIZE * 0.68, BOX_SIZE * 0.68)
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(icon_rect)
	else:
		var placeholder: ColorRect = ColorRect.new()
		placeholder.name = "Icon"
		placeholder.color = Color(0.29, 0.36, 0.3, 1.0)
		placeholder.position = Vector2(BOX_SIZE * 0.3, BOX_SIZE * 0.3)
		placeholder.size = Vector2(BOX_SIZE * 0.4, BOX_SIZE * 0.4)
		placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(placeholder)

	var qty: Label = Label.new()
	qty.name = "Qty"
	qty.text = "x%d" % item.get_stack_size()
	qty.position = Vector2(0.0, BOX_SIZE)
	qty.size = Vector2(BOX_SIZE, QTY_HEIGHT)
	qty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qty.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	qty.add_theme_font_size_override("font_size", 14)
	qty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(qty)

	tile.mouse_entered.connect(_on_tile_hover.bind(title))
	tile.mouse_exited.connect(_on_tile_unhover)
	tile.gui_input.connect(_on_tile_gui_input.bind(proto_id))
	return tile


func _box_texture_for(item: InventoryItem) -> Texture2D:
	var selected: bool = item != null and _prototype_id(item) == _selected_proto
	if selected and box_selected_texture != null:
		return box_selected_texture
	return box_texture


func _prototype_id(item: InventoryItem) -> String:
	var prototype: Prototype = item.get_prototype()
	return prototype.get_prototype_id() if prototype != null else ""


## Label nama item mengikuti kursor, muncul di atasnya.
func _on_tile_hover(title: String) -> void:
	if title.is_empty():
		return
	item_name_label.text = title
	item_name.visible = true
	item_name.reset_size()
	item_name.position = _tooltip_position()
	set_process(true)


func _on_tile_unhover() -> void:
	item_name.visible = false
	set_process(false)


## Posisi label nama: sedikit di atas-kanan kursor, dijepit ke dalam viewport.
func _tooltip_position() -> Vector2:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var mouse: Vector2 = get_viewport().get_mouse_position()
	var size: Vector2 = item_name.size
	var pos: Vector2 = mouse + Vector2(14.0, -size.y - 10.0)
	pos.x = clampf(pos.x, 4.0, maxf(4.0, viewport_size.x - size.x - 4.0))
	pos.y = clampf(pos.y, 4.0, maxf(4.0, viewport_size.y - size.y - 4.0))
	return pos


## Klik kiri pada kotak memilih item tsb sebagai sasaran aksi.
func _on_tile_gui_input(event: InputEvent, proto_id: String) -> void:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			_selected_proto = proto_id
			refresh()


## Tampilkan / sembunyikan tombol aksi sesuai item terpilih.
func _update_actions() -> void:
	var has_selection: bool = _selected_proto != ""
	# Baris aksi selalu tampil supaya pemain tahu slot hotbar bisa diatur; tombol
	# urut dimatikan (bukan disembunyikan) saat belum ada item terpilih.
	# Tombol "Pakai" tampil untuk SEMUA item yang punya aksi pakai (data-driven).
	actions.visible = true
	use_button.visible = has_selection and GameState.is_item_usable(_selected_proto)
	up_button.disabled = not has_selection
	down_button.disabled = not has_selection


## "Pakai" langsung dari inventory. Menjalankan aksi pakai terpusat
## (`GameState.use_item`) dan menangani tablet (buka monitor kamera).
func _on_use_pressed() -> void:
	if _selected_proto == "":
		return
	var result: Dictionary = GameState.use_item(_selected_proto)
	if String(result.get("action", "")) == "tablet":
		_open_tablet_monitor()
	var message: String = String(result.get("message", ""))
	if message != "":
		SignalBus.item_feedback.emit(message)
	refresh()


## Membuka layar monitor kamera tablet bila item tablet dipakai.
func _open_tablet_monitor() -> void:
	if CAMERA_MONITOR_SCRIPT.open(get_tree().current_scene) == null:
		# Sudah terbuka atau scene tidak siap: beri tahu pemain.
		SignalBus.item_feedback.emit("Monitor kamera sudah terbuka.")


## Menggeser slot hotbar item terpilih searah `direction` (-1 naik / +1 turun).
func _on_move_pressed(direction: int) -> void:
	var index: int = GameState.hotbar_order.find(_selected_proto)
	if index >= 0:
		GameState.move_hotbar_slot(index, direction)


func _on_currency_changed(_value: int) -> void:
	refresh()


## Dipanggil saat properti item berubah di GLoot (mis. `stack_size`). Refresh
## label supaya jumlah bibit berkurang tepat saat dipakai (BUG-006).
func _on_item_property_changed(_item: InventoryItem, _property: String) -> void:
	refresh()


## Menutup layar inventory lewat tombol silang (✕) di kanan-atas (permintaan
## user 2026-12-09; setara menekan Tab).
func _on_close_pressed() -> void:
	visible = false
	item_name.visible = false

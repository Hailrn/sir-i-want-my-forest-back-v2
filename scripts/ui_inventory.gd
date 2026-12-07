extends CanvasLayer
## ui_inventory — UI inventory sederhana (Sprint 2, Prompt 07; GDD §4.2).
##
## Menampilkan isi `GameState.inventory` (GLoot): satu baris per item stack
## (ikon + nama + jumlah). Di-toggle dengan aksi input `inventory` (Tab).
## Menyegarkan tampilan saat `GameState.inventory_changed`/`currency_changed`
## **dan** saat properti item berubah (`Inventory.item_property_changed`, mis.
## `stack_size` berkurang ketika bibit dipakai) — lihat BUG-006.
##
## Placeholder (AGENTS.md §2, D-008): ikon memakai `item_icon_placeholder`
## (@export Texture2D) atau ColorRect kecil bila kosong. Item final diisi tim
## Game Research; tanpa berkas gambar di sini.

## Ikon placeholder untuk semua item (di-swap ilustrator, ASSETS.md).
@export var item_icon_placeholder: Texture2D

## Item yang bisa dipakai langsung dari layar inventory (R/hotbar juga bisa).
const USABLE_ITEMS: Array[String] = ["obat", "perbekalan", "baterai"]

## Menu pause global (Prompt 14 bag. A). `ui_inventory` adalah satu-satunya UI
## yang hadir di SEMUA scene gameplay (desa + level), sehingga di sinilah menu
## `ui_pause` di-instansiasi sekali per scene tanpa menyentuh scene level/desa
## (di luar daftar berkas Prompt 14).
const PAUSE_SCENE_PATH: String = "res://scenes/ui/ui_pause.tscn"
const PAUSE_GROUP: StringName = &"pause_menu"

## True saat dialog aktif; Tab tidak boleh membuka inventory (Prompt 16c, D).
var _dialog_active: bool = false

@onready var title_label: Label = $Panel/Title
@onready var summary_label: Label = $Panel/Summary
@onready var items_list: VBoxContainer = $Panel/Items
@onready var empty_label: Label = $Panel/Items/EmptyLabel
@onready var hint_label: Label = $Panel/Hint


func _ready() -> void:
	visible = false
	title_label.text = "[PLACEHOLDER — Game Research] Inventory"
	hint_label.text = "[PLACEHOLDER — Game Research] Tab: tutup · ▲/▼: atur urutan hotbar · Pakai: langsung pakai item"
	GameState.inventory_changed.connect(refresh)
	GameState.currency_changed.connect(_on_currency_changed)
	GameState.hotbar_changed.connect(refresh)
	# Perubahan stack (mis. bibit 5 -> 4) tidak memancarkan item_added/removed,
	# hanya `item_property_changed`. Dengarkan sinyal GLoot itu agar label ikut
	# berubah setiap pemakaian (BUG-006, Prompt 16b).
	if GameState.inventory != null:
		GameState.inventory.item_property_changed.connect(_on_item_property_changed)
	# Dialog aktif memblokir Tab inventory (Prompt 16c, BUG-008).
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)
	_setup_pause_menu()
	refresh()


func _unhandled_input(event: InputEvent) -> void:
	if _dialog_active or get_tree().paused:
		return
	if event.is_action_pressed("inventory"):
		visible = not visible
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


func _on_dialog_ended() -> void:
	_dialog_active = false


func refresh() -> void:
	if items_list == null:
		return
	# Bersihkan baris lama (sisakan label "kosong").
	for child: Node in items_list.get_children():
		if child != empty_label:
			child.queue_free()

	var items: Array[InventoryItem] = []
	if GameState.inventory != null:
		items = GameState.inventory.get_items()

	if summary_label != null:
		summary_label.text = "[PLACEHOLDER — Game Research] Slot: %d / %d · Uang: %d" % [
			items.size(), GameState.inventory_capacity, GameState.currency
		]
	if empty_label != null:
		empty_label.visible = items.is_empty()

	for item: InventoryItem in items:
		items_list.add_child(_build_row(item))


func _build_row(item: InventoryItem) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	# Sembunyikan slot bila jumlah item 0 (BUG-007, Prompt 16b).
	row.visible = item.get_stack_size() > 0

	row.add_child(_build_icon(item))

	var label: Label = Label.new()
	label.text = "%s x%d" % [item.get_title(), item.get_stack_size()]
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)

	var prototype: Prototype = item.get_prototype()
	var proto_id: String = prototype.get_prototype_id() if prototype != null else ""
	if USABLE_ITEMS.has(proto_id):
		var use_button: Button = Button.new()
		use_button.text = "Pakai"
		use_button.pressed.connect(_on_use_pressed.bind(proto_id))
		row.add_child(use_button)

	# Atur urutan slot hotbar (tidak mengubah isi inventory).
	var up_button: Button = Button.new()
	up_button.text = "▲"
	up_button.tooltip_text = "Naikkan slot hotbar"
	up_button.pressed.connect(_on_move_pressed.bind(proto_id, -1))
	row.add_child(up_button)
	var down_button: Button = Button.new()
	down_button.text = "▼"
	down_button.tooltip_text = "Turunkan slot hotbar"
	down_button.pressed.connect(_on_move_pressed.bind(proto_id, 1))
	row.add_child(down_button)

	return row


## "Pakai" langsung dari inventory (obat/perbekalan/baterai).
func _on_use_pressed(proto_id: String) -> void:
	if proto_id == "obat":
		GameState.use_medicine()
	elif proto_id == "perbekalan":
		GameState.use_supplies()
	elif proto_id == "baterai":
		GameState.use_battery()
	refresh()


## Menggeser slot hotbar prototipe ini searah `direction` (-1 naik / +1 turun).
func _on_move_pressed(proto_id: String, direction: int) -> void:
	var index: int = GameState.hotbar_order.find(proto_id)
	if index >= 0:
		GameState.move_hotbar_slot(index, direction)


## Ikon item: tekstur dari `image` prototipe, lalu `item_icon_placeholder`,
## akhirnya ColorRect kecil sebagai placeholder terakhir.
func _build_icon(item: InventoryItem) -> Control:
	var texture: Texture2D = item.get_texture()
	if texture == null:
		texture = item_icon_placeholder
	if texture != null:
		var icon: TextureRect = TextureRect.new()
		icon.texture = texture
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.custom_minimum_size = Vector2(28, 28)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		return icon
	var placeholder: ColorRect = ColorRect.new()
	placeholder.color = Color(0.29, 0.36, 0.3, 1.0)
	placeholder.custom_minimum_size = Vector2(28, 28)
	return placeholder


func _on_currency_changed(_value: int) -> void:
	refresh()


## Dipanggil saat properti item berubah di GLoot (mis. `stack_size`). Refresh
## label supaya jumlah bibit berkurang tepat saat dipakai (BUG-006).
func _on_item_property_changed(_item: InventoryItem, _property: String) -> void:
	refresh()

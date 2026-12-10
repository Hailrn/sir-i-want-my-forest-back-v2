extends CanvasLayer
## ui_shop — UI toko NPC (Sprint 2, Prompt 07; GDD §4.1/§4.2).
##
## Menampilkan daftar item beserta harga dari `data/items/items.json`, membeli
## memakai `GameState.currency`, dan menolak bila uang atau slot kurang.
## Saat ditutup, `GameState.safe_snapshot()` disimpan (dasar aturan fail, D-012).
##
## Harga/nama item hanya placeholder (Prompt 07; tim Game Research menulis final).
## Ikon memakai `item_icon_placeholder` (@export Texture2D, D-008).

## Dipancarkan saat toko ditutup (dipakai npc_shop untuk mengaktifkan kembali NPC).
signal closed

const ITEMS_PROTOSET_PATH: String = "res://data/items/items.json"

## Ikon placeholder untuk semua item (di-swap ilustrator, ASSETS.md).
@export var item_icon_placeholder: Texture2D

@onready var title_label: Label = $Panel/Title
@onready var currency_label: Label = $Panel/Currency
@onready var status_label: Label = $Panel/Status
@onready var items_list: VBoxContainer = $Panel/Items
@onready var wage_button: Button = $Panel/WageButton
@onready var close_button: Button = $Panel/CloseButton

var _protoset: JSON = null


func _ready() -> void:
	title_label.text = "Toko"
	close_button.text = "Tutup"
	wage_button.text = "[DEBUG] Terima upah"
	# Tombol uji hanya untuk build debug; di build rilis disembunyikan agar
	# tidak bisa dipakai farming upah (BUG-001, Prompt 16b).
	wage_button.visible = OS.is_debug_build()
	print("[UiShop] debug build=%s -> tombol [DEBUG] upah visible=%s" % [
		OS.is_debug_build(), wage_button.visible
	])
	close_button.pressed.connect(close)
	wage_button.pressed.connect(_on_wage_pressed)
	GameState.currency_changed.connect(_on_currency_changed)
	GameState.inventory_changed.connect(_on_inventory_changed)
	_load_protoset()
	_build_rows()
	_refresh_currency()
	_status("Pilih barang untuk dibeli")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## Menutup toko: simpan snapshot aman, beri tahu pemilik, lalu hapus diri.
func close() -> void:
	GameState.safe_snapshot()
	closed.emit()
	queue_free()


func _build_rows() -> void:
	if _protoset == null or _protoset.data == null:
		push_warning("[UiShop] protoset item kosong; daftar toko tidak terisi")
		return
	var data: Dictionary = _protoset.data
	for prototype_id: String in data.keys():
		var prototype: Variant = data[prototype_id]
		if not (prototype is Dictionary) or not prototype.has("price"):
			continue
		# Item yang terkunci meta (mis. `sesajen_ultra_pro_max` butuh
		# `l2_completed`) baru muncul setelah meta terpenuhi (permintaan user
		# 2026-12-10). Meta dibaca dari `GameState` (data-driven, AGENTS.md §2).
		if not _is_unlocked(prototype):
			continue
		items_list.add_child(_build_row(prototype_id, int(prototype["price"])))


## True bila item tidak dibatasi meta, atau meta yang diminta sudah terpenuhi.
func _is_unlocked(prototype: Dictionary) -> bool:
	var meta_key: String = String(prototype.get("requires_meta", "")).strip_edges()
	if meta_key.is_empty():
		return true
	return bool(GameState.get_meta(StringName(meta_key), false))


func _build_row(prototype_id: String, price: int) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	row.add_child(_build_icon(prototype_id))

	var name_label: Label = Label.new()
	name_label.text = _display_name(prototype_id)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)

	var price_label: Label = Label.new()
	price_label.text = "Harga: %d" % price
	row.add_child(price_label)

	var buy_button: Button = Button.new()
	buy_button.text = "Beli"
	buy_button.pressed.connect(_on_buy_pressed.bind(prototype_id, price))
	row.add_child(buy_button)

	return row


func _build_icon(prototype_id: String) -> Control:
	var texture: Texture2D = _prototype_texture(prototype_id)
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
	placeholder.color = Color(0.36, 0.3, 0.22, 1.0)
	placeholder.custom_minimum_size = Vector2(28, 28)
	return placeholder


## Tekstur ikon item dari kolom `image` prototipe (`data/items/items.json`).
func _prototype_texture(prototype_id: String) -> Texture2D:
	if _protoset == null or _protoset.data == null or not _protoset.data.has(prototype_id):
		return null
	var prototype: Variant = _protoset.data[prototype_id]
	if prototype is Dictionary and prototype.has("image"):
		var path: String = String(prototype["image"])
		if path != "" and ResourceLoader.exists(path):
			var texture: Resource = load(path)
			if texture is Texture2D:
				return texture
	return null


func _on_buy_pressed(prototype_id: String, price: int) -> void:
	if not GameState.can_add_item(prototype_id):
		_status("Tas penuh")
		return
	if GameState.currency < price:
		_status("Uang tidak cukup")
		return
	if not GameState.spend_currency(price):
		_status("Uang tidak cukup")
		return
	if not GameState.add_item(prototype_id):
		# Kembalikan uang bila item ternyata tidak bisa ditambahkan.
		GameState.add_currency(price)
		_status("Tas penuh")
		return
	_status("Membeli %s" % _display_name(prototype_id))


func _on_wage_pressed() -> void:
	GameState.grant_wage(GameState.wage_amount)
	_status("Upah diterima: %d" % GameState.wage_amount)


func _on_currency_changed(_value: int) -> void:
	_refresh_currency()


func _on_inventory_changed() -> void:
	_refresh_currency()


func _refresh_currency() -> void:
	if currency_label != null:
		currency_label.text = "Uang: %d" % GameState.currency


func _status(text: String) -> void:
	if status_label != null:
		status_label.text = text


func _load_protoset() -> void:
	if not ResourceLoader.exists(ITEMS_PROTOSET_PATH):
		push_error("[UiShop] protoset tidak ditemukan: %s" % ITEMS_PROTOSET_PATH)
		return
	_protoset = load(ITEMS_PROTOSET_PATH) as JSON


func _display_name(prototype_id: String) -> String:
	if _protoset != null and _protoset.data != null and _protoset.data.has(prototype_id):
		var prototype: Variant = _protoset.data[prototype_id]
		if prototype is Dictionary and prototype.has("name"):
			return String(prototype["name"])
	return prototype_id

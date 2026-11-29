extends Node
## GameState — autoload (Sprint 0 stub; Sprint 1 Prompt 05: fase hari;
## Sprint 2 Prompt 07: inventory GLoot + currency/shop + safe snapshot).
##
## Menyimpan variabel global lintas scene. Nilai default/parameter
## keseimbangan dibaca dari data/balance.json pada prompt terkait.
##
## Inventory (Prompt 07, GDD §4.2) memakai GLoot 3.0.2: satu node `Inventory`
## dibuat runtime di bawah autoload ini (tidak ada autoload baru, D-010), dibatasi
## `ItemCountConstraint` (kapasitas dari `data/balance.json` bagian `inventory`).
## Protoset dibaca dari `data/items/items.json` (nama/harga/`max_stack_size`).

## Fase hari (GDD §4.1). Urutan nilai enum dipakai juga oleh `env_phase_trigger`
## lewat `@export_enum` — jangan mengubah urutan tanpa memperbarui scene trigger.
enum Phase { SIANG, MALAM, PAGI }

## Batas atas `forest_health` (GDD §4.2: Forest Health 0–100).
const FOREST_HEALTH_MAX: int = 100

## Protoset item (GLoot) dan file parameter keseimbangan.
const ITEMS_PROTOSET_PATH: String = "res://data/items/items.json"
const BALANCE_PATH: String = "res://data/balance.json"
## Id prototipe bibit (dipakai menanam, GDD §4.2).
const ITEM_BIBIT: String = "bibit"
## Nilai cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_INVENTORY_CAPACITY: int = 8
const DEFAULT_WAGE: int = 30

## Dipancarkan saat isi inventory berubah (item ditambah/dikurangi). UI
## (ui_inventory, ui_shop) mendengarkan sinyal ini untuk menyegarkan tampilan.
signal inventory_changed
## Dipancarkan saat `currency` berubah (beli, upah, pulih snapshot).
signal currency_changed(value: int)

var forest_health: int = 0
## Uang pemain (upah dari NPC, dipakai untuk belanja). GDD §4.1/§4.2.
var currency: int = 0
var sanity: int = 0
var hp: int = 0
## Fase hari aktif. Default SIANG sesuai GDD §4.1 (bicara dengan NPC dulu).
var phase: Phase = Phase.SIANG
var current_level: int = 0

## Inventory GLoot pemain (dibuat di `_ready`). Diganti dari `seed_count` stub
## Prompt 06 — jumlah `bibit` kini dibaca dari sini.
var inventory: Inventory = null
## Kapasitas inventory (jumlah baris/item stack); dari `data/balance.json`.
var inventory_capacity: int = DEFAULT_INVENTORY_CAPACITY
## Nominal upah pagi; dari `data/balance.json` (tombol uji `grant_wage`).
var wage_amount: int = DEFAULT_WAGE

## Snapshot aman untuk aturan fail (D-012): currency + isi inventory yang
## tidak boleh hilang saat pemain gagal. Diambil saat shop ditutup dan saat
## fase MALAM dimulai.
var _safe_snapshot: Dictionary = {}


func _ready() -> void:
	_load_balance()
	_setup_inventory()


## Mengubah fase hari. Memancarkan `SignalBus.phase_changed` **tepat sekali**
## per perpindahan: bila fase yang diminta sama dengan fase aktif, tidak ada
## sinyal yang dipancarkan. Saat masuk MALAM, `safe_snapshot()` dipanggil
## (dasar aturan fail, D-012).
func set_phase(p: Phase) -> void:
	if p == phase:
		return
	phase = p
	print("[GameState] set_phase -> %s" % get_phase_name(phase))
	if phase == Phase.MALAM:
		safe_snapshot()
	SignalBus.phase_changed.emit(phase)


## Nama fase untuk UI/debug ("SIANG"/"MALAM"/"PAGI").
func get_phase_name(p: Phase) -> String:
	return String(Phase.keys()[p])


## Menambah `forest_health` (mis. saat menanam pohon) lalu menjepitnya ke
## rentang 0–FOREST_HEALTH_MAX. Memancarkan `SignalBus.forest_health_changed`
## **tepat sekali** per panggilan dengan nilai terbaru.
func add_forest_health(amount: int) -> void:
	forest_health = clampi(forest_health + amount, 0, FOREST_HEALTH_MAX)
	print("[GameState] add_forest_health(%d) -> %d" % [amount, forest_health])
	SignalBus.forest_health_changed.emit(forest_health)


# ---------------------------------------------------------------------------
# Inventory (GLoot)
# ---------------------------------------------------------------------------

## Menyiapkan node `Inventory` GLoot beserta batas kapasitasnya.
func _setup_inventory() -> void:
	if not ResourceLoader.exists(ITEMS_PROTOSET_PATH):
		push_error("[GameState] protoset tidak ditemukan: %s" % ITEMS_PROTOSET_PATH)
		return
	var protoset: JSON = load(ITEMS_PROTOSET_PATH) as JSON
	if protoset == null:
		push_error("[GameState] protoset bukan JSON resource: %s" % ITEMS_PROTOSET_PATH)
		return
	inventory = Inventory.new()
	inventory.name = "PlayerInventory"
	inventory.protoset = protoset
	var constraint: ItemCountConstraint = ItemCountConstraint.new()
	constraint.name = "CapacityConstraint"
	constraint.capacity = inventory_capacity
	inventory.add_child(constraint)
	add_child(inventory)
	inventory.item_added.connect(_on_inventory_item_added)
	inventory.item_removed.connect(_on_inventory_item_removed)
	print("[GameState] inventory siap (kapasitas %d)" % inventory_capacity)


## Jumlah total satu prototipe, menjumlahkan seluruh stack (mis. "bibit").
func get_item_count(prototype_id: String) -> int:
	if inventory == null:
		return 0
	var total: int = 0
	for item: InventoryItem in inventory.get_items_with_prototype_id(prototype_id):
		total += item.get_stack_size()
	return total


## True bila masih ada ruang untuk menambah satu unit prototipe tersebut.
func can_add_item(prototype_id: String) -> bool:
	if inventory == null or not inventory.get_prototree().has_prototype(prototype_id):
		return false
	var probe: InventoryItem = inventory.create_item(prototype_id)
	if probe == null:
		return false
	return inventory.can_add_item(probe)


## Menambah `amount` unit prototipe ke inventory (menggabung stack bila ada).
## Mengembalikan false bila prototipe tidak dikenal, jumlah > max_stack, atau
## inventory penuh.
func add_item(prototype_id: String, amount: int = 1) -> bool:
	if inventory == null or amount <= 0:
		return false
	var item: InventoryItem = inventory.create_item(prototype_id)
	if item == null or item.get_prototype() == null:
		return false
	if not item.set_stack_size(amount):
		return false
	if not inventory.add_item_automerge(item):
		return false
	print("[GameState] add_item %s x%d -> total %d" % [prototype_id, amount, get_item_count(prototype_id)])
	return true


## Mengurangi `amount` unit prototipe dari inventory. Mengembalikan false bila
## persediaan kurang. Stack yang habis otomatis dilepas dari inventory.
func remove_item(prototype_id: String, amount: int = 1) -> bool:
	if inventory == null or amount <= 0:
		return false
	if get_item_count(prototype_id) < amount:
		return false
	var remaining: int = amount
	for item: InventoryItem in inventory.get_items_with_prototype_id(prototype_id):
		if remaining <= 0:
			break
		var take: int = mini(item.get_stack_size(), remaining)
		remaining -= take
		item.set_stack_size(item.get_stack_size() - take)
	print("[GameState] remove_item %s x%d -> total %d" % [prototype_id, amount, get_item_count(prototype_id)])
	return true


## True bila pemain masih memegang bibit.
func has_seed() -> bool:
	return get_item_count(ITEM_BIBIT) > 0


## Memakai satu bibit (saat menanam pohon). Mengembalikan false bila habis.
func consume_seed() -> bool:
	return remove_item(ITEM_BIBIT, 1)


func _on_inventory_item_added(_item: InventoryItem) -> void:
	inventory_changed.emit()


func _on_inventory_item_removed(_item: InventoryItem) -> void:
	inventory_changed.emit()


# ---------------------------------------------------------------------------
# Currency & upah (GDD §4.1, §4.2)
# ---------------------------------------------------------------------------

## Menambah uang pemain dan memancarkan `currency_changed`.
func add_currency(amount: int) -> void:
	if amount == 0:
		return
	currency += amount
	print("[GameState] add_currency(%d) -> %d" % [amount, currency])
	currency_changed.emit(currency)


## Mengurangi uang bila cukup. Mengembalikan false (tanpa mengubah apa pun)
## bila uang kurang.
func spend_currency(amount: int) -> bool:
	if amount < 0 or currency < amount:
		return false
	currency -= amount
	print("[GameState] spend_currency(%d) -> %d" % [amount, currency])
	currency_changed.emit(currency)
	return true


## Upah pagi dari NPC (GDD §4.1). `amount < 0` memakai nominal dari
## `data/balance.json`. Dipanggil dari dialog/trigger pagi (Prompt 10); tombol
## uji di ui_shop memakai fungsi yang sama.
func grant_wage(amount: int = -1) -> void:
	var value: int = wage_amount if amount < 0 else amount
	print("[GameState] grant_wage(%d)" % value)
	add_currency(value)


# ---------------------------------------------------------------------------
# Snapshot aman (aturan fail, D-012)
# ---------------------------------------------------------------------------

## Menyimpan currency + isi inventory sebagai snapshot aman. Dipanggil saat shop
## ditutup (ui_shop) dan saat fase MALAM dimulai (`set_phase`).
func safe_snapshot() -> void:
	if inventory == null:
		return
	_safe_snapshot = {
		"currency": currency,
		"inventory": inventory.serialize(),
	}
	var item_summary: String = ""
	for item: InventoryItem in inventory.get_items():
		item_summary += "%s x%d " % [item.get_title(), item.get_stack_size()]
	print("[GameState] safe_snapshot -> currency=%d, items=[%s]" % [currency, item_summary.strip_edges()])


## Memulihkan currency + isi inventory dari snapshot terakhir (dasar aturan fail,
## D-012). Tidak melakukan apa-apa bila belum ada snapshot.
func restore_snapshot() -> void:
	if _safe_snapshot.is_empty():
		print("[GameState] restore_snapshot: belum ada snapshot")
		return
	currency = int(_safe_snapshot.get("currency", currency))
	var data: Variant = _safe_snapshot.get("inventory", {})
	if inventory != null and data is Dictionary:
		inventory.deserialize(data)
	print("[GameState] restore_snapshot -> currency=%d, items=%d" % [currency, inventory.get_item_count() if inventory != null else 0])
	currency_changed.emit(currency)
	inventory_changed.emit()


## True bila sudah ada snapshot aman.
func has_safe_snapshot() -> bool:
	return not _safe_snapshot.is_empty()


# ---------------------------------------------------------------------------
# Keseimbangan (data/balance.json)
# ---------------------------------------------------------------------------

func _load_balance() -> void:
	inventory_capacity = DEFAULT_INVENTORY_CAPACITY
	wage_amount = DEFAULT_WAGE
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[GameState] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary):
		push_warning("[GameState] gagal mengurai %s" % BALANCE_PATH)
		return
	var data: Dictionary = parsed
	var inv: Variant = data.get("inventory")
	if inv is Dictionary:
		if inv.has("capacity"):
			inventory_capacity = maxi(1, int(inv["capacity"]))
	var wage: Variant = data.get("wage")
	if wage is Dictionary and wage.has("amount"):
		wage_amount = int(wage["amount"])

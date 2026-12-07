extends Interactable
## npc_shop — NPC penyedia yang membuka toko (Sprint 2, Prompt 07; GDD §4.1).
##
## Saat diinteraksi, meng-instansiasi `scenes/ui/ui_shop.tscn` sebagai child scene
## aktif, lalu menonaktifkan diri sampai toko ditutup (agar tidak terbuka ganda).
## Toko sendiri yang menyimpan `GameState.safe_snapshot()` saat ditutup.
##
## Penyesuaian pasca-handover: pertemuan **pertama** memutar dialog
## `rasman_first.dialogue`, lalu memberi item `senter` (daya penuh) sebelum
## membuka toko. Pertemuan berikutnya langsung membuka toko.

## Scene toko yang dibuka (scenes/ui/ui_shop.tscn).
@export var shop_ui_scene: PackedScene
## Balon dialog & resource dialog pertemuan pertama (pemberian senter).
@export var balloon_scene: PackedScene
@export var first_meet_dialogue: DialogueResource
@export var first_meet_cue: String = "start"
## Bila true (default): setelah dialog pertemuan pertama, toko langsung dibuka.
## Di koridor pra-Level-1 (`lvl_pre_l1`) di-set false — Rasman hanya berkenalan
## dan memberi senter; tokonya tetap di desa (`lvl_village`).
@export var open_shop_after_first_meet: bool = true

## Meta yang menandai Rasman sudah memberi senter (dibersihkan saat run baru).
const META_FLASHLIGHT_GIVEN: StringName = &"rasman_flashlight_given"
const ITEM_FLASHLIGHT: String = "senter"

var _shop_ui: CanvasLayer = null
var _pending_shop: bool = false


func interact(player: Node) -> void:
	if not enabled:
		return
	if shop_ui_scene == null:
		push_warning("[NpcShop] shop_ui_scene belum diisi pada %s" % name)
		return
	if _shop_ui != null and is_instance_valid(_shop_ui):
		return
	interacted.emit(player)
	if _should_show_first_meet():
		_start_first_meet()
		return
	_open_shop()


## True bila dialog pemberian senter belum pernah diputar & resource tersedia.
func _should_show_first_meet() -> bool:
	return not GameState.get_meta(META_FLASHLIGHT_GIVEN, false) \
		and first_meet_dialogue != null and balloon_scene != null


func _start_first_meet() -> void:
	enabled = false
	_pending_shop = true
	DialogueManager.dialogue_ended.connect(_on_first_meet_ended)
	DialogueManager.show_dialogue_balloon_scene(
		balloon_scene, first_meet_dialogue, first_meet_cue)


## Setelah dialog pertama selesai: beri senter, lalu buka toko.
func _on_first_meet_ended(resource: DialogueResource) -> void:
	if DialogueManager.dialogue_ended.is_connected(_on_first_meet_ended):
		DialogueManager.dialogue_ended.disconnect(_on_first_meet_ended)
	if resource != first_meet_dialogue:
		return
	GameState.set_meta(META_FLASHLIGHT_GIVEN, true)
	if GameState.add_item(ITEM_FLASHLIGHT):
		GameState.refill_flashlight()
		SignalBus.tutorial_event.emit("flashlight")
		print("[NpcShop] Rasman memberi senter (daya penuh)")
	else:
		push_warning("[NpcShop] gagal memberi senter (inventory penuh?)")
	if _pending_shop and open_shop_after_first_meet:
		_pending_shop = false
		_open_shop()
	else:
		_pending_shop = false


func _open_shop() -> void:
	enabled = false
	var ui: CanvasLayer = shop_ui_scene.instantiate() as CanvasLayer
	if ui == null:
		enabled = true
		return
	var parent: Node = get_parent()
	if parent == null:
		parent = get_tree().current_scene
	parent.add_child(ui)
	ui.closed.connect(_on_shop_closed)
	_shop_ui = ui


func _on_shop_closed() -> void:
	_shop_ui = null
	enabled = true
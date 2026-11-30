extends Interactable
## npc_shop — NPC penyedia yang membuka toko (Sprint 2, Prompt 07; GDD §4.1).
##
## Saat diinteraksi, meng-instansiasi `scenes/ui_shop.tscn` sebagai child scene
## aktif, lalu menonaktifkan diri sampai toko ditutup (agar tidak terbuka ganda).
## Toko sendiri yang menyimpan `GameState.safe_snapshot()` saat ditutup.

## Scene toko yang dibuka (scenes/ui_shop.tscn).
@export var shop_ui_scene: PackedScene

var _shop_ui: CanvasLayer = null


func interact(player: Node) -> void:
	if not enabled:
		return
	if shop_ui_scene == null:
		push_warning("[NpcShop] shop_ui_scene belum diisi pada %s" % name)
		return
	if _shop_ui != null and is_instance_valid(_shop_ui):
		return
	enabled = false
	interacted.emit(player)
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

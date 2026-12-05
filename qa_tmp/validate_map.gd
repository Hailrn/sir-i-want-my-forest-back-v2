extends SceneTree
func _init() -> void:
	var p: PackedScene = load("res://scenes/maps/village_map.tscn")
	if p == null:
		print("[VAL] FAIL load"); quit(1); return
	var n: Node2D = p.instantiate() as Node2D
	var count := 0
	var types := {}
	for c in n.get_children():
		count += 1
		types[c.get_class()] = int(types.get(c.get_class(), 0)) + 1
	print("[VAL] root=", n.name, " ysort=", n.y_sort_enabled, " children=", count, " types=", types)
	print("[VAL] sample pos Tree1=", (n.get_node("Tree1") as Node2D).position, " House=", (n.get_node("House") as Node2D).position, " Fence6=", (n.get_node("Fence6") as Node2D).position)
	n.free()
	quit()

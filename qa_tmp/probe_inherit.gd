extends SceneTree
func _init() -> void:
	var p: PackedScene = load("res://qa_tmp/inherit_test.tscn")
	var n: Node = p.instantiate()
	print("[INHERIT] root=", n.name, " type=", n.get_class(), " ysort=", (n as Node2D).y_sort_enabled)
	for c in n.get_children():
		print("[INHERIT] child ", c.name, " (", c.get_class(), ")")
	print("[INHERIT] has ChildA/Sub: ", n.has_node("ChildA/Sub"), " has Extra: ", n.has_node("Extra"))
	n.free()
	quit()

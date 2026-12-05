extends Node
func _ready() -> void:
	var sc := load("res://qa_tmp/test_inst.tscn") as PackedScene
	var n := sc.instantiate()
	add_child(n)
	var t := n.get_node("T1")
	print("[TEST] tree=", t, " variant=", t.get("variant"), " tex=", (t.get_node("Sprite") as Sprite2D).texture)
	get_tree().quit()

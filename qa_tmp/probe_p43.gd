extends Node
## Probe headless Prompt 43:
## (1) Prolog 2 spawn = titik awal jalur auto-walk (tanpa teleport).
## (2) Label/papan gerbang per level dihilangkan (sign_text kosong -> tersembunyi).

func _ready() -> void:
	await _run()
	get_tree().quit()

func _run() -> void:
	var ok: bool = true

	# --- (1) Spawn Prolog 2 = PrologSpawn ---
	var lvl: Node = (load("res://scenes/levels/lvl_prolog2.tscn") as PackedScene).instantiate()
	add_child(lvl)
	await get_tree().process_frame
	var player: Node2D = lvl.get_node_or_null("Player") as Node2D
	var def: Node2D = lvl.get_node_or_null("default") as Node2D
	var spawn: Node2D = lvl.get_node_or_null("PrologVillage/PrologSpawn") as Node2D
	var p_pos: Vector2 = player.global_position
	var d_pos: Vector2 = def.global_position
	var s_pos: Vector2 = spawn.global_position
	print("[P43] player=", p_pos, " default=", d_pos, " spawn=", s_pos)
	ok = ok and p_pos.is_equal_approx(s_pos) and d_pos.is_equal_approx(s_pos)

	# --- (2a) Instance gerbang: sign kosong -> papan+label tersembunyi ---
	var gate: Node = (load("res://scenes/environment/env_level_gate.tscn") as PackedScene).instantiate()
	add_child(gate)
	await get_tree().process_frame
	var label: CanvasItem = gate.get_node_or_null("SignLabel") as CanvasItem
	var board: CanvasItem = gate.get_node_or_null("SignBoard") as CanvasItem
	print("[P43] gate sign_text='", gate.get("sign_text"), "' label_vis=", label.visible, " board_vis=", board.visible)
	ok = ok and String(gate.get("sign_text")).is_empty() and not label.visible and not board.visible
	gate.queue_free()

	# --- (2b) Semua gerbang di level memakai sign kosong ---
	var all_empty: bool = true
	for g: Node in lvl.find_children("*", "Area2D", true, false):
		if g.get_script() == load("res://scripts/env_level_gate.gd"):
			if not String(g.get("sign_text")).is_empty():
				all_empty = false
				print("[P43] gerbang masih ada label: ", g.name, " = ", g.get("sign_text"))
	print("[P43] lvl_prolog2 semua gerbang tanpa label=", all_empty)
	ok = ok and all_empty
	lvl.queue_free()

	print("[P43] RESULT=", "PASS" if ok else "FAIL")

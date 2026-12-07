extends SceneTree
## Focused bush-hide probe: enter/exit a bush, verify is_hidden toggles and the
## enemy ignores a hidden player standing in its view.

var map: Node2D
var player: Node2D
var enemy: Node2D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var packed: PackedScene = load("res://scenes/maps/LEVEL_1.tscn") as PackedScene
	map = packed.instantiate() as Node2D
	root.add_child(map)
	current_scene = map
	await process_frame
	await process_frame
	player = map.find_child("Player", true, false) as Node2D
	enemy = map.find_child("EnemyPatrol1", true, false) as Node2D
	var bushes: Array[Node] = []
	for child: Node in map.get_children():
		var s := child.get_script() as Script
		if s != null and s.resource_path.ends_with("env_bush.gd"):
			bushes.append(child)
	print("[B] bushes=", bushes.size())
	var bush: Node2D = bushes[4]
	# Put player at the bush's collision center (child CollisionShape2D).
	var shape_node: Node2D = bush.get_node("CollisionShape2D")
	player.global_position = shape_node.global_position
	for i: int in range(6):
		await physics_frame
	print("[B] inside at=", player.global_position, " hidden=", player.get("is_hidden"),
		" shape_center=", shape_node.global_position)
	# Freeze enemy patrol so it cannot wander, then test detection while hidden.
	enemy.set("_dialog_active", true)
	enemy.global_position = player.global_position + Vector2(0, -80)
	enemy.set("facing", Vector2.DOWN)
	enemy.set("detection", 0.0)
	await create_timer(1.0).timeout
	print("[B] enemy sees hidden? detection=", enemy.get("detection"),
		" state=", enemy.get("_state"))
	# Leave bush -> should become visible and detection rise.
	player.global_position = shape_node.global_position + Vector2(0, -80)
	for i: int in range(3):
		await physics_frame
	print("[B] outside hidden=", player.get("is_hidden"))
	enemy.set("_dialog_active", false)
	await create_timer(1.0).timeout
	print("[B] after visible detection=", enemy.get("detection"),
		" state=", enemy.get("_state"))
	quit()

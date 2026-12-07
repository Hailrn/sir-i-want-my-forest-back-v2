extends SceneTree
## Integration probe for LEVEL_1: enemy patrol movement, bush hide,
## camera/evidence/palm objectives, planting, and night phase.

var map: Node2D
var player: Node2D
var enemy: Node2D
var objectives: Node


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
	objectives = map.find_child("LevelObjectives", true, false)
	print("[T] phase=", root.get_node("GameState").get("phase"), " enemy=", enemy.position)

	# 1) Enemy patrol movement.
	var start: Vector2 = enemy.global_position
	var max_dist := 0.0
	for i: int in range(12):
		await create_timer(0.5).timeout
		max_dist = maxf(max_dist, start.distance_to(enemy.global_position))
	print("[T] enemy moved max_dist=%.1f pos=%s state=%s" % [max_dist, enemy.global_position, enemy.get("_state")])

	# 2) Bush hide toggle.
	var bush: Node2D = map.find_child("Bush5", true, false) as Node2D
	var inside: Vector2 = bush.global_position + Vector2(0, -13)
	player.global_position = inside
	await physics_frame
	await physics_frame
	print("[T] bush hidden_inside=", player.get("is_hidden"), " at=", inside)
	player.global_position = inside + Vector2(260, 0)
	await physics_frame
	await physics_frame
	print("[T] bush hidden_outside=", player.get("is_hidden"))

	# 3) Camera & evidence objectives.
	var cam: Node = map.find_child("Camera1", true, false)
	cam.call("interact", player)
	await process_frame
	var ev: Node = map.find_child("Evidence1", true, false)
	ev.call("interact", player)
	await process_frame
	_print_objectives("after camera+evidence")

	# 4) Harvest one palm then plant a sapling on the soil.
	var palm: Node = map.find_child("sawit", true, false)
	palm.call("interact", player)
	await process_frame
	await process_frame
	_print_objectives("after harvest")
	var soil: Node = null
	for child: Node in map.get_children():
		var s := child.get_script() as Script
		if s != null and s.resource_path.ends_with("env_soil_patch.gd"):
			soil = child
			break
	print("[T] soil_patch=", soil != null)
	if soil != null:
		var gs: Node = root.get_node("GameState")
		var before: int = int(gs.get("forest_health"))
		soil.call("interact", player)
		await process_frame
		await process_frame
		print("[T] forest_health %d -> %d" % [before, int(gs.get("forest_health"))])
		_print_objectives("after plant")

	# 5) Detection: put player in front of enemy.
	player.set("is_hidden", false)
	var dir: Vector2 = enemy.get("facing")
	var probe_pos: Vector2 = enemy.global_position + dir * 90.0
	player.global_position = probe_pos
	var peak := 0.0
	for i: int in range(10):
		await create_timer(0.25).timeout
		peak = maxf(peak, float(enemy.get("detection")))
	print("[T] detection peak=%.2f state=%s player=%s" % [peak, enemy.get("_state"), player.global_position])
	print("[T] DONE")
	quit()


func _print_objectives(tag: String) -> void:
	if objectives == null:
		return
	var state: Array = objectives.call("get_objectives_state")
	var parts: Array[String] = []
	for obj: Dictionary in state:
		parts.append("%s=%d/%d" % [obj["id"], obj["count"], obj["required"]])
	print("[T] objectives ", tag, ": ", ", ".join(parts))

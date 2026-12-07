extends SceneTree
## Capture the enemy flashlight on/off at night and compare lit pixels.

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var packed: PackedScene = load("res://scenes/maps/LEVEL_1.tscn") as PackedScene
	var map: Node2D = packed.instantiate() as Node2D
	root.add_child(map)
	current_scene = map
	await process_frame
	await process_frame
	var player: Node2D = map.find_child("Player", true, false) as Node2D
	var enemy: Node2D = map.find_child("EnemyPatrol1", true, false) as Node2D
	var fl: PointLight2D = enemy.get_node("VisionArea/Flashlight") as PointLight2D
	var cam: Camera2D = player.get_node("Camera2D") as Camera2D
	# Freeze the patrol and stage the enemy above the player, facing down.
	enemy.set("_dialog_active", true)
	enemy.global_position = Vector2(0, -40)
	enemy.set("facing", Vector2.DOWN)
	player.global_position = Vector2(0, 140)
	await create_timer(1.2).timeout
	cam.reset_smoothing()
	await process_frame
	await process_frame
	_print_stats("on", root.get_texture().get_image())
	root.get_texture().get_image().save_png("res://docs/logs/58_level1_enemy_flashlight_on.png")
	fl.energy = 0.0
	await process_frame
	await process_frame
	_print_stats("off", root.get_texture().get_image())
	root.get_texture().get_image().save_png("res://docs/logs/59_level1_enemy_flashlight_off.png")
	quit()


func _print_stats(tag: String, img: Image) -> void:
	# Region below the enemy (light pool), screen-center area.
	var sum := 0.0
	var warm := 0
	var n := 0
	for y: int in range(200, 420):
		for x: int in range(500, 780):
			var c := img.get_pixel(x, y)
			sum += 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
			if c.r > 0.45 and c.g > 0.35 and c.b < 0.45:
				warm += 1
			n += 1
	print("[L] %s mean_lum=%.3f warm=%d" % [tag, sum / float(n), warm])

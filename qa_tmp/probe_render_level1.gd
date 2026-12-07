extends SceneTree
## Windowed render probe for charts/maps/LEVEL_1 night level.
## Saves screenshots and prints lighting/phase diagnostics.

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
	var gs: Node = root.get_node("GameState")
	var darkness: CanvasModulate = map.find_child("EnvDarkness", true, false) as CanvasModulate
	var cam: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
	print("[R] phase=", gs.get("phase"), " darkness=", darkness.color if darkness != null else "n/a")
	var fl: PointLight2D = enemy.get_node_or_null("VisionArea/Flashlight") as PointLight2D
	print("[R] enemy_flashlight=", fl != null, " energy=", fl.energy if fl != null else -1.0)
	var lamps: Array[Node] = []
	for child: Node in map.get_children():
		var s := child.get_script() as Script
		if s != null and s.resource_path.ends_with("env_lamp.gd"):
			lamps.append(child)
	print("[R] lamps=", lamps.size())
	for i: int in range(mini(3, lamps.size())):
		var l := lamps[i].get_node_or_null("Light") as PointLight2D
		print("  lamp%d energy=%.2f" % [i, l.energy if l != null else -1.0])
	# Let phase fade + camera settle.
	await create_timer(1.2).timeout
	if cam != null:
		cam.reset_smoothing()
	await process_frame
	var img: Image = root.get_texture().get_image()
	img.save_png("res://docs/logs/53_level1_night_spawn.png")
	print("[R] saved spawn shot ", img.get_size())
	_print_screen(player, enemy, img, "spawn")
	# Move near an evidence + enemy pocket.
	player.global_position = Vector2(220, 40)
	if cam != null:
		cam.reset_smoothing()
	await create_timer(0.8).timeout
	await process_frame
	img = root.get_texture().get_image()
	img.save_png("res://docs/logs/54_level1_night_enemy.png")
	print("[R] saved enemy shot ", img.get_size())
	_print_screen(player, enemy, img, "enemy-view")
	# Bush hide view.
	player.global_position = Vector2(-63, 104)
	if cam != null:
		cam.reset_smoothing()
	await create_timer(0.4).timeout
	await process_frame
	img = root.get_texture().get_image()
	img.save_png("res://docs/logs/55_level1_night_bush.png")
	print("[R] hidden=", player.get("is_hidden"))
	quit()


func _print_screen(player: Node2D, enemy: Node2D, img: Image, tag: String) -> void:
	for label: String in ["player", "enemy"]:
		var n: Node2D = player if label == "player" else enemy
		var screen: Vector2 = n.get_global_transform_with_canvas().origin
		print("[R] %s %s screen=(%.0f,%.0f) global=%s" % [tag, label, screen.x, screen.y, n.global_position])
		var x := int(screen.x)
		var y := int(screen.y)
		if x >= 2 and y >= 2 and x < img.get_width() - 2 and y < img.get_height() - 2:
			var avg := Vector3.ZERO
			for dy: int in range(-3, 4):
				for dx: int in range(-3, 4):
					var c := img.get_pixel(x + dx, y + dy)
					avg += Vector3(c.r, c.g, c.b)
			avg /= 49.0
			print("    pixel7x7=(%.3f,%.3f,%.3f)" % [avg.x, avg.y, avg.z])

extends SceneTree
## Isolate the Player sprite from LEVEL_1 art to confirm it renders.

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
	for child: Node in map.get_children():
		if child == player:
			continue
		if child is CanvasLayer:
			continue
		if child is Node2D:
			(child as Node2D).visible = false
	var darkness: CanvasModulate = map.find_child("EnvDarkness", true, false) as CanvasModulate
	if darkness != null:
		darkness.color = Color.WHITE
		darkness.set_process(false)
	var cam: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
	cam.reset_smoothing()
	var spr: AnimatedSprite2D = player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	print("[I] anim=", spr.animation, " visible=", spr.visible, " frames=", spr.sprite_frames != null,
		" tex_size=", spr.sprite_frames.get_frame_texture(spr.animation, spr.frame).get_size() if spr.sprite_frames != null else "?",
		" scale=", spr.scale)
	print("[I] player_screen=", player.get_global_transform_with_canvas().origin)
	await create_timer(0.5).timeout
	await process_frame
	var img: Image = root.get_texture().get_image()
	img.save_png("res://docs/logs/56_level1_player_isolated.png")
	# Count pixels that differ from the clear color (default #4d4d4d).
	var varied := 0
	var colors := {}
	for y: int in range(200, 520):
		for x: int in range(520, 760):
			var c := img.get_pixel(x, y)
			if absf(c.r - 0.30) > 0.05 or absf(c.g - 0.30) > 0.05 or absf(c.b - 0.30) > 0.05:
				varied += 1
				var key := "%d,%d,%d" % [int(c.r * 16), int(c.g * 16), int(c.b * 16)]
				colors[key] = colors.get(key, 0) + 1
	print("[I] varied_center_px=", varied)
	var keys: Array = colors.keys()
	keys.sort_custom(func(a, b): return colors[a] > colors[b])
	for i: int in range(mini(8, keys.size())):
		print("  color ", keys[i], " x", colors[keys[i]])
	quit()

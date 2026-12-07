extends SceneTree
## Diagnose dark player rendering: print modifiers, then capture with
## player z_index raised and (separately) with darkness forced white.

var map: Node2D
var player: Node2D
var darkness: CanvasModulate
var cam: Camera2D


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
	darkness = map.find_child("EnvDarkness", true, false) as CanvasModulate
	cam = player.get_node("Camera2D") as Camera2D
	var spr: AnimatedSprite2D = player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	print("[Z] player z=", player.z_index, " modulate=", player.modulate, " self=", player.self_modulate,
		" visible=", player.visible)
	print("[Z] sprite z=", spr.z_index, " modulate=", spr.modulate, " self=", spr.self_modulate,
		" visible=", spr.visible, " anim=", spr.animation, " frame=", spr.frame)
	await create_timer(1.2).timeout
	cam.reset_smoothing()
	await process_frame
	_sample("before", root.get_texture().get_image())
	# Raise player above all map art (art max z = 1).
	player.z_index = 10
	await process_frame
	await process_frame
	_sample("z10", root.get_texture().get_image())
	# Force full brightness after the phase tween finished.
	darkness.color = Color.WHITE
	await process_frame
	await process_frame
	_sample("white", root.get_texture().get_image())
	# Save final for inspection.
	root.get_texture().get_image().save_png("res://docs/logs/57_level1_player_z10.png")
	quit()


func _sample(tag: String, img: Image) -> void:
	var m := Vector3.ZERO
	var mx := 0.0
	var n := 0
	for y: int in range(323, 362):
		for x: int in range(626, 655):
			var c := img.get_pixel(x, y)
			m += Vector3(c.r, c.g, c.b)
			mx = maxf(mx, maxf(c.r, maxf(c.g, c.b)))
			n += 1
	m /= float(n)
	print("[Z] %s sprite_rect_mean=(%.2f,%.2f,%.2f) max=%.2f darkness=%s" % [
		tag, m.x, m.y, m.z, mx, darkness.color])

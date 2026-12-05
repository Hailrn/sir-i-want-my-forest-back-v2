extends Node
## Probe sementara: render lvl_prolog.tscn dengan skrip cutscene DIMATIKAN,
## supaya bisa melihat pose statis bus (aset baru) di atas jalan.

func _ready() -> void:
	_run.call_deferred()


func _shot(prolog: Node2D, center: Vector2, zoom: float, path: String) -> void:
	var cam: Camera2D = Camera2D.new()
	cam.position = center
	cam.zoom = Vector2(zoom, zoom)
	add_child(cam)
	cam.make_current()
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("[SHOT] ", path, " center=", center, " zoom=", zoom)
	cam.queue_free()


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1600, 900))

	var bg := ColorRect.new()
	bg.color = Color(0.14, 0.16, 0.2)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	layer.add_child(bg)

	var prolog: Node2D = (load("res://scenes/levels/lvl_prolog.tscn") as PackedScene).instantiate() as Node2D
	prolog.set_script(null)
	add_child(prolog)
	var ccam: Node = prolog.get_node_or_null("CutsceneCamera")
	if ccam is Camera2D:
		(ccam as Camera2D).enabled = false

	var bus: Node2D = prolog.get_node_or_null("Bus") as Node2D
	print("[BUS] pos=", bus.global_position if bus != null else Vector2.ZERO)
	if bus != null:
		for c: Node in bus.get_children():
			if c is AnimatedSprite2D:
				var anim: AnimatedSprite2D = c as AnimatedSprite2D
				print("[BUS-ANIM] ", c.name, " frames=", anim.sprite_frames.get_frame_count("idle"), " scale=", anim.scale, " offset=", anim.offset)
	# Pindahkan Disa ke depan bus agar proporsi manusia vs bus terlihat.
	var player: Node2D = prolog.get_node_or_null("Player") as Node2D
	if player != null:
		player.visible = true
		player.global_position = Vector2(-60, 70)
	await get_tree().process_frame
	await get_tree().process_frame

	await _shot(prolog, Vector2(-193, 28), 1.6, "res://qa_tmp/shot_prolog_bus_close.png")
	await _shot(prolog, Vector2(-40, 0), 0.85, "res://qa_tmp/shot_prolog_bus_wide.png")
	print("[SHOT] done")
	get_tree().quit()

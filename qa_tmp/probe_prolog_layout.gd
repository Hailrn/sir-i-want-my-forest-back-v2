extends Node
## Probe sementara: render lvl_prolog.tscn dengan skrip cutscene DIMATIKAN, lalu
## gambar posisi marker (spawn, WalkPath, ExitPoint), Ibu, dan Player agar
## koordinat jalur prolog bisa ditata dengan melihat.

class Topo extends Node2D:
	var points: Array = []  # Array of Dictionary {pos, color, label}

	func _draw() -> void:
		var font: Font = ThemeDB.fallback_font
		for entry: Dictionary in points:
			var p: Vector2 = entry["pos"]
			var c: Color = entry["color"]
			draw_circle(p, 9.0, c)
			draw_arc(p, 9.0, 0.0, TAU, 20, Color(0, 0, 0, 0.85), 1.5, true)
			draw_string(font, p + Vector2(12, -12), String(entry["label"]),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 1))


func _ready() -> void:
	_run.call_deferred()


func _shot(_prolog: Node2D, center: Vector2, zoom: float, path: String) -> void:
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

	var prolog: Node2D = (load("res://scenes/levels/lvl_prolog.tscn") as PackedScene).instantiate() as Node2D
	prolog.set_script(null)
	add_child(prolog)
	for c: Node in prolog.get_children():
		if c is Camera2D:
			(c as Camera2D).enabled = false

	var topo := Topo.new()
	prolog.add_child(topo)

	var spawn: Node = prolog.get_node_or_null("default")
	if spawn is Marker2D:
		topo.points.append({"pos": (spawn as Marker2D).position, "color": Color(0.3, 1, 0.4), "label": "spawn"})
	var walk: Node = prolog.get_node_or_null("WalkPath")
	if walk != null:
		for c: Node in walk.get_children():
			if c is Marker2D:
				topo.points.append({"pos": (c as Marker2D).position, "color": Color(1, 0.85, 0.2), "label": String(c.name)})
	var ex: Node = prolog.get_node_or_null("ExitPoint")
	if ex is Marker2D:
		topo.points.append({"pos": (ex as Marker2D).position, "color": Color(1, 0.4, 0.35), "label": "Exit"})
	var ibu: Node = prolog.get_node_or_null("Ibu")
	if ibu is Node2D:
		topo.points.append({"pos": (ibu as Node2D).position, "color": Color(1, 0.4, 1), "label": "Ibu"})
	var player: Node = prolog.get_node_or_null("Player")
	if player is Node2D:
		topo.points.append({"pos": (player as Node2D).position, "color": Color(0.4, 0.7, 1), "label": "Disa"})

	await get_tree().process_frame
	await get_tree().process_frame
	topo.queue_redraw()

	await _shot(prolog, Vector2(-40, -40), 0.62, "res://qa_tmp/shot_prolog_layout_wide.png")
	await _shot(prolog, Vector2(250, -100), 1.0, "res://qa_tmp/shot_prolog_layout_mid.png")
	print("[SHOT] done")
	get_tree().quit()

extends Node
## Probe sementara: render lvl_village.tscn + grid koordinat + posisi marker NPC,
## untuk menata jalur auto-walk prolog 2 (Disa menghampiri Ibu).

class Topo extends Node2D:
	var points: Array = []
	var grid_origin: Vector2 = Vector2.ZERO
	var grid_step: float = 100.0
	var grid_extent: Vector2 = Vector2(1900, 1000)

	func _draw() -> void:
		var font: Font = ThemeDB.fallback_font
		# Grid.
		var x0: float = grid_origin.x - grid_extent.x * 0.5
		var x1: float = grid_origin.x + grid_extent.x * 0.5
		var y0: float = grid_origin.y - grid_extent.y * 0.5
		var y1: float = grid_origin.y + grid_extent.y * 0.5
		var x: float = floorf(x0 / grid_step) * grid_step
		while x <= x1:
			draw_line(Vector2(x, y0), Vector2(x, y1), Color(1, 1, 1, 0.10), 1.0)
			draw_string(font, Vector2(x + 2, grid_origin.y + 14), "%d" % int(x),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.9, 0.9, 0.5, 0.8))
			x += grid_step
		var y: float = floorf(y0 / grid_step) * grid_step
		while y <= y1:
			draw_line(Vector2(x0, y), Vector2(x1, y), Color(1, 1, 1, 0.10), 1.0)
			draw_string(font, Vector2(grid_origin.x + 2, y - 2), "%d" % int(y),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.9, 0.9, 0.5, 0.8))
			y += grid_step
		# Marker.
		for entry: Dictionary in points:
			var p: Vector2 = entry["pos"]
			var c: Color = entry["color"]
			draw_circle(p, 9.0, c)
			draw_arc(p, 9.0, 0.0, TAU, 20, Color(0, 0, 0, 0.85), 1.5, true)
			draw_string(font, p + Vector2(12, -12), String(entry["label"]),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 1))


func _ready() -> void:
	_run.call_deferred()


func _shot(center: Vector2, zoom: float, path: String) -> void:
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

	var village: Node2D = (load("res://scenes/levels/lvl_village.tscn") as PackedScene).instantiate() as Node2D
	add_child(village)
	for c: Node in village.get_children():
		if c is Camera2D:
			(c as Camera2D).enabled = false
	var player: Node = village.get_node_or_null("Player")
	if player != null:
		var pcam: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
		if pcam != null:
			pcam.enabled = false

	var topo := Topo.new()
	village.add_child(topo)
	topo.grid_origin = Vector2.ZERO

	var labels: Array = [
		["default", Color(0.3, 1, 0.4)],
		["Ibu", Color(1, 0.4, 1)],
		["Player", Color(0.4, 0.7, 1)],
		["NpcMission", Color(1, 0.9, 0.3)],
		["NpcWage", Color(1, 0.9, 0.3)],
		["Shop", Color(0.9, 0.6, 1)],
		["DepartDoor", Color(1, 0.4, 0.35)],
		["Level2Door", Color(1, 0.4, 0.35)],
		["Level3Door", Color(1, 0.4, 0.35)],
	]
	for entry: Array in labels:
		var node: Node = village.get_node_or_null(String(entry[0]))
		if node is Node2D:
			topo.points.append({"pos": (node as Node2D).position, "color": entry[1], "label": String(entry[0])})

	await get_tree().process_frame
	await get_tree().process_frame
	topo.queue_redraw()

	await _shot(Vector2(-120, 120), 0.62, "res://qa_tmp/shot_village_intro_wide.png")
	await _shot(Vector2(-230, 180), 1.25, "res://qa_tmp/shot_village_intro_mid.png")
	print("[SHOT] done")
	get_tree().quit()

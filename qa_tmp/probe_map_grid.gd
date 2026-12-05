extends Node2D
## Render village_map dengan grid koordinat dunia tiap 100 px + label.

var map: Node2D

func _ready() -> void:
	DisplayServer.window_set_size(Vector2i(1600, 900))
	_run.call_deferred()

func _run() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.13, 0.15, 0.19)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := CanvasLayer.new(); l.layer = -1; add_child(l); l.add_child(bg)
	map = (load("res://scenes/maps/village_map.tscn") as PackedScene).instantiate() as Node2D
	add_child(map)
	await get_tree().process_frame
	var b := _bounds(map)
	var center := b.get_center()
	var zoom := minf(1600.0 / maxf(b.size.x, 1.0), 900.0 / maxf(b.size.y, 1.0)) * 0.92
	var cam := Camera2D.new(); cam.zoom = Vector2(zoom, zoom); cam.position = center
	add_child(cam); cam.make_current()
	print("[GRID] bounds=", b, " center=", center, " zoom=", zoom)
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://qa_tmp/shot_map_grid.png")
	print("[SHOT] done")
	get_tree().quit()

func _bounds(n: Node) -> Rect2:
	var r := Rect2()
	var first := true
	for c in n.get_children():
		if c is TileMapLayer:
			var used: Rect2i = (c as TileMapLayer).get_used_rect()
			var ts: Vector2i = (c as TileMapLayer).tile_set.tile_size
			var mins := Vector2(INF, INF); var maxs := Vector2(-INF, -INF)
			for cx in [used.position.x, used.position.x + used.size.x]:
				for cy in [used.position.y, used.position.y + used.size.y]:
					var w: Vector2 = (c as TileMapLayer).map_to_local(Vector2i(cx, cy))
					mins = mins.min(w); maxs = maxs.max(w)
			maxs += Vector2(ts.x, ts.y)
			var rr := Rect2(mins, maxs - mins)
			r = rr if first else r.merge(rr); first = false
	return r

func _draw() -> void:
	var font := ThemeDB.fallback_font
	for x in range(-900, 1000, 100):
		draw_line(Vector2(x, -700), Vector2(x, 500), Color(1, 0.3, 0.3, 0.35), 1.0)
		draw_string(font, Vector2(x + 2, -690), str(x), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 0.6, 0.6))
	for y in range(-700, 500, 100):
		draw_line(Vector2(-900, y), Vector2(1000, y), Color(0.3, 0.6, 1, 0.35), 1.0)
		draw_string(font, Vector2(-894, y - 3), str(y), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.6, 0.8, 1))

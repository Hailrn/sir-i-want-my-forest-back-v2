extends Node
## Probe sementara: render village_map.tscn untuk melihat kerangka + skala.

var _has: bool = false
var _rect: Rect2 = Rect2()


func _ready() -> void:
	_run.call_deferred()


func _add_rect(r: Rect2) -> void:
	if not _has:
		_rect = r
		_has = true
	else:
		_rect = _rect.merge(r)


func _visit(node: Node) -> void:
	if node is Sprite2D and (node as Sprite2D).texture != null:
		var sp: Sprite2D = node as Sprite2D
		var lr: Rect2 = sp.get_rect()
		var gt: Transform2D = sp.global_transform
		var pts: Array[Vector2] = [
			gt * lr.position,
			gt * (lr.position + Vector2(lr.size.x, 0.0)),
			gt * (lr.position + Vector2(0.0, lr.size.y)),
			gt * (lr.position + lr.size),
		]
		var rr: Rect2 = Rect2(pts[0], Vector2.ZERO)
		for p: Vector2 in pts:
			rr = rr.expand(p)
		_add_rect(rr)
	elif node is TileMapLayer:
		var layer: TileMapLayer = node as TileMapLayer
		var used: Rect2i = layer.get_used_rect()
		if used.size.x > 0:
			var ts: Vector2i = layer.tile_set.tile_size
			var mins: Vector2 = Vector2(INF, INF)
			var maxs: Vector2 = Vector2(-INF, -INF)
			for cx: int in [used.position.x, used.position.x + used.size.x]:
				for cy: int in [used.position.y, used.position.y + used.size.y]:
					var w: Vector2 = layer.map_to_local(Vector2i(cx, cy))
					mins = mins.min(w)
					maxs = maxs.max(w)
			maxs += Vector2(float(ts.x), float(ts.y))
			_add_rect(Rect2(mins, maxs - mins))
	for c: Node in node.get_children():
		_visit(c)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1600, 900))
	var map := (load("res://scenes/maps/village_map.tscn") as PackedScene).instantiate()
	add_child(map)
	await get_tree().process_frame
	await get_tree().process_frame

	_visit(map)
	var b: Rect2 = _rect
	print("[MAP] content bounds=", b)

	var bg := ColorRect.new()
	bg.color = Color(0.16, 0.18, 0.22)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	layer.add_child(bg)

	var cam := Camera2D.new()
	var center: Vector2 = b.get_center()
	var zoom: float = minf(1600.0 / maxf(b.size.x, 1.0), 900.0 / maxf(b.size.y, 1.0)) * 0.92
	cam.zoom = Vector2(zoom, zoom)
	cam.position = center
	add_child(cam)
	cam.make_current()
	print("[MAP] camera center=", center, " zoom=", zoom)
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://qa_tmp/shot_village_map_after.png")
	print("[SHOT] done")
	get_tree().quit()

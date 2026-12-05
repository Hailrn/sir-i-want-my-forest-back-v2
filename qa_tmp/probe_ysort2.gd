extends Node2D
## Bandingkan wadah: Node (plain), Node2D tanpa y_sort, Node2D dengan y_sort.

func _rect(col: Color, pos: Vector2, size: Vector2) -> Polygon2D:
	var p := Polygon2D.new(); p.color = col
	p.polygon = PackedVector2Array([Vector2(-size.x/2,-size.y/2), Vector2(size.x/2,-size.y/2), Vector2(size.x/2,size.y/2), Vector2(-size.x/2,size.y/2)])
	p.position = pos; return p

func _make(kind: String) -> void:
	for c in get_children():
		if c is Camera2D: continue
		c.queue_free()
	var cam := Camera2D.new(); cam.position = Vector2(0, 200); add_child(cam); cam.make_current()
	var wadah: Node
	if kind == "node":
		wadah = Node.new()
	elif kind == "node2d":
		wadah = Node2D.new()
	else:
		var n := Node2D.new(); n.y_sort_enabled = true; wadah = n
	add_child(wadah)
	wadah.add_child(_rect(Color(1,0,0), Vector2(0, 400), Vector2(300, 300)))
	add_child(_rect(Color(0,1,0), Vector2(0, 200), Vector2(200, 200)))
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var c := img.get_pixel(img.get_width()/2, img.get_height()/2)
	print("[CASE] ", kind, " -> ", "RED (flatten/sorted)" if c.r > c.g else "GREEN (block)")

func _ready() -> void:
	DisplayServer.window_set_size(Vector2i(400, 400))
	await _make("node")
	await _make("node2d")
	await _make("node2d_ysort")
	get_tree().quit()

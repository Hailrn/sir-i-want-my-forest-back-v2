extends Node2D
## Uji apakah Y-sort Godot 4 "flatten" antar grup bersarang.
## Grup (y=0) berisi sprite di y=+400 (merah). Player sprite di y=+200 (hijau).
## Jika flatten global: merah (y400) menutup hijau (y200).
## Jika block-based: grup (y0) digambar dulu -> hijau menutup merah.

func _make_rect(col: Color, pos: Vector2, size: Vector2) -> Polygon2D:
	var p := Polygon2D.new()
	p.color = col
	p.polygon = PackedVector2Array([Vector2(-size.x/2,-size.y/2), Vector2(size.x/2,-size.y/2), Vector2(size.x/2,size.y/2), Vector2(-size.x/2,size.y/2)])
	p.position = pos
	return p

func _ready() -> void:
	DisplayServer.window_set_size(Vector2i(400, 400))
	var cam := Camera2D.new(); cam.position = Vector2(0, 200); add_child(cam); cam.make_current()
	var group := Node2D.new(); group.y_sort_enabled = true; add_child(group)
	var g2 := Node2D.new(); g2.y_sort_enabled = true; group.add_child(g2)
	g2.add_child(_make_rect(Color(1,0,0), Vector2(0, 400), Vector2(300, 300)))
	add_child(_make_rect(Color(0,1,0), Vector2(0, 200), Vector2(200, 200)))
	_run.call_deferred()

func _run() -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var c := img.get_pixel(img.get_width()/2, img.get_height()/2)
	print("[YSORT] center pixel=", c, " (hijau=block-based, merah=flatten global)")
	get_tree().quit()

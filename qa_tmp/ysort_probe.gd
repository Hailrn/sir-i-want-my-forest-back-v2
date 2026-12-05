extends Node2D

var _bands: Array = []   # [label, red_sprite, green_sprite, band_center_x]

func _mk_white() -> ImageTexture:
	var im := Image.create(1, 1, false, Image.FORMAT_RGB8)
	im.fill(Color.WHITE)
	return ImageTexture.create_from_image(im)

func _spr(tex: ImageTexture, col: Color, pos: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex; s.modulate = col; s.centered = false
	s.position = pos; s.scale = Vector2(260, 260)
	return s

func _ready() -> void:
	y_sort_enabled = true
	var cam := Camera2D.new(); cam.position = Vector2(0, 150); cam.zoom = Vector2(0.8, 0.8)
	add_child(cam); cam.make_current()
	var tex := _mk_white()
	var centers: Array = [-600.0, -200.0, 200.0, 600.0]

	# band 0: direct children of root
	_bands.append(["direct", _spr(tex, Color(1,0,0), Vector2(-600-130, 100)), _spr(tex, Color(0,1,0), Vector2(-600-130, -100)), -600.0])
	add_child(_bands[0][1]); add_child(_bands[0][2])

	# band 1: under a plain Node
	var g1 := Node.new(); add_child(g1)
	_bands.append(["plainNode", _spr(tex, Color(1,0,0), Vector2(-200-130, 100)), _spr(tex, Color(0,1,0), Vector2(-200-130, -100)), -200.0])
	g1.add_child(_bands[1][1]); g1.add_child(_bands[1][2])

	# band 2: under a Node2D with y_sort_enabled
	var g2 := Node2D.new(); g2.y_sort_enabled = true; add_child(g2)
	_bands.append(["Node2D+ys", _spr(tex, Color(1,0,0), Vector2(200-130, 100 - g2.global_position.y)), _spr(tex, Color(0,1,0), Vector2(200-130, -100)), 200.0])
	g2.add_child(_bands[2][1]); g2.add_child(_bands[2][2])

	# band 3: two separate Node2D+ys groups (red in A, green in B)
	var ga := Node2D.new(); ga.y_sort_enabled = true; add_child(ga)
	var gb := Node2D.new(); gb.y_sort_enabled = true; add_child(gb)
	_bands.append(["twoGroups", _spr(tex, Color(1,0,0), Vector2(600-130, 100)), _spr(tex, Color(0,1,0), Vector2(600-130, -100)), 600.0])
	ga.add_child(_bands[3][1]); gb.add_child(_bands[3][2])

	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://qa_tmp/ysort_probe.png")
	var w := img.get_width(); var h := img.get_height()
	var order := [0, 1, 2, 3]   # bands are left->right
	for bi: int in order:
		var band: Array = _bands[bi]
		var label: String = band[0]
		var x0 := bi * w / 4; var x1 := (bi + 1) * w / 4
		var rmin := Vector2i(999999, 999999); var rmax := Vector2i(-1, -1)
		var gmin := Vector2i(999999, 999999); var gmax := Vector2i(-1, -1)
		for y in h:
			for x in range(x0, x1):
				var c := img.get_pixel(x, y)
				if c.r > 0.6 and c.g < 0.3:
					rmin.x = min(rmin.x, x); rmin.y = min(rmin.y, y); rmax.x = max(rmax.x, x); rmax.y = max(rmax.y, y)
				elif c.g > 0.6 and c.r < 0.3:
					gmin.x = min(gmin.x, x); gmin.y = min(gmin.y, y); gmax.x = max(gmax.x, x); gmax.y = max(gmax.y, y)
		var top := "?"
		if rmax.x >= 0 and gmax.x >= 0:
			var ovl_top: int = max(rmin.y, gmin.y)
			var ovl_bot: int = min(rmax.y, gmax.y)
			var sx: int = (max(rmin.x, gmin.x) + min(rmax.x, gmax.x)) / 2
			var sy: int = (ovl_top + ovl_bot) / 2
			var cc := img.get_pixel(sx, sy)
			top = "RED(sorted)" if cc.r > 0.6 else ("GREEN(unsorted)" if cc.g > 0.6 else str(cc))
		print("[BAND %-10s] red=" % label, rmin, rmax, " green=", gmin, gmax, " -> overlap top=", top)
	get_tree().quit()

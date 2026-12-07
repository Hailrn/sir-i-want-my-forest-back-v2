extends SceneTree
## Print ground bounds + used cells summary for LEVEL_1.

func _initialize() -> void:
	var packed: PackedScene = load("res://scenes/maps/LEVEL_1.tscn") as PackedScene
	var map: Node2D = packed.instantiate() as Node2D
	root.add_child(map)
	current_scene = map
	await process_frame
	for child: Node in map.get_children():
		if child is TileMapLayer:
			var layer := child as TileMapLayer
			var used: Rect2i = layer.get_used_rect()
			print("tile used rect: %s size=%s" % [used, used.size])
			print("top-left local: %s" % layer.map_to_local(used.position))
			print("bottom-right local: %s" % layer.map_to_local(used.position + used.size))
			print("tile set shape=%d tile_size=%s" % [layer.tile_set.tile_shape, layer.tile_set.tile_size])
			var rows: PackedStringArray = []
			for y: int in range(used.position.y, used.position.y + used.size.y):
				var row := ""
				for x: int in range(used.position.x, used.position.x + used.size.x):
					row += "#" if layer.get_cell_source_id(Vector2i(x, y)) != -1 else "."
				rows.append(row)
			for row: String in rows:
				print(row)
	quit()

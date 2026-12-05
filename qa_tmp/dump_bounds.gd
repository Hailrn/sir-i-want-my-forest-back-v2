extends Node
func _ready() -> void:
	var m: Node2D = (load("res://scenes/maps/village_map.tscn") as PackedScene).instantiate() as Node2D
	add_child(m)
	var layer: TileMapLayer = m.get_node("TileMapLayer") as TileMapLayer
	var used: Array[Vector2i] = layer.get_used_cells()
	var rows := {}
	for c in used:
		if not rows.has(c.y): rows[c.y] = [9999, -9999]
		rows[c.y][0] = mini(rows[c.y][0], c.x); rows[c.y][1] = maxi(rows[c.y][1], c.x)
	for y in range(-28, 26, 2):
		if rows.has(y):
			var xr = rows[y]
			var wx0: float = layer.map_to_local(Vector2i(xr[0], y)).x
			var wx1: float = layer.map_to_local(Vector2i(xr[1], y)).x
			print("[ROW] cell_y=%d world_y=%d cell_x=%d..%d world_x=%.0f..%.0f" % [y, layer.map_to_local(Vector2i(0,y)).y, xr[0], xr[1], wx0, wx1])
	get_tree().quit()

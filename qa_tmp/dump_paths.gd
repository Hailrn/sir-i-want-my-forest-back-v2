extends Node

func _ready() -> void:
	var m: Node2D = (load("res://scenes/maps/village_map.tscn") as PackedScene).instantiate() as Node2D
	add_child(m)
	var layer: TileMapLayer = m.get_node("TileMapLayer") as TileMapLayer
	var used: Array[Vector2i] = layer.get_used_cells()
	var counts := {}
	var atlas_counts := {}
	for c in used:
		var s: int = layer.get_cell_source_id(c)
		counts[s] = int(counts.get(s, 0)) + 1
		var key := "%d@%s" % [s, str(layer.get_cell_atlas_coords(c))]
		atlas_counts[key] = int(atlas_counts.get(key, 0)) + 1
	print("[SRC] ", counts)
	print("[ATLAS] ", atlas_counts)
	# distribution of world Y for path tiles
	var ys := []
	for c in used:
		if layer.get_cell_source_id(c) == 0:
			ys.append(layer.map_to_local(c))
	ys.sort_custom(func(a, b): return a.y < b.y)
	print("[PATH] n=", ys.size(), " first=", ys[0] if ys.size() > 0 else "-", " last=", ys[-1] if ys.size() > 0 else "-")
	get_tree().quit()

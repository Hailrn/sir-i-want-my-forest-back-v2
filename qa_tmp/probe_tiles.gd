extends Node
func _ready() -> void:
	var map := (load("res://scenes/maps/village_map.tscn") as PackedScene).instantiate()
	add_child(map)
	var layer: TileMapLayer = null
	for c: Node in map.get_children():
		if c is TileMapLayer: layer = c; break
	var ts := layer.tile_set
	print("tile_size=", ts.tile_size, " shape=", ts.tile_shape, " layout=", ts.tile_layout, " offset_axis=", ts.tile_offset_axis)
	for x: int in range(-2,4):
		print("y=0 x=",x," -> ", layer.map_to_local(Vector2i(x,0)))
	for y: int in range(-2,4):
		print("x=0 y=",y," -> ", layer.map_to_local(Vector2i(0,y)))
	get_tree().quit()

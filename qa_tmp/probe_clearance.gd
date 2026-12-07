extends SceneTree
## Check clearance at the specific gameplay placements in LEVEL_1.

const POINTS := {
	"player": Vector2(-160, 190),
	"exit": Vector2(-100, 240),
	"enemy_start": Vector2(20, -20),
	"waypoint_a": Vector2(-160, 0),
	"waypoint_b": Vector2(80, 0),
	"camera1": Vector2(100, -20),
	"camera2": Vector2(340, 60),
	"evidence1": Vector2(260, -100),
	"evidence2": Vector2(-340, 60),
}
const RADIUS := 16.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var packed: PackedScene = load("res://scenes/maps/LEVEL_1.tscn") as PackedScene
	var map: Node2D = packed.instantiate() as Node2D
	root.add_child(map)
	current_scene = map
	await process_frame
	var layer: TileMapLayer = null
	for child: Node in map.get_children():
		if child is TileMapLayer:
			layer = child as TileMapLayer
			break
	var shapes: Array = []
	_collect(map, shapes)
	for key: String in POINTS:
		var p: Vector2 = POINTS[key]
		var cell: Vector2i = layer.local_to_map(layer.to_local(p))
		var ground := layer.get_cell_source_id(cell) != -1
		var blocked := ""
		for s: Array in shapes:
			var kind: int = int(s[0])
			var center: Vector2 = s[1]
			var size: Vector2 = s[2]
			if kind == 0:
				var d: float = p.distance_to(center) - size.x
				if d <= RADIUS:
					blocked += " circle@%.0f,%.0f(%.1f)" % [center.x, center.y, d]
			else:
				var half: Vector2 = size * 0.5 + Vector2.ONE * RADIUS
				if absf(p.x - center.x) <= half.x and absf(p.y - center.y) <= half.y:
					blocked += " rect@%.0f,%.0f" % [center.x, center.y]
		print("[C] %-12s %s ground=%s blocked=%s" % [key, p, ground, "none" if blocked == "" else blocked])
	quit()


func _collect(node: Node, out: Array) -> void:
	if node is StaticBody2D:
		for child: Node in node.get_children():
			if child is CollisionShape2D:
				var cs := child as CollisionShape2D
				var shape: Shape2D = cs.shape
				if shape is CircleShape2D:
					out.append([0, cs.global_position, Vector2((shape as CircleShape2D).radius, 0)])
				elif shape is RectangleShape2D:
					out.append([1, cs.global_position, (shape as RectangleShape2D).size])
				elif shape is CapsuleShape2D:
					out.append([0, cs.global_position, Vector2((shape as CapsuleShape2D).height * 0.5, 0)])
	for child: Node in node.get_children():
		_collect(child, out)

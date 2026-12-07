extends SceneTree
## Find walkable pockets in LEVEL_1 for player-sized agents (radius ~16 px).
## Ground = tile cell exists; blocked = static collider shape grown by radius.

const STEP := 16.0
const RADIUS := 16.0
const X0 := -700.0
const Y0 := -320.0
const COLS := 88
const ROWS := 46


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
	print("shapes=", shapes.size())
	var free: Array = []
	for r: int in range(ROWS):
		var row: Array = []
		for c: int in range(COLS):
			var p := Vector2(X0 + (c + 0.5) * STEP, Y0 + (r + 0.5) * STEP)
			row.append(_is_free(layer, shapes, p))
		free.append(row)
	# Flood fill components.
	var seen: Array = []
	for r: int in range(ROWS):
		seen.append([])
		for c: int in range(COLS):
			seen[r].append(false)
	var comps: Array = []
	for r: int in range(ROWS):
		for c: int in range(COLS):
			if not free[r][c] or seen[r][c]:
				continue
			var stack: Array[Vector2i] = [Vector2i(c, r)]
			seen[r][c] = true
			var cells: Array[Vector2i] = []
			while not stack.is_empty():
				var cur: Vector2i = stack.pop_back()
				cells.append(cur)
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var n: Vector2i = cur + d
					if n.x < 0 or n.y < 0 or n.x >= COLS or n.y >= ROWS:
						continue
					if seen[n.y][n.x] or not free[n.y][n.x]:
						continue
					seen[n.y][n.x] = true
					stack.append(n)
			comps.append(cells)
	comps.sort_custom(func(a: Array, b: Array) -> bool: return a.size() > b.size())
	print("components=", comps.size())
	for i: int in range(mini(12, comps.size())):
		var cells: Array = comps[i]
		var sum := Vector2.ZERO
		var mn := Vector2(1e9, 1e9)
		var mx := Vector2(-1e9, -1e9)
		for cell: Vector2i in cells:
			var p := Vector2(X0 + (cell.x + 0.5) * STEP, Y0 + (cell.y + 0.5) * STEP)
			sum += p
			mn = mn.min(p)
			mx = mx.max(p)
		var center: Vector2 = sum / float(cells.size())
		print("  comp %d cells=%d center=(%.0f,%.0f) bounds=(%.0f,%.0f)-(%.0f,%.0f)" % [
			i, cells.size(), center.x, center.y, mn.x, mn.y, mx.x, mx.y])
	# Print coarse grid 40px for orientation ('.' free, '#' blocked).
	print("grid 40px:")
	for r: int in range(0, ROWS, 2):
		var line := ""
		for c: int in range(0, COLS, 2):
			line += "." if free[r][c] else "#"
		print("%5.0f %s" % [Y0 + (r + 1) * STEP, line])
	var probes: Array[Vector2] = [
		Vector2(-100, 190), Vector2(0, 190), Vector2(0, 220), Vector2(40, 200),
		Vector2(-60, 200), Vector2(60, -20), Vector2(40, -20), Vector2(20, -20),
		Vector2(-60, -20), Vector2(0, 20), Vector2(260, -100), Vector2(220, 140),
		Vector2(-340, 60), Vector2(340, 60), Vector2(-420, 20), Vector2(100, -20),
		Vector2(180, 140), Vector2(-380, 60), Vector2(-140, 20), Vector2(-100, 160),
		Vector2(0, 180), Vector2(-140, 150), Vector2(0, 0), Vector2(-100, 0),
		Vector2(200, 0), Vector2(-200, 100), Vector2(100, 100),
		Vector2(-160, 190), Vector2(-200, 200), Vector2(-100, 240), Vector2(0, 240),
		Vector2(100, 200), Vector2(60, 180), Vector2(160, 160), Vector2(220, 100),
		Vector2(-340, 20), Vector2(-420, 60), Vector2(-380, 20), Vector2(180, 20),
		Vector2(218, -160), Vector2(-291, -68), Vector2(-300, -80), Vector2(220, -180),
		Vector2(-120, 0), Vector2(120, 0), Vector2(240, -120), Vector2(-360, 60),
	]
	print("probes:")
	for p: Vector2 in probes:
		var ok := _is_free(layer, shapes, p)
		var nearest := 1e9
		for s: Array in shapes:
			var d: float = p.distance_to(s[1]) - (float(s[2].x) if int(s[0]) == 0 else float(s[2].length()) * 0.5)
			nearest = minf(nearest, d)
		print("  (%.0f,%.0f) free=%s nearest_obstacle=%.0f" % [p.x, p.y, ok, nearest])
	quit()


func _is_free(layer: TileMapLayer, shapes: Array, p: Vector2) -> bool:
	var cell: Vector2i = layer.local_to_map(layer.to_local(p))
	if layer.get_cell_source_id(cell) == -1:
		return false
	for s: Array in shapes:
		var kind: int = int(s[0])
		var center: Vector2 = s[1]
		var size: Vector2 = s[2]
		if kind == 0:
			if p.distance_to(center) <= size.x + RADIUS:
				return false
		else:
			var half: Vector2 = size * 0.5 + Vector2.ONE * RADIUS
			if absf(p.x - center.x) <= half.x and absf(p.y - center.y) <= half.y:
				return false
	return true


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

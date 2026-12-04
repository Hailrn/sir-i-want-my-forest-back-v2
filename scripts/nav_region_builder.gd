extends NavigationRegion2D
## nav_region_builder — membangun `NavigationPolygon` saat runtime dari batas
## area (node pada `bounds_node_path`) dan rintangan statis (`StaticBody2D` di
## bawah `obstacle_root_path`).
##
## Dipakai agar musuh bisa mencari jalur memutar (menghindari tembok/pilar)
## tanpa perlu memanggang nav mesh manual di editor, dan tetap ikut bila layout
## level dipindah. Hanya `StaticBody2D` yang dianggap rintangan — `Area2D`
## (pintu) dan `CharacterBody2D` (pemain, bos) diabaikan.
##
## Bila batas area tidak ditemukan, region dibiarkan kosong dan musuh otomatis
## jatuh ke gerak garis lurus (lihat `enemy_patrol.gd`).

@export var bounds_node_path: NodePath = ^"../Background"
@export var obstacle_root_path: NodePath = ^".."
## Jarak aman dari tepi area (px) agar jalur tidak menempel batas.
@export var edge_margin: float = 16.0
## Jarak tambahan di sekeliling rintangan (px) = radius agen + kelonggaran.
@export var obstacle_margin: float = 12.0
## Jumlah titik saat mengira-ngira rintangan berbentuk lingkaran/kapsul.
@export var circle_segments: int = 12

const MIN_AREA_SIZE: float = 32.0

var _obstruction_count: int = 0


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	_obstruction_count = 0
	var area: Rect2 = _resolve_bounds()
	if area.size.x < MIN_AREA_SIZE or area.size.y < MIN_AREA_SIZE:
		push_warning("[NavRegionBuilder] %s: batas area tidak valid (%s); nav mesh dilewati" % [name, area])
		return
	var inset: float = minf(edge_margin, minf(area.size.x, area.size.y) * 0.25)
	var walkable: Rect2 = area.grow(-inset)

	var source: NavigationMeshSourceGeometryData2D = NavigationMeshSourceGeometryData2D.new()
	source.add_traversable_outline(_rect_outline(walkable))
	for outline: PackedVector2Array in _collect_obstructions():
		source.add_obstruction_outline(outline)

	var poly: NavigationPolygon = NavigationPolygon.new()
	NavigationServer2D.bake_from_source_geometry_data(poly, source)
	navigation_polygon = poly
	print("[NavRegionBuilder] %s: area=(%s, %s) rintangan=%d poligon=%d" % [
		name, walkable.position, walkable.size, _obstruction_count, poly.get_polygon_count()])


# ---------------------------------------------------------------------------
# Batas area
# ---------------------------------------------------------------------------

func _resolve_bounds() -> Rect2:
	var node: Node = get_node_or_null(bounds_node_path)
	if node is Control:
		return (node as Control).get_global_rect()
	if node is TileMapLayer:
		return _tilemap_bounds(node as TileMapLayer)
	return Rect2()


func _tilemap_bounds(layer: TileMapLayer) -> Rect2:
	var used: Rect2i = layer.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return Rect2()
	# Sudut dalam koordinat global (menghormati transform layer).
	var a: Vector2 = layer.to_global(layer.map_to_local(used.position))
	var b: Vector2 = layer.to_global(layer.map_to_local(used.position + used.size))
	return Rect2(a.min(b), (b - a).abs())


# ---------------------------------------------------------------------------
# Rintangan (StaticBody2D)
# ---------------------------------------------------------------------------

func _collect_obstructions() -> Array[PackedVector2Array]:
	var outlines: Array[PackedVector2Array] = []
	var root: Node = get_node_or_null(obstacle_root_path)
	if root != null:
		_walk(root, outlines)
	return outlines


func _walk(node: Node, outlines: Array[PackedVector2Array]) -> void:
	if node is StaticBody2D:
		_collect_body(node as StaticBody2D, outlines)
		return
	for child: Node in node.get_children():
		_walk(child, outlines)


func _collect_body(body: StaticBody2D, outlines: Array[PackedVector2Array]) -> void:
	for child: Node in body.get_children():
		_collect_collider(child, outlines)


## Menelusuri subtree dan mengumpulkan outline dari setiap collider 2D milik
## `StaticBody2D` ini. Objek fisika lain (mis. `Area2D` bantuan) dilewati.
func _collect_collider(node: Node, outlines: Array[PackedVector2Array]) -> void:
	if node is CollisionObject2D:
		return
	if node is CollisionShape2D:
		var shape_outline: PackedVector2Array = _shape_outline(node as CollisionShape2D)
		if not shape_outline.is_empty():
			outlines.append(shape_outline)
			_obstruction_count += 1
		return
	if node is CollisionPolygon2D:
		outlines.append(_polygon_outline(node as CollisionPolygon2D))
		_obstruction_count += 1
		return
	for child: Node in node.get_children():
		_collect_collider(child, outlines)


func _shape_outline(shape_node: CollisionShape2D) -> PackedVector2Array:
	var shape: Shape2D = shape_node.shape
	if shape == null:
		return PackedVector2Array()
	var xf: Transform2D = shape_node.global_transform
	if shape is RectangleShape2D:
		var half: Vector2 = ((shape as RectangleShape2D).size * 0.5) + Vector2.ONE * obstacle_margin
		return PackedVector2Array([
			xf * Vector2(-half.x, -half.y),
			xf * Vector2(half.x, -half.y),
			xf * Vector2(half.x, half.y),
			xf * Vector2(-half.x, half.y),
		])
	if shape is CircleShape2D:
		return _circle_outline(xf, (shape as CircleShape2D).radius + obstacle_margin)
	if shape is CapsuleShape2D:
		var cap: CapsuleShape2D = shape as CapsuleShape2D
		var radius: float = cap.radius + obstacle_margin
		var half_len: float = maxf(cap.height * 0.5 - cap.radius, 0.0)
		var points: PackedVector2Array = PackedVector2Array()
		for i: int in circle_segments:
			var a: float = PI * float(i) / float(circle_segments)
			points.append(xf * (Vector2(cos(a), sin(a)) * radius + Vector2(0.0, -half_len)))
		for i: int in circle_segments:
			var a: float = PI + PI * float(i) / float(circle_segments)
			points.append(xf * (Vector2(cos(a), sin(a)) * radius + Vector2(0.0, half_len)))
		return points
	push_warning("[NavRegionBuilder] %s: bentuk %s belum didukung; dilewati" % [name, shape.get_class()])
	return PackedVector2Array()


func _circle_outline(xf: Transform2D, radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in circle_segments:
		var a: float = TAU * float(i) / float(circle_segments)
		points.append(xf * (Vector2(cos(a), sin(a)) * radius))
	return points


func _polygon_outline(poly_node: CollisionPolygon2D) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in poly_node.polygon:
		points.append(poly_node.global_transform * p)
	return points


func _rect_outline(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		rect.end,
		Vector2(rect.position.x, rect.end.y),
	])

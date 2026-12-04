extends Node2D
## objective_hint — panah penunjuk objektif saat pemain diam (Prompt 19).
##
## Node ini adalah anak `LevelObjectives`. Bila tidak ada kemajuan objektif
## selama `balance.json` §`hint.idle_seconds`, panah ">" muncul di tepi layar
## menunjuk objektif tak selesai terdekat (dicari dari grup di
## `data/levels/lvl_*_objectives.json`). Panah hilang setiap ada kemajuan.
##
## D-017: panah disembunyikan selama dialog aktif.

const BALANCE_PATH: String = "res://data/balance.json"
const DEFAULT_IDLE_SECONDS: float = 12.0
const EDGE_MARGIN: float = 70.0
const SOIL_PATCH_SCRIPT: String = "res://scripts/env_soil_patch.gd"

var _idle_seconds: float = DEFAULT_IDLE_SECONDS
var _idle_timer: float = 0.0
var _dialog_active: bool = false
var _objectives: Node = null
var _canvas: CanvasLayer = null
var _root: Control = null
var _arrow: Label = null


func _ready() -> void:
	_objectives = get_parent()
	_load_balance()
	_build_ui()
	SignalBus.objective_progressed.connect(_on_objective_progressed)
	SignalBus.level_objectives_complete.connect(_hide_arrow)
	SignalBus.dialog_started.connect(_on_dialog_changed.bind(true))
	SignalBus.dialog_ended.connect(_on_dialog_changed.bind(false))


func _process(delta: float) -> void:
	if _dialog_active:
		_hide_arrow()
		return
	_idle_timer += delta
	if _idle_timer < _idle_seconds:
		_hide_arrow()
		return
	var target: Node2D = _find_nearest_objective()
	if target == null:
		_hide_arrow()
		return
	_show_arrow(target)


func _build_ui() -> void:
	_canvas = CanvasLayer.new()
	_canvas.name = "ObjectiveHintLayer"
	_canvas.layer = 6
	add_child(_canvas)
	_root = Control.new()
	_root.name = "ObjectiveHintRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(_root)
	_arrow = Label.new()
	_arrow.name = "Arrow"
	_arrow.text = ">"
	_arrow.add_theme_font_size_override("font_size", 34)
	_arrow.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4, 0.95))
	_arrow.custom_minimum_size = Vector2(52, 52)
	_arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow.visible = false
	_root.add_child(_arrow)


## Objektif tak selesai terdekat: kandidat dari grup JSON (atau petak tanah
## untuk objektif tanam), dipilih berdasarkan jarak ke pemain.
func _find_nearest_objective() -> Node2D:
	if _objectives == null or not _objectives.has_method("get_objectives_state"):
		return null
	var player: Node2D = _get_player()
	if player == null:
		return null
	var best: Node2D = null
	var best_distance: float = INF
	for entry: Variant in _objectives.call("get_objectives_state"):
		if not (entry is Dictionary):
			continue
		var data: Dictionary = entry
		if int(data.get("count", 0)) >= int(data.get("required", 1)):
			continue
		for candidate: Node in _objective_candidates(data):
			if not (candidate is Node2D) or not candidate.is_inside_tree():
				continue
			if candidate.get("enabled") == false:
				continue
			var distance: float = player.global_position.distance_squared_to((candidate as Node2D).global_position)
			if distance < best_distance:
				best_distance = distance
				best = candidate as Node2D
	return best


func _objective_candidates(entry: Dictionary) -> Array[Node]:
	var result: Array[Node] = []
	var group: String = String(entry.get("group", ""))
	if group != "":
		result.assign(get_tree().get_nodes_in_group(group))
	elif String(entry.get("source", "")) == "sapling_node":
		result = _find_soil_patches()
	return result


func _find_soil_patches() -> Array[Node]:
	var result: Array[Node] = []
	var scene: Node = get_tree().current_scene
	if scene == null:
		return result
	for node: Node in scene.find_children("*", "", true, false):
		var script: Script = node.get_script() as Script
		if script != null and script.resource_path == SOIL_PATCH_SCRIPT:
			result.append(node)
	return result


func _show_arrow(target: Node2D) -> void:
	if _arrow == null or _root == null:
		return
	var viewport_size: Vector2 = _root.get_viewport_rect().size
	var center: Vector2 = viewport_size * 0.5
	var screen: Vector2 = get_viewport().get_canvas_transform() * target.global_position
	var direction: Vector2 = screen - center
	if direction.length_squared() < 1.0:
		direction = Vector2.DOWN
	direction = direction.normalized()
	var edge: Vector2 = center + direction * minf(viewport_size.x, viewport_size.y) * 0.42
	var edge_position: Vector2 = Vector2(
		clampf(edge.x, EDGE_MARGIN, viewport_size.x - EDGE_MARGIN),
		clampf(edge.y, EDGE_MARGIN, viewport_size.y - EDGE_MARGIN)
	)
	_arrow.position = edge_position - _arrow.custom_minimum_size * 0.5
	_arrow.rotation = direction.angle()
	_arrow.visible = true


func _hide_arrow() -> void:
	if _arrow != null:
		_arrow.visible = false


func _on_objective_progressed(_objective_id: String, _count: int, _required: int) -> void:
	_idle_timer = 0.0
	_hide_arrow()


func _get_player() -> Node2D:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	return scene.find_child("Player", true, false) as Node2D


func _on_dialog_changed(active: bool) -> void:
	_dialog_active = active
	if active:
		_hide_arrow()


func _load_balance() -> void:
	if not FileAccess.file_exists(BALANCE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary):
		return
	var hint: Variant = parsed.get("hint", {})
	if hint is Dictionary and hint.has("idle_seconds"):
		_idle_seconds = maxf(1.0, float(hint["idle_seconds"]))
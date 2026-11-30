extends Node2D
## level_objectives — objektif Level 1 (Sprint 2, Prompt 10; GDD §5).
## Daftar dari data/levels/lvl_1_objectives.json, jumlah dari data/balance.json
## bagian "level_1". Progres lewat sinyal -> SignalBus.level_objectives_complete
## + pintu keluar aktif. Kamera pengintai penuh (Should) di luar prompt ini.

const OBJECTIVES_PATH := "res://data/levels/lvl_1_objectives.json"
const BALANCE_PATH := "res://data/balance.json"
const VILLAGE_PATH := "res://scenes/lvl_village.tscn"
const SAPLING_SCRIPT := "res://scripts/env_tree_sapling.gd"
const SUPPLIES_META := &"l1_supplies_given"

@export var objectives_list: NodePath = ^"UIObjectives/Panel/List"
@export var exit_door_path: NodePath = ^"../ExitDoor"

var _objectives: Array[Dictionary] = []
var _counts: Dictionary = {}
var _complete := false
var _level: Dictionary = {}
var _list: VBoxContainer = null
var _door: Interactable = null

func _ready() -> void:
	_list = get_node_or_null(objectives_list) as VBoxContainer
	_door = get_node_or_null(exit_door_path) as Interactable
	var balance := _read_json(BALANCE_PATH)
	_level = balance.get("level_1") if balance.get("level_1") is Dictionary else {}
	_grant_supplies()
	GameState.set_phase(GameState.Phase.MALAM)
	# Pastikan snapshot level memuat perbekalan awal walau fase sudah MALAM
	# (mis. pemain menekan PhaseTrigger desa sebelum berangkat).
	GameState.safe_snapshot()
	for entry: Variant in _read_json(OBJECTIVES_PATH).get("objectives", []):
		if not (entry is Dictionary):
			continue
		entry["required"] = maxi(1, int(_level.get(String(entry.get("balance_key", "")), 1)))
		_objectives.append(entry)
		_counts[String(entry["id"])] = 0
		for node: Node in get_tree().get_nodes_in_group(String(entry.get("group", ""))):
			if node is Interactable:
				node.interacted.connect(_on_objective.bind(String(entry["id"]), node))
	get_tree().node_added.connect(_on_node_added)
	if _door != null:
		_door.set("enabled", false)
		_door.interacted.connect(_on_exit)
	_refresh_ui()

func _increment(objective_id: String) -> void:
	if _complete:
		return
	_counts[objective_id] = int(_counts.get(objective_id, 0)) + 1
	print("[LevelObjectives] %s -> %d" % [objective_id, _counts[objective_id]])
	_refresh_ui()
	_check_complete()

func _on_objective(_player: Node, objective_id: String, node: Node) -> void:
	_increment(objective_id)
	if node is Interactable:
		node.set("enabled", false)

func _on_node_added(node: Node) -> void:
	var script := node.get_script() as Script
	if script == null or script.resource_path != SAPLING_SCRIPT:
		return
	for obj: Dictionary in _objectives:
		if String(obj.get("source", "")) == "sapling_node":
			_increment(String(obj["id"]))

func _check_complete() -> void:
	if _complete:
		return
	for obj: Dictionary in _objectives:
		if int(_counts.get(String(obj["id"]), 0)) < int(obj["required"]):
			return
	_complete = true
	print("[LevelObjectives] semua objektif selesai")
	if _door != null:
		_door.set("enabled", true)
	SignalBus.level_objectives_complete.emit()

func _refresh_ui() -> void:
	if _list == null:
		return
	for child: Node in _list.get_children():
		child.free()
	for obj: Dictionary in _objectives:
		var required := int(obj["required"])
		var count := mini(int(_counts.get(String(obj["id"]), 0)), required)
		var label := Label.new()
		label.text = ("[x] " if count >= required else "[ ] ") + String(obj.get("label", "")) + " (%d/%d)" % [count, required]
		_list.add_child(label)

func _on_exit(_player: Node) -> void:
	if not _complete:
		return
	GameState.set_meta(&"l1_completed", true)
	GameState.set_phase(GameState.Phase.PAGI)
	SceneManager.change_scene(VILLAGE_PATH)

func _grant_supplies() -> void:
	if not GameState.has_meta(SUPPLIES_META):
		GameState.set_meta(SUPPLIES_META, true)
		var bibit := int(_level.get("start_bibit", 5))
		var money := int(_level.get("start_currency", 20))
		if bibit > 0:
			GameState.add_item("bibit", bibit)
		if money > 0:
			GameState.add_currency(money)
	var missing := int(_level.get("saplings_required", 5)) - GameState.get_item_count("bibit")
	if missing > 0:
		GameState.add_item("bibit", missing)

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("[LevelObjectives] tidak ada %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}
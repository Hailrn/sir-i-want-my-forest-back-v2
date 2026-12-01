extends Node2D
## level_objectives — controller objektif level (Sprint 2, Prompt 10; Sprint 3,
## Prompt 12: dipakai ulang Level 2 lewat parameter @export).
##
## Daftar objektif dari `objectives_path` (default Level 1), jumlahnya dari
## `data/balance.json` bagian `balance_section` (default "level_1"; mendukung
## path bertitik seperti "levels.lvl_2"). Progres lewat sinyal ->
## SignalBus.level_objectives_complete + pintu keluar aktif. Kamera pengintai
## penuh (Should) di luar prompt ini.
##
## Semua parameter punya nilai default = perilaku Level 1, sehingga
## `scenes/lvl_1.tscn` tidak perlu diubah (lihat DECISIONS AS-051).

const BALANCE_PATH := "res://data/balance.json"
const SAPLING_SCRIPT := "res://scripts/env_tree_sapling.gd"

@export var objectives_list: NodePath = ^"UIObjectives/Panel/List"
@export var exit_door_path: NodePath = ^"../ExitDoor"
## Sumber daftar objektif (JSON). Level 2 memakai lvl_2_objectives.json.
@export var objectives_path: String = "res://data/levels/lvl_1_objectives.json"
## Bagian balance.json untuk angka objektif (mendukung "levels.lvl_2").
@export var balance_section: String = "level_1"
## Fase saat level dimulai (-1 = jangan ubah fase). L1 = MALAM (1).
@export_range(-1, 2) var start_phase: int = 1
## Beri perbekalan awal + top-up bibit sampai saplings_required.
@export var grant_supplies: bool = true
## Meta penanda perbekalan awal sudah diberikan (per level).
@export var supplies_meta: StringName = &"l1_supplies_given"
## Meta yang diset saat pintu keluar dipakai.
@export var exit_meta: StringName = &"l1_completed"
## Fase saat keluar (-1 = jangan ubah). L1 = PAGI (2).
@export_range(-1, 2) var exit_phase: int = 2
## Scene tujuan saat keluar; "" = jangan pindah scene (pintu menangani sendiri).
@export var exit_scene_path: String = "res://scenes/lvl_village.tscn"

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
	_level = _read_section(balance, balance_section)
	if grant_supplies:
		_grant_supplies()
	if start_phase >= 0:
		GameState.set_phase(_phase_from_index(start_phase))
	# Snapshot level harus memuat perbekalan awal walau fase sudah MALAM.
	GameState.safe_snapshot()
	for entry: Variant in _read_json(objectives_path).get("objectives", []):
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
	var required: int = 1
	var objective_label: String = objective_id
	for obj: Dictionary in _objectives:
		if String(obj.get("id", "")) == objective_id:
			required = int(obj.get("required", 1))
			objective_label = String(obj.get("label", objective_id))
			break
	var count: int = int(_counts[objective_id])
	print("[LevelObjectives] %s -> %d" % [objective_id, count])
	SignalBus.objective_progressed.emit(objective_id, count, required)
	if count == required:
		SignalBus.objective_completed.emit(objective_label)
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

## Keadaan objektif untuk `objective_hint` (Prompt 19): id, label, grup,
## sumber, jumlah, dan target tiap objektif.
func get_objectives_state() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for obj: Dictionary in _objectives:
		var objective_id: String = String(obj.get("id", ""))
		result.append({
			"id": objective_id,
			"label": String(obj.get("label", "")),
			"group": String(obj.get("group", "")),
			"source": String(obj.get("source", "")),
			"count": int(_counts.get(objective_id, 0)),
			"required": int(obj.get("required", 1)),
		})
	return result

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
	if exit_meta != &"":
		GameState.set_meta(exit_meta, true)
	if exit_phase >= 0:
		GameState.set_phase(_phase_from_index(exit_phase))
	if exit_scene_path != "":
		SceneManager.change_scene(exit_scene_path)

func _grant_supplies() -> void:
	if not GameState.has_meta(supplies_meta):
		GameState.set_meta(supplies_meta, true)
		var bibit := int(_level.get("start_bibit", 5))
		var money := int(_level.get("start_currency", 20))
		_add_bibit(bibit)
		if money > 0:
			GameState.add_currency(money)
	var missing := int(_level.get("saplings_required", 5)) - GameState.get_item_count("bibit")
	_add_bibit(missing)

## Menambah bibit satu per satu agar tetap di bawah `max_stack_size` item
## (bibit maks 5 per stack; Level 2 butuh 6). Berhenti bila inventory penuh.
func _add_bibit(amount: int) -> void:
	for _i: int in range(amount):
		if not GameState.add_item("bibit", 1):
			break

func _phase_from_index(index: int) -> int:
	match index:
		1: return GameState.Phase.MALAM
		2: return GameState.Phase.PAGI
		_: return GameState.Phase.SIANG

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("[LevelObjectives] tidak ada %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}

## Membaca bagian balance bertingkat (mis. "levels.lvl_2") dari dictionary.
func _read_section(data: Dictionary, path: String) -> Dictionary:
	var current: Variant = data
	for part: String in path.split("."):
		if not (current is Dictionary) or not current.has(part):
			return {}
		current = current[part]
	return current if current is Dictionary else {}
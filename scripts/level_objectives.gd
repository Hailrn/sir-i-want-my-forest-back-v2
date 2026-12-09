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
## `scenes/levels/lvl_1.tscn` tidak perlu diubah (lihat DECISIONS AS-051).

const BALANCE_PATH := "res://data/balance.json"
const SAPLING_SCRIPT := "res://scripts/env_tree_sapling.gd"
## Kartu fakta (Prompt 21): data + scene overlay + pemetaan level -> indeks.
const FACT_DATA_PATH := "res://data/facts/karhutla.json"
const FACT_CARD_SCENE_PATH := "res://scenes/ui/ui_fact_card.tscn"
const FOREST_RECOVERY_SCENE_PATH := "res://scenes/system/forest_recovery.tscn"
const FOREST_RECOVERY_GROUP := &"forest_recovery"
const FACT_INDEX_BY_LEVEL := {"lvl_1": 0, "lvl_2": 1, "lvl_3": 2}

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
@export var exit_scene_path: String = "res://scenes/levels/lvl_village.tscn"

var _objectives: Array[Dictionary] = []
var _counts: Dictionary = {}
var _complete := false
var _level: Dictionary = {}
var _list: VBoxContainer = null
var _door: Interactable = null
## Id level dari JSON objektif ("lvl_1"/"lvl_2") untuk checkpoint & kartu fakta.
var _level_id: String = ""
## Overlay kartu fakta aktif (Prompt 21).
var _fact_card: Node = null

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
	var objectives_data: Dictionary = _read_json(objectives_path)
	_level_id = String(objectives_data.get("level", ""))
	for entry: Variant in objectives_data.get("objectives", []):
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
	_restore_checkpoint()
	_restore_progress()
	_ensure_cameras()
	_ensure_forest_recovery()
	_refresh_ui()
	_check_complete()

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
	# Statistik run (Prompt 21).
	if objective_id == "palm":
		GameState.add_run_stat("palms_removed", 1)
	elif GameState.is_checkpoint_objective(objective_id):
		GameState.add_run_stat("evidence_found", 1)
	SignalBus.objective_progressed.emit(objective_id, count, required)
	if count == required:
		if GameState.is_checkpoint_objective(objective_id):
			GameState.mark_objective_checkpoint(_level_id, objective_id)
		SignalBus.objective_completed.emit(objective_label)
	_refresh_ui()
	_check_complete()
	_save_progress()

func _on_objective(_player: Node, objective_id: String, node: Node) -> void:
	_increment(objective_id)
	if node is Interactable:
		node.set("enabled", false)
	if _objective_has_flag(objective_id, "fact_on_collect"):
		_show_evidence_fact_card(objective_id)

func _on_node_added(node: Node) -> void:
	# Saat memuat save, pohon hasil pemulihan tidak boleh menambah progres lagi.
	if GameState.loading_save or node.has_meta("restored_from_save"):
		return
	var script := node.get_script() as Script
	if script == null or script.resource_path != SAPLING_SCRIPT:
		return
	for obj: Dictionary in _objectives:
		if String(obj.get("source", "")) == "sapling_node":
			GameState.add_run_stat("saplings_planted", 1)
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
	_show_level_fact_card()

## Memulihkan objektif bukti/kamera yang sudah selesai sebelum retry (D-019).
func _restore_checkpoint() -> void:
	if _level_id == "":
		return
	for id_value: Variant in GameState.get_checkpoint_objectives(_level_id):
		var objective_id: String = String(id_value)
		if not GameState.is_checkpoint_objective(objective_id):
			continue
		for obj: Dictionary in _objectives:
			if String(obj.get("id", "")) != objective_id:
				continue
			_counts[objective_id] = int(obj.get("required", 1))
			for node: Node in get_tree().get_nodes_in_group(String(obj.get("group", ""))):
				if node is Interactable:
					node.set("enabled", false)
			print("[LevelObjectives] checkpoint dipulihkan: %s" % objective_id)
			break

## Memulihkan progres objektif dari save (save/load di tengah level). Dipanggil
## setelah checkpoint; nilai tersimpan dianggap sumber kebenaran.
func _restore_progress() -> void:
	if _level_id == "":
		return
	var saved: Dictionary = GameState.get_level_progress(_level_id)
	if saved.is_empty():
		return
	var counts: Variant = saved.get("counts", {})
	if counts is Dictionary:
		for key: Variant in (counts as Dictionary).keys():
			_counts[String(key)] = int((counts as Dictionary)[key])
	_complete = bool(saved.get("complete", false))
	if _complete and _door != null:
		_door.set("enabled", true)
	print("[LevelObjectives] progres dipulihkan: %s (selesai=%s)" % [_level_id, _complete])


## Menyimpan progres objektif level ini (dipakai SaveManager).
func _save_progress() -> void:
	if _level_id == "":
		return
	GameState.set_level_progress(_level_id, _counts, _complete)

## Indeks kartu fakta untuk sebuah level (L1 -> 0, L2 -> 1; -1 = tidak ada).
func get_level_fact_index(level_id: String) -> int:
	return int(FACT_INDEX_BY_LEVEL.get(level_id, -1))


## Menampilkan kartu fakta level (L1 -> kartu 1, L2 -> kartu 2) sekali per run.
func _show_level_fact_card() -> void:
	var index: int = get_level_fact_index(_level_id)
	if index < 0 or GameState.is_fact_card_seen(index):
		return
	var cards: Variant = _read_json(FACT_DATA_PATH).get("cards", [])
	if not (cards is Array) or index >= (cards as Array).size():
		return
	var fact: Variant = (cards as Array)[index]
	if not (fact is Dictionary):
		return
	GameState.mark_fact_card_seen(index)
	if _show_fact_card(fact, "Lanjut"):
		print("[LevelObjectives] kartu fakta %d tampil setelah %s" % [index + 1, _level_id])


## Menampilkan kartu fakta karhutla (bisa ditutup) saat objektif bertanda
## `fact_on_collect` dikumpulkan (mis. bukti). Indeks kartu bergilir agar tiap
## bukti menampilkan fakta berbeda; teks tetap placeholder (AGENTS.md §4.7,
## permintaan user 2026-12-08).
func _show_evidence_fact_card(objective_id: String) -> void:
	var cards: Variant = _read_json(FACT_DATA_PATH).get("cards", [])
	if not (cards is Array) or (cards as Array).is_empty():
		return
	var total: int = (cards as Array).size()
	var base: int = maxi(0, get_level_fact_index(_level_id))
	var collected: int = int(_counts.get(objective_id, 1))
	var index: int = (base + collected - 1) % total
	var fact: Variant = (cards as Array)[index]
	if not (fact is Dictionary):
		return
	if _show_fact_card(fact, "Tutup"):
		print("[LevelObjectives] kartu fakta bukti %d tampil (%s)" % [index + 1, objective_id])


## Membangun overlay kartu fakta dan mengisinya. Mengembalikan true bila tampil.
## Mengabaikan permintaan bila sebuah kartu sedang terbuka (tidak menumpuk).
func _show_fact_card(fact: Dictionary, next_text: String) -> bool:
	if _fact_card != null and is_instance_valid(_fact_card):
		return false
	var scene: PackedScene = load(FACT_CARD_SCENE_PATH) as PackedScene
	if scene == null:
		return false
	_fact_card = scene.instantiate()
	var host: Node = get_tree().current_scene
	if host == null:
		host = self
	host.add_child(_fact_card)
	if _fact_card.has_signal("advanced"):
		_fact_card.connect(&"advanced", _on_fact_card_advanced)
	if _fact_card.has_method("show_fact"):
		_fact_card.call("show_fact", fact, next_text)
	return true


## True bila objektif `objective_id` punya flag `flag` di daftar objektif.
func _objective_has_flag(objective_id: String, flag: String) -> bool:
	for obj: Dictionary in _objectives:
		if String(obj.get("id", "")) == objective_id:
			return bool(obj.get(flag, false))
	return false

func _on_fact_card_advanced() -> void:
	if _fact_card != null and is_instance_valid(_fact_card):
		_fact_card.queue_free()
	_fact_card = null

## Menambahkan `forest_recovery` bila level belum memilikinya (Prompt 21).
func _ensure_forest_recovery() -> void:
	if get_tree().get_first_node_in_group(FOREST_RECOVERY_GROUP) != null:
		return
	var scene: Node = get_tree().current_scene
	if scene == null or not ResourceLoader.exists(FOREST_RECOVERY_SCENE_PATH):
		return
	var packed: PackedScene = load(FOREST_RECOVERY_SCENE_PATH) as PackedScene
	if packed == null:
		return
	# `_ready` berjalan saat scene masih menyiapkan anak-anaknya; `add_child`
	# langsung akan gagal ("Parent node is busy setting up children").
	scene.add_child.call_deferred(packed.instantiate())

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

## Memberi item kamera sejumlah tugas level (`cameras_required`) agar bisa
## dipasang bebas di tiang listrik (permintaan user 2026-12-09). Menghitung
## kamera yang sudah terpasang (progres/checkpoint) & yang masih di inventory
## agar tidak terjadi duplikasi saat save/load atau retry.
func _ensure_cameras() -> void:
	var required := int(_level.get("cameras_required", 0))
	if required <= 0:
		return
	var placed := int(_counts.get("camera", 0))
	var have := GameState.get_item_count(GameState.ITEM_CAMERA)
	var missing := required - placed - have
	for _i: int in range(maxi(missing, 0)):
		if not GameState.add_item(GameState.ITEM_CAMERA, 1):
			break

func _grant_supplies() -> void:
	# Saat memuat save, inventory & meta sudah dipulihkan; jangan beri bibit awal
	# atau menambah bibit sampai target (bisa menduplikasi bibit yang terpakai).
	if GameState.loading_save:
		return
	if not GameState.has_meta(supplies_meta):
		GameState.set_meta(supplies_meta, true)
		var bibit := int(_level.get("start_bibit", 5))
		var money := int(_level.get("start_currency", 20))
		_add_bibit(bibit)
		if money > 0:
			GameState.add_currency(money)
		# Tablet pemantau kamera (Level 1; permintaan user 2026-12-08).
		var tablet := int(_level.get("start_tablet", 0))
		if tablet > 0:
			GameState.add_item(GameState.ITEM_TABLET, tablet)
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
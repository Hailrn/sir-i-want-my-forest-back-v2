extends SceneTree
## Load levels headless and report parse/runtime errors + key node presence.

const PATHS := [
	"res://scenes/maps/LEVEL_1.tscn",
	"res://scenes/levels/lvl_1.tscn",
	"res://scenes/enemies/enemy_patrol.tscn",
	"res://scenes/ui/ui_dialogue_balloon.tscn",
]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for path: String in PATHS:
		print("=== LOAD ", path)
		var packed: PackedScene = load(path) as PackedScene
		if packed == null:
			print("  !! FAILED TO LOAD")
			continue
		var inst: Node = packed.instantiate()
		root.add_child(inst)
		current_scene = inst
		await process_frame
		await process_frame
		if path.contains("LEVEL_1"):
			_report_level(inst)
		inst.queue_free()
		await process_frame
	print("=== DONE")
	quit()


func _report_level(root_node: Node) -> void:
	for name: String in ["Player", "default", "NavRegion", "Camera1", "Camera2",
			"Evidence1", "Evidence2", "EnemyPatrol1", "ExitDoor",
			"LevelObjectives", "HUD", "ForestHealthBar", "InventoryUI",
			"EnvDarkness", "PhaseOverlay", "TutorialHint", "AudioCues"]:
		var n: Node = root_node.find_child(name, true, false)
		print("  %-16s %s" % [name, "OK" if n != null else "MISSING"])
	var player: Node = root_node.find_child("Player", true, false)
	if player != null:
		print("  player pos=", (player as Node2D).position,
			" hidden=", player.get("is_hidden"),
			" camera=", player.get_node_or_null("Camera2D") != null)
	var enemy: Node = root_node.find_child("EnemyPatrol1", true, false)
	if enemy != null:
		var fl: Node = enemy.get_node_or_null("VisionArea/Flashlight")
		print("  enemy flashlight=", fl != null, " energy=", (fl as PointLight2D).energy if fl != null else -1.0)
	var groups := {}
	for g: StringName in [&"l1_palm", &"l1_camera", &"l1_evidence"]:
		groups[g] = get_nodes_in_group(g).size()
	var gs: Node = root.get_node_or_null("GameState")
	print("  groups=", groups, " phase=", gs.get("phase") if gs != null else "n/a")
	var nav: NavigationRegion2D = root_node.find_child("NavRegion", true, false) as NavigationRegion2D
	if nav != null:
		print("  nav polygons=", nav.navigation_polygon.get_polygon_count() if nav.navigation_polygon != null else -1)

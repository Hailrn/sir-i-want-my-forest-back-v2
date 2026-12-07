extends SceneTree
## Night spawn screenshot with the player flashlight on.

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var packed: PackedScene = load("res://scenes/maps/LEVEL_1.tscn") as PackedScene
	var map: Node2D = packed.instantiate() as Node2D
	root.add_child(map)
	current_scene = map
	await process_frame
	await process_frame
	var player: Node2D = map.find_child("Player", true, false) as Node2D
	var gs: Node = root.get_node("GameState")
	if not bool(gs.get("flashlight_on")):
		gs.call("toggle_flashlight")
	await create_timer(1.2).timeout
	var cam: Camera2D = player.get_node("Camera2D") as Camera2D
	cam.reset_smoothing()
	await process_frame
	await process_frame
	var img: Image = root.get_texture().get_image()
	img.save_png("res://docs/logs/60_level1_night_flashlight_on.png")
	print("[F] flashlight=", gs.get("flashlight_on"), " saved ", img.get_size())
	var hint: Node = map.find_child("TutorialHint", true, false)
	var panel: Panel = hint.get_node_or_null("Panel") as Panel if hint != null else null
	var label: Label = panel.get_node_or_null("Label") as Label if panel != null else null
	print("[F] hint_visible=", panel.visible if panel != null else "n/a",
		" hint_text=", label.text if label != null else "n/a")
	quit()

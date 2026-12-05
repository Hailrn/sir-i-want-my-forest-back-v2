extends Node
## Probe: render lvl_village (overview + kamera pemain) + label posisi node penting.

const TARGETS := {
	"Player": "PLAYER",
	"Ibu": "IBU",
	"Shop": "SHOP",
	"NpcMission": "WARGA-MISI",
	"NpcWage": "WARGA-UPAH",
	"DepartDoor": "GATE L1",
	"Level2Door": "GATE L2",
	"Level3Door": "GATE L3",
}

func _ready() -> void:
	DisplayServer.window_set_size(Vector2i(1600, 900))
	_run.call_deferred()

func _run() -> void:
	var level: Node2D = (load("res://scenes/levels/lvl_village.tscn") as PackedScene).instantiate() as Node2D
	add_child(level)
	await get_tree().process_frame
	await get_tree().process_frame

	var cam := Camera2D.new()
	cam.zoom = Vector2(0.82, 0.82)
	cam.position = Vector2(32, 16)
	add_child(cam)
	cam.make_current()

	var ui := CanvasLayer.new(); ui.layer = 100; add_child(ui)
	await get_tree().process_frame
	for key: String in TARGETS:
		var n: Node2D = level.get_node_or_null(key) as Node2D
		if n == null:
			print("[PROBE] missing ", key)
			continue
		var w: Vector2 = n.global_position
		var lbl := Label.new()
		lbl.text = "%s %s" % [TARGETS[key], str(w.round())]
		lbl.add_theme_font_size_override("font_size", 22)
		lbl.add_theme_color_override("font_color", Color(1, 1, 0.2))
		lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		lbl.add_theme_constant_override("outline_size", 6)
		var scr: Vector2 = cam.get_canvas_transform() * w
		lbl.position = scr + Vector2(-60, -30)
		ui.add_child(lbl)
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://qa_tmp/shot_village_overview.png")
	print("[PROBE] overview saved")

	# Kamera pemain (zoom 3) untuk melihat framing gameplay.
	var pcam: Camera2D = level.get_node("Player/Camera2D") as Camera2D
	var p: Node2D = level.get_node("Player") as Node2D
	pcam.make_current()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://qa_tmp/shot_village_player.png")
	print("[PROBE] player view saved at ", p.global_position)
	get_tree().quit()

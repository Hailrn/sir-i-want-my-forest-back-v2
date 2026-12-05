extends Node
## Probe: cek Y-sort (pemain di belakang rumah) + tampilan gerbang.

func _ready() -> void:
	DisplayServer.window_set_size(Vector2i(1600, 900))
	_run.call_deferred()

func _run() -> void:
	var level: Node2D = (load("res://scenes/levels/lvl_village.tscn") as PackedScene).instantiate() as Node2D
	add_child(level)
	await get_tree().process_frame
	await get_tree().process_frame
	var p: Node2D = level.get_node("Player") as Node2D
	var cam: Camera2D = level.get_node("Player/Camera2D") as Camera2D
	cam.make_current()

	# 1) Pemain di belakang rumah (-64,-43) -> atap harus menutupi pemain.
	p.global_position = Vector2(-64, -120)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://qa_tmp/shot_village_behind_house.png")
	print("[PROBE] behind-house saved")

	# 2) Dekat gerbang L1 (-176,160): pemain di utara gerbang.
	p.global_position = Vector2(-176, 104)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://qa_tmp/shot_village_gate_l1.png")
	print("[PROBE] gate L1 saved")

	# 3) Gerbang L2 (176,112)
	p.global_position = Vector2(176, 56)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://qa_tmp/shot_village_gate_l2.png")
	print("[PROBE] gate L2 saved")

	# 4) Gerbang L3 (-368,176)
	p.global_position = Vector2(-368, 120)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://qa_tmp/shot_village_gate_l3.png")
	print("[PROBE] gate L3 saved")
	get_tree().quit()

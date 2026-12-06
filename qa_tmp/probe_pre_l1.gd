extends Node
## Probe QA sementara (Prompt 41): koridor pra-Level-1 alur dialog baru +
## gating gerbang Prolog 2. Membuktikan:
##   (1) monolog pembuka muncul saat masuk koridor;
##   (2) setelah sawit dicabut: dialog terkejut -> Rasman muncul/berjalan ->
##       percakapan pertama -> senter -> meta `pre_l1_ready` true;
##   (3) gerbang desa Prolog 2 terkunci saat syarat belum terpenuhi.

var _inst: Node = null


func _ready() -> void:
	_run.call_deferred()


func _wait(frames: int) -> void:
	for i: int in frames:
		await get_tree().process_frame


func _press(action: StringName) -> void:
	var down: InputEventAction = InputEventAction.new()
	down.action = action
	down.pressed = true
	Input.parse_input_event(down)
	var up: InputEventAction = InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)


func _find_balloon() -> Node:
	return _find_balloon_rec(get_tree().root)


func _find_balloon_rec(n: Node) -> Node:
	if n == self:
		pass
	if n.has_method("skip_all"):
		return n
	for c: Node in n.get_children():
		var r: Node = _find_balloon_rec(c)
		if r != null:
			return r
	return null


## Menampilkan dialog dan menutupnya lewat API balon (deterministik di headless).
func _drive_dialogues(max_frames: int, stop_meta: StringName = &"") -> bool:
	for i: int in max_frames:
		await get_tree().process_frame
		if not stop_meta.is_empty() and GameState.get_meta(stop_meta, false):
			return true
		var b: Node = _find_balloon()
		if b != null:
			_advance_balloon(b)
	return false


## Maju satu baris dialog (skip animasi ketik dulu, lalu `next`).
func _advance_balloon(b: Node) -> void:
	var label: Object = b.get("dialogue_label")
	if label != null and bool(label.get("is_typing")):
		label.call("skip_typing")
		return
	if bool(b.get("is_waiting_for_input")):
		var line: Object = b.get("dialogue_line")
		if line != null:
			print("[DBG] line next_id='", line.get("next_id"), "' text='", String(line.get("text")).left(48), "'")
			b.call("next", line.get("next_id"))


func _shot(center: Vector2, zoom: float, path: String) -> void:
	if DisplayServer.get_name() == "headless":
		print("[SHOT] dilewati (headless) ", path)
		return
	var cam: Camera2D = Camera2D.new()
	cam.position = center
	cam.zoom = Vector2(zoom, zoom)
	add_child(cam)
	cam.make_current()
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("[SHOT] ", path, " center=", center, " zoom=", zoom)
	cam.queue_free()


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1600, 900))

	# ---- Bagian 1: koridor pra-Level-1 ----
	GameState.reset_new_game()
	var packed: PackedScene = load("res://scenes/levels/lvl_pre_l1.tscn")
	_inst = packed.instantiate()
	add_child(_inst)
	for c: Node in _inst.get_children():
		if c is Camera2D:
			(c as Camera2D).enabled = false
	await _wait(2)

	var player: Node = _inst.get_node_or_null("Player")
	var rasman: Node2D = _inst.get_node_or_null("Rasman")
	var gate: Node = _inst.get_node_or_null("GateExit")
	var palm: Node = _inst.get_node_or_null("TunasSawit")
	var ctrl: Node = _inst.get_node_or_null("PreLevel1Forest")
	print("[P] inst=", _inst != null, " player=", player != null, " palm=", palm != null, " rasman=", rasman != null, " gate=", gate != null, " ctrl=", ctrl != null)
	print("[P] palm tekstur child=", palm.get_node_or_null("TunasSprite") != null)
	print("[P] palm pull_sfx=", palm.get("pull_sfx") != null)
	print("[P] rasman awal vis=", rasman.visible, " enabled=", rasman.get("enabled"))
	print("[P] gate target=", gate.get("target_level_id"), " requires_meta=", gate.get("gate_requires_meta"), " meta=", gate.get("gate_meta"))
	print("[P] pre_l1_ready awal=", GameState.get_meta(&"pre_l1_ready", false))

	# gerbang terkunci: masuk tanpa syarat -> pesan, tidak pindah
	gate.call("_on_body_entered", player)
	await _wait(2)
	print("[P] gate terkunci -> masih di scene=", get_tree().current_scene == self, " overlay=", gate.has_node("GateMessage"))

	# monolog pembuka dipicu saat pemain mendekati sawit (sawit terlihat).
	print("[P] monolog saat pemain jauh=", _find_balloon() != null)
	player.global_position = Vector2(-120, 80)
	await _wait(4)
	var intro_balloon: Node = _find_balloon()
	print("[P] monolog pembuka muncul (dekat sawit)=", intro_balloon != null)
	await _shot(Vector2(300, 0), 0.9, "res://qa_tmp/shot_pre_l1_before.png")
	await _drive_dialogues(180)
	print("[P] monolog selesai, balloon=", _find_balloon() != null)

	# tebas sawit -> alur dialog + Rasman + percakapan pertama
	palm.call("interact", player)
	await _wait(2)
	var ready: bool = await _drive_dialogues(900, &"pre_l1_ready")
	print("[P] rasman vis=", rasman.visible, " pos=", rasman.global_position, " enabled=", rasman.get("enabled"))
	print("[P] flashlight_given=", GameState.get_meta(&"rasman_flashlight_given", false))
	print("[P] pre_l1_ready=", ready, " (meta=", GameState.get_meta(&"pre_l1_ready", false), ")")

	await _shot(Vector2(300, 0), 0.9, "res://qa_tmp/shot_pre_l1_after.png")

	# gerbang kini terbuka
	gate.call("_on_body_entered", player)
	await _wait(2)
	print("[P] gate terbuka -> tetap di scene? (scene pindah ditangani SceneManager)")

	_inst.queue_free()
	_inst = null
	await _wait(2)

	# ---- Bagian 2: gerbang desa Prolog 2 ----
	GameState.set_meta(&"prolog_village_done", true)
	var p2: Node = (load("res://scenes/levels/lvl_prolog2.tscn") as PackedScene).instantiate()
	add_child(p2)
	for c: Node in p2.get_children():
		if c is Camera2D:
			(c as Camera2D).enabled = false
	await _wait(2)
	var pv: Node = p2.get_node_or_null("PrologVillage")
	print("[P] prolog2 advance_to_village=", pv.get("advance_to_village"))
	for n: String in ["Warga1", "Warga2", "Warga3", "Warga4", "GateL1", "GateL2", "GateL3", "AudioCues"]:
		print("[P] prolog2 node ", n, "=", p2.get_node_or_null(n) != null)
	var g1: Node = p2.get_node_or_null("GateL1")
	var g2: Node = p2.get_node_or_null("GateL2")
	var g3: Node = p2.get_node_or_null("GateL3")
	print("[P] GateL1 target=", g1.get("target_level_id"), " gate_meta='", g1.get("gate_meta"), "'")
	print("[P] GateL2 requires=", g2.get("gate_requires_meta"), " meta=", g2.get("gate_meta"), " msg='", g2.get("gate_message"), "'")
	print("[P] GateL3 requires=", g3.get("gate_requires_meta"), " meta=", g3.get("gate_meta"))
	g2.call("_on_body_entered", p2.get_node_or_null("Player"))
	await _wait(2)
	print("[P] GateL2 terkunci -> masih di scene=", get_tree().current_scene == self)

	var w1: Node = p2.get_node_or_null("Warga1")
	print("[P] Warga1 dialogue=", w1.get("dialogue_resource") != null, " sprite=", w1.get_node_or_null("AnimatedSprite2D") != null, " frames=", w1.get_node_or_null("AnimatedSprite2D").sprite_frames != null)

	await _shot(Vector2(-40, 0), 0.62, "res://qa_tmp/shot_prolog2_village.png")

	print("[P] SELESAI")
	get_tree().quit(0)

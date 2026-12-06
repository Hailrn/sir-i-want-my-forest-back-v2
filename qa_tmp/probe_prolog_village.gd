extends Node
## Probe sementara Prolog 2 (scene mandiri `lvl_prolog2.tscn`): memuat scene,
## memeriksa jalur/animasi/potret, mengisi nama, menyelesaikan dialog, lalu
## membiarkan watcher memverifikasi perpindahan ke `lvl_village.tscn`.

var _prolog2: Node2D = null
var _player: Node2D = null
var _ibu: Node = null
var _prolog: Node = null


func _ready() -> void:
	_run.call_deferred()


func _find_by_script(root: Node, suffix: String, type_name: String = "") -> Node:
	var nodes: Array[Node] = root.find_children("*", type_name, true, false)
	for node: Node in nodes:
		var script: Script = node.get_script() as Script
		if script != null and String(script.resource_path).ends_with(suffix):
			return node
	return null


func _wait(seconds: float) -> void:
	await get_tree().create_timer(maxf(seconds, 0.0)).timeout


func _shot(path: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("[SHOT] ", path)


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1600, 900))
	GameState.reset_new_game()

	# Watcher langsung di bawah root agar tidak ikut terhapus saat ganti scene.
	var watcher: Node = Node.new()
	watcher.set_script(load("res://qa_tmp/prolog2_watcher.gd"))
	get_tree().root.add_child(watcher)

	_prolog2 = (load("res://scenes/levels/lvl_prolog2.tscn") as PackedScene).instantiate() as Node2D
	add_child(_prolog2)
	await _wait(0.2)

	_player = _prolog2.get_node_or_null("Player") as Node2D
	_ibu = _prolog2.get_node_or_null("Ibu")
	_prolog = _prolog2.get_node_or_null("PrologVillage")
	print("[PROBE] scene=", _prolog2.scene_file_path)
	print("[PROBE] prolog=", _prolog != null, " player=", _player != null, " ibu=", _ibu != null)
	print("[PROBE] village_scene_path=", _prolog.get("village_scene_path"))
	print("[PROBE] meta awal=", GameState.get_meta(&"prolog_village_done", false))
	print("[PROBE] spawn=", _prolog.call("get_spawn_point"), " talk=", _prolog.call("get_talk_point"))
	print("[PROBE] walk=", _prolog.call("get_walk_points"))
	print("[PROBE] posisi awal player=", _player.global_position,
		" physics=", _player.is_physics_processing())

	var sprite: AnimatedSprite2D = _ibu.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	print("[PROBE] ibu idle_down frames=", sprite.sprite_frames.get_frame_count("idle_down"),
		" playing=", sprite.is_playing(), " anim=", sprite.animation)

	var library: DialogPortraitLibrary = load("res://data/portraits.tres") as DialogPortraitLibrary
	for expression: String in ["flat", "happy", "angry", "confused"]:
		var texture: Texture2D = library.get_portrait("Ibu", expression)
		print("[PROBE] potret Ibu/", expression, "=", texture != null,
			" ukuran=", texture.get_size() if texture != null else Vector2.ZERO)

	# Percepat auto-walk, lalu tunggu balon dialog muncul.
	Engine.time_scale = 4.0
	var balloon: Node = null
	var waited_frames: int = 0
	while waited_frames < 1200:
		await get_tree().process_frame
		waited_frames += 1
		balloon = _find_by_script(get_tree().current_scene, "ui_dialogue_balloon.gd", "CanvasLayer")
		if balloon != null and balloon.dialogue_line != null:
			break
	print("[PROBE] balon dialog=", balloon != null, " frame=", waited_frames,
		" posisi player=", _player.global_position)
	if balloon == null:
		print("[PROBE] GAGAL: balon tidak muncul")
		return
	print("[PROBE] baris 1 karakter='", balloon.dialogue_line.character,
		"' teks='", balloon.dialogue_line.text, "'")
	print("[PROBE] potret baris 1=", balloon.portrait_rect.texture)
	await _wait(0.15)
	await _shot("res://qa_tmp/shot_prolog2_dialogue.png")
	print("[PROBE] frame potret: pos=", balloon.portrait_rect.global_position,
		" size=", balloon.portrait_rect.size)

	# Lanjut dari "..." -> popup nama.
	Engine.time_scale = 1.0
	if balloon.dialogue_label.is_typing:
		balloon.dialogue_label.skip_typing()
	balloon.call("_on_continue_pressed")
	await _wait(0.4)
	var popup: Node = _find_by_script(get_tree().root, "ui_name_input.gd", "CanvasLayer")
	print("[PROBE] popup nama=", popup != null)
	if popup != null:
		popup.name_edit.text = "Rimba"
		popup.call("_on_confirm_pressed")
		await _wait(0.4)
	print("[PROBE] player_name=", GameState.player_name)
	if is_instance_valid(balloon) and balloon.dialogue_line != null:
		print("[PROBE] baris 2 karakter='", balloon.dialogue_line.character,
			"' teks='", balloon.dialogue_line.text, "'")
		if balloon.dialogue_label.is_typing:
			balloon.dialogue_label.skip_typing()
		await _wait(0.15)
		await _shot("res://qa_tmp/shot_prolog2_dialogue2.png")
		# Maju baris per baris seperti pemain menekan "Lanjut" sampai dialog selesai.
		for step: int in 20:
			if not is_instance_valid(balloon) or balloon.dialogue_line == null:
				break
			if balloon.dialogue_label.is_typing:
				balloon.dialogue_label.skip_typing()
			await get_tree().process_frame
			await get_tree().process_frame
			print("[PROBE] tekan lanjut step=", step, " next_id='", balloon.dialogue_line.next_id, "'")
			balloon.call("_on_continue_pressed")
			await _wait(0.35)
			await get_tree().process_frame
	print("[PROBE] meta akhir=", GameState.get_meta(&"prolog_village_done", false))
	print("[PROBE] menunggu watcher memverifikasi perpindahan ke desa...")

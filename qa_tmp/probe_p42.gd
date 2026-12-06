extends Node
## Probe headless Prompt 42: cek (1) perbaikan SFX, (2) dialog ulang Ibu ala
## "ke utara", (3) SFX ketik dialog. Jalankan:
##   godot --headless res://qa_tmp/probe_p42.tscn

func _ready() -> void:
	await _run()
	get_tree().quit()

func _run() -> void:
	var ok: bool = true

	# --- (2) Ibu di lvl_prolog2 memakai dialog ulang, bukan prolog.dialogue ---
	var packed: PackedScene = load("res://scenes/levels/lvl_prolog2.tscn") as PackedScene
	var lvl: Node = packed.instantiate()
	add_child(lvl)
	await get_tree().process_frame
	var ibu: Node = lvl.get_node_or_null("Ibu")
	var res: DialogueResource = ibu.get("dialogue_resource") if ibu != null else null
	var path: String = res.resource_path if res != null else "<null>"
	print("[P42] Ibu dialogue_resource=", path)
	ok = ok and path == "res://data/dialog/prolog2_ibu_after.dialogue"

	# Dialog ulang: tanpa prompt nama, menyebut arah utara.
	var lines: Array[String] = await _all_lines(res)
	var joined: String = "\n".join(lines)
	print("[P42] after lines=", lines.size(), " has_ask=", joined.contains("ask_player_name"), " has_utara=", joined.to_lower().contains("utara"))
	ok = ok and lines.size() >= 2 and not joined.contains("ask_player_name") and joined.to_lower().contains("utara")
	lvl.queue_free()

	# Dialog asli prolog.dialogue tetap memanggil ask_player_name (sekali);
	# cukup diperiksa dari berkasnya (iterasi akan memicu popup nama yang
	# menunggu input sehingga menggantung di headless).
	var prolog_src: String = FileAccess.get_file_as_string("res://data/dialog/prolog.dialogue")
	print("[P42] prolog has_ask=", prolog_src.contains("ask_player_name"))
	ok = ok and prolog_src.contains("ask_player_name")

	# --- (3) SFX ketik: balon punya stream + pemutar runtime ---
	var bp: PackedScene = load("res://scenes/ui/ui_dialogue_balloon.tscn") as PackedScene
	var balloon: Node = bp.instantiate()
	add_child(balloon)
	await get_tree().process_frame
	var has_stream: bool = balloon.get("type_sfx") != null
	var player: Node = balloon.get_node_or_null("TypeSfx")
	print("[P42] balloon type_sfx=", has_stream, " TypeSfx=", player != null)
	ok = ok and has_stream and player != null
	if player != null:
		balloon.call("_on_spoke", "a", 0, 1.0)
		balloon.call("_on_spoke", " ", 1, 1.0)
		await get_tree().process_frame
	balloon.queue_free()

	# --- (1) Cap SFX: env_palm_oil punya start/duration; audio_cue bounds terisi ---
	var palm_scene: PackedScene = load("res://scenes/environment/env_palm_oil.tscn") as PackedScene
	var palm: Node = palm_scene.instantiate()
	add_child(palm)
	await get_tree().process_frame
	print("[P42] palm start=", palm.get("pull_sfx_start"), " dur=", palm.get("pull_sfx_duration"), " stream=", palm.get("pull_sfx") != null)
	ok = ok and float(palm.get("pull_sfx_duration")) > 0.0 and palm.get("pull_sfx") != null
	palm.queue_free()

	var cues: Node = (load("res://scenes/system/audio_cues.tscn") as PackedScene).instantiate()
	add_child(cues)
	await get_tree().process_frame
	var bounds: Dictionary = cues.get("DEFAULT_SFX_BOUNDS")
	print("[P42] audio_cue bounds keys=", bounds.keys())
	# Uji _play dengan bounds (tidak boleh error) pada pemutar.
	cues.call("_play", cues.get_node("Sfx"), cues.get("plant_stream"), "plant")
	await get_tree().process_frame
	ok = ok and not bounds.is_empty()
	cues.queue_free()

	print("[P42] RESULT=", "PASS" if ok else "FAIL")

func _all_lines(res: DialogueResource) -> Array[String]:
	var out: Array[String] = []
	if res == null:
		return out
	var line: DialogueLine = await res.get_next_dialogue_line("start", [])
	var guard: int = 0
	while line != null and guard < 100:
		out.append(line.text)
		if line.next_id.is_empty():
			break
		line = await res.get_next_dialogue_line(line.next_id, [])
		guard += 1
	return out

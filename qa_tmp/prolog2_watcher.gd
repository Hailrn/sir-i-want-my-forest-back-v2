extends Node
## Watcher probe Prolog 2: ditambahkan langsung ke root tree agar **selamat**
## saat controller Prolog 2 berpindah scene ke `lvl_village.tscn`, lalu
## memverifikasi scene tujuan dan keluar.

var _frames: int = 0
const MAX_FRAMES: int = 60 * 90


func _process(_delta: float) -> void:
	_frames += 1
	var cs: Node = get_tree().current_scene
	if cs != null and cs.scene_file_path.ends_with("lvl_village.tscn"):
		print("[WATCH] current_scene=", cs.scene_file_path)
		print("[WATCH] PrologVillage di desa=", cs.find_child("PrologVillage", true, false) != null)
		print("[WATCH] DepartDoor=", cs.find_child("DepartDoor", true, false) != null,
			" Shop=", cs.find_child("Shop", true, false) != null,
			" Ibu=", cs.find_child("Ibu", true, false) != null)
		print("[WATCH] meta prolog_village_done=", GameState.get_meta(&"prolog_village_done", false))
		print("[WATCH] SELESAI")
		get_tree().quit()
	elif _frames > MAX_FRAMES:
		print("[WATCH] TIMEOUT current_scene=",
			cs.scene_file_path if cs != null else "<null>")
		get_tree().quit()

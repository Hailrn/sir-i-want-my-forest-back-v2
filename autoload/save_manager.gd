extends Node
## SaveManager — simpan/muat permainan (Prompt 24).
##
## Satu slot **otomatis** (`auto`, ditimpa tiap `AUTOSAVE_INTERVAL` detik) dan
## tiga slot **manual** (`slot1`..`slot3`). Berkas JSON di `user://saves/`.
##
## Isi satu save: state run (`GameState.serialize_run()` — uang, inventory,
## sanity/HP, fase, statistik, meta cerita, senter, kericuhan), **state dunia**
## per level (sawit dicabut, bibit ditanam, kamera/bukti terpasang, altar
## selesai, keberanian boss), progres objektif per level, path scene + posisi
## pemain.
##
## Keamanan (permintaan user): semua nilai dipulihkan dengan **set** (bukan
## tambah) sehingga tidak ada duplikasi uang/item; inventory GLoot
## `deserialize()` mengosongkan dulu; bibit awal & penghitungan objektif
## dilewati saat memuat (`GameState.loading_save`) agar tidak ganda; berkas
## ditulis lewat berkas sementara lalu di-*rename* (tidak korup bila gagal).

## Slot otomatis (hanya satu, selalu ditimpa).
const AUTOSAVE_SLOT: String = "auto"
## Slot manual (dipilih pemain).
const MANUAL_SLOTS: Array[String] = ["slot1", "slot2", "slot3"]
## Semua slot (auto + manual) untuk daftar muat.
const ALL_SLOTS: Array[String] = ["auto", "slot1", "slot2", "slot3"]
## Versi format berkas save; naikkan bila struktur berubah.
const SAVE_VERSION: int = 1
## Jarak autosave (detik).
const AUTOSAVE_INTERVAL: float = 300.0
## Folder berkas save.
const SAVE_DIR: String = "user://saves"
## Scene yang boleh disimpan (level gameplay; bukan menu/prolog/epilog).
const SAVABLE_SCENES: Array[String] = [
	"res://scenes/levels/lvl_prolog2.tscn",
	"res://scenes/levels/lvl_pre_l1.tscn",
	"res://scenes/levels/lvl_village.tscn",
	"res://scenes/levels/lvl_1.tscn",
	"res://scenes/levels/lvl_2.tscn",
	"res://scenes/levels/lvl_3.tscn",
]
## Nama level yang ramah untuk ditampilkan di daftar slot.
const SCENE_LABELS: Dictionary = {
	"res://scenes/levels/lvl_prolog.tscn": "Prolog",
	"res://scenes/levels/lvl_prolog2.tscn": "Prolog 2",
	"res://scenes/levels/lvl_pre_l1.tscn": "Koridor Hutan",
	"res://scenes/levels/lvl_village.tscn": "Desa",
	"res://scenes/levels/lvl_1.tscn": "Level 1",
	"res://scenes/levels/lvl_2.tscn": "Level 2",
	"res://scenes/levels/lvl_3.tscn": "Level 3",
	"res://scenes/levels/lvl_epilog.tscn": "Epilog",
}
## Nama scene yang dipakai deteksi toko terbuka (sama dgn ui_pause).
const SHOP_NODE_NAME: String = "ShopUI"

## Dipancarkan setelah percobaan menyimpan (berhasil atau tidak).
signal save_completed(slot_id: String, ok: bool)
## Dipancarkan saat memuat mulai (sebelum pergantian scene).
signal load_started(slot_id: String)
## Dipancarkan saat isi slot berubah (simpan/hapus) agar UI menyegarkan.
signal slots_changed

## Akumulator waktu menuju autosave berikutnya.
var _autosave_elapsed: float = 0.0
## True saat dialog aktif (autosave ditunda).
var _dialog_active: bool = false


func _ready() -> void:
	_ensure_dir()
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)


func _process(delta: float) -> void:
	if _autosave_elapsed < AUTOSAVE_INTERVAL:
		_autosave_elapsed += delta
	if _autosave_elapsed < AUTOSAVE_INTERVAL:
		return
	# Cap di ambang, jangan menumpuk: begitu kondisi mengizinkan (tidak
	# pause/dialog/toko/transisi, di scene yang bisa disimpan) autosave langsung
	# terjadi. Tidak mereset timer saat tertunda agar progres tidak hilang.
	_autosave_elapsed = AUTOSAVE_INTERVAL
	if autosave_allowed():
		save_to_slot(AUTOSAVE_SLOT)


# ---------------------------------------------------------------------------
# Simpan
# ---------------------------------------------------------------------------

## True bila menyimpan manual boleh dilakukan sekarang (scene level + pemain ada).
func can_save_now() -> bool:
	var path: String = GameState.current_scene_path()
	if not SAVABLE_SCENES.has(path):
		return false
	if SceneManager.is_transitioning():
		return false
	var scene: Node = get_tree().current_scene
	if scene == null or scene.find_child("Player", true, false) == null:
		return false
	return true


## Syarat autosave: kondisi manual terpenuhi dan tidak sedang jeda/dialog/toko.
func autosave_allowed() -> bool:
	if get_tree().paused:
		return false
	if _dialog_active:
		return false
	if _shop_open():
		return false
	return can_save_now()


## Menyimpan ke `slot_id`. Mengembalikan true bila berhasil.
func save_to_slot(slot_id: String) -> bool:
	if not ALL_SLOTS.has(slot_id):
		push_warning("[SaveManager] slot tidak dikenal: %s" % slot_id)
		return false
	if not can_save_now():
		print("[SaveManager] simpan diabaikan (scene tidak bisa disimpan sekarang)")
		save_completed.emit(slot_id, false)
		return false
	var data: Dictionary = _gather()
	if data.is_empty():
		save_completed.emit(slot_id, false)
		return false
	var ok: bool = _write_slot(slot_id, data)
	if ok:
		# Hanya autosave yang mereset penghitungnya; simpan manual tidak, agar
		# autosave tetap muncul tiap `AUTOSAVE_INTERVAL` walau pemain sering
		# menyimpan sendiri.
		if slot_id == AUTOSAVE_SLOT:
			_autosave_elapsed = 0.0
		print("[SaveManager] tersimpan ke '%s' (%s)" % [slot_id, data.get("scene_label", "?")])
		save_completed.emit(slot_id, true)
		slots_changed.emit()
	else:
		push_warning("[SaveManager] gagal menyimpan ke '%s'" % slot_id)
		save_completed.emit(slot_id, false)
	return ok


## Mengumpulkan seluruh data save dari kondisi permainan saat ini.
func _gather() -> Dictionary:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return {}
	var scene_path: String = scene.scene_file_path
	if scene_path == "":
		return {}
	_capture_live_objects(scene, scene_path)
	var position: Array = []
	var player: Node2D = scene.find_child("Player", true, false) as Node2D
	if player != null:
		position = [player.global_position.x, player.global_position.y]
	return {
		"version": SAVE_VERSION,
		"timestamp": int(Time.get_unix_time_from_system()),
		"datetime": Time.get_datetime_string_from_system(false, true),
		"scene_path": scene_path,
		"scene_label": scene_label(scene_path),
		"player_position": position,
		"run": GameState.serialize_run(),
		"world": GameState.world_state.duplicate(true),
		"level_progress": GameState.level_progress.duplicate(true),
	}


## Menanyakan state objek yang "hidup" (tidak dilepas) saat menyimpan.
## Objek yang dilepas (sawit/bukti) mencatat state-nya sendiri saat berubah.
func _capture_live_objects(scene: Node, scene_path: String) -> void:
	var boss: Node = scene.find_child("Boss", true, false)
	if boss != null and boss.has_method("save_state"):
		GameState.set_world_state(scene_path, GameState.persist_id(boss), boss.call("save_state"))


# ---------------------------------------------------------------------------
# Muat
# ---------------------------------------------------------------------------

## Memuat `slot_id` lalu berpindah ke scene tersimpan. Mengembalikan true bila
## berkas valid (pergantian scene berjalan asinkron).
func load_from_slot(slot_id: String) -> bool:
	var data: Dictionary = _read_slot(slot_id)
	if data.is_empty():
		push_warning("[SaveManager] slot '%s' kosong / rusak" % slot_id)
		return false
	var scene_path: String = String(data.get("scene_path", ""))
	if scene_path == "" or not ResourceLoader.exists(scene_path):
		push_warning("[SaveManager] scene save tidak ditemukan: %s" % scene_path)
		return false
	if SceneManager.is_transitioning():
		push_warning("[SaveManager] muat diabaikan: transisi scene sedang berjalan")
		return false
	var run: Variant = data.get("run", {})
	var run_data: Dictionary = run as Dictionary if run is Dictionary else {}
	print("[SaveManager] memuat '%s' -> %s" % [slot_id, scene_path])
	load_started.emit(slot_id)
	GameState.loading_save = true
	GameState.apply_run(run_data)
	var world: Variant = data.get("world", {})
	GameState.world_state = (world as Dictionary).duplicate(true) if world is Dictionary else {}
	var progress: Variant = data.get("level_progress", {})
	GameState.level_progress = (progress as Dictionary).duplicate(true) if progress is Dictionary else {}
	get_tree().paused = false

	# Layar ditahan hitam (`fade_in=false`) sampai seluruh state dipulihkan, agar
	# pemain tidak melihat scene muncul di spawn lalu ter-teleport.
	await SceneManager.change_scene(scene_path, SceneManager.DEFAULT_SPAWN_ID, false)

	# Fase & posisi pemain dipulihkan setelah scene siap (scene mengeset fase awal).
	var phase_value: int = int(run_data.get("phase", -1)) if not run_data.is_empty() else -1
	if phase_value >= 0:
		GameState.set_phase(phase_value)
	_restore_player_position(data)
	# Beri satu frame agar perubahan posisi/kamera diterapkan sebelum tampil.
	await get_tree().process_frame
	GameState.loading_save = false
	GameState.refresh_ui_signals()
	await SceneManager.fade_in()
	print("[SaveManager] selesai memuat '%s'" % slot_id)
	return true


func _restore_player_position(data: Dictionary) -> void:
	var position: Variant = data.get("player_position", [])
	if not (position is Array) or (position as Array).size() != 2:
		return
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	var player: Node2D = scene.find_child("Player", true, false) as Node2D
	if player == null:
		return
	player.global_position = Vector2(float((position as Array)[0]), float((position as Array)[1]))
	# Snap kamera agar tidak meluncur dari spawn ke posisi tersimpan saat layar
	# memudar masuk (player Camera2D memakai position smoothing).
	var camera: Node = player.get_node_or_null("Camera2D")
	if camera is Camera2D:
		(camera as Camera2D).reset_smoothing()


# ---------------------------------------------------------------------------
# Info slot / berkas
# ---------------------------------------------------------------------------

## True bila berkas slot ada.
func has_slot(slot_id: String) -> bool:
	return FileAccess.file_exists(_slot_path(slot_id))


## Info ringkas satu slot untuk UI; `{}` bila kosong/rusak.
func get_slot_info(slot_id: String) -> Dictionary:
	var data: Dictionary = _read_slot(slot_id)
	if data.is_empty():
		return {}
	return {
		"slot": slot_id,
		"timestamp": int(data.get("timestamp", 0)),
		"datetime": String(data.get("datetime", "")),
		"scene_label": String(data.get("scene_label", "?")),
		"scene_path": String(data.get("scene_path", "")),
	}


## Slot tersimpan dengan stempel waktu terbaru; "" bila tidak ada save.
func get_latest_slot() -> String:
	var best: String = ""
	var best_time: int = -1
	for slot: String in ALL_SLOTS:
		var info: Dictionary = get_slot_info(slot)
		if info.is_empty():
			continue
		var stamp: int = int(info.get("timestamp", 0))
		if stamp > best_time:
			best_time = stamp
			best = slot
	return best


## Menghapus satu slot.
func delete_slot(slot_id: String) -> void:
	if not ALL_SLOTS.has(slot_id):
		return
	if has_slot(slot_id):
		DirAccess.remove_absolute(_slot_path(slot_id))
		slots_changed.emit()


## Nama tampilan ramah untuk sebuah slot.
func slot_display_name(slot_id: String) -> String:
	match slot_id:
		AUTOSAVE_SLOT:
			return "Otomatis"
		"slot1":
			return "Slot 1"
		"slot2":
			return "Slot 2"
		"slot3":
			return "Slot 3"
		_:
			return slot_id


## Nama level ramah untuk sebuah path scene.
func scene_label(scene_path: String) -> String:
	return String(SCENE_LABELS.get(scene_path, scene_path.get_file()))


## Menyiapkan ulang timer autosave (mis. saat memulai game baru).
func reset_autosave_timer() -> void:
	_autosave_elapsed = 0.0


# ---------------------------------------------------------------------------
# Internal
# ---------------------------------------------------------------------------

func _slot_path(slot_id: String) -> String:
	return SAVE_DIR.path_join(slot_id + ".json")


func _ensure_dir() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		var err: Error = DirAccess.make_dir_recursive_absolute(SAVE_DIR)
		if err != OK:
			push_warning("[SaveManager] gagal membuat folder %s (error %d)" % [SAVE_DIR, err])


## Menulis JSON ke berkas sementara lalu me-*rename* (atomik) agar tidak korup.
func _write_slot(slot_id: String, data: Dictionary) -> bool:
	_ensure_dir()
	var final_path: String = _slot_path(slot_id)
	var tmp_path: String = final_path + ".tmp"
	var file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_warning("[SaveManager] gagal membuka %s" % tmp_path)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	var err: Error = DirAccess.rename_absolute(tmp_path, final_path)
	if err != OK:
		push_warning("[SaveManager] gagal menulis %s (error %d)" % [final_path, err])
		DirAccess.remove_absolute(tmp_path)
		return false
	return true


## Membaca & mengurai satu slot; `{}` bila kosong/rusak.
func _read_slot(slot_id: String) -> Dictionary:
	var path: String = _slot_path(slot_id)
	if not FileAccess.file_exists(path):
		return {}
	var text: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("[SaveManager] berkas save rusak: %s" % path)
		return {}
	var data: Dictionary = parsed
	if int(data.get("version", 0)) > SAVE_VERSION:
		push_warning("[SaveManager] versi save lebih baru dari game: %s" % path)
		return {}
	return data


## Toko (ui_shop) hadir sebagai `ShopUI` di scene aktif saat dibuka.
func _shop_open() -> bool:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return false
	var shop: Node = scene.find_child(SHOP_NODE_NAME, true, false)
	if shop is CanvasLayer:
		return (shop as CanvasLayer).visible
	return false


func _on_dialog_started() -> void:
	_dialog_active = true


func _on_dialog_ended() -> void:
	_dialog_active = false

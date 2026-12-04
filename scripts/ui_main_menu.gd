extends Control
## ui_main_menu — menu utama (Sprint 3, Prompt 14; GDD §6 Must).
##
## Judul game + tombol "Mulai" (memulai Prolog), "Lanjutkan" (slot terbaru),
## "Muat Permainan" (pilih slot mana pun lewat `ui_save_menu`), dan "Keluar".
## "Mulai" memuat scene prolog dari `data/levels.json` (id `prolog`); bila id
## belum diisi, jatuh ke path default `res://scenes/levels/lvl_prolog.tscn`.
##
## Prompt 18: "Mulai" memanggil `GameState.reset_new_game()` agar run baru
## bersih (BUG-011), dan `--smoke` (cmdline user args) menjalankan smoke check
## isi build lalu keluar dengan kode status.
##
## Placeholder (AGENTS.md §2, D-008): latar `ColorRect` + `Label`/`Button`
## bawaan; tanpa berkas gambar. Skin final menyusul di `assets/final/ui/`.

## Path cadangan bila id `prolog` di `data/levels.json` masih `null`.
const PROLOG_DEFAULT_PATH: String = "res://scenes/levels/lvl_prolog.tscn"
## Id level prolog di `data/levels.json`.
const PROLOG_LEVEL_ID: StringName = &"prolog"
## Id di `data/levels.json` yang khusus uji dan tidak ikut smoke check.
const SMOKE_SKIP_LEVEL_IDS: Array[String] = ["lvl_test_a", "lvl_test_b"]
## Scene uji yang harus **tidak ada** di build ekspor (`export_presets.cfg`).
const TEST_SCENE_PATHS: Array[String] = [
	"res://scenes/levels/lvl_hello.tscn",
	"res://scenes/levels/lvl_test_a.tscn",
	"res://scenes/levels/lvl_test_b.tscn",
	"res://scenes/levels/lvl_test_iso.tscn",
	"res://scenes/levels/lvl_sprint1_demo.tscn",
	"res://scenes/environment/env_interact_dummy.tscn",
]
## Berkas dokumentasi/prompt yang harus tidak ada di build ekspor.
const DEV_ONLY_FILES: Array[String] = [
	"res://docs/ECONOMY.md",
	"res://docs/GDD.md",
	"res://prompts/17_build_export.md",
]

#@onready var title_label: Label = $Center/VBox/Title
@onready var start_button: TextureButton = $Center/VBox/StartButton
@onready var continue_button: TextureButton = $Center/VBox/ContinueButton
@onready var load_button: TextureButton = $Center/VBox/LoadButton
@onready var options_button: TextureButton = $Center/VBox/OptionsButton
@onready var quit_button: TextureButton = $Center/VBox/QuitButton
@onready var options_menu: CanvasLayer = $UIOptions
@onready var save_menu: CanvasLayer = $SaveMenu
@onready var continue_confirm: ConfirmationDialog = $ContinueConfirm

## Slot terbaru yang menunggu konfirmasi "Lanjutkan".
var _pending_continue_slot: String = ""


func _ready() -> void:
	#title_label.text = "Sir I want my forest back"
	start_button.pressed.connect(_on_start_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	load_button.pressed.connect(_on_load_pressed)
	options_button.pressed.connect(_on_options_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	continue_confirm.confirmed.connect(_on_continue_confirmed)
	save_menu.load_requested.connect(_on_load_requested)
	save_menu.closed.connect(_on_save_menu_closed)
	start_button.grab_focus()
	# Menu utama tidak pernah dalam keadaan pause.
	get_tree().paused = false
	_refresh_continue_button()
	SaveManager.slots_changed.connect(_refresh_continue_button)
	if "--smoke" in OS.get_cmdline_user_args():
		_run_smoke.call_deferred()


## "Lanjutkan" dan "Muat" hanya aktif bila ada berkas save (otomatis/manual).
func _refresh_continue_button() -> void:
	if continue_button == null or load_button == null:
		return
	var has_any: bool = SaveManager.get_latest_slot() != ""
	continue_button.disabled = not has_any
	load_button.disabled = not has_any


## Memuat slot tersimpan dengan stempel waktu terbaru (otomatis/manual).
## Konfirmasi dulu karena memuat akan membuang progres run yang belum disimpan.
func _on_continue_pressed() -> void:
	var slot_id: String = SaveManager.get_latest_slot()
	if slot_id == "":
		return
	_pending_continue_slot = slot_id
	continue_confirm.popup_centered()


func _on_continue_confirmed() -> void:
	if _pending_continue_slot == "":
		return
	var slot_id: String = _pending_continue_slot
	_pending_continue_slot = ""
	print("[MainMenu] lanjutkan -> slot '%s'" % slot_id)
	SaveManager.load_from_slot(slot_id)


## Tombol "Muat": buka daftar slot (otomatis + manual) agar pemain memilih
## simpanan mana yang dimuat, bukan langsung ke yang terbaru.
func _on_load_pressed() -> void:
	save_menu.open_load()


## Panel slot meminta memuat slot tertentu (sudah dikonfirmasi di dalam panel).
func _on_load_requested(slot_id: String) -> void:
	print("[MainMenu] muat -> slot '%s'" % slot_id)
	SaveManager.load_from_slot(slot_id)


## Panel slot ditutup: kembalikan fokus ke tombol "Muat".
func _on_save_menu_closed() -> void:
	if load_button != null and not load_button.disabled:
		load_button.grab_focus()


func _on_start_pressed() -> void:
	# Run baru selalu bersih (BUG-011): currency, inventory, meta, fase, stats.
	GameState.reset_new_game()
	SaveManager.reset_autosave_timer()
	var path: String = SceneManager.get_level_path(PROLOG_LEVEL_ID)
	if path.is_empty():
		path = PROLOG_DEFAULT_PATH
	print("[MainMenu] mulai -> prolog: %s" % path)
	SceneManager.change_scene(path)


func _on_quit_pressed() -> void:
	print("[MainMenu] keluar")
	get_tree().quit()


## Tombol "Opsi": menu opsi/aksesibilitas (Prompt 20).
func _on_options_pressed() -> void:
	options_menu.open_options()


# ---------------------------------------------------------------------------
# Smoke check build (Prompt 18, Bagian C3)
# ---------------------------------------------------------------------------

## Memuat semua JSON di `data/`, semua `.dialogue`, dan semua path scene di
## `data/levels.json` (kecuali id uji), lalu mencetak `[SMOKE] OK/FAIL` dan
## keluar dengan kode 0/1. Hanya berjalan bila argumen `--smoke` diberikan.
## Daftar `.dialogue`. Di build ekspor, resource ter-import tidak muncul lewat
## `DirAccess` (hanya tersimpan di `.godot/imported`), jadi sumber utamanya
## `ProjectSettings` `internationalization/locale/translations_pot_files` yang
## diisi otomatis importer Dialogue Manager. Scan direktori hanya cadangan.
func _list_dialogue_files() -> Array[String]:
	var result: Array[String] = []
	var setting: Variant = ProjectSettings.get_setting("internationalization/locale/translations_pot_files", [])
	if setting is PackedStringArray or setting is Array:
		for path: Variant in setting:
			var text: String = String(path)
			if text.ends_with(".dialogue") and not result.has(text):
				result.append(text)
	if result.is_empty():
		result = _collect_files("res://data/dialog", ".dialogue")
	return result


func _run_smoke() -> void:
	var failures: Array[String] = []
	var json_files: Array[String] = _collect_files("res://data", ".json")
	if json_files.is_empty():
		failures.append("tidak ada JSON di res://data")
	for path: String in json_files:
		if _parse_json_file(path) == null:
			failures.append("JSON gagal diurai: %s" % path)

	var dialogue_files: Array[String] = _list_dialogue_files()
	if dialogue_files.is_empty():
		failures.append("tidak ada .dialogue di res://data/dialog")
	for path: String in dialogue_files:
		if not _loads_as_resource(path):
			failures.append("dialog gagal dimuat: %s" % path)

	var levels: Dictionary = {}
	var levels_path: String = "res://data/levels.json"
	var parsed: Variant = _parse_json_file(levels_path)
	if parsed is Dictionary:
		levels = parsed
	else:
		failures.append("data/levels.json gagal diurai")
	var scene_count: int = 0
	for level_id: String in levels.keys():
		if level_id in SMOKE_SKIP_LEVEL_IDS:
			continue
		var scene_path: String = String(levels[level_id])
		if scene_path.is_empty():
			continue
		scene_count += 1
		if not ResourceLoader.exists(scene_path):
			failures.append("scene level tidak ada: %s (%s)" % [scene_path, level_id])
		elif not (load(scene_path) is PackedScene):
			failures.append("scene level bukan PackedScene: %s" % scene_path)

	print("[SMOKE] debug_build=%s json=%d dialogue=%d levels=%d" % [
		OS.is_debug_build(), json_files.size(), dialogue_files.size(), scene_count
	])
	# Hanya di build ekspor: scene uji & folder pengembangan tidak boleh ikut.
	if OS.has_feature("template"):
		for test_path: String in TEST_SCENE_PATHS:
			if ResourceLoader.exists(test_path):
				failures.append("scene uji ikut terekspor: %s" % test_path)
		for dev_file: String in DEV_ONLY_FILES:
			if FileAccess.file_exists(dev_file):
				failures.append("berkas pengembangan ikut terekspor: %s" % dev_file)
	if failures.is_empty():
		print("[SMOKE] OK")
		get_tree().quit(0)
		return
	for message: String in failures:
		printerr("[SMOKE] FAIL %s" % message)
	print("[SMOKE] FAIL total=%d" % failures.size())
	get_tree().quit(1)


## Mengumpulkan berkas dengan akhiran tertentu di bawah `root` secara rekursif.
## Di build ekspor, resource ter-import muncul sebagai `<nama>.remap`; akhiran itu
## dilepas agar path yang dikembalikan tetap path logis (`res://.../x.dialogue`).
func _collect_files(root: String, suffix: String) -> Array[String]:
	var result: Array[String] = []
	var dir: DirAccess = DirAccess.open(root)
	if dir == null:
		return result
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while entry != "":
		if not entry.begins_with("."):
			var clean: String = entry.trim_suffix(".remap")
			var full_path: String = root.path_join(clean)
			if dir.current_is_dir():
				result.append_array(_collect_files(full_path, suffix))
			elif entry == clean and clean.ends_with(suffix):
				result.append(full_path)
			elif entry != clean and clean.ends_with(suffix) and not result.has(full_path):
				result.append(full_path)
		entry = dir.get_next()
	dir.list_dir_end()
	return result


## Mengurai JSON dari disk/PCK; null bila gagal.
func _parse_json_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


## True bila berkas resource (impor, mis. `.dialogue`) bisa dimuat.
func _loads_as_resource(path: String) -> bool:
	return ResourceLoader.exists(path) and load(path) != null

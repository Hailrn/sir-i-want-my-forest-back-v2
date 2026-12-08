extends Control
## ui_main_menu — menu utama (Sprint 3, Prompt 14; GDD §6 Must).
##
## Sejak penyesuaian pasca-handover, menu utama dan cutscene prolog **menyatu
## dalam satu scene**: scene prolog (`lvl_prolog.tscn`, `auto_start = false`)
## berjalan sebagai latar di dalam `SubViewport` (sisi kanan layar), sedangkan
## HUD menu (panel bayangan + tombol) berada di kiri pada `CanvasLayer`.
##
## Tombol "Mulai" (prolog), "Lanjutkan" (slot terbaru), "Muat Permainan" (pilih
## slot lewat `ui_save_menu`), "Opsi", dan "Keluar". Sebelum "Mulai" ditekan,
## bus di latar berulang-ulang datang/pergi; setelah ditekan HUD menu digeser
## keluar layar, kamera bergeser ke kanan, dan bus berhenti menurunkan Disa lalu
## cutscene prolog berjalan seperti biasa.
##
## Prompt 18: "Mulai" memanggil `GameState.reset_new_game()` agar run baru
## bersih (BUG-011), dan `--smoke` (cmdline user args) menjalankan smoke check
## isi build lalu keluar dengan kode status.
##
## Placeholder (AGENTS.md §2, D-008): panel bayangan memakai gradient bawaan,
## tombol memakai aset `assets/HUD/`; latar cutscene memakai placeholder prolog.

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
@onready var start_button: TextureButton = $MenuHUD/Center/VBox/StartButton
@onready var continue_button: TextureButton = $MenuHUD/Center/VBox/ContinueButton
@onready var load_button: TextureButton = $MenuHUD/Center/VBox/LoadButton
@onready var options_button: TextureButton = $MenuHUD/Center/VBox/OptionsButton
@onready var quit_button: TextureButton = $MenuHUD/Center/VBox/QuitButton
@onready var menu_hud: CanvasLayer = $MenuHUD
@onready var prolog: Node = $World/SubViewport/Prolog
@onready var options_menu: CanvasLayer = $UIOptions
@onready var save_menu: CanvasLayer = $SaveMenu
@onready var continue_confirm: UIConfirmPopup = $ConfirmLayer/ContinueConfirm

@export_group("Menu Transition")
## Sejauh mana HUD menu digeser (px) saat "Mulai" ditekan (negatif = ke atas).
@export var menu_slide_distance: float = 780.0
## Lama animasi HUD menu keluar layar (dtk).
@export var menu_slide_duration: float = 0.6

## Slot terbaru yang menunggu konfirmasi "Lanjutkan".
var _pending_continue_slot: String = ""
## True setelah "Mulai" ditekan agar tidak terpicu dua kali.
var _starting: bool = false


func _ready() -> void:
	#title_label.text = "Sir I want my forest back"
	start_button.pressed.connect(_on_start_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	load_button.pressed.connect(_on_load_pressed)
	options_button.pressed.connect(_on_options_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	continue_confirm.confirmed.connect(_on_continue_confirmed)
	continue_confirm.cancelled.connect(_on_continue_cancelled)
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
	continue_confirm.open("Lanjutkan Permainan?",
		"Muat simpanan terakhir? Progres yang belum disimpan akan hilang.", "Lanjutkan", "Batal")


## Popup konfirmasi terbuka: ESC membatalkannya (bukan menutup game).
func _unhandled_input(event: InputEvent) -> void:
	if continue_confirm == null or not continue_confirm.is_open():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		continue_confirm.cancel()


func _on_continue_cancelled() -> void:
	_pending_continue_slot = ""
	if continue_button != null and not continue_button.disabled:
		continue_button.grab_focus()


func _on_continue_confirmed() -> void:
	if _pending_continue_slot == "":
		return
	var slot_id: String = _pending_continue_slot
	_pending_continue_slot = ""
	print("[MainMenu] lanjutkan -> slot '%s'" % slot_id)
	var ok: bool = await SaveManager.load_from_slot(slot_id)
	if not ok:
		push_warning("[MainMenu] gagal memuat slot '%s' (berkas rusak atau transisi tertahan)" % slot_id)


## Tombol "Muat": buka daftar slot (otomatis + manual) agar pemain memilih
## simpanan mana yang dimuat, bukan langsung ke yang terbaru.
func _on_load_pressed() -> void:
	save_menu.open_load()


## Panel slot meminta memuat slot tertentu (sudah dikonfirmasi di dalam panel).
func _on_load_requested(slot_id: String) -> void:
	print("[MainMenu] muat -> slot '%s'" % slot_id)
	var ok: bool = await SaveManager.load_from_slot(slot_id)
	if not ok:
		push_warning("[MainMenu] gagal memuat slot '%s' (berkas rusak atau transisi tertahan)" % slot_id)


## Panel slot ditutup: kembalikan fokus ke tombol "Muat".
func _on_save_menu_closed() -> void:
	if load_button != null and not load_button.disabled:
		load_button.grab_focus()


func _on_start_pressed() -> void:
	if _starting:
		return
	# Run baru selalu bersih (BUG-011): currency, inventory, meta, fase, stats.
	GameState.reset_new_game()
	SaveManager.reset_autosave_timer()
	print("[MainMenu] mulai -> cutscene prolog (latar menyatu)")
	_starting = true
	_set_menu_buttons_enabled(false)
	# Geser HUD menu keluar layar, lalu mulailah cutscene prolog (kamera bergeser
	# ke kanan dan bus berhenti menurunkan Disa).
	await _slide_menu_out()
	if prolog != null and prolog.has_method("start_sequence"):
		prolog.call("start_sequence")


## Geser seluruh HUD menu (panel bayangan + tombol) keluar layar ke atas.
func _slide_menu_out() -> void:
	if menu_hud == null:
		return
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(menu_hud, "offset", Vector2(0.0, -absf(menu_slide_distance)), maxf(menu_slide_duration, 0.01))
	await tween.finished


## Aktifkan/matikan semua tombol menu (dipakai saat transisi keluar).
func _set_menu_buttons_enabled(enabled: bool) -> void:
	var buttons: Array[BaseButton] = [start_button, continue_button, load_button, options_button, quit_button]
	for button: BaseButton in buttons:
		if button != null:
			button.disabled = not enabled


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

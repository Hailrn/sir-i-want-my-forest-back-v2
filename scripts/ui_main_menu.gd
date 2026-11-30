extends Control
## ui_main_menu — menu utama (Sprint 3, Prompt 14; GDD §6 Must).
##
## Judul game + tombol "Mulai" (memulai Prolog) dan "Keluar". "Mulai" memuat
## scene prolog dari `data/levels.json` (id `prolog`); bila id belum diisi,
## jatuh ke path default `res://scenes/lvl_prolog.tscn` (Prompt 14 bag. A).
##
## Placeholder (AGENTS.md §2, D-008): latar `ColorRect` + `Label`/`Button`
## bawaan; tanpa berkas gambar. Skin final menyusul di `assets/final/ui/`.

## Path cadangan bila id `prolog` di `data/levels.json` masih `null`.
const PROLOG_DEFAULT_PATH: String = "res://scenes/lvl_prolog.tscn"
## Id level prolog di `data/levels.json`.
const PROLOG_LEVEL_ID: StringName = &"prolog"

@onready var title_label: Label = $Center/VBox/Title
@onready var start_button: Button = $Center/VBox/StartButton
@onready var quit_button: Button = $Center/VBox/QuitButton


func _ready() -> void:
	title_label.text = "Sir I want my forest back"
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	start_button.grab_focus()
	# Menu utama tidak pernah dalam keadaan pause.
	get_tree().paused = false


func _on_start_pressed() -> void:
	var path: String = SceneManager.get_level_path(PROLOG_LEVEL_ID)
	if path.is_empty():
		path = PROLOG_DEFAULT_PATH
	print("[MainMenu] mulai -> prolog: %s" % path)
	SceneManager.change_scene(path)


func _on_quit_pressed() -> void:
	print("[MainMenu] keluar")
	get_tree().quit()

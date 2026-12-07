extends Control
## ui_end_screen — layar akhir "Tamat" (Sprint 3, Prompt 14 bag. B; GDD §6 Must).
##
## Menampilkan penanda tamat dan tombol "Kembali ke menu" yang memuat
## `ui_main_menu`. Placeholder (AGENTS.md §2, D-008): kontrol bawaan + ColorRect.

const MAIN_MENU_PATH: String = "res://scenes/ui/ui_main_menu.tscn"

@onready var title_label: Label = $Center/VBox/Title
@onready var subtitle_label: Label = $Center/VBox/Subtitle
@onready var menu_button: TextureButton = $Center/VBox/MenuButton


func _ready() -> void:
	title_label.text = "TAMAT"
	subtitle_label.text = "[PLACEHOLDER — Game Research] Hutan mulai pulih."
	menu_button.pressed.connect(_on_menu_pressed)
	menu_button.grab_focus()
	# Layar akhir tidak pernah dalam keadaan pause.
	get_tree().paused = false


func _on_menu_pressed() -> void:
	print("[EndScreen] kembali ke menu")
	SceneManager.change_scene(MAIN_MENU_PATH)
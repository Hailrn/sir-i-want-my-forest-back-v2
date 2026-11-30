extends CanvasLayer
## ui_pause — menu pause (Sprint 3, Prompt 14; GDD §6 Must).
##
## Menjeda game (`get_tree().paused = true`) lewat aksi input `pause` (ESC).
## Root scene dan kontrol anak memakai `process_mode = ALWAYS` (dari .tscn) agar
## tetap menerima input saat tree di-pause. Tombol: "Lanjut" (resume) dan
## "Menu Utama" (resume lalu kembali ke menu).
##
## Dialog aktif tidak boleh di-pause (D-017): selama `SignalBus.dialog_started`
## s/d `dialog_ended`, aksi `pause` diabaikan sehingga ESC tetap dipakai untuk
## melewati animasi ketik balon dialog.
##
## Placeholder (AGENTS.md §2, D-008): Panel/Label/Button bawaan + ColorRect redup.

const MAIN_MENU_PATH: String = "res://scenes/ui_main_menu.tscn"

@onready var resume_button: Button = $Center/Panel/VBox/ResumeButton
@onready var menu_button: Button = $Center/Panel/VBox/MenuButton

## True selama dialog aktif; aksi `pause` diabaikan (D-017).
var _dialog_active: bool = false


func _ready() -> void:
	# Tetap memproses saat tree di-pause (defensif, selain nilai pada .tscn).
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	resume_button.pressed.connect(_on_resume_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)


func _unhandled_input(event: InputEvent) -> void:
	if _dialog_active:
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if is_open():
			close()
		else:
			open()


## True bila menu pause sedang tampil (game terjeda).
func is_open() -> bool:
	return visible


## Menjeda game dan menampilkan menu.
func open() -> void:
	if visible:
		return
	visible = true
	get_tree().paused = true
	resume_button.grab_focus()
	print("[UIPause] pause")


## Melanjutkan game dan menyembunyikan menu.
func close() -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = false
	print("[UIPause] lanjut")


func _on_resume_pressed() -> void:
	close()


func _on_menu_pressed() -> void:
	# Lanjutkan dulu agar fade/transisi SceneManager tidak ikut terjeda.
	close()
	SceneManager.change_scene(MAIN_MENU_PATH)


func _on_dialog_started() -> void:
	_dialog_active = true
	# Dialog beku (D-017); pastikan tidak terjeda saat dialog muncul.
	close()


func _on_dialog_ended() -> void:
	_dialog_active = false

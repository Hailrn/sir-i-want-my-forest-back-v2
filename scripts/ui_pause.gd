extends CanvasLayer
## ui_pause — menu pause (Sprint 3, Prompt 14; GDD §6 Must; Prompt 20 Bagian B).
##
## Menjeda game (`get_tree().paused = true`) lewat aksi input `pause` (ESC).
## Root scene dan kontrol anak memakai `process_mode = ALWAYS` (dari .tscn) agar
## tetap menerima input saat tree di-pause. Tombol: "Lanjut", "Opsi", dan
## "Menu Utama" (meminta konfirmasi dulu karena progres run hilang).
##
## Aturan pause (ditetapkan Prompt 20, dicatat DECISIONS):
##   - dialog aktif (D-017)      -> pause diblokir,
##   - toko terbuka (`ShopUI`)   -> pause diblokir,
##   - fade/transisi SceneManager berjalan -> pause diblokir,
##   - menu opsi/konfirmasi terbuka -> ESC ditangani menu itu, bukan pause.
##
## Placeholder (AGENTS.md §2, D-008): Panel/Label/Button bawaan + ColorRect redup;
## teks konfirmasi bertanda `[PLACEHOLDER — Game Research]`.

const MAIN_MENU_PATH: String = "res://scenes/ui/ui_main_menu.tscn"
const SHOP_NODE_NAME: String = "ShopUI"
const FADE_RECT_PATH: String = "SceneManagerFade/FadeRect"

@onready var resume_button: Button = $Center/Panel/VBox/ResumeButton
@onready var options_button: Button = $Center/Panel/VBox/OptionsButton
@onready var menu_button: Button = $Center/Panel/VBox/MenuButton
@onready var options_menu: CanvasLayer = $UIOptions
@onready var confirm_dialog: ConfirmationDialog = $MainMenuConfirm

## True selama dialog aktif; aksi `pause` diabaikan (D-017).
var _dialog_active: bool = false


func _ready() -> void:
	# Tetap memproses saat tree di-pause (defensif, selain nilai pada .tscn).
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	resume_button.pressed.connect(_on_resume_pressed)
	options_button.pressed.connect(_on_options_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	confirm_dialog.confirmed.connect(_on_menu_confirmed)
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)


func _unhandled_input(event: InputEvent) -> void:
	if _dialog_active:
		return
	# Menu opsi menangani ESC sendiri saat terbuka.
	if is_options_open() or confirm_dialog.visible:
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if is_open():
			close()
		elif can_pause():
			open()


## True bila menu pause sedang tampil (game terjeda).
func is_open() -> bool:
	return visible


## True bila menu opsi sedang terbuka.
func is_options_open() -> bool:
	return options_menu != null and options_menu.visible


## Pause diblokir selama dialog, toko terbuka, atau fade berjalan.
func can_pause() -> bool:
	if _dialog_active:
		return false
	if is_shop_open():
		return false
	if is_fading():
		return false
	return true


## Toko (ui_shop) hadir sebagai `ShopUI` di scene aktif saat dibuka.
func is_shop_open() -> bool:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return false
	var shop: Node = scene.find_child(SHOP_NODE_NAME, true, false)
	if shop is CanvasLayer:
		return (shop as CanvasLayer).visible
	return false


## True selama overlay fade SceneManager belum transparan penuh.
func is_fading() -> bool:
	var rect: Node = SceneManager.get_node_or_null(FADE_RECT_PATH)
	if rect is ColorRect:
		return (rect as ColorRect).color.a > 0.001
	return false


## Menjeda game dan menampilkan menu.
func open() -> void:
	if visible:
		return
	visible = true
	get_tree().paused = true
	resume_button.grab_focus()
	print("[UIPause] pause")


## Melanjutkan game dan menyembunyikan menu (termasuk menu opsi).
func close() -> void:
	if not visible:
		return
	if is_options_open():
		options_menu.close_options()
	visible = false
	get_tree().paused = false
	print("[UIPause] lanjut")


func _on_resume_pressed() -> void:
	close()


func _on_options_pressed() -> void:
	options_menu.open_options()


func _on_menu_pressed() -> void:
	# Progres run hilang -> minta konfirmasi dulu.
	confirm_dialog.popup_centered()


func _on_menu_confirmed() -> void:
	# Lanjutkan dulu agar fade/transisi SceneManager tidak ikut terjeda.
	close()
	SceneManager.change_scene(MAIN_MENU_PATH)


func _on_dialog_started() -> void:
	_dialog_active = true
	# Dialog beku (D-017); pastikan tidak terjeda saat dialog muncul.
	close()


func _on_dialog_ended() -> void:
	_dialog_active = false